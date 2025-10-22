import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/performance_trends_data.dart';
import '../models/metric_time_range.dart';

/// Provider for performance trends data
/// Provides universal metrics that apply to all user types (strength, cardio, mixed)
///
/// Metrics included:
/// - Activity frequency: workouts per week/month
/// - Consistency score: regularity of workouts (0-100%)
/// - Overall progress trend: up/down/stable indicator
/// - Time range: week or month view
final performanceTrendsProvider = Provider<PerformanceTrendsData>((ref) {
  // TODO: Replace with actual data from database
  // This should calculate metrics from workout history

  return const PerformanceTrendsData(
    activityFrequency: 4, // workouts this week
    consistencyScore: 85.0, // 85% consistency
    overallProgressTrend: ProgressTrend.up,
    timeRange: MetricTimeRange.lastWeek,
  );
});

/// Provider for month view performance trends
final monthlyPerformanceTrendsProvider = Provider<PerformanceTrendsData>((ref) {
  return const PerformanceTrendsData(
    activityFrequency: 16, // workouts this month
    consistencyScore: 82.0,
    overallProgressTrend: ProgressTrend.up,
    timeRange: MetricTimeRange.lastMonth,
  );
});

/// TODO: Implement calculation functions for real data
///
/// Functions needed:
/// 1. _calculateActivityFrequency(timeRange):
///    - Count workouts in the selected time period
///    - For week: count workouts in last 7 days
///    - For month: count workouts in last 30 days
///
/// 2. _calculateConsistencyScore(timeRange):
///    - Calculate workout regularity as percentage
///    - Formula: (days with workouts / total days) * 100
///    - Consider workout distribution (penalize clustering)
///
/// 3. _calculateProgressTrend(timeRange):
///    - Compare current period vs previous period
///    - Metrics: volume, duration, frequency
///    - Return: up (improving), down (declining), stable (maintaining)
