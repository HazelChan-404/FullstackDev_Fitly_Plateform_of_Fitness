import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:fitly/database/app_database.dart';
import 'package:fitly/models/workout_draft_state.dart';
import 'package:fitly/services/workout_diff.dart';

/// Saves workout changes using minimal diff-based database writes
///
/// Computes the minimal set of changes between original and draft states,
/// then applies only those changes in a single atomic transaction.
class OptimizedWorkoutSaver {
  final AppDatabase _db;
  final _uuid = const Uuid();

  OptimizedWorkoutSaver(this._db);

  /// Save workout changes with minimal writes
  ///
  /// Process:
  /// 1. Compute diff between original and draft
  /// 2. Generate real IDs for temp entities
  /// 3. Execute minimal transaction with correct ordering
  /// 4. Return success/error status
  Future<SaveResult> saveWorkoutChanges({
    required String workoutId,
    required WorkoutDraftState original,
    required WorkoutDraftState draft,
  }) async {
    final startTime = DateTime.now();

    try {
      // 1. Compute minimal diff
      debugPrint('🔍 Computing diff for workout $workoutId');
      final diff = computeWorkoutDiff(original, draft);

      if (!diff.hasChanges) {
        debugPrint('ℹ️ No changes detected - skipping save');
        return SaveResult.noChanges();
      }

      debugPrint('📊 Diff summary:');
      debugPrint('   Workout modified: ${diff.workoutModified}');
      debugPrint('   Exercises: +${diff.exercisesAdded.length} -${diff.exercisesRemoved.length} ~${diff.exercisesUpdated.length}');
      debugPrint('   Sets: +${diff.setsAdded.length} -${diff.setsRemoved.length} ~${diff.setsUpdated.length}');

      // 2. Generate real IDs for temp entities (stable within transaction)
      final idMap = _generateRealIds(diff);

      // 3. Execute transaction with correct ordering
      int rowsAffected = 0;
      await _db.transaction(() async {
        rowsAffected = await _applyDiff(workoutId, diff, idMap);
      });

      final duration = DateTime.now().difference(startTime);
      debugPrint('✅ Save complete: $rowsAffected rows affected in ${duration.inMilliseconds}ms');

      return SaveResult.success(
        rowsAffected: rowsAffected,
        duration: duration,
      );
    } catch (e, stack) {
      debugPrint('❌ Save failed: $e');
      debugPrint('Stack: $stack');
      return SaveResult.error(error: e.toString());
    }
  }

  /// Generate real UUIDs for temporary IDs
  ///
  /// Creates stable mapping from temp_* IDs to real UUIDs.
  /// This mapping is used consistently throughout the transaction.
  Map<String, String> _generateRealIds(WorkoutDiff diff) {
    final idMap = <String, String>{};

    // Generate IDs for new exercises
    for (final exerciseEntry in diff.exercisesAdded) {
      if (exerciseEntry.entry.id.startsWith('temp_')) {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final realId = 'ex_${timestamp}_${_uuid.v4().substring(0, 8)}';
        idMap[exerciseEntry.entry.id] = realId;
        debugPrint('   ID mapping: ${exerciseEntry.entry.id} → $realId');
      }
    }

    // Generate IDs for new sets
    for (final set in diff.setsAdded) {
      if (set.id.startsWith('temp_')) {
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final realId = 'set_${timestamp}_${_uuid.v4().substring(0, 8)}';
        idMap[set.id] = realId;
      }
    }

    return idMap;
  }

