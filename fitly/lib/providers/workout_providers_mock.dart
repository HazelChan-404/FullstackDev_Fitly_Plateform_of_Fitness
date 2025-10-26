import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Simple workout models for mock providers
class SimpleWorkout {
  final String id;
  final String name;
  final String description;
  final DateTime startTime;
  final DateTime? endTime;
  final String status;
  final int totalExercises;
  final int totalSets;
  final double totalVolume;
  final int? duration;
  final List<WorkoutExerciseDetail> exercises;

  SimpleWorkout({
    required this.id,
    required this.name,
    required this.description,
    required this.startTime,
    this.endTime,
    this.status = 'completed',
    this.totalExercises = 0,
    this.totalSets = 0,
    this.totalVolume = 0.0,
    this.duration,
    this.exercises = const [],
  });
}

/// Exercise detail within a workout
class WorkoutExerciseDetail {
  final String exerciseId;
  final String exerciseName;
  final String muscleGroup;
  final List<WorkoutSetDetail> sets;
  final double totalWeight;
  final int totalReps;
  final double personalRecordWeight;
  final int personalRecordReps;

  WorkoutExerciseDetail({
    required this.exerciseId,
    required this.exerciseName,
    required this.muscleGroup,
    required this.sets,
    required this.totalWeight,
    required this.totalReps,
    this.personalRecordWeight = 0.0,
    this.personalRecordReps = 0,
  });
}

/// Set detail within a workout exercise
class WorkoutSetDetail {
  final int setNumber;
  final double weight;
  final int reps;
  final double volume;
  final DateTime timestamp;

  WorkoutSetDetail({
    required this.setNumber,
    required this.weight,
    required this.reps,
    required this.volume,
    required this.timestamp,
  });
}

/// Mock workout providers for development without database dependencies

