import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/features/main/providers/workout_metrics_provider.dart';
import 'package:workout_tracker/features/main/providers/metrics_time_range_provider.dart';
import 'package:workout_tracker/providers/database_providers.dart';

/// Debug script to check metrics provider
///
/// Run with: flutter run debug_metrics_home.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();

  print('🔍 Debug: Checking Metrics Provider');
  print('═' * 50);

  // Check current user
  final userId = container.read(currentUserIdProvider);
  print('✅ Current User ID: $userId');

  // Check time range
  final timeRange = container.read(metricsTimeRangeProvider);
  print('✅ Time Range: $timeRange');

  // Try to read metrics
  print('\n📊 Fetching metrics...');
  try {
    final metricsAsync = container.read(workoutMetricsProvider);

    metricsAsync.when(
      loading: () {
        print('⏳ Loading metrics...');
      },
      error: (error, stack) {
        print('❌ Error loading metrics:');
        print('   Error: $error');
        print('   Stack trace:');
        print(stack);
      },
      data: (metrics) {
        print('✅ Metrics loaded successfully!');
        print('   Total Workouts: ${metrics.totalWorkouts}');
        print('   Total Volume: ${metrics.totalVolume}');
        print('   Total Duration: ${metrics.totalDuration}');
        print('   Calories: ${metrics.caloriesBurned}');
        print('   Current Streak: ${metrics.currentStreak}');
        print('   Longest Streak: ${metrics.longestStreak}');
        print('   PR Count: ${metrics.personalRecordsCount}');
        print('   Workout Frequency: ${metrics.workoutFrequency}');
        print('   Most Trained Muscle: ${metrics.mostTrainedMuscleGroup}');
        print('   Total Exercises: ${metrics.totalExercises}');
        print('   Last Workout: ${metrics.lastWorkoutDate}');
        print('   Has Data: ${metrics.hasData}');
      },
    );
  } catch (e, stack) {
    print('❌ Exception reading metrics:');
    print('   Exception: $e');
    print('   Stack trace:');
    print(stack);
  }

  print('═' * 50);

  container.dispose();
}
