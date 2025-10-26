import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Statistics data model
class WorkoutStats {
  final int totalWorkouts;
  final double totalDuration;
  final int totalVolume;
  final int personalRecords;
  final int currentStreak;
  final int longestStreak;
  final Map<String, int> workoutsByMonth;
  final Map<String, int> volumeByMuscleGroup;
  final List<double> weeklyProgress;

  WorkoutStats({
    required this.totalWorkouts,
    required this.totalDuration,
    required this.totalVolume,
    required this.personalRecords,
    required this.currentStreak,
    required this.longestStreak,
    required this.workoutsByMonth,
    required this.volumeByMuscleGroup,
    required this.weeklyProgress,
  });
}

/// Achievement model
class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final int progress;
  final int maxProgress;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.isUnlocked,
    this.unlockedAt,
    required this.progress,
    required this.maxProgress,
  });
}

/// Personal record model
class PersonalRecord {
  final String id;
  final String exerciseName;
  final double value;
  final String unit;
  final DateTime achievedAt;
  final String type; // weight, reps, duration

  PersonalRecord({
    required this.id,
    required this.exerciseName,
    required this.value,
    required this.unit,
    required this.achievedAt,
    required this.type,
  });
}

/// Provider for workout statistics
final workoutStatsProvider = FutureProvider<WorkoutStats>(
  (ref) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Generate mock statistics data
    final now = DateTime.now();
    final workoutsByMonth = <String, int>{};
    final volumeByMuscleGroup = <String, int>{};
    final weeklyProgress = <double>[];

    // Generate monthly data for the past 6 months
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final monthKey = DateFormat('MMM yyyy').format(month);
      workoutsByMonth[monthKey] = (i * 2) + 3; // Mock increasing workout count
    }

    // Generate muscle group volume data
    volumeByMuscleGroup.addAll({
      'Chest': 8500,
      'Back': 9200,
      'Legs': 12000,
      'Shoulders': 6800,
      'Arms': 5400,
      'Core': 3200,
    });

    // Generate weekly progress for past 12 weeks
    for (int i = 0; i < 12; i++) {
      weeklyProgress.add(50.0 + (i * 8.3) + (10 * (i % 3))); // Mock progressive data
    }

    return WorkoutStats(
      totalWorkouts: 47,
      totalDuration: 3520.0, // minutes
      totalVolume: 45100, // kg
      personalRecords: 12,
      currentStreak: 3,
      longestStreak: 8,
      workoutsByMonth: workoutsByMonth,
      volumeByMuscleGroup: volumeByMuscleGroup,
      weeklyProgress: weeklyProgress,
    );
  },
);

/// Provider for achievements
final achievementsProvider = FutureProvider<List<Achievement>>(
  (ref) async {
    await Future.delayed(const Duration(milliseconds: 500));

    return [
      Achievement(
        id: 'first_workout',
        title: 'First Workout',
        description: 'Complete your first workout',
        icon: '🏋️',
        isUnlocked: true,
        unlockedAt: DateTime.now().subtract(const Duration(days: 30)),
        progress: 1,
        maxProgress: 1,
      ),
      Achievement(
        id: 'week_streak',
        title: 'Week Warrior',
        description: 'Work out 7 days in a row',
        icon: '🔥',
        isUnlocked: true,
        unlockedAt: DateTime.now().subtract(const Duration(days: 15)),
        progress: 7,
        maxProgress: 7,
      ),
      Achievement(
        id: 'month_streak',
        title: 'Monthly Master',
        description: 'Work out 30 days in a month',
        icon: '📅',
        isUnlocked: false,
        progress: 18,
        maxProgress: 30,
      ),
      Achievement(
        id: 'heavy_lifter',
        title: 'Heavy Lifter',
        description: 'Lift a total of 10,000 kg',
        icon: '💪',
        isUnlocked: true,
        unlockedAt: DateTime.now().subtract(const Duration(days: 7)),
        progress: 10000,
        maxProgress: 10000,
      ),
      Achievement(
        id: 'variety_packed',
        title: 'Variety Seeker',
        description: 'Try 20 different exercises',
        icon: '🎯',
        isUnlocked: false,
        progress: 14,
        maxProgress: 20,
      ),
      Achievement(
        id: 'early_bird',
        title: 'Early Bird',
        description: 'Complete 10 morning workouts',
        icon: '🌅',
        isUnlocked: true,
        unlockedAt: DateTime.now().subtract(const Duration(days: 3)),
        progress: 10,
        maxProgress: 10,
      ),
    ];
  },
);

/// Provider for personal records
final personalRecordsProvider = FutureProvider<List<PersonalRecord>>(
  (ref) async {
    await Future.delayed(const Duration(milliseconds: 400));

    return [
      PersonalRecord(
        id: 'pr1',
        exerciseName: 'Bench Press',
        value: 80.0,
        unit: 'kg',
        achievedAt: DateTime.now().subtract(const Duration(days: 2)),
        type: 'weight',
      ),
      PersonalRecord(
        id: 'pr2',
        exerciseName: 'Squat',
        value: 100.0,
        unit: 'kg',
        achievedAt: DateTime.now().subtract(const Duration(days: 5)),
        type: 'weight',
      ),
      PersonalRecord(
        id: 'pr3',
        exerciseName: 'Pull-ups',
        value: 12.0,
        unit: 'reps',
        achievedAt: DateTime.now().subtract(const Duration(days: 7)),
        type: 'reps',
      ),
      PersonalRecord(
        id: 'pr4',
        exerciseName: '5K Run',
        value: 24.5,
        unit: 'min',
        achievedAt: DateTime.now().subtract(const Duration(days: 10)),
        type: 'duration',
      ),
      PersonalRecord(
        id: 'pr5',
        exerciseName: 'Deadlift',
        value: 120.0,
        unit: 'kg',
        achievedAt: DateTime.now().subtract(const Duration(days: 12)),
        type: 'weight',
      ),
    ];
  },
);

/// Provider for recent workout activity
final recentActivityProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final now = DateTime.now();
    return [
      {
        'id': '1',
        'type': 'workout_completed',
        'title': 'Morning Strength Training',
        'description': 'Upper body focus - 45 minutes',
        'timestamp': now.subtract(const Duration(hours: 2)),
        'icon': Icons.fitness_center,
        'color': Colors.green,
      },
      {
        'id': '2',
        'type': 'personal_record',
        'title': 'New PR on Bench Press',
        'description': '80 kg - Previous: 75 kg',
        'timestamp': now.subtract(const Duration(days: 2)),
        'icon': Icons.emoji_events,
        'color': Colors.amber,
      },
      {
        'id': '3',
        'type': 'achievement_unlocked',
        'title': 'Heavy Lifter Achievement',
        'description': 'Lifted 10,000 kg total',
        'timestamp': now.subtract(const Duration(days: 7)),
        'icon': Icons.military_tech,
        'color': Colors.purple,
      },
      {
        'id': '4',
        'type': 'workout_completed',
        'title': 'Evening Cardio',
        'description': '5K run - 24:30 minutes',
        'timestamp': now.subtract(const Duration(days: 3)),
        'icon': Icons.directions_run,
        'color': Colors.blue,
      },
    ];
  },
);