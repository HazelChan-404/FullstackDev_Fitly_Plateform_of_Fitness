import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

// Mock data models based on data-model.md
class WorkoutSession {
  final String id;
  final String name;
  final DateTime date;
  final Duration duration;
  final List<ExerciseSet> exercises;
  final int estimatedCaloriesBurned;
  final double totalVolume;

  WorkoutSession({
    required this.id,
    required this.name,
    required this.date,
    required this.duration,
    required this.exercises,
    required this.estimatedCaloriesBurned,
    required this.totalVolume,
  });
}

class ExerciseSet {
  final String exerciseName;
  final int reps;
  final double weight;
  final int sets;

  ExerciseSet({
    required this.exerciseName,
    required this.reps,
    required this.weight,
    required this.sets,
  });
}

class WorkoutRoutine {
  final String id;
  final String name;
  final String description;
  final List<String> exerciseNames;
  final String iconEmoji;

  WorkoutRoutine({
    required this.id,
    required this.name,
    required this.description,
    required this.exerciseNames,
    required this.iconEmoji,
  });
}

class WorkoutStats {
  final int workoutsThisMonth;
  final int workoutsThisWeek;
  final int currentStreak;
  final int longestStreak;
  final double totalVolumeThisMonth;
  final int totalCaloriesBurnedThisMonth;
  final Duration totalWorkoutTimeThisMonth;

  WorkoutStats({
    required this.workoutsThisMonth,
    required this.workoutsThisWeek,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalVolumeThisMonth,
    required this.totalCaloriesBurnedThisMonth,
    required this.totalWorkoutTimeThisMonth,
  });
}

// Mock workout sessions provider
final workoutSessionsProvider = Provider<List<WorkoutSession>>((ref) {
  return [
    WorkoutSession(
      id: 'workout_1',
      name: 'Upper Body Strength',
      date: DateTime.now().subtract(const Duration(days: 1)),
      duration: const Duration(minutes: 65),
      exercises: [
        ExerciseSet(
          exerciseName: 'Bench Press',
          reps: 8,
          weight: 80.0,
          sets: 4,
        ),
        ExerciseSet(
          exerciseName: 'Dumbbell Rows',
          reps: 10,
          weight: 25.0,
          sets: 4,
        ),
        ExerciseSet(
          exerciseName: 'Shoulder Press',
          reps: 12,
          weight: 15.0,
          sets: 3,
        ),
        ExerciseSet(
          exerciseName: 'Bicep Curls',
          reps: 12,
          weight: 12.5,
          sets: 3,
        ),
      ],
      estimatedCaloriesBurned: 320,
      totalVolume: 5680.0,
    ),
    WorkoutSession(
      id: 'workout_2',
      name: 'Lower Body Power',
      date: DateTime.now().subtract(const Duration(days: 3)),
      duration: const Duration(minutes: 55),
      exercises: [
        ExerciseSet(
          exerciseName: 'Squats',
          reps: 8,
          weight: 100.0,
          sets: 4,
        ),
        ExerciseSet(
          exerciseName: 'Romanian Deadlifts',
          reps: 10,
          weight: 60.0,
          sets: 4,
        ),
        ExerciseSet(
          exerciseName: 'Leg Press',
          reps: 12,
          weight: 180.0,
          sets: 3,
        ),
        ExerciseSet(
          exerciseName: 'Calf Raises',
          reps: 15,
          weight: 80.0,
          sets: 3,
        ),
      ],
      estimatedCaloriesBurned: 280,
      totalVolume: 8640.0,
    ),
    WorkoutSession(
      id: 'workout_3',
      name: 'Push Day',
      date: DateTime.now().subtract(const Duration(days: 5)),
      duration: const Duration(minutes: 60),
      exercises: [
        ExerciseSet(
          exerciseName: 'Incline Bench Press',
          reps: 10,
          weight: 60.0,
          sets: 4,
        ),
        ExerciseSet(
          exerciseName: 'Overhead Press',
          reps: 8,
          weight: 35.0,
          sets: 4,
        ),
        ExerciseSet(
          exerciseName: 'Lateral Raises',
          reps: 15,
          weight: 7.5,
          sets: 3,
        ),
        ExerciseSet(
          exerciseName: 'Tricep Pushdowns',
          reps: 12,
          weight: 25.0,
          sets: 3,
        ),
      ],
      estimatedCaloriesBurned: 300,
      totalVolume: 4590.0,
    ),
    WorkoutSession(
      id: 'workout_4',
      name: 'Pull Day',
      date: DateTime.now().subtract(const Duration(days: 7)),
      duration: const Duration(minutes: 58),
      exercises: [
        ExerciseSet(
          exerciseName: 'Pull-ups',
          reps: 6,
          weight: 0.0, // Bodyweight
          sets: 4,
        ),
        ExerciseSet(
          exerciseName: 'Barbell Rows',
          reps: 8,
          weight: 70.0,
          sets: 4,
        ),
        ExerciseSet(
          exerciseName: 'Face Pulls',
          reps: 15,
          weight: 15.0,
          sets: 3,
        ),
        ExerciseSet(
          exerciseName: 'Hammer Curls',
          reps: 12,
          weight: 15.0,
          sets: 3,
        ),
      ],
      estimatedCaloriesBurned: 310,
      totalVolume: 3360.0,
    ),
    WorkoutSession(
      id: 'workout_5',
      name: 'Leg Day',
      date: DateTime.now().subtract(const Duration(days: 10)),
      duration: const Duration(minutes: 70),
      exercises: [
        ExerciseSet(
          exerciseName: 'Front Squats',
          reps: 6,
          weight: 80.0,
          sets: 4,
        ),
        ExerciseSet(
          exerciseName: 'Bulgarian Split Squats',
          reps: 10,
          weight: 20.0,
          sets: 3,
        ),
        ExerciseSet(
          exerciseName: 'Leg Curls',
          reps: 12,
          weight: 45.0,
          sets: 3,
        ),
        ExerciseSet(
          exerciseName: 'Leg Extensions',
          reps: 15,
          weight: 50.0,
          sets: 3,
        ),
      ],
      estimatedCaloriesBurned: 350,
      totalVolume: 5370.0,
    ),
  ];
});

