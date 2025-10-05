import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:workout_tracker/providers/workout_providers_mock.dart';

/// Exercise statistics model
class ExerciseStats {
  final String exerciseId;
  final String exerciseName;
  final int totalWorkouts;
  final double totalVolume;
  final int totalSets;
  final double personalRecordWeight;
  final int personalRecordReps;
  final double averageWeight;
  final double averageReps;
  final List<ExerciseSession> sessions;
  final Map<String, double> volumeByMonth;
  final Map<String, double> weightProgression;

  ExerciseStats({
    required this.exerciseId,
    required this.exerciseName,
    required this.totalWorkouts,
    required this.totalVolume,
    required this.totalSets,
    required this.personalRecordWeight,
    required this.personalRecordReps,
    required this.averageWeight,
    required this.averageReps,
    required this.sessions,
    required this.volumeByMonth,
    required this.weightProgression,
  });
}

/// Exercise session model
class ExerciseSession {
  final String workoutId;
  final String workoutName;
  final DateTime date;
  final List<WorkoutSetDetail> sets;
  final double sessionVolume;
  final double sessionWeight;
  final int sessionReps;
  final bool isPersonalRecord;

  ExerciseSession({
    required this.workoutId,
    required this.workoutName,
    required this.date,
    required this.sets,
    required this.sessionVolume,
    required this.sessionWeight,
    required this.sessionReps,
    required this.isPersonalRecord,
  });
}

/// Exercise performance trend model
class ExerciseTrend {
  final String period; // e.g., "Last 7 days", "Last 30 days"
  final List<TrendDataPoint> volumeTrend;
  final List<TrendDataPoint> weightTrend;
  final List<TrendDataPoint> repsTrend;
  final double volumeChange; // percentage change
  final double weightChange; // percentage change
  final double repsChange; // percentage change

  ExerciseTrend({
    required this.period,
    required this.volumeTrend,
    required this.weightTrend,
    required this.repsTrend,
    required this.volumeChange,
    required this.weightChange,
    required this.repsChange,
  });
}

/// Trend data point model
class TrendDataPoint {
  final DateTime date;
  final double value;
  final String label;

  TrendDataPoint({
    required this.date,
    required this.value,
    required this.label,
  });
}

/// Provider for exercise statistics by ID
final exerciseStatsProvider = FutureProvider.family<ExerciseStats?, String>(
  (ref, exerciseId) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Find all exercises with this ID across all workouts
    final allSessions = <ExerciseSession>[];
    final volumeByMonth = <String, double>{};
    final weightProgression = <String, double>{};

    double totalVolume = 0;
    int totalSets = 0;
    double prWeight = 0;
    int prReps = 0;

    // Process mock workouts
    for (final workout in _mockWorkouts) {
      for (final exercise in workout.exercises) {
        if (exercise.exerciseId == exerciseId) {
          // Calculate session stats
          final sessionVolume = exercise.sets.fold<double>(
            0, (sum, set) => sum + set.volume,
          );
          final sessionWeight = exercise.sets.isEmpty ? 0 :
            exercise.sets.map((set) => set.weight).reduce((a, b) => a > b ? a : b);
          final sessionReps = exercise.sets.fold<int>(
            0, (sum, set) => sum + set.reps,
          );

          totalVolume += sessionVolume;
          totalSets += exercise.sets.length;
          prWeight = prWeight > exercise.personalRecordWeight ? prWeight : exercise.personalRecordWeight;
          prReps = prReps > exercise.personalRecordReps ? prReps : exercise.personalRecordReps;

          // Add to monthly volume
          final monthKey = DateFormat('MMM yyyy').format(workout.startTime);
          volumeByMonth[monthKey] = (volumeByMonth[monthKey] ?? 0) + sessionVolume;

          // Add to weight progression
          final dateKey = DateFormat('MM/dd').format(workout.startTime);
          if (sessionWeight > 0) {
            weightProgression[dateKey] = sessionWeight.toDouble();
          }

          // Create session
          allSessions.add(ExerciseSession(
            workoutId: workout.id,
            workoutName: workout.name,
            date: workout.startTime,
            sets: exercise.sets,
            sessionVolume: sessionVolume,
            sessionWeight: sessionWeight.toDouble(),
            sessionReps: sessionReps,
            isPersonalRecord: sessionWeight >= exercise.personalRecordWeight ||
                               sessionReps >= exercise.personalRecordReps,
          ));
        }
      }
    }

    if (allSessions.isEmpty) {
      return null;
    }

    // Sort sessions by date (newest first)
    allSessions.sort((a, b) => b.date.compareTo(a.date));

    final averageWeight = allSessions.isEmpty ? 0.0 :
      allSessions.map((s) => s.sessionWeight).where((w) => w > 0).reduce((a, b) => a + b) /
      allSessions.map((s) => s.sessionWeight).where((w) => w > 0).length;
    final averageReps = allSessions.isEmpty ? 0.0 :
      allSessions.map((s) => s.sessionReps).reduce((a, b) => a + b) / allSessions.length;

    return ExerciseStats(
      exerciseId: exerciseId,
      exerciseName: allSessions.first.sets.isNotEmpty ?
        _getExerciseName(exerciseId) : 'Unknown Exercise',
      totalWorkouts: allSessions.length,
      totalVolume: totalVolume,
      totalSets: totalSets,
      personalRecordWeight: prWeight,
      personalRecordReps: prReps,
      averageWeight: averageWeight,
      averageReps: averageReps,
      sessions: allSessions,
      volumeByMonth: volumeByMonth,
      weightProgression: weightProgression,
    );
  },
);

