import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/models/workout.dart';
import '../models/performance_trends_data.dart';
import '../models/metric_time_range.dart';

/// Provider for performance trends data (weekly view)
/// Provides universal metrics that apply to all user types (strength, cardio, mixed)
final performanceTrendsProvider = FutureProvider<PerformanceTrendsData>((ref) async {
  final database = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);

  if (userId == null) {
    return const PerformanceTrendsData(
      activityFrequency: 0,
      consistencyScore: 0,
      overallProgressTrend: ProgressTrend.stable,
      timeRange: MetricTimeRange.lastWeek,
    );
  }

  // Get workouts for the last 7 days
  final now = DateTime.now();
  final weekAgo = now.subtract(const Duration(days: 7));
  final twoWeeksAgo = now.subtract(const Duration(days: 14));

  final allWorkouts = await database.workoutDao.getUserWorkouts(userId);
  final completedWorkouts = allWorkouts
      .where((w) => w.status == WorkoutStatus.completed.name)
      .toList();

  final thisWeekWorkouts = completedWorkouts
      .where((w) => w.startTime.isAfter(weekAgo))
      .toList();

  final lastWeekWorkouts = completedWorkouts
      .where((w) => w.startTime.isAfter(twoWeeksAgo) && w.startTime.isBefore(weekAgo))
      .toList();

  return PerformanceTrendsData(
    activityFrequency: thisWeekWorkouts.length,
    consistencyScore: _calculateConsistencyScore(thisWeekWorkouts, 7),
    overallProgressTrend: _calculateProgressTrend(thisWeekWorkouts, lastWeekWorkouts),
    timeRange: MetricTimeRange.lastWeek,
  );
});

/// Provider for monthly performance trends
final monthlyPerformanceTrendsProvider = FutureProvider<PerformanceTrendsData>((ref) async {
  final database = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);

  if (userId == null) {
    return const PerformanceTrendsData(
      activityFrequency: 0,
      consistencyScore: 0,
      overallProgressTrend: ProgressTrend.stable,
      timeRange: MetricTimeRange.lastMonth,
    );
  }

  // Get workouts for the last 30 days
  final now = DateTime.now();
  final monthAgo = now.subtract(const Duration(days: 30));
  final twoMonthsAgo = now.subtract(const Duration(days: 60));

  final allWorkouts = await database.workoutDao.getUserWorkouts(userId);
  final completedWorkouts = allWorkouts
      .where((w) => w.status == WorkoutStatus.completed.name)
      .toList();

  final thisMonthWorkouts = completedWorkouts
      .where((w) => w.startTime.isAfter(monthAgo))
      .toList();

  final lastMonthWorkouts = completedWorkouts
      .where((w) => w.startTime.isAfter(twoMonthsAgo) && w.startTime.isBefore(monthAgo))
      .toList();

  return PerformanceTrendsData(
    activityFrequency: thisMonthWorkouts.length,
    consistencyScore: _calculateConsistencyScore(thisMonthWorkouts, 30),
    overallProgressTrend: _calculateProgressTrend(thisMonthWorkouts, lastMonthWorkouts),
    timeRange: MetricTimeRange.lastMonth,
  );
});

/// Calculate consistency score based on workout distribution
/// Returns a percentage (0-100) indicating how evenly workouts are distributed
double _calculateConsistencyScore(List<WorkoutsTableData> workouts, int days) {
  if (workouts.isEmpty) return 0;

  // Count unique days with workouts
  final uniqueDays = <DateTime>{};
  for (final workout in workouts) {
    final workoutDate = DateTime(
      workout.startTime.year,
      workout.startTime.month,
      workout.startTime.day,
    );
    uniqueDays.add(workoutDate);
  }

  // Base score: percentage of days with at least one workout
  final baseScore = (uniqueDays.length / days) * 100;

  // Bonus for good distribution (penalize if all workouts clustered together)
  // Calculate average gap between workout days
  if (uniqueDays.length > 1) {
    final sortedDays = uniqueDays.toList()..sort();
    var totalGap = 0;
    for (var i = 1; i < sortedDays.length; i++) {
      totalGap += sortedDays[i].difference(sortedDays[i - 1]).inDays;
    }
    final avgGap = totalGap / (sortedDays.length - 1);

    // Ideal gap is about 2-3 days between workouts
    // Penalize if workouts are too clustered (gap < 1) or too spread out (gap > 5)
    final distributionBonus = (avgGap >= 1 && avgGap <= 4) ? 10.0 : 0.0;

    return (baseScore + distributionBonus).clamp(0, 100);
  }

  return baseScore.clamp(0, 100);
}

/// Calculate progress trend by comparing current vs previous period
ProgressTrend _calculateProgressTrend(
  List<WorkoutsTableData> currentWorkouts,
  List<WorkoutsTableData> previousWorkouts,
) {
  // Compare frequency
  final currentCount = currentWorkouts.length;
  final previousCount = previousWorkouts.length;

  // Compare total volume
  final currentVolume = currentWorkouts.fold<double>(
    0,
    (sum, w) => sum + w.totalVolume,
  );
  final previousVolume = previousWorkouts.fold<double>(
    0,
    (sum, w) => sum + w.totalVolume,
  );

  // Compare total duration
  final currentDuration = currentWorkouts.fold<int>(
    0,
    (sum, w) => sum + (w.duration ?? 0),
  );
  final previousDuration = previousWorkouts.fold<int>(
    0,
    (sum, w) => sum + (w.duration ?? 0),
  );

  // Calculate improvement metrics
  var improvementCount = 0;
  var declineCount = 0;

  // Frequency trend
  if (currentCount > previousCount) {
    improvementCount++;
  } else if (currentCount < previousCount) {
    declineCount++;
  }

  // Volume trend (only if both periods have volume data)
  if (previousVolume > 0) {
    if (currentVolume > previousVolume * 1.05) {
      // 5% threshold
      improvementCount++;
    } else if (currentVolume < previousVolume * 0.95) {
      declineCount++;
    }
  }

  // Duration trend (only if both periods have duration data)
  if (previousDuration > 0) {
    if (currentDuration > previousDuration * 1.05) {
      improvementCount++;
    } else if (currentDuration < previousDuration * 0.95) {
      declineCount++;
    }
  }

  // Determine overall trend
  if (improvementCount > declineCount) {
    return ProgressTrend.up;
  } else if (declineCount > improvementCount) {
    return ProgressTrend.down;
  } else {
    return ProgressTrend.stable;
  }
}
