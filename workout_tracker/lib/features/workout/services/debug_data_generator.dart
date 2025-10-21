import 'dart:math';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import 'package:workout_tracker/database/app_database.dart';

/// Debug-only service to inject random historical workout data for testing
///
/// **IMPORTANT**: Only available in debug mode (kDebugMode == true)
///
/// Generates realistic workout history including:
/// - Mixed-category workouts (Weight + Cardio combinations)
/// - Various exercise types (Strength, Cardio, Bodyweight, HIIT)
/// - Personal records across different exercises
/// - Workout streaks and gaps
/// - Different time periods (last 30 days)
class DebugDataGenerator {
  final AppDatabase database;
  final Random _random = Random();
  final Uuid _uuid = const Uuid();

  DebugDataGenerator({required this.database});

  /// Check if running in debug mode
  static bool get isDebugMode => kDebugMode;

  // Exercise pools
  static const List<String> _strengthExercises = [
    'Bench Press',
    'Squat',
    'Deadlift',
    'Overhead Press',
    'Barbell Row',
    'Pull-ups',
    'Dumbbell Curl',
    'Tricep Dips',
  ];

  static const List<String> _cardioExercises = [
    'Running',
    'Cycling',
    'Rowing',
    'Elliptical',
    'Treadmill',
    'Jump Rope',
  ];

  // Data ranges
  static const List<double> _weights = [20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0, 100.0];
  static const List<int> _reps = [8, 10, 12, 15];
  static const List<int> _sets = [3, 4, 5];
  static const List<int> _durations = [10, 15, 20, 25, 30, 40, 45]; // minutes
  static const List<double> _distances = [2.0, 3.0, 5.0, 8.0, 10.0]; // km

  /// Generate and insert random workout history
  ///
  /// Creates [numberOfWorkouts] workout sessions distributed over last [daysBack] days
  /// Includes 5 consecutive workouts for streak testing
  /// Mix: 50% strength, 30% cardio, 20% mixed
  Future<void> generateWorkoutHistory({
    required String userId,
    int numberOfWorkouts = 20,
    int daysBack = 30,
  }) async {
    await database.transaction(() async {
      final now = DateTime.now();

      for (int i = 0; i < numberOfWorkouts; i++) {
        // Calculate workout date (distributed over daysBack period)
        final daysAgo = _generateDayOffset(i, numberOfWorkouts, daysBack);
        final workoutDate = now.subtract(Duration(days: daysAgo));

        // Generate workout
        final workoutId = _uuid.v4();
        final workoutName = _generateWorkoutName(workoutDate);

        // Create workout entry
        await database.workoutDao.createWorkout(
          WorkoutsTableCompanion.insert(
            id: workoutId,
            userId: userId,
            name: workoutName,
            startTime: workoutDate,
            status: 'active',
            createdAt: workoutDate,
            updatedAt: workoutDate,
          ),
        );

        // Determine workout type and generate exercises
        final workoutType = _random.nextDouble();
        if (workoutType < 0.5) {
          // Strength workout (50%)
          await _generateStrengthWorkout(workoutId, userId);
        } else if (workoutType < 0.8) {
          // Cardio workout (30%)
          await _generateCardioWorkout(workoutId, userId);
        } else {
          // Mixed workout (20%)
          await _generateMixedWorkout(workoutId, userId);
        }

        // Complete the workout
        await _completeWorkout(workoutId);
      }
    });
  }

  /// Clear all workout data for user
  ///
  /// Deletes in order: sets → entries → workouts (maintains referential integrity)
  /// Wrapped in transaction for atomicity
  Future<void> clearWorkoutHistory({required String userId}) async {
    await database.transaction(() async {
      // Get all user workouts
      final workouts = await database.workoutDao.getUserWorkouts(userId);

      for (final workout in workouts) {
        // Delete all exercise entries and their sets for this workout
        final entries = await database.exerciseEntryDao.getWorkoutExerciseEntries(workout.id);

        for (final entry in entries) {
          // Delete sets for this entry
          final sets = await database.workoutSetDao.getExerciseEntrySets(entry.id);
          for (final set in sets) {
            await database.workoutSetDao.deleteWorkoutSet(set.id);
          }

          // Delete the entry
          await database.exerciseEntryDao.deleteExerciseEntry(entry.id);
        }

        // Delete the workout
        await database.workoutDao.deleteWorkout(workout.id);
      }
    });
  }

  // Private helper methods

  int _generateDayOffset(int index, int total, int daysBack) {
    // First 5 workouts in consecutive days (for streak) - recent dates
    if (index < 5) {
      return index; // 0, 1, 2, 3, 4 days ago (today, yesterday, etc.)
    }
    // Remaining workouts distributed randomly over the past daysBack days
    return _random.nextInt(daysBack);
  }

  String _generateWorkoutName(DateTime date) {
    final timeOfDay = date.hour < 12
        ? 'Morning'
        : date.hour < 17
            ? 'Afternoon'
            : 'Evening';
    const workoutTypes = ['Upper Body', 'Lower Body', 'Full Body', 'Cardio', 'HIIT'];
    return '$timeOfDay ${workoutTypes[_random.nextInt(workoutTypes.length)]}';
  }

