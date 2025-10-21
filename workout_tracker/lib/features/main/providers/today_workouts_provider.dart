import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/providers/workout_providers.dart';

/// Provider for today's completed workouts with exercise details
final todayWorkoutsProvider = FutureProvider<List<WorkoutWithExercises>>((ref) async {
  final database = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);

  if (userId == null) {
    return [];
  }

  // Get today's date range (midnight to midnight)
  final now = DateTime.now();
  final startOfDay = DateTime(now.year, now.month, now.day);
  final endOfDay = startOfDay.add(const Duration(days: 1));

  // Get today's completed workouts
  final workouts = await database.workoutDao.getWorkoutsByDateRange(
    userId,
    startOfDay,
    endOfDay,
  );

  final completedWorkouts = workouts
      .where((w) => w.status == WorkoutStatus.completed.name)
      .toList();

  // Get exercise details for each workout
  final workoutsWithExercises = <WorkoutWithExercises>[];

  for (final workout in completedWorkouts) {
    final entries = await database.exerciseEntryDao.getWorkoutExerciseEntries(workout.id);

    // Get exercise details for each entry
    final exerciseDetails = <ExerciseWithSets>[];
    for (final entry in entries) {
      final exercise = await database.exerciseDao.getExerciseById(entry.exerciseId);
      final sets = await database.workoutSetDao.getExerciseEntrySets(entry.id);

      if (exercise != null) {
        exerciseDetails.add(ExerciseWithSets(
          name: exercise.name,
          category: exercise.category,
          sets: sets.where((s) => s.completed).toList(),
        ));
      }
    }

    workoutsWithExercises.add(WorkoutWithExercises(
      workout: workout,
      exercises: exerciseDetails,
    ));
  }

  return workoutsWithExercises;
});

/// Provider for today's total calories burned
final todayCaloriesProvider = FutureProvider<int>((ref) async {
  final workouts = await ref.watch(todayWorkoutsProvider.future);

  double totalCalories = 0;
  for (final workoutData in workouts) {
    final workout = workoutData.workout;
    // Estimate calories: 5 cal/min based on workout duration (duration is in seconds)
    if (workout.duration != null) {
      totalCalories += (workout.duration! / 60 * 5);
    }
  }

  return totalCalories.round();
});

/// Provider for today's workout summary statistics
final todayWorkoutStatsProvider = FutureProvider<TodayWorkoutStats>((ref) async {
  final workouts = await ref.watch(todayWorkoutsProvider.future);

  int totalSessions = workouts.length;
  int totalDurationSeconds = 0;
  int totalExercises = 0;

  for (final workoutData in workouts) {
    final workout = workoutData.workout;
    if (workout.duration != null) {
      totalDurationSeconds += workout.duration!;
    }
    totalExercises += workoutData.exercises.length;
  }

  return TodayWorkoutStats(
    sessionCount: totalSessions,
    totalDurationMinutes: (totalDurationSeconds / 60).round(),
    exerciseCount: totalExercises,
  );
});

/// Data class for today's workout statistics
class TodayWorkoutStats {
  final int sessionCount;
  final int totalDurationMinutes;
  final int exerciseCount;

  TodayWorkoutStats({
    required this.sessionCount,
    required this.totalDurationMinutes,
    required this.exerciseCount,
  });

  String get durationFormatted {
    if (totalDurationMinutes < 60) {
      return '${totalDurationMinutes}min';
    }
    final hours = totalDurationMinutes ~/ 60;
    final minutes = totalDurationMinutes % 60;
    if (minutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${minutes}m';
  }
}

/// Data class for workout with its exercises
class WorkoutWithExercises {
  final WorkoutsTableData workout;
  final List<ExerciseWithSets> exercises;

  WorkoutWithExercises({
    required this.workout,
    required this.exercises,
  });
}

/// Data class for exercise with its completed sets
class ExerciseWithSets {
  final String name;
  final String category;
  final List<dynamic> sets; // WorkoutSet list

  ExerciseWithSets({
    required this.name,
    required this.category,
    required this.sets,
  });

  /// Get summary of sets (e.g., "3 sets" or "3×10 @ 50kg")
  String getSummary() {
    if (sets.isEmpty) return 'No sets';

    // Check if it's strength training with weight
    final firstSet = sets.first;
    if (firstSet.weight != null && firstSet.reps != null) {
      // Group by weight
      final uniqueWeights = sets.map((s) => s.weight).toSet();
      if (uniqueWeights.length == 1) {
        return '${sets.length}×${firstSet.reps} @ ${firstSet.weight}kg';
      } else {
        return '${sets.length} sets';
      }
    }

    // For cardio or bodyweight
    return '${sets.length} sets';
  }
}
