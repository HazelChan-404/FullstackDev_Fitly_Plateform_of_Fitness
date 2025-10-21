import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/metric_time_range.dart';

/// State provider for currently selected time range for workout metrics
///
/// Changing this value will trigger WorkoutMetricsProvider to rebuild
/// with the new date range.
///
/// Default: This Week (MetricTimeRange.week)
final metricsTimeRangeProvider = StateProvider<MetricTimeRange>((ref) {
  return MetricTimeRange.week;
});