/// Provider for exercise performance trends
final exerciseTrendsProvider = FutureProvider.family<ExerciseTrend, String>(
  (ref, exerciseId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final now = DateTime.now();
    final volumeTrend = <TrendDataPoint>[];
    final weightTrend = <TrendDataPoint>[];
    final repsTrend = <TrendDataPoint>[];

    // Generate mock trend data for the last 30 days
    for (int i = 29; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = DateFormat('MM/dd').format(date);

      // Generate realistic trend data based on exercise type
      final baseVolume = _getBaseVolumeForExercise(exerciseId);
      final baseWeight = _getBaseWeightForExercise(exerciseId);
      final baseReps = _getBaseRepsForExercise(exerciseId);

      // Add some random variation and progression
      final volumeValue = baseVolume + (i * 2.5) + (10 * (i % 3)) + (5 * (i % 7));
      final weightValue = baseWeight + (i * 0.3) + (2 * (i % 4));
      final repsValue = baseReps + (i * 0.1) + (1 * (i % 5));

      volumeTrend.add(TrendDataPoint(
        date: date,
        value: volumeValue,
        label: dateKey,
      ));

      if (baseWeight > 0) {
        weightTrend.add(TrendDataPoint(
          date: date,
          value: weightValue,
          label: dateKey,
        ));
      }

      repsTrend.add(TrendDataPoint(
        date: date,
        value: repsValue,
        label: dateKey,
      ));
    }

    // Calculate percentage changes
    final volumeChange = volumeTrend.length >= 2
        ? ((volumeTrend.last.value - volumeTrend.first.value) / volumeTrend.first.value) * 100.0
        : 0.0;
    final weightChange = weightTrend.length >= 2
        ? ((weightTrend.last.value - weightTrend.first.value) / weightTrend.first.value) * 100.0
        : 0.0;
    final repsChange = repsTrend.length >= 2
        ? ((repsTrend.last.value - repsTrend.first.value) / repsTrend.first.value) * 100.0
        : 0.0;

    return ExerciseTrend(
      period: 'Last 30 Days',
      volumeTrend: volumeTrend,
      weightTrend: weightTrend,
      repsTrend: repsTrend,
      volumeChange: volumeChange,
      weightChange: weightChange,
      repsChange: repsChange,
    );
  },
);

