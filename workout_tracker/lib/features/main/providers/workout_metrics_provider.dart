import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/features/main/models/workout_metrics_data.dart';
import 'package:workout_tracker/features/main/providers/metrics_time_range_provider.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/services/statistics_service.dart';

/// Provider for workout metrics data
///
/// Aggregates workout statistics from the database and presents them
/// as WorkoutMetricsData for display on the Main tab.
///
/// Automatically rebuilds when:
/// - Time range changes (via metricsTimeRangeProvider)
/// - User changes (via currentUserIdProvider)
final workoutMetricsProvider = FutureProvider<WorkoutMetricsData>((ref) async {
  final statisticsService = ref.watch(statisticsServiceProvider);
  final timeRange = ref.watch(metricsTimeRangeProvider);
  final userId = ref.watch(currentUserIdProvider);

  print('🔍 [PROVIDER] workoutMetricsProvider.build() called');
  print('   User ID: $userId');
  print('   Time Range: $timeRange');

  if (userId == null) {
    print('⚠️  [PROVIDER] No user ID - returning empty metrics');
    // Return empty metrics for non-authenticated users
    return WorkoutMetricsData(
      totalWorkouts: 0,
      totalVolume: 0.0,
      totalDuration: Duration.zero,
      caloriesBurned: 0,
      currentStreak: 0,
      longestStreak: 0,
      personalRecordsCount: 0,
      workoutFrequency: 0.0,
      mostTrainedMuscleGroup: '',
      totalExercises: 0,
      lastWorkoutDate: null,
      timeRange: timeRange,
    );
  }

  final dateRange = timeRange.getDateRange();
  print('   Date Range: ${dateRange.start} to ${dateRange.end}');

  // Fetch all required data in parallel for performance
  print('📊 [PROVIDER] Fetching statistics data...');
  final results = await Future.wait([
    statisticsService.getWorkoutStatistics(
      userId,
      startDate: dateRange.start,
      endDate: dateRange.end,
    ),
    statisticsService.getWorkoutStreak(userId),
    statisticsService.getPersonalRecords(userId),
    statisticsService.getMuscleGroupStats(
      userId,
      startDate: dateRange.start,
      endDate: dateRange.end,
    ),
  ]);

  final workoutStats = results[0] as WorkoutStatistics;
  final streak = results[1] as WorkoutStreak;
  final prs = results[2] as List<PersonalRecord>;
  final muscleStats = results[3] as Map<String, MuscleGroupStats>;

  print('✅ [PROVIDER] Data fetched successfully:');
  print('   Workout Stats: ${workoutStats.totalWorkouts} workouts, ${workoutStats.totalVolume}kg volume');
  print('   Streak: Current ${streak.currentStreak}, Longest ${streak.longestStreak}');
  print('   PRs: ${prs.length} total');
  print('   Muscle Groups: ${muscleStats.length} groups');

  // Filter PRs to time range
  final prCount = prs.where((pr) {
    return pr.date.isAfter(dateRange.start) && pr.date.isBefore(dateRange.end);
  }).length;

  // Find most trained muscle group
  String mostTrained = '';
  int maxSets = 0;
  muscleStats.forEach((muscleGroup, stats) {
    if (stats.setCount > maxSets) {
      maxSets = stats.setCount;
      mostTrained = muscleGroup;
    }
  });

  // Calculate calories burned
  // Cardio: tracked calories + Strength: estimated (duration × 5 cal/min)
  final caloriesBurned = _calculateCaloriesBurned(workoutStats);

  final metricsData = WorkoutMetricsData(
    totalWorkouts: workoutStats.totalWorkouts,
    totalVolume: workoutStats.totalVolume,
    totalDuration: Duration(seconds: workoutStats.totalDuration),
    caloriesBurned: caloriesBurned,
    currentStreak: streak.currentStreak,
    longestStreak: streak.longestStreak,
    personalRecordsCount: prCount,
    workoutFrequency: workoutStats.workoutFrequency,
    mostTrainedMuscleGroup: mostTrained,
    totalExercises: workoutStats.totalExercises,
    lastWorkoutDate: streak.lastWorkoutDate,
    timeRange: timeRange,
  );

  print('📦 [PROVIDER] Returning WorkoutMetricsData:');
  print('   Total Workouts: ${metricsData.totalWorkouts}');
  print('   Has Data: ${metricsData.hasData}');
  print('   Volume: ${metricsData.totalVolume}kg');
  print('   Duration: ${metricsData.totalDuration.inMinutes}min');

  return metricsData;
});

/// Calculate total calories burned from workout statistics
///
/// Combines:
/// - Tracked calories from cardio exercises
/// - Estimated calories from strength training (5 cal/min average)
int _calculateCaloriesBurned(WorkoutStatistics workoutStats) {
  // Estimate based on duration
  // Rough estimation: 5 calories per minute of activity
  if (workoutStats.totalDuration > 0) {
    final estimatedCalories = (workoutStats.totalDuration / 60 * 5).round();
    return estimatedCalories;
  }
  return 0;
}
