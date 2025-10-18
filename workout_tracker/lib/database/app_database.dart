import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

// Import all table definitions
import '../models/user.dart';
import '../models/user_preferences.dart';
import '../models/exercise.dart';
import '../models/workout.dart';
import '../models/exercise_entry.dart';
import '../models/workout_set.dart';
import '../models/feedback.dart';

// Import DAOs
import 'daos.dart';

// Import migration helper
import 'exercise_migration_helper.dart';

part 'app_database.g.dart';

/// Main application database class
///
/// Manages all data persistence using Drift (SQLite)
/// Supports offline-first architecture with local storage
@DriftDatabase(
  tables: [
    UsersTable,
    UserPreferencesTable,
    ExercisesTable,
    WorkoutsTable,
    ExerciseEntriesTable,
    WorkoutSetsTable,
    FeedbackTable,
  ],
  daos: [
    UserDao,
    UserPreferencesDao,
    ExerciseDao,
    WorkoutDao,
    ExerciseEntryDao,
    WorkoutSetDao,
    FeedbackDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        // Create all tables
        await m.createAll();

        // Insert initial exercise library data
        await _seedExerciseLibrary();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle database migrations
        switch (from) {
          case 1:
            if (to >= 2) {
              // Migration from version 1 to 2 - Add user-created exercises support
              await ExerciseMigrationHelper.migrateFromV1ToV2(m, this);
            }
            break;
          // Handle future migrations here
        }
      },
      beforeOpen: (OpeningDetails details) async {
        // Enable foreign key constraints
        await customStatement('PRAGMA foreign_keys = ON');

        // Set SQLite settings for performance
        await customStatement('PRAGMA journal_mode = WAL');
        await customStatement('PRAGMA synchronous = NORMAL');
        await customStatement('PRAGMA cache_size = 10000');
        await customStatement('PRAGMA temp_store = MEMORY');
      },
    );
  }

  /// Seed the exercise library with initial data
  Future<void> _seedExerciseLibrary() async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    final exercises = [
      ExercisesTableCompanion.insert(
        id: 'bench_press',
        name: 'Bench Press',
        category: ExerciseCategory.strength.name,
        exerciseType: ExerciseType.strength.toJson,
        description: 'Compound exercise for chest, shoulders, and triceps',
        instructions: '["Lie on your back on a flat bench", "Grip the barbell with hands slightly wider than shoulder-width", "Lower the bar to your chest", "Press the bar back up to starting position"]',
        equipment: const Value('["barbell", "bench"]'),
        muscleGroups: '["chest", "shoulders", "triceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      ExercisesTableCompanion.insert(
        id: 'squat',
        name: 'Squat',
        category: ExerciseCategory.strength.name,
        exerciseType: ExerciseType.strength.toJson,
        description: 'Compound exercise for legs and glutes',
        instructions: '["Stand with feet shoulder-width apart", "Lower your body as if sitting in a chair", "Keep your back straight and chest up", "Return to starting position"]',
        equipment: const Value('["barbell", "squat_rack"]'),
        muscleGroups: '["quadriceps", "glutes", "hamstrings"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      ExercisesTableCompanion.insert(
        id: 'deadlift',
        name: 'Deadlift',
        category: ExerciseCategory.strength.name,
        exerciseType: ExerciseType.strength.toJson,
        description: 'Full-body compound exercise for posterior chain',
        instructions: '["Stand with feet hip-width apart", "Bend at hips and knees to grip bar", "Keep back straight, lift by extending hips and knees", "Lower bar with control"]',
        equipment: const Value('["barbell"]'),
        muscleGroups: '["glutes", "hamstrings", "back", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      ExercisesTableCompanion.insert(
        id: 'running',
        name: 'Running',
        category: ExerciseCategory.cardio.name,
        exerciseType: ExerciseType.cardio.toJson,
        description: 'Cardiovascular exercise for endurance',
        instructions: '["Start with a warm-up walk", "Gradually increase pace to comfortable jog", "Maintain steady breathing", "Cool down with walking"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["legs", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      ExercisesTableCompanion.insert(
        id: 'indoor_cycling',
        name: 'Indoor Cycling',
        category: ExerciseCategory.cardio.name,
        exerciseType: ExerciseType.cardio.toJson,
        description: 'Low-impact cardio exercise on stationary bike',
        instructions: '["Adjust seat to proper height", "Start with easy resistance", "Maintain steady cadence", "Cool down with reduced resistance"]',
        equipment: const Value('["stationary_bike"]'),
        muscleGroups: '["legs", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      ExercisesTableCompanion.insert(
        id: 'push_ups',
        name: 'Push-ups',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: ExerciseType.bodyweight.toJson,
        description: 'Bodyweight exercise for upper body strength',
        instructions: '["Start in plank position", "Lower your body until chest nearly touches floor", "Push back up to starting position", "Keep core engaged throughout"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["chest", "shoulders", "triceps", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      ExercisesTableCompanion.insert(
        id: 'pull_ups',
        name: 'Pull-ups',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: ExerciseType.bodyweight.toJson,
        description: 'Bodyweight exercise for back and arms',
        instructions: '["Grip bar with hands slightly wider than shoulders", "Pull body up until chin is over bar", "Lower body with control", "Maintain straight body line"]',
        equipment: const Value('["pull_up_bar"]'),
        muscleGroups: '["back", "biceps", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      ExercisesTableCompanion.insert(
        id: 'plank',
        name: 'Plank',
        category: ExerciseCategory.flexibility.name,
        exerciseType: ExerciseType.bodyweight.toJson,
        description: 'Core strengthening and stability exercise',
        instructions: '["Start in push-up position", "Hold body in straight line from head to heels", "Engage core muscles", "Hold for specified duration"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["core", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      ExercisesTableCompanion.insert(
        id: 'yoga_stretch',
        name: 'Yoga Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: ExerciseType.bodyweight.toJson,
        description: 'Flexibility and mobility exercise',
        instructions: '["Start in comfortable position", "Hold each stretch for 15-30 seconds", "Breathe deeply and relax", "Avoid bouncing or forcing movements"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["full_body"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
      ExercisesTableCompanion.insert(
        id: 'hiit_workout',
        name: 'HIIT Workout',
        category: ExerciseCategory.hiit.name,
        exerciseType: ExerciseType.hiit.toJson,
        description: 'High-intensity interval training',
        instructions: '["Warm up for 5 minutes", "Alternate high-intensity work with rest periods", "Monitor exertion level", "Cool down and stretch"]',
        equipment: const Value('["none", "timer"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: now,
      ),
    ];

    for (final exercise in exercises) {
      await into(exercisesTable).insert(exercise);
    }
    
    debugPrint('✅ Seeded ${exercises.length} default exercises');
  }

  /// Open database connection
  static QueryExecutor _openConnection() {
    // Use file-based database for all platforms (including macOS)
    return LazyDatabase(() async {
      final dbFolder = await getApplicationDocumentsDirectory();
      final file = File(path.join(dbFolder.path, 'workout_tracker.sqlite'));

      // Log database location for debugging
      debugPrint('📁 Database location: ${file.path}');

      return NativeDatabase(file);
    });
  }

  /// Clean up database connection
  @override
  Future<void> close() async {
    await executor.close();
  }

  /// Clear all data (for testing/debugging)
  Future<void> clearAllData() async {
    // Delete in order of dependencies
    await delete(workoutSetsTable).go();
    await delete(exerciseEntriesTable).go();
    await delete(workoutsTable).go();
    await delete(feedbackTable).go();
    await delete(userPreferencesTable).go();
    await delete(usersTable).go();
    // Don't delete exercises - they are master data
  }

  /// Vacuum database to optimize size
  Future<void> vacuum() async {
    await customStatement('VACUUM');
  }

  /// Analyze database to update query planner statistics
  Future<void> analyze() async {
    await customStatement('ANALYZE');
  }
}

// Type aliases for cleaner code
/// Shorter alias for WorkoutsTableData
typedef Workout = WorkoutsTableData;

/// Shorter alias for ExerciseEntriesTableData
typedef ExerciseEntry = ExerciseEntriesTableData;

/// Shorter alias for WorkoutSetsTableData
typedef WorkoutSet = WorkoutSetsTableData;

/// Shorter alias for ExercisesTableData
typedef Exercise = ExercisesTableData;

/// Shorter alias for UsersTableData
typedef User = UsersTableData;

/// Shorter alias for UserPreferencesTableData
typedef UserPreferences = UserPreferencesTableData;

/// Shorter alias for FeedbackTableData
typedef Feedback = FeedbackTableData;
