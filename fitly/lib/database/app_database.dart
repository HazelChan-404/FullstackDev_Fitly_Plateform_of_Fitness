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
import '../models/workout_draft.dart';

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
    WorkoutDraftsTable,
  ],
  daos: [
    UserDao,
    UserPreferencesDao,
    ExerciseDao,
    WorkoutDao,
    ExerciseEntryDao,
    WorkoutSetDao,
    FeedbackDao,
    WorkoutDraftDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 6;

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
        debugPrint('🔄 Database upgrade from $from to $to');

        // Run migrations sequentially
        if (from <= 1 && to >= 2) {
          // Migration from version 1 to 2 - Add user-created exercises support
          debugPrint('🔄 Running migration from v1 to v2');
          await ExerciseMigrationHelper.migrateFromV1ToV2(m, this);
        }

        if (from <= 2 && to >= 3) {
          // Migration from version 2 to 3 - Add 21 new exercises
          debugPrint('🔄 Running migration from v2 to v3');
          await _addNewExercisesV3();
        }

        if (from <= 3 && to >= 4) {
          // Migration from version 3 to 4 - Add workout drafts table and performance indexes
          debugPrint('🔄 Running migration from v3 to v4');
          await m.createTable(workoutDraftsTable);
          await _addPerformanceIndexes();
        }

        if (from <= 4 && to >= 5) {
          // Migration from version 4 to 5 - Add createdAt to workout_drafts
          debugPrint('🔄 Running migration from v4 to v5');
          await customStatement(
            'ALTER TABLE workout_drafts_table ADD COLUMN created_at INTEGER'
          );
          // Backfill with updated_at for existing drafts
          await customStatement(
            'UPDATE workout_drafts_table SET created_at = updated_at WHERE created_at IS NULL'
          );
        }

        if (from <= 5 && to >= 6) {
          // Migration from version 5 to 6 - Add metric registry fields for cardio, HIIT, stretch
          debugPrint('🔄 Running migration from v5 to v6 - Adding metric registry fields');

          // Cardio-specific fields
          await m.addColumn(workoutSetsTable, workoutSetsTable.distanceMeters);
          await m.addColumn(workoutSetsTable, workoutSetsTable.heartRate);
          await m.addColumn(workoutSetsTable, workoutSetsTable.powerWatts);
          await m.addColumn(workoutSetsTable, workoutSetsTable.cadence);

          // HIIT-specific fields
          await m.addColumn(workoutSetsTable, workoutSetsTable.workSec);
          await m.addColumn(workoutSetsTable, workoutSetsTable.restSec);
          await m.addColumn(workoutSetsTable, workoutSetsTable.rounds);

          // Stretch-specific field
          await m.addColumn(workoutSetsTable, workoutSetsTable.holdType);

          debugPrint('✅ Migration v5→v6 complete: Added 8 new nullable columns for enhanced workout tracking');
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

  /// Seed the exercise library with comprehensive initial data
  Future<void> _seedExerciseLibrary() async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    
    final exercises = [
      // STRENGTH TRAINING EXERCISES (20 exercises - includes all variations)
      ExercisesTableCompanion.insert(
        id: 'bench_press',
        name: 'Bench Press',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Compound exercise for chest, shoulders, and triceps',
        instructions: '["Lie on your back on a flat bench", "Grip the barbell with hands slightly wider than shoulder-width", "Lower the bar to your chest", "Press the bar back up to starting position"]',
        equipment: const Value('["barbell", "bench"]'),
        muscleGroups: '["chest", "shoulders", "triceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'incline_bench_press',
        name: 'Incline Bench Press',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Upper chest focused bench press variation',
        instructions: '["Set bench to 30-45 degree incline", "Lie back and grip barbell", "Lower bar to upper chest", "Press up until arms are extended"]',
        equipment: const Value('["barbell", "bench", "squat_rack"]'),
        muscleGroups: '["chest", "shoulders", "triceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'decline_bench_press',
        name: 'Decline Bench Press',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Lower chest focused bench press variation',
        instructions: '["Set bench to slight decline", "Secure feet at end of bench", "Lower bar to lower chest", "Press up to starting position"]',
        equipment: const Value('["barbell", "bench"]'),
        muscleGroups: '["chest", "shoulders", "triceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'dumbbell_flyes',
        name: 'Dumbbell Flyes',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for chest muscles',
        instructions: '["Lie on flat bench with dumbbells", "Extend arms above chest with slight bend", "Lower arms out to sides", "Bring arms back up following same arc"]',
        equipment: const Value('["dumbbells", "bench"]'),
        muscleGroups: '["chest"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'shoulder_press',
        name: 'Shoulder Press',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Compound exercise for shoulder development',
        instructions: '["Sit or stand with back straight", "Hold dumbbells at shoulder height", "Press weights overhead until arms extended", "Lower with control to shoulder height"]',
        equipment: const Value('["dumbbells", "bench"]'),
        muscleGroups: '["shoulders", "triceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'lateral_raises',
        name: 'Lateral Raises',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for side deltoids',
        instructions: '["Stand with dumbbells at sides", "Raise arms out to sides to shoulder height", "Keep slight bend in elbows", "Lower with control"]',
        equipment: const Value('["dumbbells"]'),
        muscleGroups: '["shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'bicep_curls',
        name: 'Bicep Curls',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for biceps',
        instructions: '["Stand with dumbbells, palms facing forward", "Curl weights up toward shoulders", "Keep elbows close to body", "Lower with control"]',
        equipment: const Value('["dumbbells"]'),
        muscleGroups: '["biceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'tricep_extensions',
        name: 'Tricep Extensions',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for triceps',
        instructions: '["Lie on bench holding dumbbell with both hands", "Extend arms straight up", "Lower dumbbell behind head", "Extend arms back to starting position"]',
        equipment: const Value('["dumbbell", "bench"]'),
        muscleGroups: '["triceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'dips',
        name: 'Dips',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Compound exercise for chest and triceps',
        instructions: '["Grip parallel bars with straight arms", "Lower body until elbows are 90 degrees", "Push back up to starting position", "Keep body upright"]',
        equipment: const Value('["dip_bars"]'),
        muscleGroups: '["chest", "triceps", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'rows',
        name: 'Barbell Rows',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Compound exercise for back development',
        instructions: '["Bend at hips with knees slightly bent", "Grip barbell with overhand grip", "Pull bar to lower chest", "Lower with control"]',
        equipment: const Value('["barbell"]'),
        muscleGroups: '["back", "biceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'squat',
        name: 'Squat',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Compound exercise for legs and glutes',
        instructions: '["Stand with feet shoulder-width apart", "Lower your body as if sitting in a chair", "Keep your back straight and chest up", "Return to starting position"]',
        equipment: const Value('["barbell", "squat_rack"]'),
        muscleGroups: '["quadriceps", "glutes", "hamstrings"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'deadlift',
        name: 'Deadlift',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Full-body compound exercise for posterior chain',
        instructions: '["Stand with feet hip-width apart", "Bend at hips and knees to grip bar", "Keep back straight, lift by extending hips and knees", "Lower bar with control"]',
        equipment: const Value('["barbell"]'),
        muscleGroups: '["glutes", "hamstrings", "back", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'lunges',
        name: 'Lunges',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Single-leg exercise for lower body',
        instructions: '["Step forward with one leg", "Lower hips until both knees are 90 degrees", "Push back to starting position", "Alternate legs"]',
        equipment: const Value('["dumbbells"]'),
        muscleGroups: '["quadriceps", "glutes", "hamstrings"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'leg_press',
        name: 'Leg Press',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Machine exercise for leg development',
        instructions: '["Sit in leg press machine", "Place feet on platform shoulder-width apart", "Lower platform toward chest", "Press back to starting position"]',
        equipment: const Value('["leg_press_machine"]'),
        muscleGroups: '["quadriceps", "glutes", "hamstrings"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'calf_raises',
        name: 'Calf Raises',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for calf muscles',
        instructions: '["Stand on edge of platform or step", "Rise up onto balls of feet", "Hold for a moment", "Lower heels below platform"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["calves"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'front_raises',
        name: 'Front Raises',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for front deltoids',
        instructions: '["Stand with dumbbells at sides", "Raise arms forward to shoulder height", "Keep slight bend in elbows", "Lower with control"]',
        equipment: const Value('["dumbbells"]'),
        muscleGroups: '["shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'hammer_curls',
        name: 'Hammer Curls',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Bicep exercise with neutral grip',
        instructions: '["Stand with dumbbells, palms facing each other", "Curl weights up toward shoulders", "Keep elbows close to body", "Lower with control"]',
        equipment: const Value('["dumbbells"]'),
        muscleGroups: '["biceps", "forearms"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'overhead_tricep_extensions',
        name: 'Overhead Tricep Extensions',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for triceps',
        instructions: '["Stand or sit with dumbbell overhead", "Lower weight behind head", "Keep elbows pointing up", "Extend arms back to starting position"]',
        equipment: const Value('["dumbbell"]'),
        muscleGroups: '["triceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'romanian_deadlift',
        name: 'Romanian Deadlift',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Hamstring-focused deadlift variation',
        instructions: '["Stand with barbell at hip level", "Hinge at hips with slight knee bend", "Lower bar along legs", "Drive hips forward to stand"]',
        equipment: const Value('["barbell"]'),
        muscleGroups: '["hamstrings", "glutes", "back"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'face_pulls',
        name: 'Face Pulls',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for rear deltoids and upper back',
        instructions: '["Attach rope to cable at face height", "Pull rope toward face", "Spread rope ends apart at face level", "Squeeze shoulder blades together"]',
        equipment: const Value('["cable_machine"]'),
        muscleGroups: '["shoulders", "back"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),

      // CARDIO EXERCISES (8 exercises)
      ExercisesTableCompanion.insert(
        id: 'running',
        name: 'Running',
        category: ExerciseCategory.cardio.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'Cardiovascular exercise for endurance',
        instructions: '["Start with a warm-up walk", "Gradually increase pace to comfortable jog", "Maintain steady breathing", "Cool down with walking"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["legs", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'indoor_cycling',
        name: 'Indoor Cycling',
        category: ExerciseCategory.cardio.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'Low-impact cardio exercise on stationary bike',
        instructions: '["Adjust seat to proper height", "Start with easy resistance", "Maintain steady cadence", "Cool down with reduced resistance"]',
        equipment: const Value('["stationary_bike"]'),
        muscleGroups: '["legs", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'outdoor_cycling',
        name: 'Outdoor Cycling',
        category: ExerciseCategory.cardio.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'Cardio exercise on bicycle outdoors',
        instructions: '["Check bike and safety equipment", "Start with easy pace", "Maintain steady cadence", "Observe traffic rules"]',
        equipment: const Value('["outdoor_bike", "helmet"]'),
        muscleGroups: '["legs", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'swimming',
        name: 'Swimming',
        category: ExerciseCategory.cardio.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'Full-body low-impact cardio exercise',
        instructions: '["Start with comfortable stroke", "Focus on proper breathing", "Maintain steady pace", "Cool down with easy laps"]',
        equipment: const Value('["pool"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'rowing',
        name: 'Rowing',
        category: ExerciseCategory.cardio.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'Full-body cardio exercise on rowing machine',
        instructions: '["Sit with proper posture", "Drive with legs, then pull with arms", "Control the recovery", "Maintain steady rhythm"]',
        equipment: const Value('["rowing_machine"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'jump_rope',
        name: 'Jump Rope',
        category: ExerciseCategory.cardio.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'High-intensity cardio exercise',
        instructions: '["Hold handles with proper grip", "Jump with small bounces", "Keep elbows close to body", "Maintain steady rhythm"]',
        equipment: const Value('["jump_rope"]'),
        muscleGroups: '["legs", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'elliptical',
        name: 'Elliptical',
        category: ExerciseCategory.cardio.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'Low-impact full-body cardio exercise',
        instructions: '["Step onto pedals and grab handles", "Start with easy resistance", "Maintain steady pace", "Use both arms and legs"]',
        equipment: const Value('["elliptical"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'brisk_walking',
        name: 'Brisk Walking',
        category: ExerciseCategory.cardio.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'Low-impact cardio exercise',
        instructions: '["Start with normal walking pace", "Gradually increase speed", "Swing arms naturally", "Maintain good posture"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["legs", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),

      // BODYWEIGHT EXERCISES (16 exercises)
      ExercisesTableCompanion.insert(
        id: 'push_ups',
        name: 'Push-ups',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Bodyweight exercise for upper body strength',
        instructions: '["Start in plank position", "Lower your body until chest nearly touches floor", "Push back up to starting position", "Keep core engaged throughout"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["chest", "shoulders", "triceps", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'wide_push_ups',
        name: 'Wide Push-ups',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Push-up variation targeting chest more',
        instructions: '["Start in plank with hands wider than shoulders", "Lower chest toward floor", "Push back up to starting position", "Keep core engaged"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["chest", "shoulders", "triceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'diamond_push_ups',
        name: 'Diamond Push-ups',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Push-up variation targeting triceps',
        instructions: '["Place hands close together forming diamond", "Lower chest toward hands", "Push back up to starting position", "Keep elbows close to body"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["triceps", "chest", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'pull_ups',
        name: 'Pull-ups',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Bodyweight exercise for back and arms',
        instructions: '["Grip bar with hands slightly wider than shoulders", "Pull body up until chin is over bar", "Lower body with control", "Maintain straight body line"]',
        equipment: const Value('["pull_up_bar"]'),
        muscleGroups: '["back", "biceps", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'chin_ups',
        name: 'Chin-ups',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Pull-up variation with underhand grip',
        instructions: '["Grip bar with underhand grip", "Pull body up until chin is over bar", "Lower body with control", "Focus on biceps"]',
        equipment: const Value('["pull_up_bar"]'),
        muscleGroups: '["biceps", "back", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'bodyweight_dips',
        name: 'Bodyweight Dips',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Bodyweight exercise for chest and triceps',
        instructions: '["Use chair or bench for support", "Lower body until elbows are 90 degrees", "Push back up to starting position", "Keep legs straight or bent"]',
        equipment: const Value('["bench", "chair"]'),
        muscleGroups: '["chest", "triceps", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'bodyweight_squats',
        name: 'Bodyweight Squats',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Bodyweight exercise for legs and glutes',
        instructions: '["Stand with feet shoulder-width apart", "Lower hips back and down", "Keep chest up and back straight", "Return to starting position"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["quadriceps", "glutes", "hamstrings"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'bodyweight_lunges',
        name: 'Bodyweight Lunges',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Bodyweight single-leg exercise',
        instructions: '["Step forward with one leg", "Lower hips until both knees are 90 degrees", "Push back to starting position", "Alternate legs"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["quadriceps", "glutes", "hamstrings"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'plank',
        name: 'Plank',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Core strengthening and stability exercise',
        instructions: '["Start in push-up position", "Hold body in straight line from head to heels", "Engage core muscles", "Hold for specified duration"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["core", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'burpees',
        name: 'Burpees',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Full-body bodyweight exercise',
        instructions: '["Start in standing position", "Drop to squat position", "Kick feet back to plank", "Jump feet back to squat, then jump up"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'mountain_climbers',
        name: 'Mountain Climbers',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Dynamic core and cardio exercise',
        instructions: '["Start in plank position", "Bring one knee toward chest", "Alternate knees quickly", "Keep hips level"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["core", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'jumping_jacks',
        name: 'Jumping Jacks',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Classic cardio bodyweight exercise',
        instructions: '["Start standing with feet together", "Jump feet apart while raising arms", "Jump back to starting position", "Maintain steady rhythm"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["legs", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'crunches',
        name: 'Crunches',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Core exercise for abdominal muscles',
        instructions: '["Lie on back with knees bent", "Place hands behind head", "Lift shoulders off ground", "Lower with control"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["abs", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'bicycle_crunches',
        name: 'Bicycle Crunches',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Dynamic core exercise for abs and obliques',
        instructions: '["Lie on back with hands behind head", "Bring opposite elbow to opposite knee", "Alternate sides in cycling motion", "Keep core engaged"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["abs", "obliques", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'side_plank',
        name: 'Side Plank',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Core exercise for obliques and stability',
        instructions: '["Lie on side with elbow under shoulder", "Lift hips off ground", "Keep body in straight line", "Hold and switch sides"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["obliques", "core", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'leg_raises',
        name: 'Leg Raises',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Core exercise for lower abs',
        instructions: '["Lie on back with legs straight", "Keep lower back pressed to floor", "Raise legs to 90 degrees", "Lower with control"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["abs", "core", "hip_flexors"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),

      // FLEXIBILITY EXERCISES (12 exercises)
      ExercisesTableCompanion.insert(
        id: 'yoga_stretch',
        name: 'Yoga Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Flexibility and mobility exercise',
        instructions: '["Start in comfortable position", "Hold each stretch for 15-30 seconds", "Breathe deeply and relax", "Avoid bouncing or forcing movements"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["full_body"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'hamstring_stretch',
        name: 'Hamstring Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for hamstring flexibility',
        instructions: '["Sit on floor with one leg extended", "Lean forward toward extended leg", "Hold stretch without bouncing", "Switch legs and repeat"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["hamstrings"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'quad_stretch',
        name: 'Quad Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for quadriceps flexibility',
        instructions: '["Stand holding onto support", "Grab one foot and pull heel toward glute", "Keep knees together", "Hold and switch legs"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["quadriceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'shoulder_stretch',
        name: 'Shoulder Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for shoulder flexibility',
        instructions: '["Bring one arm across chest", "Use other arm to pull gently", "Hold stretch without pain", "Switch arms and repeat"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'hip_flexor_stretch',
        name: 'Hip Flexor Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for hip flexor muscles',
        instructions: '["Kneel on one knee", "Step other foot forward", "Lean forward to stretch hip", "Hold and switch sides"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["hip_flexors"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'cat_cow_stretch',
        name: 'Cat-Cow Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Dynamic stretch for spine mobility',
        instructions: '["Start on hands and knees", "Arch back and look up (cow)", "Round back and tuck chin (cat)", "Alternate between positions"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["back", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'chest_stretch',
        name: 'Chest Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for chest and shoulder flexibility',
        instructions: '["Stand in doorway or corner", "Place forearms on wall", "Lean forward gently", "Hold for 20-30 seconds"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["chest", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'tricep_stretch',
        name: 'Tricep Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for tricep and shoulder flexibility',
        instructions: '["Raise one arm overhead", "Bend elbow and reach down your back", "Use other hand to gently push elbow", "Hold and switch arms"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["triceps", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'calf_stretch',
        name: 'Calf Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for calf muscle flexibility',
        instructions: '["Stand facing wall", "Step one foot back", "Keep back leg straight and heel down", "Lean forward and hold"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["calves"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'seated_spinal_twist',
        name: 'Seated Spinal Twist',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for spine and torso flexibility',
        instructions: '["Sit on floor with legs extended", "Bend one knee and cross over other leg", "Twist torso toward bent knee", "Hold and switch sides"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["back", "core", "obliques"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'childs_pose',
        name: "Child's Pose",
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Relaxing stretch for back and hips',
        instructions: '["Kneel on floor", "Sit back on heels", "Extend arms forward and lower chest", "Hold and breathe deeply"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["back", "shoulders", "hips"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'pigeon_pose',
        name: 'Pigeon Pose',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Deep hip flexor and glute stretch',
        instructions: '["Start on hands and knees", "Bring one knee forward and out", "Extend back leg straight behind", "Lower hips and hold"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["hips", "glutes", "hip_flexors"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),

      // HIIT EXERCISES (5 exercises)
      ExercisesTableCompanion.insert(
        id: 'hiit_workout',
        name: 'HIIT Workout',
        category: ExerciseCategory.hiit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: 'High-intensity interval training',
        instructions: '["Warm up for 5 minutes", "Alternate high-intensity work with rest periods", "Monitor exertion level", "Cool down and stretch"]',
        equipment: const Value('["none", "timer"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'tabata',
        name: 'Tabata',
        category: ExerciseCategory.hiit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: '20 seconds work, 10 seconds rest intervals',
        instructions: '["Choose one exercise", "Work for 20 seconds at maximum intensity", "Rest for 10 seconds", "Repeat 8 times (4 minutes total)"]',
        equipment: const Value('["none", "timer"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'circuit_training',
        name: 'Circuit Training',
        category: ExerciseCategory.hiit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: 'Series of exercises performed consecutively',
        instructions: '["Perform each exercise for set time", "Move to next exercise without rest", "Complete all exercises in circuit", "Rest and repeat circuits"]',
        equipment: const Value('["none", "timer"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'amrap',
        name: 'AMRAP',
        category: ExerciseCategory.hiit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: 'As Many Rounds As Possible in set time',
        instructions: '["Set timer for desired duration", "Perform exercises in sequence", "Complete as many rounds as possible", "Track total rounds completed"]',
        equipment: const Value('["none", "timer"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'emom',
        name: 'EMOM',
        category: ExerciseCategory.hiit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: 'Every Minute On the Minute',
        instructions: '["Set timer for desired duration", "Perform exercise at start of each minute", "Rest for remaining time in minute", "Repeat every minute"]',
        equipment: const Value('["none", "timer"]'),
        muscleGroups: '["full_body", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),

      // CIRCUIT TRAINING EXERCISES (4 exercises)
      ExercisesTableCompanion.insert(
        id: 'full_body_circuit',
        name: 'Full Body Circuit',
        category: ExerciseCategory.circuit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: 'Circuit training for entire body',
        instructions: '["Perform upper body exercise", "Move to lower body exercise", "Include core exercise", "Add cardio movement", "Repeat sequence"]',
        equipment: const Value('["none", "timer"]'),
        muscleGroups: '["full_body"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'upper_body_circuit',
        name: 'Upper Body Circuit',
        category: ExerciseCategory.circuit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: 'Circuit training for upper body',
        instructions: '["Perform chest exercise", "Move to back exercise", "Include shoulder movement", "Add arm exercise", "Repeat sequence"]',
        equipment: const Value('["dumbbells", "timer"]'),
        muscleGroups: '["chest", "back", "shoulders", "arms"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'lower_body_circuit',
        name: 'Lower Body Circuit',
        category: ExerciseCategory.circuit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: 'Circuit training for lower body',
        instructions: '["Perform squat variation", "Move to lunge variation", "Include calf exercise", "Add glute movement", "Repeat sequence"]',
        equipment: const Value('["none", "timer"]'),
        muscleGroups: '["legs", "glutes"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'core_circuit',
        name: 'Core Circuit',
        category: ExerciseCategory.circuit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: 'Circuit training for core muscles',
        instructions: '["Perform plank variation", "Move to crunch variation", "Include oblique exercise", "Add lower back movement", "Repeat sequence"]',
        equipment: const Value('["none", "timer"]'),
        muscleGroups: '["core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),

      // CROSSFIT EXERCISES (10 exercises - functional fitness movements)
      ExercisesTableCompanion.insert(
        id: 'crossfit_wod',
        name: 'CrossFit WOD',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.hiit.toJson),
        description: 'Workout of the Day CrossFit style',
        instructions: '["Follow prescribed workout", "Maintain proper form", "Scale movements as needed", "Track time or reps"]',
        equipment: const Value('["varied"]'),
        muscleGroups: '["full_body"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'box_jumps',
        name: 'Box Jumps',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Plyometric exercise for power',
        instructions: '["Stand in front of box", "Jump onto box with both feet", "Land softly and stand up", "Step down and repeat"]',
        equipment: const Value('["box", "plyo_box"]'),
        muscleGroups: '["legs", "glutes", "cardio"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'kettlebell_swings',
        name: 'Kettlebell Swings',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Dynamic exercise for posterior chain',
        instructions: '["Stand with feet shoulder-width apart", "Hold kettlebell with both hands", "Hinge at hips and swing back", "Drive hips forward to swing kettlebell up"]',
        equipment: const Value('["kettlebell"]'),
        muscleGroups: '["glutes", "hamstrings", "back", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'wall_balls',
        name: 'Wall Balls',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Full-body exercise with medicine ball',
        instructions: '["Stand facing wall with medicine ball", "Perform squat", "Throw ball to target on wall", "Catch ball and repeat"]',
        equipment: const Value('["medicine_ball", "wall"]'),
        muscleGroups: '["legs", "glutes", "shoulders", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'thrusters',
        name: 'Thrusters',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Combined front squat and overhead press',
        instructions: '["Hold barbell at shoulder height", "Perform front squat", "Drive up and press bar overhead", "Lower and repeat"]',
        equipment: const Value('["barbell"]'),
        muscleGroups: '["legs", "glutes", "shoulders", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'double_unders',
        name: 'Double Unders',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'Jump rope with two passes per jump',
        instructions: '["Hold jump rope handles", "Jump higher than normal", "Spin rope twice per jump", "Land softly and maintain rhythm"]',
        equipment: const Value('["jump_rope"]'),
        muscleGroups: '["legs", "cardio", "coordination"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'rope_climbs',
        name: 'Rope Climbs',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Climb rope using arms and legs',
        instructions: '["Grip rope with both hands", "Use feet to grip rope", "Pull with arms while pushing with legs", "Climb to target height"]',
        equipment: const Value('["climbing_rope"]'),
        muscleGroups: '["back", "biceps", "grip", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'toes_to_bar',
        name: 'Toes to Bar',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Hanging core exercise touching toes to bar',
        instructions: '["Hang from pull-up bar", "Keep arms straight", "Swing legs up to touch bar with toes", "Lower with control"]',
        equipment: const Value('["pull_up_bar"]'),
        muscleGroups: '["core", "abs", "hip_flexors"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'handstand_push_ups',
        name: 'Handstand Push-ups',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Advanced inverted shoulder press',
        instructions: '["Kick up into handstand against wall", "Lower head to floor", "Press back to handstand", "Maintain control"]',
        equipment: const Value('["wall"]'),
        muscleGroups: '["shoulders", "triceps", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'muscle_ups',
        name: 'Muscle-ups',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Advanced combination of pull-up and dip',
        instructions: '["Hang from bar or rings", "Pull explosively to chest", "Transition over bar with lean forward", "Press to support position"]',
        equipment: const Value('["pull_up_bar"]'),
        muscleGroups: '["back", "chest", "shoulders", "triceps", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
    ];

    for (final exercise in exercises) {
      await into(exercisesTable).insert(exercise);
    }
    
    debugPrint('✅ Seeded ${exercises.length} default exercises across all categories');
  }

  /// Add new exercises for v3 migration
  /// Only adds the 21 exercises that were added between v2 and v3
  Future<void> _addNewExercisesV3() async {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    debugPrint('🔄 Adding 21 new exercises for v3...');

    final newExercises = [
      // NEW STRENGTH EXERCISES (5 new)
      ExercisesTableCompanion.insert(
        id: 'front_raises',
        name: 'Front Raises',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for front deltoids',
        instructions: '["Stand with dumbbells at sides", "Raise arms forward to shoulder height", "Keep slight bend in elbows", "Lower with control"]',
        equipment: const Value('["dumbbells"]'),
        muscleGroups: '["shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'hammer_curls',
        name: 'Hammer Curls',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Bicep exercise with neutral grip',
        instructions: '["Stand with dumbbells, palms facing each other", "Curl weights up toward shoulders", "Keep elbows close to body", "Lower with control"]',
        equipment: const Value('["dumbbells"]'),
        muscleGroups: '["biceps", "forearms"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'overhead_tricep_extensions',
        name: 'Overhead Tricep Extensions',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Isolation exercise for triceps',
        instructions: '["Stand or sit with dumbbell overhead", "Lower weight behind head", "Keep elbows pointing up", "Extend arms back to starting position"]',
        equipment: const Value('["dumbbell"]'),
        muscleGroups: '["triceps"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'romanian_deadlift',
        name: 'Romanian Deadlift',
        category: ExerciseCategory.strength.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Hamstring-focused deadlift variation',
        instructions: '["Stand with barbell at hip level", "Hinge at hips with slight knee bend", "Lower bar along legs", "Drive hips forward to stand"]',
        equipment: const Value('["barbell"]'),
        muscleGroups: '["hamstrings", "glutes", "back"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),

      // NEW BODYWEIGHT EXERCISES (4 new)
      ExercisesTableCompanion.insert(
        id: 'crunches',
        name: 'Crunches',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Core exercise for abdominal muscles',
        instructions: '["Lie on back with knees bent", "Place hands behind head", "Lift shoulders off ground", "Lower with control"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["abs", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'bicycle_crunches',
        name: 'Bicycle Crunches',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Dynamic core exercise for abs and obliques',
        instructions: '["Lie on back with hands behind head", "Bring opposite elbow to opposite knee", "Alternate sides in cycling motion", "Keep core engaged"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["abs", "obliques", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'side_plank',
        name: 'Side Plank',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Core exercise for obliques and stability',
        instructions: '["Lie on side with elbow under shoulder", "Lift hips off ground", "Keep body in straight line", "Hold and switch sides"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["obliques", "core", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'leg_raises',
        name: 'Leg Raises',
        category: ExerciseCategory.bodyweight.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Core exercise for lower abs',
        instructions: '["Lie on back with legs straight", "Keep lower back pressed to floor", "Raise legs to 90 degrees", "Lower with control"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["abs", "core", "hip_flexors"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),

      // NEW FLEXIBILITY EXERCISES (6 new)
      ExercisesTableCompanion.insert(
        id: 'chest_stretch',
        name: 'Chest Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for chest and shoulder flexibility',
        instructions: '["Stand in doorway or corner", "Place forearms on wall", "Lean forward gently", "Hold for 20-30 seconds"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["chest", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'tricep_stretch',
        name: 'Tricep Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for tricep and shoulder flexibility',
        instructions: '["Raise one arm overhead", "Bend elbow and reach down your back", "Use other hand to gently push elbow", "Hold and switch arms"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["triceps", "shoulders"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'calf_stretch',
        name: 'Calf Stretch',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for calf muscle flexibility',
        instructions: '["Stand facing wall", "Step one foot back", "Keep back leg straight and heel down", "Lean forward and hold"]',
        equipment: const Value('["none"]'),
        muscleGroups: '["calves"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'seated_spinal_twist',
        name: 'Seated Spinal Twist',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Stretch for spine and torso flexibility',
        instructions: '["Sit on floor with legs extended", "Bend one knee and cross over other leg", "Twist torso toward bent knee", "Hold and switch sides"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["back", "core", "obliques"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'childs_pose',
        name: "Child's Pose",
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Relaxing stretch for back and hips',
        instructions: '["Kneel on floor", "Sit back on heels", "Extend arms forward and lower chest", "Hold and breathe deeply"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["back", "shoulders", "hips"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'pigeon_pose',
        name: 'Pigeon Pose',
        category: ExerciseCategory.flexibility.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Deep hip flexor and glute stretch',
        instructions: '["Start on hands and knees", "Bring one knee forward and out", "Extend back leg straight behind", "Lower hips and hold"]',
        equipment: const Value('["yoga_mat"]'),
        muscleGroups: '["hips", "glutes", "hip_flexors"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),

      // NEW CROSSFIT EXERCISES (6 new)
      ExercisesTableCompanion.insert(
        id: 'thrusters',
        name: 'Thrusters',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.strength.toJson),
        description: 'Combined front squat and overhead press',
        instructions: '["Hold barbell at shoulder height", "Perform front squat", "Drive up and press bar overhead", "Lower and repeat"]',
        equipment: const Value('["barbell"]'),
        muscleGroups: '["legs", "glutes", "shoulders", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'double_unders',
        name: 'Double Unders',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.cardio.toJson),
        description: 'Jump rope with two passes per jump',
        instructions: '["Hold jump rope handles", "Jump higher than normal", "Spin rope twice per jump", "Land softly and maintain rhythm"]',
        equipment: const Value('["jump_rope"]'),
        muscleGroups: '["legs", "cardio", "coordination"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'rope_climbs',
        name: 'Rope Climbs',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Climb rope using arms and legs',
        instructions: '["Grip rope with both hands", "Use feet to grip rope", "Pull with arms while pushing with legs", "Climb to target height"]',
        equipment: const Value('["climbing_rope"]'),
        muscleGroups: '["back", "biceps", "grip", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'toes_to_bar',
        name: 'Toes to Bar',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Hanging core exercise touching toes to bar',
        instructions: '["Hang from pull-up bar", "Keep arms straight", "Swing legs up to touch bar with toes", "Lower with control"]',
        equipment: const Value('["pull_up_bar"]'),
        muscleGroups: '["core", "abs", "hip_flexors"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
      ExercisesTableCompanion.insert(
        id: 'handstand_push_ups',
        name: 'Handstand Push-ups',
        category: ExerciseCategory.crossfit.name,
        exerciseType: Value(ExerciseType.bodyweight.toJson),
        description: 'Advanced inverted shoulder press',
        instructions: '["Kick up into handstand against wall", "Lower head to floor", "Press back to handstand", "Maintain control"]',
        equipment: const Value('["wall"]'),
        muscleGroups: '["shoulders", "triceps", "core"]',
        images: '[]',
        createdAt: now,
        updatedAt: Value(now),
      ),
    ];

    // Insert new exercises, skipping if they already exist
    for (final exercise in newExercises) {
      try {
        await into(exercisesTable).insert(exercise, mode: InsertMode.insertOrIgnore);
      } catch (e) {
        debugPrint('⚠️ Skipped exercise ${exercise.id.value} (already exists): $e');
      }
    }

    debugPrint('✅ Added ${newExercises.length} new exercises for v3');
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

  /// Add performance indexes for v4 migration
  Future<void> _addPerformanceIndexes() async {
    debugPrint('🔍 Creating performance indexes for workout operations...');

    try {
      // Index for efficient exercise entry lookups by workout and order
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_exercise_entries_workout_order '
        'ON exercise_entries_table(workout_id, "order")'
      );

      // Index for efficient workout set lookups by exercise entry
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_workout_sets_entry_order '
        'ON workout_sets_table(exercise_entry_id, "order")'
      );

      // Index for workout set lookups by timestamp (for chronological queries)
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_workout_sets_timestamp '
        'ON workout_sets_table(timestamp)'
      );

      debugPrint('✅ Performance indexes created successfully');
    } catch (e) {
      debugPrint('❌ Error creating performance indexes: $e');
      rethrow;
    }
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

/// Shorter alias for WorkoutDraftsTableData
typedef WorkoutDraft = WorkoutDraftsTableData;
