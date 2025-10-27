import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:fitly/database/app_database.dart';
import 'package:fitly/models/user.dart';
import 'package:fitly/models/user_preferences.dart';
import 'package:fitly/models/exercise.dart' as exercise_model;
import 'package:fitly/models/workout.dart';
import 'package:fitly/models/exercise_entry.dart';
import 'package:fitly/models/workout_set.dart';
import 'package:fitly/models/feedback.dart';
import 'package:fitly/models/workout_draft.dart';

part 'daos.g.dart';

/// User Data Access Object
@DriftAccessor(tables: [UsersTable, UserPreferencesTable])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(AppDatabase db) : super(db);

  /// Get user by ID
  Future<User?> getUserById(String userId) {
    return (select(usersTable)..where((tbl) => tbl.id.equals(userId))).getSingleOrNull();
  }

  /// Get user with preferences
  Future<UserWithPreferences?> getUserWithPreferences(String userId) {
    final query = select(usersTable).join([
      innerJoin(userPreferencesTable, userPreferencesTable.userId.equalsExp(usersTable.id)),
    ])..where(usersTable.id.equals(userId));

    return query.map((row) => UserWithPreferences(
      user: row.readTable(usersTable),
      preferences: row.readTable(userPreferencesTable),
    )).getSingleOrNull();
  }

  /// Create or update user
  Future<void> upsertUser(UsersTableCompanion user) {
    return into(usersTable).insertOnConflictUpdate(user);
  }

  /// Delete user and all related data
  Future<void> deleteUser(String userId) async {
    // This will cascade delete all related data due to foreign key constraints
    await (delete(usersTable)..where((tbl) => tbl.id.equals(userId))).go();
  }

  /// Update last login time
  Future<void> updateLastLogin(String userId) {
    return (update(usersTable)..where((tbl) => tbl.id.equals(userId)))
        .write(UsersTableCompanion(lastLogin: Value(DateTime.now())));
  }
}

/// User Preferences Data Access Object
@DriftAccessor(tables: [UserPreferencesTable])
class UserPreferencesDao extends DatabaseAccessor<AppDatabase> with _$UserPreferencesDaoMixin {
  UserPreferencesDao(AppDatabase db) : super(db);

  /// Get user preferences
  Future<UserPreferences?> getUserPreferences(String userId) {
    return (select(userPreferencesTable)..where((tbl) => tbl.userId.equals(userId)))
        .getSingleOrNull();
  }

  /// Create or update user preferences
  Future<void> upsertPreferences(UserPreferencesTableCompanion preferences) {
    return into(userPreferencesTable).insertOnConflictUpdate(preferences);
  }

  /// Update specific preference fields
  Future<void> updatePreferences(String userId, UserPreferencesTableCompanion updates) {
    return (update(userPreferencesTable)..where((tbl) => tbl.userId.equals(userId)))
        .write(updates);
  }
}

/// Exercise Data Access Object
@DriftAccessor(tables: [exercise_model.ExercisesTable])
class ExerciseDao extends DatabaseAccessor<AppDatabase> with _$ExerciseDaoMixin {
  ExerciseDao(AppDatabase db) : super(db);

