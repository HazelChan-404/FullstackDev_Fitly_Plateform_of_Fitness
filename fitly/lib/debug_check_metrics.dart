/// Quick diagnostic checks for metrics display
///
/// Add these debug print statements to your WorkoutMetricsCard widget
/// to diagnose why metrics aren't showing.
///
/// USAGE:
/// 1. Add these prints to WorkoutMetricsCard.build() method
/// 2. Run app and navigate to Home tab
/// 3. Check console output to identify the issue

import 'package:flutter/foundation.dart';

// Add to WorkoutMetricsCard.build() method after line 18:

void debugMetricsProvider(dynamic metricsAsync, String? userId, dynamic timeRange) {
  if (kDebugMode) {
    print('🔍 [METRICS DEBUG]');
    print('   User ID: ${userId ?? "NULL - USER NOT AUTHENTICATED!"}');
    print('   Time Range: $timeRange');
    print('   Provider State: ${metricsAsync.runtimeType}');

    metricsAsync.when(
      loading: () {
        print('   ⏳ STATUS: Loading...');
      },
      error: (error, stack) {
        print('   ❌ STATUS: Error!');
        print('   Error: $error');
        print('   Stack: ${stack.toString().split('\n').take(5).join('\n')}');
      },
      data: (metrics) {
        print('   ✅ STATUS: Data loaded');
        print('   Total Workouts: ${metrics.totalWorkouts}');
        print('   Has Data: ${metrics.hasData}');
        if (!metrics.hasData) {
          print('   ⚠️  WARNING: No workout data - showing empty state');
        }
        print('   Volume: ${metrics.totalVolume}kg');
        print('   Duration: ${metrics.totalDuration.inMinutes}min');
        print('   Calories: ${metrics.caloriesBurned}kcal');
      },
    );
  }
}

// Example integration in WorkoutMetricsCard:
/*
@override
Widget build(BuildContext context, WidgetRef ref) {
  final metricsAsync = ref.watch(workoutMetricsProvider);
  final timeRange = ref.watch(metricsTimeRangeProvider);
  final userId = ref.watch(currentUserIdProvider);

  // ADD THIS LINE:
  debugMetricsProvider(metricsAsync, userId, timeRange);

  return Card(
    // ... rest of widget
  );
}
*/
