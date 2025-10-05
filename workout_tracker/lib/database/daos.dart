import 'package:drift/drift.dart';
import 'package:workout_tracker/database/app_database.dart';

part 'daos.g.dart';

/// User Data Access Object
@DriftAccessor(tables: [UsersTable, UserPreferencesTable])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  UserDao(AppDatabase db) : super(db);

  /// Get user by ID
  Future<User?> getUserById(String userId) {
    return (select(users)..where((tbl) => tbl.id.equals(userId))).getSingleOrNull();
  }

  /// Get user with preferences
  Future<UserWithPreferences?> getUserWithPreferences(String userId) {
    final query = select(users).join([
      innerJoin(userPreferences, userPreferences.userId.equalsExp(users.id)),
    ])..where(users.id.equals(userId));

    return query.map((row) => UserWithPreferences(
      user: row.readTable(users),
      preferences: row.readTable(userPreferences),
    )).getSingleOrNull();
  }

  /// Create or update user
  Future<void> upsertUser(UsersTableCompanion user) {
    return into(users).insertOnConflictUpdate(user);
  }

  /// Delete user and all related data
  Future<void> deleteUser(String userId) async {
    // This will cascade delete all related data due to foreign key constraints
    await (delete(users)..where((tbl) => tbl.id.equals(userId))).go();
  }

  /// Update last login time
  Future<void> updateLastLogin(String userId) {
    return (update(users)..where((tbl) => tbl.id.equals(userId)))
        .write(UsersTableCompanion(lastLogin: Value(DateTime.now())));
  }
}

/// User Preferences Data Access Object
@DriftAccessor(tables: [UserPreferencesTable])
class UserPreferencesDao extends DatabaseAccessor<AppDatabase> with _$UserPreferencesDaoMixin {
  UserPreferencesDao(AppDatabase db) : super(db);

  /// Get user preferences
  Future<UserPreference?> getUserPreferences(String userId) {
    return (select(userPreferences)..where((tbl) => tbl.userId.equals(userId)))
        .getSingleOrNull();
  }

  /// Create or update user preferences
  Future<void> upsertPreferences(UserPreferencesTableCompanion preferences) {
    return into(userPreferences).insertOnConflictUpdate(preferences);
  }

  /// Update specific preference fields
  Future<void> updatePreferences(String userId, UserPreferencesTableCompanion updates) {
    return (update(userPreferences)..where((tbl) => tbl.userId.equals(userId)))
        .write(updates);
  }
}

/// Exercise Data Access Object
@DriftAccessor(tables: [ExercisesTable])
class ExerciseDao extends DatabaseAccessor<AppDatabase> with _$ExerciseDaoMixin {
  ExerciseDao(AppDatabase db) : super(db);

  /// Get all exercises
  Future<List<Exercise>> getAllExercises() {
    return (select(exercises)..orderBy([(tbl) => OrderingTerm.asc(tbl.name)])).get();
  }