  /// Get all active exercises (both default and user-created)
  Future<List<Exercise>> getAllActiveExercises() {
    return (select(exercisesTable)
          ..where((tbl) => tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Get all exercises (including inactive - for admin purposes)
  Future<List<Exercise>> getAllExercises() {
    return (select(exercisesTable)..orderBy([(tbl) => OrderingTerm.asc(tbl.name)])).get();
  }

  /// Get exercises by category
  Future<List<Exercise>> getExercisesByCategory(String category) {
    return (select(exercisesTable)
          ..where((tbl) => tbl.category.equals(category) & tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Get exercises by type
  Future<List<Exercise>> getExercisesByType(String exerciseType) {
    return (select(exercisesTable)
          ..where((tbl) => tbl.exerciseType.equals(exerciseType) & tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Search exercises by name (searches active exercises only)
  Future<List<Exercise>> searchExercises(String query) {
    return (select(exercisesTable)
          ..where((tbl) => tbl.name.contains(query) & tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Search exercises with filters
  Future<List<Exercise>> searchExercisesWithFilters({
    String? query,
    String? category,
    String? exerciseType,
    String? userId,
    bool? isUserCreated,
  }) {
    var queryBuilder = select(exercisesTable)..where((tbl) => tbl.isActive.equals(true));
    
    if (query != null && query.isNotEmpty) {
      queryBuilder = queryBuilder..where((tbl) => tbl.name.contains(query));
    }
    
    if (category != null && category.isNotEmpty) {
      queryBuilder = queryBuilder..where((tbl) => tbl.category.equals(category));
    }
    
    if (exerciseType != null && exerciseType.isNotEmpty) {
      queryBuilder = queryBuilder..where((tbl) => tbl.exerciseType.equals(exerciseType));
    }
    
    if (userId != null && userId.isNotEmpty) {
      queryBuilder = queryBuilder..where((tbl) => tbl.userId.equals(userId));
    }
    
    if (isUserCreated != null) {
      queryBuilder = queryBuilder..where((tbl) => tbl.isUserCreated.equals(isUserCreated));
    }
    
    return (queryBuilder..orderBy([(tbl) => OrderingTerm.asc(tbl.name)])).get();
  }

  /// Get exercise by ID
  Future<Exercise?> getExerciseById(String exerciseId) {
    return (select(exercisesTable)..where((tbl) => tbl.id.equals(exerciseId)))
        .getSingleOrNull();
  }

  /// Get active exercise by ID
  Future<Exercise?> getActiveExerciseById(String exerciseId) {
    return (select(exercisesTable)
          ..where((tbl) => tbl.id.equals(exerciseId) & tbl.isActive.equals(true)))
        .getSingleOrNull();
  }

  /// Create a new custom exercise
  Future<void> createCustomExercise({
    required String id,
    required String name,
    required String category,
    required String exerciseType,
    required String description,
    required List<String> instructions,
    required List<String> muscleGroups,
    List<String>? equipment,
    List<String>? images,
    required String userId,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await into(exercisesTable).insert(
      ExercisesTableCompanion.insert(
        id: id,
        name: name,
        category: category,
        exerciseType: Value(exerciseType),
        description: description,
        instructions: jsonEncode(instructions),
        equipment: equipment != null ? Value(jsonEncode(equipment)) : const Value(null),
        muscleGroups: jsonEncode(muscleGroups),
        images: images != null ? jsonEncode(images) : '[]',
        userNotes: const Value(null),
        isUserCreated: const Value(true),
        userId: Value(userId),
        createdAt: now,
        updatedAt: Value(now),
        isActive: const Value(true),
      ),
    );
  }

  /// Update an existing custom exercise
  Future<void> updateCustomExercise({
    required String id,
    required String name,
    required String category,
    required String exerciseType,
    required String description,
    required List<String> instructions,
    required List<String> muscleGroups,
    List<String>? equipment,
    List<String>? images,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await (update(exercisesTable)..where((tbl) => tbl.id.equals(id)))
        .write(ExercisesTableCompanion(
          name: Value(name),
          category: Value(category),
          exerciseType: Value(exerciseType),
          description: Value(description),
          instructions: Value(jsonEncode(instructions)),
          equipment: equipment != null ? Value(jsonEncode(equipment)) : const Value(null),
          muscleGroups: Value(jsonEncode(muscleGroups)),
          images: images != null ? Value(jsonEncode(images)) : const Value('[]'),
          updatedAt: Value(now),
        ));
  }

  /// Soft delete an exercise (mark as inactive)
  Future<void> softDeleteExercise(String exerciseId) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await (update(exercisesTable)..where((tbl) => tbl.id.equals(exerciseId)))
        .write(ExercisesTableCompanion(
          isActive: const Value(false),
          updatedAt: Value(now),
        ));
  }

  /// Restore a soft-deleted exercise
  Future<void> restoreExercise(String exerciseId) async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    await (update(exercisesTable)..where((tbl) => tbl.id.equals(exerciseId)))
        .write(ExercisesTableCompanion(
          isActive: const Value(true),
          updatedAt: Value(now),
        ));
  }

  /// Permanently delete an exercise (use with caution)
  Future<void> permanentlyDeleteExercise(String exerciseId) {
    return (delete(exercisesTable)..where((tbl) => tbl.id.equals(exerciseId))).go();
  }

  /// Get exercises for a specific user
  Future<List<Exercise>> getUserExercises(String userId) {
    return (select(exercisesTable)
          ..where((tbl) => tbl.userId.equals(userId) & tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.updatedAt)]))
        .get();
  }

  /// Get default exercises (not user-created)
  Future<List<Exercise>> getDefaultExercises() {
    return (select(exercisesTable)
          ..where((tbl) => tbl.isUserCreated.equals(false) & tbl.isActive.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Update user notes for exercise
  Future<void> updateExerciseNotes(String exerciseId, String notes) {
    return (update(exercisesTable)..where((tbl) => tbl.id.equals(exerciseId)))
        .write(ExercisesTableCompanion(userNotes: Value(notes)));
  }

  /// Get exercises that target specific muscle groups
  Future<List<Exercise>> getExercisesByMuscleGroup(List<String> muscleGroups) {
    // muscleGroups is stored as JSON string, so we use LIKE for matching
    return (select(exercisesTable)
          ..where((tbl) {
            Expression<bool>? condition;
            for (final mg in muscleGroups) {
              final check = tbl.muscleGroups.like('%"$mg"%');
              condition = condition == null ? check : (condition | check);
            }
            return condition! & tbl.isActive.equals(true);
          })
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Get exercises by list of IDs
  Future<List<Exercise>> getExercisesByIds(List<String> exerciseIds) {
    return (select(exercisesTable)
          ..where((tbl) => tbl.id.isIn(exerciseIds) & tbl.isActive.equals(true)))
        .get();
  }

  /// Check if an exercise name already exists for a user
  Future<bool> doesExerciseNameExist(String name, String? userId) {
    final query = select(exercisesTable)
      ..where((tbl) => 
        tbl.name.equals(name.toLowerCase()) & 
        tbl.isActive.equals(true) &
        (userId != null 
          ? (tbl.userId.equals(userId) | tbl.isUserCreated.equals(false))
          : tbl.isUserCreated.equals(false)
        )
      );
    
    return query.get().then((exercises) => exercises.isNotEmpty);
  }

  /// Insert exercise (for testing purposes)
  Future<void> insertExercise(ExercisesTableCompanion exercise) {
    return into(exercisesTable).insert(exercise);
  }

  /// Update exercise (for testing purposes)
  Future<void> updateExercise(ExercisesTableCompanion exercise) {
    return (update(exercisesTable)..where((tbl) => tbl.id.equals(exercise.id.value)))
        .write(exercise);
  }

  /// Get exercise statistics
  Future<Map<String, int>> getExerciseStatistics() async {
    final result = await customSelect('''
      SELECT 
        COUNT(*) as total_exercises,
        COUNT(CASE WHEN is_user_created = 1 THEN 1 END) as user_created,
        COUNT(CASE WHEN is_user_created = 0 THEN 1 END) as default_exercises,
        COUNT(CASE WHEN is_active = 1 THEN 1 END) as active_exercises,
        COUNT(CASE WHEN is_active = 0 THEN 1 END) as inactive_exercises
      FROM exercises
    ''').getSingle();
    
    return {
      'total_exercises': result.read<int>('total_exercises'),
      'user_created': result.read<int>('user_created'),
      'default_exercises': result.read<int>('default_exercises'),
      'active_exercises': result.read<int>('active_exercises'),
      'inactive_exercises': result.read<int>('inactive_exercises'),
    };
  }
}

/// Workout Data Access Object
@DriftAccessor(tables: [WorkoutsTable])
class WorkoutDao extends DatabaseAccessor<AppDatabase> with _$WorkoutDaoMixin {
  WorkoutDao(AppDatabase db) : super(db);

  /// Get all workouts for a user
  Future<List<Workout>> getUserWorkouts(String userId, {int? limit}) {
    final query = select(workoutsTable)
      ..where((tbl) => tbl.userId.equals(userId) & tbl.status.isNotIn(['discarded']))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.startTime)]);

    if (limit != null) {
      query.limit(limit);
    }

    return query.get();
  }

  /// Get active workout for user
  Future<Workout?> getActiveWorkout(String userId) {
    return (select(workoutsTable)
          ..where((tbl) => tbl.userId.equals(userId) & tbl.status.equals('active')))
        .getSingleOrNull();
  }

  /// Get workout by ID
  Future<Workout?> getWorkoutById(String workoutId) {
    return (select(workoutsTable)..where((tbl) => tbl.id.equals(workoutId)))
        .getSingleOrNull();
  }

  /// Create new workout
  Future<void> createWorkout(WorkoutsTableCompanion workout) {
    return into(workoutsTable).insert(workout);
  }

  /// Update workout
  Future<void> updateWorkout(String workoutId, WorkoutsTableCompanion updates) {
    return (update(workoutsTable)..where((tbl) => tbl.id.equals(workoutId)))
        .write(updates.copyWith(updatedAt: Value(DateTime.now())));
  }

  /// Complete workout
  Future<void> completeWorkout(String workoutId) {
    return updateWorkout(workoutId, WorkoutsTableCompanion(
      status: Value('completed'),
      endTime: Value(DateTime.now()),
    ));
  }

  /// Delete workout
  Future<void> deleteWorkout(String workoutId) {
    return (delete(workoutsTable)..where((tbl) => tbl.id.equals(workoutId))).go();
  }

  /// Get workout statistics for date range
  Future<List<Workout>> getWorkoutsByDateRange(String userId, DateTime startDate, DateTime endDate) {
    return (select(workoutsTable)
          ..where((tbl) =>
            tbl.userId.equals(userId) &
            tbl.startTime.isBetweenValues(startDate, endDate) &
            tbl.status.isNotIn(['discarded']))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.startTime)]))
        .get();
  }
}

/// Exercise Entry Data Access Object
@DriftAccessor(tables: [ExerciseEntriesTable, WorkoutsTable])
class ExerciseEntryDao extends DatabaseAccessor<AppDatabase> with _$ExerciseEntryDaoMixin {
  ExerciseEntryDao(AppDatabase db) : super(db);

  /// Get all exercise entries for a workout
  Future<List<ExerciseEntry>> getWorkoutExerciseEntries(String workoutId) {
    return (select(exerciseEntriesTable)
          ..where((tbl) => tbl.workoutId.equals(workoutId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.order)]))
        .get();
  }

  /// Create exercise entry
  Future<void> createExerciseEntry(ExerciseEntriesTableCompanion entry) {
    return into(exerciseEntriesTable).insert(entry);
  }

  /// Update exercise entry
  Future<void> updateExerciseEntry(String entryId, ExerciseEntriesTableCompanion updates) {
    return (update(exerciseEntriesTable)..where((tbl) => tbl.id.equals(entryId)))
        .write(updates.copyWith(updatedAt: Value(DateTime.now())));
  }

  /// Delete exercise entry
  Future<void> deleteExerciseEntry(String entryId) {
    return (delete(exerciseEntriesTable)..where((tbl) => tbl.id.equals(entryId))).go();
  }

  /// Get exercise entries by exercise ID
  Future<List<ExerciseEntry>> getExerciseHistory(String exerciseId, {int? limit}) {
    final query = select(exerciseEntriesTable)
      ..where((tbl) => tbl.exerciseId.equals(exerciseId))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]);

    if (limit != null) {
      query.limit(limit);
    }

    return query.get();
  }

  /// Get exercise entries for a specific user and exercise in date range
  Future<List<ExerciseEntry>> getExerciseEntriesForUser(
    String userId,
    String exerciseId, {
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final query = select(exerciseEntriesTable).join([
      innerJoin(workoutsTable, workoutsTable.id.equalsExp(exerciseEntriesTable.workoutId)),
    ])
      ..where(workoutsTable.userId.equals(userId) & exerciseEntriesTable.exerciseId.equals(exerciseId))
      ..orderBy([OrderingTerm.desc(exerciseEntriesTable.createdAt)]);

    if (startDate != null && endDate != null) {
      query.where(exerciseEntriesTable.createdAt.isBetweenValues(startDate, endDate));
    }

    return query
        .map((row) => row.readTable(exerciseEntriesTable))
        .get();
  }
}

/// Workout Set Data Access Object
@DriftAccessor(tables: [WorkoutSetsTable])
class WorkoutSetDao extends DatabaseAccessor<AppDatabase> with _$WorkoutSetDaoMixin {
  WorkoutSetDao(AppDatabase db) : super(db);

  /// Get all sets for an exercise entry
  Future<List<WorkoutSet>> getExerciseEntrySets(String exerciseEntryId) {
    return (select(workoutSetsTable)
          ..where((tbl) => tbl.exerciseEntryId.equals(exerciseEntryId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.order)]))
        .get();
  }

  /// Create workout set
  Future<void> createWorkoutSet(WorkoutSetsTableCompanion workoutSet) {
    return into(workoutSetsTable).insert(workoutSet);
  }

  /// Update workout set
  Future<void> updateWorkoutSet(String setId, WorkoutSetsTableCompanion updates) {
    return (update(workoutSetsTable)..where((tbl) => tbl.id.equals(setId)))
        .write(updates.copyWith(updatedAt: Value(DateTime.now())));
  }

  /// Delete workout set
  Future<void> deleteWorkoutSet(String setId) {
    return (delete(workoutSetsTable)..where((tbl) => tbl.id.equals(setId))).go();
  }

  /// Get completed sets count for exercise entry
  Future<int> getCompletedSetsCount(String exerciseEntryId) async {
    final query = selectOnly(workoutSetsTable)
      ..addColumns([workoutSetsTable.id.count()])
      ..where(workoutSetsTable.exerciseEntryId.equals(exerciseEntryId) &
              workoutSetsTable.completed.equals(true));

    final result = await query.map((row) => row.read(workoutSetsTable.id.count())).getSingle();
    return result ?? 0;
  }
}

/// Feedback Data Access Object
@DriftAccessor(tables: [FeedbackTable])
class FeedbackDao extends DatabaseAccessor<AppDatabase> with _$FeedbackDaoMixin {
  FeedbackDao(AppDatabase db) : super(db);

  /// Get all feedback for a user
  Future<List<Feedback>> getUserFeedback(String userId) {
    return (select(feedbackTable)
          ..where((tbl) => tbl.userId.equals(userId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.submittedAt)]))
        .get();
  }

  /// Get unsynced feedback
  Future<List<Feedback>> getUnsyncedFeedback() {
    return (select(feedbackTable)
          ..where((tbl) => tbl.submittedAtCloud.isNull() & tbl.shouldRetry.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.retryCount)]))
        .get();
  }

  /// Create feedback
  Future<void> createFeedback(FeedbackTableCompanion feedbackItem) {
    return into(feedbackTable).insert(feedbackItem);
  }

  /// Update feedback
  Future<void> updateFeedback(String feedbackId, FeedbackTableCompanion updates) {
    return (update(feedbackTable)..where((tbl) => tbl.id.equals(feedbackId)))
        .write(updates.copyWith(updatedAt: Value(DateTime.now())));
  }

  /// Mark feedback as submitted to cloud
  Future<void> markFeedbackSubmitted(String feedbackId, DateTime submittedAt) {
    return updateFeedback(feedbackId, FeedbackTableCompanion(
      submittedAtCloud: Value(submittedAt),
      status: Value('submitted'),
    ));
  }

  /// Update admin response
  Future<void> updateAdminResponse(String feedbackId, String response, DateTime reviewedAt) {
    return updateFeedback(feedbackId, FeedbackTableCompanion(
      adminResponse: Value(response),
      reviewedAt: Value(reviewedAt),
      status: Value('reviewed'),
    ));
  }

  /// Increment retry count
  Future<void> incrementRetryCount(String feedbackId) {
    // Use raw SQL for atomic increment
    return customUpdate('UPDATE feedback SET retry_count = retry_count + 1 WHERE id = ?',
                       variables: [Variable.withString(feedbackId)]);
  }

  /// Delete feedback
  Future<void> deleteFeedback(String feedbackId) {
    return (delete(feedbackTable)..where((tbl) => tbl.id.equals(feedbackId))).go();
  }
}

/// Workout Draft Data Access Object
/// Handles temporary storage of unsaved workout edits
@DriftAccessor(tables: [WorkoutDraftsTable])
class WorkoutDraftDao extends DatabaseAccessor<AppDatabase> with _$WorkoutDraftDaoMixin {
  WorkoutDraftDao(AppDatabase db) : super(db);

  /// Get draft for a specific workout
  Future<WorkoutDraft?> getDraft(String workoutId) {
    return (select(workoutDraftsTable)..where((tbl) => tbl.workoutId.equals(workoutId)))
        .getSingleOrNull();
  }

  /// Save or update draft with size validation
  Future<void> saveDraft(String workoutId, String draftJson) {
    // Size cap check: warn if draft is unexpectedly large
    const maxSizeBytes = 128 * 1024; // 128 KB
    if (draftJson.length > maxSizeBytes) {
      debugPrint('⚠️ WARNING: Draft JSON exceeds 128KB (${draftJson.length} bytes)');
      // Could throw or compress here, but for now just warn
    }

    final now = DateTime.now();

    return into(workoutDraftsTable).insertOnConflictUpdate(
      WorkoutDraftsTableCompanion.insert(
        workoutId: workoutId,
        draftJson: draftJson,
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  /// Delete draft after successful save or cancel
  Future<void> deleteDraft(String workoutId) {
    return (delete(workoutDraftsTable)..where((tbl) => tbl.workoutId.equals(workoutId))).go();
  }

  /// Get all drafts (for crash recovery listing)
  Future<List<WorkoutDraft>> getAllDrafts() {
    return select(workoutDraftsTable).get();
  }

  /// Clean up old drafts (older than 7 days)
  Future<void> cleanupOldDrafts() {
    final cutoffDate = DateTime.now().subtract(const Duration(days: 7));
    return (delete(workoutDraftsTable)..where((tbl) => tbl.updatedAt.isSmallerThanValue(cutoffDate))).go();
  }
}

/// Data class for user with preferences
class UserWithPreferences {
  final User user;
  final UserPreferences preferences;

  UserWithPreferences({
    required this.user,
    required this.preferences,
  });
}