  /// Apply diff to database in correct order
  ///
  /// Transaction order (critical for foreign key integrity):
  /// 1. Update workout scalars
  /// 2. DELETE in reverse dependency order (sets → exercises)
  /// 3. INSERT in dependency order (exercises → sets)
  /// 4. UPDATE existing entities
  Future<int> _applyDiff(
    String workoutId,
    WorkoutDiff diff,
    Map<String, String> idMap,
  ) async {
    int rowsAffected = 0;

    // 1. Update workout scalars
    if (diff.workoutModified) {
      debugPrint('📝 Updating workout metadata');
      await _db.workoutDao.updateWorkout(
        workoutId,
        WorkoutsTableCompanion(
          name: diff.workoutChangedFields.containsKey('name')
              ? Value(diff.workoutChangedFields['name'] as String)
              : const Value.absent(),
          startTime: diff.workoutChangedFields.containsKey('startTime')
              ? Value(diff.workoutChangedFields['startTime'] as DateTime)
              : const Value.absent(),
          endTime: diff.workoutChangedFields.containsKey('endTime')
              ? Value(diff.workoutChangedFields['endTime'] as DateTime?)
              : const Value.absent(),
          status: diff.workoutChangedFields.containsKey('status')
              ? Value(diff.workoutChangedFields['status'] as String)
              : const Value.absent(),
          notes: diff.workoutChangedFields.containsKey('notes')
              ? Value(diff.workoutChangedFields['notes'] as String?)
              : const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );
      rowsAffected++;
    }

    // 2. DELETE in reverse dependency order
    // 2a. Delete removed sets first
    for (final setId in diff.setsRemoved) {
      debugPrint('🗑️ Deleting set $setId');
      await _db.workoutSetDao.deleteWorkoutSet(setId);
      rowsAffected++;
    }

    // 2b. Delete removed exercises (sets cascade if FK configured)
    for (final exerciseId in diff.exercisesRemoved) {
      debugPrint('🗑️ Deleting exercise $exerciseId');
      await _db.exerciseEntryDao.deleteExerciseEntry(exerciseId);
      rowsAffected++;
    }

    // 3. INSERT in dependency order
    // 3a. Insert new exercises first
    for (final exerciseEntry in diff.exercisesAdded) {
      final realId = idMap[exerciseEntry.entry.id] ?? exerciseEntry.entry.id;
      debugPrint('➕ Creating exercise $realId');

      await _db.exerciseEntryDao.createExerciseEntry(
        ExerciseEntriesTableCompanion.insert(
          id: realId,
          workoutId: workoutId,
          exerciseId: exerciseEntry.entry.exerciseId,
          notes: Value(exerciseEntry.entry.notes),
          completed: Value(exerciseEntry.entry.completed),
          order: exerciseEntry.entry.order,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
      rowsAffected++;

      // 3b. Insert sets for this exercise
      for (final set in exerciseEntry.sets) {
        final realSetId = idMap[set.id] ?? set.id;
        debugPrint('  ➕ Creating set $realSetId');

        await _db.workoutSetDao.createWorkoutSet(
          WorkoutSetsTableCompanion.insert(
            id: realSetId,
            exerciseEntryId: realId, // Use mapped exercise ID
            type: set.type,
            weight: Value(set.weight),
            reps: Value(set.reps),
            duration: Value(set.duration),
            distance: Value(set.distance),
            workTime: Value(set.workTime),
            restTime: Value(set.restTime),
            perceivedExertion: Value(set.perceivedExertion),
            completed: Value(set.completed),
            order: set.order,
            timestamp: set.timestamp,
            notes: Value(set.notes),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
        rowsAffected++;
      }
    }

    // 4. UPDATE existing entities
    // 4a. Update modified exercises
    for (final update in diff.exercisesUpdated) {
      debugPrint('📝 Updating exercise ${update.id}');

      await _db.exerciseEntryDao.updateExerciseEntry(
        update.id,
        ExerciseEntriesTableCompanion(
          notes: update.changedFields.containsKey('notes')
              ? Value(update.changedFields['notes'] as String?)
              : const Value.absent(),
          completed: update.changedFields.containsKey('completed')
              ? Value(update.changedFields['completed'] as bool)
              : const Value.absent(),
          order: update.changedFields.containsKey('order')
              ? Value(update.changedFields['order'] as int)
              : const Value.absent(),
          updatedAt: Value(DateTime.now()),
        ),
      );
      rowsAffected++;
    }

    // 4b. Update modified sets
    for (final set in diff.setsUpdated) {
      debugPrint('📝 Updating set ${set.id}');

      await _db.workoutSetDao.updateWorkoutSet(
        set.id,
        WorkoutSetsTableCompanion(
          weight: Value(set.weight),
          reps: Value(set.reps),
          duration: Value(set.duration),
          distance: Value(set.distance),
          workTime: Value(set.workTime),
          restTime: Value(set.restTime),
          perceivedExertion: Value(set.perceivedExertion),
          completed: Value(set.completed),
          order: Value(set.order),
          notes: Value(set.notes),
          updatedAt: Value(DateTime.now()),
        ),
      );
      rowsAffected++;
    }

    return rowsAffected;
  }
}

/// Result of a save operation
class SaveResult {
  final bool success;
  final int rowsAffected;
  final Duration? duration;
  final String? error;

  SaveResult._({
    required this.success,
    required this.rowsAffected,
    this.duration,
    this.error,
  });

  factory SaveResult.success({
    required int rowsAffected,
    required Duration duration,
  }) {
    return SaveResult._(
      success: true,
      rowsAffected: rowsAffected,
      duration: duration,
    );
  }

  factory SaveResult.noChanges() {
    return SaveResult._(
      success: true,
      rowsAffected: 0,
    );
  }

  factory SaveResult.error({required String error}) {
    return SaveResult._(
      success: false,
      rowsAffected: 0,
      error: error,
    );
  }

  @override
  String toString() {
    if (!success) return 'SaveResult(error: $error)';
    if (rowsAffected == 0) return 'SaveResult(no changes)';
    return 'SaveResult(success: $rowsAffected rows in ${duration?.inMilliseconds}ms)';
  }
}