// Mock workout data for development (using SimpleWorkout directly)
final List<SimpleWorkout> _mockWorkouts = [
  SimpleWorkout(
    id: 'workout-1',
    name: 'Morning Strength Training',
    description: 'Full body workout',
    startTime: DateTime.now().subtract(const Duration(days: 1)),
    endTime: DateTime.now().subtract(const Duration(days: 1, hours: -1)),
    status: 'completed',
    totalExercises: 4,
    totalSets: 12,
    totalVolume: 1850.0,
    duration: 3600, // 1 hour
    exercises: [
      WorkoutExerciseDetail(
        exerciseId: 'exercise-1',
        exerciseName: 'Bench Press',
        muscleGroup: 'Chest',
        sets: [
          WorkoutSetDetail(setNumber: 1, weight: 60.0, reps: 12, volume: 720.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
          WorkoutSetDetail(setNumber: 2, weight: 65.0, reps: 10, volume: 650.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
          WorkoutSetDetail(setNumber: 3, weight: 60.0, reps: 8, volume: 480.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
        ],
        totalWeight: 1850.0,
        totalReps: 30,
        personalRecordWeight: 65.0,
        personalRecordReps: 12,
      ),
      WorkoutExerciseDetail(
        exerciseId: 'exercise-2',
        exerciseName: 'Squats',
        muscleGroup: 'Legs',
        sets: [
          WorkoutSetDetail(setNumber: 1, weight: 80.0, reps: 15, volume: 1200.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
          WorkoutSetDetail(setNumber: 2, weight: 80.0, reps: 12, volume: 960.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
          WorkoutSetDetail(setNumber: 3, weight: 85.0, reps: 10, volume: 850.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
        ],
        totalWeight: 3010.0,
        totalReps: 37,
        personalRecordWeight: 85.0,
        personalRecordReps: 15,
      ),
      WorkoutExerciseDetail(
        exerciseId: 'exercise-3',
        exerciseName: 'Pull-ups',
        muscleGroup: 'Back',
        sets: [
          WorkoutSetDetail(setNumber: 1, weight: 0.0, reps: 8, volume: 0.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
          WorkoutSetDetail(setNumber: 2, weight: 0.0, reps: 6, volume: 0.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
          WorkoutSetDetail(setNumber: 3, weight: 0.0, reps: 5, volume: 0.0, timestamp: DateTime.now().subtract(const Duration(days: 1))),
        ],
        totalWeight: 0.0,
        totalReps: 19,
        personalRecordWeight: 0.0,
        personalRecordReps: 8,
      ),
      WorkoutExerciseDetail(
        exerciseId: 'exercise-4',
        exerciseName: 'Plank',
        muscleGroup: 'Core',
        sets: [
          WorkoutSetDetail(setNumber: 1, weight: 0.0, reps: 60, volume: 0.0, timestamp: DateTime.now().subtract(const Duration(days: 1))), // 60 seconds
        ],
        totalWeight: 0.0,
        totalReps: 60,
        personalRecordWeight: 0.0,
        personalRecordReps: 75,
      ),
    ],
  ),
  SimpleWorkout(
    id: 'workout-2',
    name: 'Evening Cardio',
    description: 'Running session',
    startTime: DateTime.now().subtract(const Duration(days: 3)),
    endTime: DateTime.now().subtract(const Duration(days: 3, hours: -0, minutes: -30)),
    status: 'completed',
    totalExercises: 1,
    totalSets: 1,
    totalVolume: 0.0,
    duration: 1800, // 30 minutes
    exercises: [
      WorkoutExerciseDetail(
        exerciseId: 'exercise-5',
        exerciseName: 'Running',
        muscleGroup: 'Cardio',
        sets: [
          WorkoutSetDetail(setNumber: 1, weight: 0.0, reps: 30, volume: 0.0, timestamp: DateTime.now().subtract(const Duration(days: 3))), // 30 minutes
        ],
        totalWeight: 0.0,
        totalReps: 30,
        personalRecordWeight: 0.0,
        personalRecordReps: 45,
      ),
    ],
  ),
  SimpleWorkout(
    id: 'workout-3',
    name: 'Leg Day',
    description: 'Lower body strength training',
    startTime: DateTime.now().subtract(const Duration(days: 5)),
    endTime: DateTime.now().subtract(const Duration(days: 5, hours: -1, minutes: -15)),
    status: 'completed',
    totalExercises: 5,
    totalSets: 15,
    totalVolume: 2400.0,
    duration: 4500, // 1 hour 15 minutes
    exercises: [
      WorkoutExerciseDetail(
        exerciseId: 'exercise-2',
        exerciseName: 'Squats',
        muscleGroup: 'Legs',
        sets: [
          WorkoutSetDetail(setNumber: 1, weight: 75.0, reps: 12, volume: 900.0, timestamp: DateTime.now().subtract(const Duration(days: 5))),
          WorkoutSetDetail(setNumber: 2, weight: 80.0, reps: 10, volume: 800.0, timestamp: DateTime.now().subtract(const Duration(days: 5))),
          WorkoutSetDetail(setNumber: 3, weight: 75.0, reps: 8, volume: 600.0, timestamp: DateTime.now().subtract(const Duration(days: 5))),
        ],
        totalWeight: 2300.0,
        totalReps: 30,
        personalRecordWeight: 85.0,
        personalRecordReps: 15,
      ),
      WorkoutExerciseDetail(
        exerciseId: 'exercise-6',
        exerciseName: 'Deadlifts',
        muscleGroup: 'Legs',
        sets: [
          WorkoutSetDetail(setNumber: 1, weight: 100.0, reps: 8, volume: 800.0, timestamp: DateTime.now().subtract(const Duration(days: 5))),
          WorkoutSetDetail(setNumber: 2, weight: 100.0, reps: 6, volume: 600.0, timestamp: DateTime.now().subtract(const Duration(days: 5))),
          WorkoutSetDetail(setNumber: 3, weight: 105.0, reps: 5, volume: 525.0, timestamp: DateTime.now().subtract(const Duration(days: 5))),
        ],
        totalWeight: 1925.0,
        totalReps: 19,
        personalRecordWeight: 105.0,
        personalRecordReps: 8,
      ),
      WorkoutExerciseDetail(
        exerciseId: 'exercise-7',
        exerciseName: 'Lunges',
        muscleGroup: 'Legs',
        sets: [
          WorkoutSetDetail(setNumber: 1, weight: 15.0, reps: 12, volume: 180.0, timestamp: DateTime.now().subtract(const Duration(days: 5))),
          WorkoutSetDetail(setNumber: 2, weight: 15.0, reps: 10, volume: 150.0, timestamp: DateTime.now().subtract(const Duration(days: 5))),
        ],
        totalWeight: 330.0,
        totalReps: 22,
        personalRecordWeight: 20.0,
        personalRecordReps: 15,
      ),
    ],
  ),
];

/// Parameters for workout history queries
class WorkoutHistoryParams {
  final int? limit;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? status;

  const WorkoutHistoryParams({
    this.limit,
    this.startDate,
    this.endDate,
    this.status,
  });
}

/// Provider for workout history
final workoutHistoryProvider = FutureProvider.family<List<SimpleWorkout>, WorkoutHistoryParams>(
  (ref, params) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Filter mock workouts based on parameters
    var workouts = _mockWorkouts.where((workout) {
      if (params.status != null && workout.status != params.status) {
        return false;
      }
      if (params.startDate != null && workout.startTime.isBefore(params.startDate!)) {
        return false;
      }
      if (params.endDate != null && workout.startTime.isAfter(params.endDate!)) {
        return false;
      }
      return true;
    }).toList();

    // Sort by start time (newest first)
    workouts.sort((a, b) => b.startTime.compareTo(a.startTime));

    // Apply limit
    if (params.limit != null && params.limit! > 0) {
      workouts = workouts.take(params.limit!).toList();
    }

    return workouts;
  },
);

/// Provider for current active workout
final activeWorkoutProvider = FutureProvider<SimpleWorkout?>(
  (ref) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Return null for now - no active workout
    return null;
  },
);

/// Provider for workout streak
final workoutStreakProvider = FutureProvider<WorkoutStreak>(
  (ref) async {
    await Future.delayed(const Duration(milliseconds: 300));

    // Calculate mock streak (simplified logic)
    final now = DateTime.now();
    final recentWorkouts = _mockWorkouts.where((w) =>
      w.status == 'completed' &&
      now.difference(w.startTime).inDays <= 7
    ).toList();

    return WorkoutStreak(
      currentStreak: recentWorkouts.isNotEmpty ? 3 : 0,
      longestStreak: 5,
      totalWorkouts: _mockWorkouts.where((w) => w.status == 'completed').length,
    );
  },
);

/// User information provider (mock for now)
final currentUserProvider = Provider<MockUser?>((ref) {
  return MockUser(
    uid: 'mock-user-123',
    displayName: 'Development User',
    email: 'dev@workout-tracker.com',
    photoURL: null,
  );
});

/// User preferences provider
final userPreferencesProvider = FutureProvider<UserPreferences>(
  (ref) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return UserPreferences(
      units: 'metric',
      darkMode: false,
      notificationsEnabled: true,
    );
  },
);

/// Auth notifier provider
final authNotifierProvider = Provider<MockAuthService>((ref) {
  return MockAuthService();
});

/// Simple mock user model
class MockUser {
  final String uid;
  final String? displayName;
  final String email;
  final String? photoURL;

  MockUser({
    required this.uid,
    this.displayName,
    required this.email,
    this.photoURL,
  });
}

/// Workout streak model
class WorkoutStreak {
  final int currentStreak;
  final int longestStreak;
  final int totalWorkouts;

  WorkoutStreak({
    required this.currentStreak,
    required this.longestStreak,
    required this.totalWorkouts,
  });
}

/// User preferences model
class UserPreferences {
  final String units;
  final bool darkMode;
  final bool notificationsEnabled;

  UserPreferences({
    required this.units,
    required this.darkMode,
    required this.notificationsEnabled,
  });
}

/// Mock auth service (simplified)
class MockAuthService {
  void signOut() {
    // Mock sign out - in real app would handle auth state
  }
}