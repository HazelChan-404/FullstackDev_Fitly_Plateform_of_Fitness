import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/models/exercise_entry.dart';
import 'package:workout_tracker/models/workout_set.dart';
import 'package:workout_tracker/core/naming/workout_naming_service.dart';

/// Workout Manager Service
///
/// Handles all workout session business logic
/// Manages workout creation, exercise entries, sets, and auto-save
class WorkoutManager {
  final AppDatabase _database;
  final Uuid _uuid;
  Timer? _autoSaveTimer;

  WorkoutManager({required AppDatabase database})
      : _database = database,
        _uuid = const Uuid();

  /// Get current active workout for user
  Future<Workout?> getActiveWorkout(String userId) async {
    return await _database.workoutDao.getActiveWorkout(userId);
  }

  /// Create new workout session
  Future<Workout> createWorkout(String userId) async {
    final workoutName = _generateInitialWorkoutName();
    final now = DateTime.now();

    final workoutId = _uuid.v4();
    final workoutCompanion = WorkoutsTableCompanion.insert(
      id: workoutId,
      userId: userId,
      name: workoutName,
      startTime: now,
      status: WorkoutStatus.active.name,
      totalVolume: const Value(0),
      totalExercises: const Value(0),
      totalSets: const Value(0),
      createdAt: now,
      updatedAt: now,
    );

    await _database.workoutDao.createWorkout(workoutCompanion);

    // Start auto-save timer
    _startAutoSaveTimer(workoutId);

    // Get the created workout
    final workouts = await _database.workoutDao.getUserWorkouts(userId, limit: 1);
    return workouts.first;
  }

  /// Generate initial workout name based on time of day
  String _generateInitialWorkoutName() {
    final now = DateTime.now();
    final hour = now.hour;

    String timeOfDay;
    if (hour < 12) {
      timeOfDay = 'Morning';
    } else if (hour < 17) {
      timeOfDay = 'Afternoon';
    } else {
      timeOfDay = 'Evening';
    }

    return '$timeOfDay Workout';
  }

  /// Generate intelligent workout name based on workout content
  Future<String> generateIntelligentWorkoutName(
    String workoutId,
    List<ExerciseEntry> exerciseEntries, [
    List<Exercise>? exercises,
  ]) async {
    try {
      // Get workout data
      final workout = await _database.workoutDao.getWorkoutById(workoutId);
      if (workout == null) return 'Untitled Workout';

      // Use naming service to generate name
      final namingService = WorkoutNamingService.instance;
      final workoutName = namingService.generateWorkoutName(
        workout,
        exerciseEntries,
        exercises,
      );

      // Update workout with new name
      await _database.workoutDao.updateWorkout(
        workoutId,
        WorkoutsTableCompanion(name: Value(workoutName)),
      );

      return workoutName;
    } catch (e) {
      debugPrint('❌ Error generating intelligent workout name: $e');
      return 'Untitled Workout';
    }
  }

  /// Get workout name suggestions
  Future<List<WorkoutNameSuggestion>> getWorkoutNameSuggestions(
    String workoutId,
    List<ExerciseEntry> exerciseEntries, [
    List<Exercise>? exercises,
  ]) async {
    try {
      // Get workout data
      final workout = await _database.workoutDao.getWorkoutById(workoutId);
      if (workout == null) return [];

      // Use naming service to generate suggestions
      final namingService = WorkoutNamingService.instance;
      return namingService.generateNameSuggestions(
        workout,
        exerciseEntries,
        exercises,
      );
    } catch (e) {
      debugPrint('❌ Error generating workout name suggestions: $e');
      return [];
    }
  }

