import 'package:freezed_annotation/freezed_annotation.dart';
import 'metric_time_range.dart';

part 'performance_trends_data.freezed.dart';

/// Data model representing performance trends over time
/// Contains universal metrics that apply to all user types (strength, cardio, mixed)
@freezed
class PerformanceTrendsData with _$PerformanceTrendsData {
  const factory PerformanceTrendsData({
    /// Number of workouts per time period (week/month)
    required int activityFrequency,

    /// Consistency score based on workout regularity (0-100%)
    required double consistencyScore,

    /// Overall progress trend (up/down/stable)
    required ProgressTrend overallProgressTrend,

    /// Time range for the data (week/month)
    required MetricTimeRange timeRange,
  }) = _PerformanceTrendsData;
}

/// Enum representing progress trend direction
enum ProgressTrend {
  up,
  down,
  stable;
}
