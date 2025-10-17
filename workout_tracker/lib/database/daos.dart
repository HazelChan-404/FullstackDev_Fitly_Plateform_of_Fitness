import 'package:drift/drift.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/user.dart';
import 'package:workout_tracker/models/user_preferences.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/models/exercise_entry.dart';
import 'package:workout_tracker/models/workout_set.dart';
import 'package:workout_tracker/models/feedback.dart';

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
@DriftAccessor(tables: [ExercisesTable])
class ExerciseDao extends DatabaseAccessor<AppDatabase> with _$ExerciseDaoMixin {
  ExerciseDao(AppDatabase db) : super(db);

  /// Get all exercises
  Future<List<Exercise>> getAllExercises() {
    return (select(exercisesTable)..orderBy([(tbl) => OrderingTerm.asc(tbl.name)])).get();
  }

  /// Get exercises by category
  Future<List<Exercise>> getExercisesByCategory(String category) {
    return (select(exercisesTable)
          ..where((tbl) => tbl.category.equals(category))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Search exercises by name
  Future<List<Exercise>> searchExercises(String query) {
    return (select(exercisesTable)
          ..where((tbl) => tbl.name.contains(query))
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Get exercise by ID
  Future<Exercise?> getExerciseById(String exerciseId) {
    return (select(exercisesTable)..where((tbl) => tbl.id.equals(exerciseId)))
        .getSingleOrNull();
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
            return condition!;
          })
          ..orderBy([(tbl) => OrderingTerm.asc(tbl.name)]))
        .get();
  }

  /// Get exercises by list of IDs
  Future<List<Exercise>> getExercisesByIds(List<String> exerciseIds) {
    return (select(exercisesTable)
          ..where((tbl) => tbl.id.isIn(exerciseIds)))
        .get();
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

/// Data class for user with preferences
class UserWithPreferences {
  final User user;
  final UserPreferences preferences;

  UserWithPreferences({
    required this.user,
    required this.preferences,
  });
}