/// Provider for exercise comparison (how user performs vs previous period)
final exerciseComparisonProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, exerciseId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    // Generate mock comparison data
    return {
      'currentPeriod': {
        'avgWeight': _getBaseWeightForExercise(exerciseId) + 5.0,
        'avgReps': _getBaseRepsForExercise(exerciseId) + 1.5,
        'totalVolume': _getBaseVolumeForExercise(exerciseId) * 1.2,
        'workoutsCount': 8,
      },
      'previousPeriod': {
        'avgWeight': _getBaseWeightForExercise(exerciseId),
        'avgReps': _getBaseRepsForExercise(exerciseId),
        'totalVolume': _getBaseVolumeForExercise(exerciseId),
        'workoutsCount': 6,
      },
      'improvement': {
        'weightImprovement': 8.5, // percentage
        'repsImprovement': 12.3, // percentage
        'volumeImprovement': 20.0, // percentage
        'frequencyImprovement': 33.3, // percentage
      },
    };
  },
);

// Helper functions for generating realistic mock data
String _getExerciseName(String exerciseId) {
  final names = {
    'exercise-1': 'Bench Press',
    'exercise-2': 'Squats',
    'exercise-3': 'Pull-ups',
    'exercise-4': 'Plank',
    'exercise-5': 'Running',
    'exercise-6': 'Deadlifts',
    'exercise-7': 'Lunges',
  };
  return names[exerciseId] ?? 'Unknown Exercise';
}

double _getBaseWeightForExercise(String exerciseId) {
  final weights = {
    'exercise-1': 60.0, // Bench Press
    'exercise-2': 80.0, // Squats
    'exercise-3': 0.0,  // Pull-ups (bodyweight)
    'exercise-4': 0.0,  // Plank (bodyweight)
    'exercise-5': 0.0,  // Running (cardio)
    'exercise-6': 100.0, // Deadlifts
    'exercise-7': 15.0,  // Lunges
  };
  return weights[exerciseId] ?? 50.0;
}

double _getBaseRepsForExercise(String exerciseId) {
  final reps = {
    'exercise-1': 10.0, // Bench Press
    'exercise-2': 12.0, // Squats
    'exercise-3': 8.0,  // Pull-ups
    'exercise-4': 60.0, // Plank (seconds)
    'exercise-5': 30.0, // Running (minutes)
    'exercise-6': 8.0,  // Deadlifts
    'exercise-7': 12.0, // Lunges
  };
  return reps[exerciseId] ?? 10.0;
}

double _getBaseVolumeForExercise(String exerciseId) {
  final volumes = {
    'exercise-1': 600.0, // Bench Press
    'exercise-2': 960.0, // Squats
    'exercise-3': 0.0,   // Pull-ups
    'exercise-4': 0.0,   // Plank
    'exercise-5': 0.0,   // Running
    'exercise-6': 800.0, // Deadlifts
    'exercise-7': 180.0, // Lunges
  };
  return volumes[exerciseId] ?? 500.0;
}

// Mock workout data (same as in workout_providers_mock.dart)
final List<SimpleWorkout> _mockWorkouts = [
  // This would be the same data as in workout_providers_mock.dart
  // For now, I'll just reference it - in a real app, this would be shared
  SimpleWorkout(
    id: 'workout-1',
    name: 'Morning Strength Training',
    description: 'Full body workout',
    startTime: DateTime.now().subtract(const Duration(days: 1)),
    exercises: [
      WorkoutExerciseDetail(
        exerciseId: 'exercise-1',
        exerciseName: 'Bench Press',
        muscleGroup: 'Chest',
        sets: [
          WorkoutSetDetail(setNumber: 1, weight: 60.0, reps: 12, volume: 720.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
          WorkoutSetDetail(setNumber: 2, weight: 65.0, reps: 10, volume: 650.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
        ],
        totalWeight: 1850.0,
        totalReps: 30,
        personalRecordWeight: 65.0,
        personalRecordReps: 12,
      ),
    ],
  ),
];