  Future<void> _generateStrengthWorkout(String workoutId, String userId) async {
    final numberOfExercises = 3 + _random.nextInt(3); // 3-5 exercises

    for (int i = 0; i < numberOfExercises; i++) {
      final exerciseName = _strengthExercises[_random.nextInt(_strengthExercises.length)];
      final exercise = await _getOrCreateExercise(exerciseName, 'strength');

      if (exercise != null) {
        final entryId = await _createExerciseEntry(workoutId, exercise.id, i);
        await _generateStrengthSets(entryId);
      }
    }
  }

  Future<void> _generateCardioWorkout(String workoutId, String userId) async {
    final numberOfExercises = 1 + _random.nextInt(2); // 1-2 cardio exercises

    for (int i = 0; i < numberOfExercises; i++) {
      final exerciseName = _cardioExercises[_random.nextInt(_cardioExercises.length)];
      final exercise = await _getOrCreateExercise(exerciseName, 'cardio');

      if (exercise != null) {
        final entryId = await _createExerciseEntry(workoutId, exercise.id, i);
        await _generateCardioSets(entryId);
      }
    }
  }

  Future<void> _generateMixedWorkout(String workoutId, String userId) async {
    // 2-3 strength exercises
    final strengthCount = 2 + _random.nextInt(2);
    for (int i = 0; i < strengthCount; i++) {
      final exerciseName = _strengthExercises[_random.nextInt(_strengthExercises.length)];
      final exercise = await _getOrCreateExercise(exerciseName, 'strength');

      if (exercise != null) {
        final entryId = await _createExerciseEntry(workoutId, exercise.id, i);
        await _generateStrengthSets(entryId);
      }
    }

    // 1 cardio exercise
    final exerciseName = _cardioExercises[_random.nextInt(_cardioExercises.length)];
    final exercise = await _getOrCreateExercise(exerciseName, 'cardio');

    if (exercise != null) {
      final entryId = await _createExerciseEntry(workoutId, exercise.id, strengthCount);
      await _generateCardioSets(entryId);
    }
  }

  Future<Exercise?> _getOrCreateExercise(String name, String category) async {
    // Try to find existing exercise
    final exercises = await database.exerciseDao.searchExercises(name);
    if (exercises.isNotEmpty) {
      return exercises.first;
    }

    // Create new exercise if not found
    final exerciseId = _uuid.v4();
    await database.exerciseDao.insertExercise(
      ExercisesTableCompanion.insert(
        id: exerciseId,
        name: name,
        description: '', // Required field
        instructions: '', // Required field
        category: category,
        exerciseType: Value(category == 'cardio' ? 'cardio' : 'strength'),
        muscleGroups: '[]',
        images: '[]',
        createdAt: DateTime.now().millisecondsSinceEpoch,
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );

    return database.exerciseDao.getExerciseById(exerciseId);
  }

  Future<String> _createExerciseEntry(String workoutId, String exerciseId, int order) async {
    final entryId = _uuid.v4();
    await database.exerciseEntryDao.createExerciseEntry(
      ExerciseEntriesTableCompanion.insert(
        id: entryId,
        workoutId: workoutId,
        exerciseId: exerciseId,
        order: order,
        completed: const Value(true),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    return entryId;
  }

  Future<void> _generateStrengthSets(String entryId) async {
    final numberOfSets = _sets[_random.nextInt(_sets.length)];
    final weight = _weights[_random.nextInt(_weights.length)];
    final reps = _reps[_random.nextInt(_reps.length)];

    for (int i = 0; i < numberOfSets; i++) {
      await database.workoutSetDao.createWorkoutSet(
        WorkoutSetsTableCompanion.insert(
          id: _uuid.v4(),
          exerciseEntryId: entryId,
          type: 'strength',
          weight: Value(weight),
          reps: Value(reps),
          completed: const Value(true),
          order: i,
          timestamp: DateTime.now(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  Future<void> _generateCardioSets(String entryId) async {
    final durationMinutes = _durations[_random.nextInt(_durations.length)];
    final distance = _distances[_random.nextInt(_distances.length)];

    await database.workoutSetDao.createWorkoutSet(
      WorkoutSetsTableCompanion.insert(
        id: _uuid.v4(),
        exerciseEntryId: entryId,
        type: 'cardio',
        duration: Value(durationMinutes * 60), // Convert to seconds
        distance: Value(distance),
        completed: const Value(true),
        order: 0,
        timestamp: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> _completeWorkout(String workoutId) async {
    // Get workout
    final workout = await database.workoutDao.getWorkoutById(workoutId);
    if (workout == null) return;

    // Calculate totals
    final entries = await database.exerciseEntryDao.getWorkoutExerciseEntries(workoutId);
    double totalVolume = 0.0;
    int totalSets = 0;

    for (final entry in entries) {
      final sets = await database.workoutSetDao.getExerciseEntrySets(entry.id);
      totalSets += sets.length;

      for (final set in sets) {
        // Calculate volume for strength sets
        if (set.type == 'strength' || set.type == 'bodyweight') {
          final weight = set.weight ?? 0.0;
          final reps = set.reps ?? 0;
          totalVolume += weight * reps;
        }
      }
    }

    // Random workout duration between 30-90 minutes
    final workoutDuration = (30 + _random.nextInt(60)) * 60; // seconds
    final endTime = workout.startTime.add(Duration(seconds: workoutDuration));

    // Update workout with totals
    await database.workoutDao.updateWorkout(
      workoutId,
      WorkoutsTableCompanion(
        endTime: Value(endTime),
        status: const Value('completed'),
        totalVolume: Value(totalVolume),
        totalExercises: Value(entries.length),
        totalSets: Value(totalSets),
        duration: Value(workoutDuration),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