  /// Add exercise to workout
  Future<ExerciseEntry> addExerciseToWorkout(
    String workoutId,
    String exerciseId, {
    String? notes,
  }) async {
    // Get current exercise count for ordering
    final existingEntries = await _database.exerciseEntryDao
        .getWorkoutExerciseEntries(workoutId);
    final order = existingEntries.length;

    final entryCompanion = ExerciseEntriesTableCompanion.insert(
      id: _uuid.v4(),
      workoutId: workoutId,
      exerciseId: exerciseId,
      notes: notes != null ? Value(notes) : const Value.absent(),
      completed: const Value(false),
      order: order,
      totalVolume: const Value(0),
      totalSets: const Value(0),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _database.exerciseEntryDao.createExerciseEntry(entryCompanion);

    // Update workout total exercises
    await _updateWorkoutTotals(workoutId);

    // Get the created entry
    final entries = await _database.exerciseEntryDao
        .getWorkoutExerciseEntries(workoutId);
    return entries.last;
  }

  /// Add set to exercise entry
  Future<WorkoutSet> addSetToExerciseEntry(
    String exerciseEntryId, {
    double? weight,
    int? reps,
    int? duration,
    double? distance,
    int? workTime,
    int? restTime,
    double? perceivedExertion,
    String? notes,
    String setType = 'strength',
  }) async {
    // Get current set count for ordering
    final existingSets = await _database.workoutSetDao
        .getExerciseEntrySets(exerciseEntryId);
    final order = existingSets.length;

    final setCompanion = WorkoutSetsTableCompanion.insert(
      id: _uuid.v4(),
      exerciseEntryId: exerciseEntryId,
      type: setType,
      weight: weight != null ? Value(weight) : const Value.absent(),
      reps: reps != null ? Value(reps) : const Value.absent(),
      duration: duration != null ? Value(duration) : const Value.absent(),
      distance: distance != null ? Value(distance) : const Value.absent(),
      workTime: workTime != null ? Value(workTime) : const Value.absent(),
      restTime: restTime != null ? Value(restTime) : const Value.absent(),
      perceivedExertion: perceivedExertion != null
          ? Value(perceivedExertion)
          : const Value.absent(),
      completed: const Value(false),
      order: order,
      timestamp: DateTime.now(),
      notes: notes != null ? Value(notes) : const Value.absent(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _database.workoutSetDao.createWorkoutSet(setCompanion);

    // Get the created set
    final sets = await _database.workoutSetDao
        .getExerciseEntrySets(exerciseEntryId);
    return sets.last;
  }

  /// Complete a set
  Future<void> completeSet(String setId) async {
    await _database.workoutSetDao.updateWorkoutSet(
      setId,
      WorkoutSetsTableCompanion(
        completed: const Value(true),
        timestamp: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
      ),
    );

    // Update exercise entry totals
    final set = await _getSetById(setId);
    if (set != null) {
      await _updateExerciseEntryTotals(set.exerciseEntryId);
    }
  }

  /// Get set by ID
  Future<WorkoutSet?> _getSetById(String setId) async {
    // TODO: Implement getSetById in WorkoutSetDao
    return null; // Placeholder
  }

  /// Update exercise entry totals (volume, sets)
  Future<void> _updateExerciseEntryTotals(String exerciseEntryId) async {
    final sets = await _database.workoutSetDao
        .getExerciseEntrySets(exerciseEntryId);
    final completedSets = sets.where((s) => s.completed).toList();

    // Calculate total volume (weight * reps for strength exercises)
    double totalVolume = 0;
    for (final set in completedSets) {
      if (set.weight != null && set.reps != null) {
        totalVolume += (set.weight! * set.reps!);
      }
    }

    // Update exercise entry
    await _database.exerciseEntryDao.updateExerciseEntry(
      exerciseEntryId,
      ExerciseEntriesTableCompanion(
        totalVolume: Value(totalVolume),
        totalSets: Value(completedSets.length),
        completed: Value(completedSets.isNotEmpty),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Update workout totals (volume, exercises, sets)
  Future<void> _updateWorkoutTotals(String workoutId) async {
    final entries = await _database.exerciseEntryDao
        .getWorkoutExerciseEntries(workoutId);

    int totalExercises = 0;
    int totalSets = 0;
    double totalVolume = 0;

    for (final entry in entries) {
      if (entry.completed) totalExercises++;
      totalSets += entry.totalSets;
      totalVolume += entry.totalVolume;
    }

    // Update workout
    await _database.workoutDao.updateWorkout(
      workoutId,
      WorkoutsTableCompanion(
        totalExercises: Value(totalExercises),
        totalSets: Value(totalSets),
        totalVolume: Value(totalVolume),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Pause workout
  Future<void> pauseWorkout(String workoutId) async {
    await _database.workoutDao.updateWorkout(
      workoutId,
      WorkoutsTableCompanion(
        status: Value(WorkoutStatus.paused.name),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Resume workout
  Future<void> resumeWorkout(String workoutId) async {
    await _database.workoutDao.updateWorkout(
      workoutId,
      WorkoutsTableCompanion(
        status: Value(WorkoutStatus.active.name),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Update workout name
  Future<void> updateWorkoutName(String workoutId, String name) async {
    await _database.workoutDao.updateWorkout(
      workoutId,
      WorkoutsTableCompanion(
        name: Value(name),
        updatedAt: Value(DateTime.now()),
      ),
    );
    debugPrint('✏️ Updated workout name: $workoutId -> "$name"');
  }

  /// Complete workout
  Future<void> completeWorkout(String workoutId, {String? notes}) async {
    final now = DateTime.now();
    final workout = await _database.workoutDao.getWorkoutById(workoutId);

    if (workout == null) {
      debugPrint('⚠️ Workout $workoutId not found when trying to complete');
      return;
    }

    debugPrint('✅ Completing workout: $workoutId (${workout.name})');
    debugPrint('   User ID: ${workout.userId}');
    debugPrint('   Start time: ${workout.startTime}');

    // Calculate duration
    final duration = now.difference(workout.startTime).inSeconds;

    // Stop auto-save timer
    _stopAutoSaveTimer();

    // Complete workout
    await _database.workoutDao.updateWorkout(
      workoutId,
      WorkoutsTableCompanion(
        status: Value(WorkoutStatus.completed.name),
        endTime: Value(now),
        duration: Value(duration),
        notes: notes != null ? Value(notes) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );

    // Final totals update
    await _updateWorkoutTotals(workoutId);

    // Verify workout was saved
    final completedWorkout = await _database.workoutDao.getWorkoutById(workoutId);
    if (completedWorkout != null) {
      debugPrint('✅ Workout saved successfully:');
      debugPrint('   Status: ${completedWorkout.status}');
      debugPrint('   Duration: ${completedWorkout.duration}s');
      debugPrint('   Total sets: ${completedWorkout.totalSets}');
      debugPrint('   Total exercises: ${completedWorkout.totalExercises}');
      debugPrint('   Total volume: ${completedWorkout.totalVolume}');
    } else {
      debugPrint('❌ Failed to verify workout save!');
    }

    // Query all workouts for this user
    final allWorkouts = await _database.workoutDao.getUserWorkouts(workout.userId);
    debugPrint('📊 Total workouts in DB for user ${workout.userId}: ${allWorkouts.length}');
    for (final w in allWorkouts) {
      debugPrint('   - ${w.name} (${w.status}) - ${w.startTime}');
    }
  }

  /// Discard workout (completely delete from database)
  Future<void> discardWorkout(String workoutId) async {
    _stopAutoSaveTimer();

    debugPrint('🗑️ Discarding workout: $workoutId - completely removing from database');
    
    // Completely delete the workout from database (cascade delete will remove related entries and sets)
    await _database.workoutDao.deleteWorkout(workoutId);
    
    debugPrint('✅ Workout $workoutId has been completely deleted from database');
  }

  /// Get workout with all exercises and sets
  Future<WorkoutWithDetails?> getWorkoutWithDetails(String workoutId) async {
    final workout = await _database.workoutDao.getWorkoutById(workoutId);
    if (workout == null) return null;

    final entries = await _database.exerciseEntryDao
        .getWorkoutExerciseEntries(workoutId);

    final List<ExerciseEntryWithSets> entriesWithSets = [];
    for (final entry in entries) {
      final sets = await _database.workoutSetDao
          .getExerciseEntrySets(entry.id);
      entriesWithSets.add(ExerciseEntryWithSets(entry: entry, sets: sets));
    }

    return WorkoutWithDetails(
      workout: workout,
      exerciseEntries: entriesWithSets,
    );
  }

  /// Auto-save timer management
  void _startAutoSaveTimer(String workoutId) {
    _stopAutoSaveTimer();

    _autoSaveTimer = Timer.periodic(
      const Duration(seconds: 30), // Auto-save every 30 seconds
      (_) => _autoSaveWorkout(workoutId),
    );
  }

  void _stopAutoSaveTimer() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = null;
  }

  /// Auto-save workout data
  Future<void> _autoSaveWorkout(String workoutId) async {
    try {
      await _updateWorkoutTotals(workoutId);
    } catch (e) {
      print('Auto-save failed: $e');
    }
  }

  /// Get workout history for user
  Future<List<Workout>> getWorkoutHistory(
    String userId, {
    int? limit,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    if (startDate != null && endDate != null) {
      final workouts = await _database.workoutDao.getWorkoutsByDateRange(
        userId,
        startDate,
        endDate,
      );
      // Apply limit if specified
      if (limit != null && workouts.length > limit) {
        return workouts.take(limit).toList();
      }
      return workouts;
    }

    return await _database.workoutDao.getUserWorkouts(userId, limit: limit);
  }

  /// Delete workout
  Future<void> deleteWorkout(String workoutId) async {
    _stopAutoSaveTimer();
    await _database.workoutDao.deleteWorkout(workoutId);
  }

  /// Dispose resources
  void dispose() {
    _stopAutoSaveTimer();
  }
}

/// Data class for workout with all details
class WorkoutWithDetails {
  final Workout workout;
  final List<ExerciseEntryWithSets> exerciseEntries;

  WorkoutWithDetails({
    required this.workout,
    required this.exerciseEntries,
  });

  Duration get duration {
    if (workout.duration != null) {
      return Duration(seconds: workout.duration!);
    } else if (workout.endTime != null) {
      return workout.endTime!.difference(workout.startTime);
    }
    return Duration.zero;
  }

  int get totalSets {
    return exerciseEntries
        .map((e) => e.sets.length)
        .fold(0, (sum, count) => sum + count);
  }

  int get completedSets {
    return exerciseEntries
        .map((e) => e.sets.where((s) => s.completed).length)
        .fold(0, (sum, count) => sum + count);
  }
}

/// Data class for exercise entry with sets
class ExerciseEntryWithSets {
  final ExerciseEntry entry;
  final List<WorkoutSet> sets;

  ExerciseEntryWithSets({
    required this.entry,
    required this.sets,
  });

  int get completedSetsCount => sets.where((s) => s.completed).length;
  bool get isCompleted => completedSetsCount > 0;
}