// Mock workout routines provider
final workoutRoutinesProvider = Provider<List<WorkoutRoutine>>((ref) {
  return [
    WorkoutRoutine(
      id: 'routine_1',
      name: 'Chest Day',
      description: 'Focus on chest development with compound and isolation movements',
      exerciseNames: ['Bench Press', 'Incline Dumbbell Press', 'Cable Flys', 'Push-ups'],
      iconEmoji: '💪',
    ),
    WorkoutRoutine(
      id: 'routine_2',
      name: 'Leg Day',
      description: 'Complete lower body workout with emphasis on strength and size',
      exerciseNames: ['Squats', 'Romanian Deadlifts', 'Leg Press', 'Calf Raises'],
      iconEmoji: '🦵',
    ),
    WorkoutRoutine(
      id: 'routine_3',
      name: 'Back Day',
      description: 'Build a strong back with rows and pull movements',
      exerciseNames: ['Pull-ups', 'Barbell Rows', 'Lat Pulldowns', 'Face Pulls'],
      iconEmoji: '🏋️',
    ),
    WorkoutRoutine(
      id: 'routine_4',
      name: 'Shoulder Day',
      description: 'Develop rounded shoulders with pressing and lateral movements',
      exerciseNames: ['Overhead Press', 'Lateral Raises', 'Front Raises', 'Shrugs'],
      iconEmoji: '🤸',
    ),
    WorkoutRoutine(
      id: 'routine_5',
      name: 'Arm Day',
      description: 'Isolation workout for biceps and triceps',
      exerciseNames: ['Barbell Curls', 'Tricep Pushdowns', 'Hammer Curls', 'Overhead Extensions'],
      iconEmoji: '💪',
    ),
    WorkoutRoutine(
      id: 'routine_6',
      name: 'Full Body',
      description: 'Complete full body workout for overall fitness',
      exerciseNames: ['Squats', 'Bench Press', 'Rows', 'Overhead Press', 'Deadlifts'],
      iconEmoji: '🏃',
    ),
  ];
});

// Workout stats provider
final workoutStatsProvider = Provider<WorkoutStats>((ref) {
  return WorkoutStats(
    workoutsThisMonth: 12,
    workoutsThisWeek: 3,
    currentStreak: 4,
    longestStreak: 12,
    totalVolumeThisMonth: 45680.0,
    totalCaloriesBurnedThisMonth: 3840,
    totalWorkoutTimeThisMonth: const Duration(hours: 12, minutes: 30),
  );
});

// Workout history calendar provider (dates with workouts)
final workoutHistoryCalendarProvider = Provider<Set<DateTime>>((ref) {
  final sessions = ref.watch(workoutSessionsProvider);
  return sessions.map((session) => DateTime(
    session.date.year,
    session.date.month,
    session.date.day,
  )).toSet();
});

// Personal records provider
final personalRecordsProvider = Provider<Map<String, double>>((ref) {
  return {
    'Bench Press': 85.0,
    'Squat': 120.0,
    'Deadlift': 140.0,
    'Overhead Press': 45.0,
    'Barbell Row': 75.0,
  };
});