  /// Get exercises by category
  Future<List<Exercise>> getExercisesByCategory(String category) {
    return (select(exercises)
          ..where((tbl) => tbl.category.equals(category))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Search exercises by name
  Future<List<Exercise>> searchExercises(String query) {
    return (select(exercises)
          ..where((tbl) => tbl.name.contains(query))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Get exercise by ID
  Future<Exercise?> getExerciseById(String exerciseId) {
    return (select(exercises)..where((tbl) => tbl.id.equals(exerciseId)))
        .getSingleOrNull();
  }

  /// Update user notes for exercise
  Future<void> updateExerciseNotes(String exerciseId, String notes) {
    return (update(exercises)..where((tbl) => tbl.id.equals(exerciseId)))
        .write(ExercisesTableCompanion(userNotes: Value(notes)));
  }

  /// Get exercises that target specific muscle groups
  Future<List<Exercise>> getExercisesByMuscleGroup(List<String> muscleGroups) {
    return (select(exercises)
          ..where((tbl) => muscleGroups.any((mg) => tbl.muscleGroups.contains(mg)))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Get exercises by list of IDs
  Future<List<Exercise>> getExercisesByIds(List<String> exerciseIds) {
    return (select(exercises)
          ..where((tbl) => exerciseIds.contains(tbl.id)))
        .get();
  }
}

/// Workout Data Access Object
@DriftAccessor(tables: [WorkoutsTable])
class WorkoutDao extends DatabaseAccessor<AppDatabase> with _$WorkoutDaoMixin {
  WorkoutDao(AppDatabase db) : super(db);

  /// Get all workouts for a user
  Future<List<Workout>> getUserWorkouts(String userId, {int? limit}) {
    final query = select(workouts)
      ..where((tbl) => tbl.userId.equals(userId))
      ..orderBy([(tbl) => OrderingTerm.desc(tbl.startTime)]);

    if (limit != null) {
      query.limit(limit);
    }

    return query.get();
  }

  /// Get active workout for user
  Future<Workout?> getActiveWorkout(String userId) {
    return (select(workouts)
          ..where((tbl) => tbl.userId.equals(userId) & tbl.status.equals('active')))
        .getSingleOrNull();
  }

  /// Get workout by ID
  Future<Workout?> getWorkoutById(String workoutId) {
    return (select(workouts)..where((tbl) => tbl.id.equals(workoutId)))
        .getSingleOrNull();
  }

  /// Create new workout
  Future<void> createWorkout(WorkoutsTableCompanion workout) {
    return into(workouts).insert(workout);
  }

  /// Update workout
  Future<void> updateWorkout(String workoutId, WorkoutsTableCompanion updates) {
    return (update(workouts)..where((tbl) => tbl.id.equals(workoutId)))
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
    return (delete(workouts)..where((tbl) => tbl.id.equals(workoutId))).go();
  }

  /// Get workout statistics for date range
  Future<List<Workout>> getWorkoutsByDateRange(String userId, DateTime startDate, DateTime endDate) {
    return (select(workouts)
          ..where((tbl) =>
            tbl.userId.equals(userId) &
            tbl.startTime.isBetweenValues(startDate, endDate)))
        .get();
  }
}

/// Exercise Entry Data Access Object
@DriftAccessor(tables: [ExerciseEntriesTable])
class ExerciseEntryDao extends DatabaseAccessor<AppDatabase> with _$ExerciseEntryDaoMixin {
  ExerciseEntryDao(AppDatabase db) : super(db);

  /// Get all exercise entries for a workout
  Future<List<ExerciseEntry>> getWorkoutExerciseEntries(String workoutId) {
    return (select(exerciseEntries)
          ..where((tbl) => tbl.workoutId.equals(workoutId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.order)]))
        .get();
  }

  /// Create exercise entry
  Future<void> createExerciseEntry(ExerciseEntriesTableCompanion entry) {
    return into(exerciseEntries).insert(entry);
  }

  /// Update exercise entry
  Future<void> updateExerciseEntry(String entryId, ExerciseEntriesTableCompanion updates) {
    return (update(exerciseEntries)..where((tbl) => tbl.id.equals(entryId)))
        .write(updates.copyWith(updatedAt: Value(DateTime.now())));
  }

  /// Delete exercise entry
  Future<void> deleteExerciseEntry(String entryId) {
    return (delete(exerciseEntries)..where((tbl) => tbl.id.equals(entryId))).go();
  }

  /// Get exercise entries by exercise ID
  Future<List<ExerciseEntry>> getExerciseHistory(String exerciseId, {int? limit}) {
    final query = select(exerciseEntries)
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
    final query = select(exerciseEntries).join([
      innerJoin(workouts, workouts.id.equals(exerciseEntries.workoutId)),
    ])
      ..where(workouts.userId.equals(userId) & exerciseEntries.exerciseId.equals(exerciseId));

    if (startDate != null && endDate != null) {
      query.where(exerciseEntries.createdAt.isBetweenValues(startDate, endDate));
    }

    return query
        .map((row) => row.readTable(exerciseEntries))
        .orderBy([(t) => OrderingTerm.desc(t.createdAt)])
        .get();
  }
}

/// Workout Set Data Access Object
@DriftAccessor(tables: [WorkoutSetsTable])
class WorkoutSetDao extends DatabaseAccessor<AppDatabase> with _$WorkoutSetDaoMixin {
  WorkoutSetDao(AppDatabase db) : super(db);

  /// Get all sets for an exercise entry
  Future<List<WorkoutSet>> getExerciseEntrySets(String exerciseEntryId) {
    return (select(workoutSets)
          ..where((tbl) => tbl.exerciseEntryId.equals(exerciseEntryId))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.order)]))
        .get();
  }

  /// Create workout set
  Future<void> createWorkoutSet(WorkoutSetsTableCompanion workoutSet) {
    return into(workoutSets).insert(workoutSet);
  }

  /// Update workout set
  Future<void> updateWorkoutSet(String setId, WorkoutSetsTableCompanion updates) {
    return (update(workoutSets)..where((tbl) => tbl.id.equals(setId)))
        .write(updates.copyWith(updatedAt: Value(DateTime.now())));
  }

  /// Delete workout set
  Future<void> deleteWorkoutSet(String setId) {
    return (delete(workoutSets)..where((tbl) => tbl.id.equals(setId))).go();
  }

  /// Get completed sets count for exercise entry
  Future<int> getCompletedSetsCount(String exerciseEntryId) {
    final query = selectOnly(workoutSets)
      ..addColumns([workoutSets.id.count()])
      ..where(workoutSets.exerciseEntryId.equals(exerciseEntryId) &
              workoutSets.completed.equals(true));

    return query.map((row) => row.read(workoutSets.id.count())).getSingle();
  }
}

/// Feedback Data Access Object
@DriftAccessor(tables: [FeedbackTable])
class FeedbackDao extends DatabaseAccessor<AppDatabase> with _$FeedbackDaoMixin {
  FeedbackDao(AppDatabase db) : super(db);

  /// Get all feedback for a user
  Future<List<Feedback>> getUserFeedback(String userId) {
    return (select(feedback)
          ..where((tbl) => tbl.userId.equals(userId))
          ..orderBy([(tbl) => OrderingTerm.desc(tbl.submittedAt)]))
        .get();
  }

  /// Get unsynced feedback
  Future<List<Feedback>> getUnsyncedFeedback() {
    return (select(feedback)
          ..where((tbl) => tbl.submittedAtCloud.isNull() & tbl.shouldRetry.equals(true))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.retryCount)]))
        .get();
  }

  /// Create feedback
  Future<void> createFeedback(FeedbackTableCompanion feedbackItem) {
    return into(feedback).insert(feedbackItem);
  }

  /// Update feedback
  Future<void> updateFeedback(String feedbackId, FeedbackTableCompanion updates) {
    return (update(feedback)..where((tbl) => tbl.id.equals(feedbackId)))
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
    return (delete(feedback)..where((tbl) => tbl.id.equals(feedbackId))).go();
  }
}

/// Data class for user with preferences
class UserWithPreferences {
  final User user;
  final UserPreference preferences;

  UserWithPreferences({
    required this.user,
    required this.preferences,
  });
}