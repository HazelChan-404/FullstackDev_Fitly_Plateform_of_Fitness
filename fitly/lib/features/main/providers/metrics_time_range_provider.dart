import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/metric_time_range.dart';

/// State provider for currently selected time range for workout metrics
///
/// Changing this value will trigger WorkoutMetricsProvider to rebuild
/// with the new date range.
///
/// Default: Last Week (MetricTimeRange.lastWeek)
final metricsTimeRangeProvider = StateProvider<MetricTimeRange>((ref) {
  return MetricTimeRange.lastWeek;
});
