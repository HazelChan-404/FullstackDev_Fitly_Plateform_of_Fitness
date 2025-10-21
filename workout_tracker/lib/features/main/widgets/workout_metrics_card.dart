import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/features/main/models/metric_time_range.dart';
import 'package:workout_tracker/features/main/providers/workout_metrics_provider.dart';
import 'package:workout_tracker/features/main/providers/metrics_time_range_provider.dart';
import 'package:workout_tracker/features/main/widgets/workout_metrics_grid.dart';

/// A card widget displaying workout metrics with time range selector
/// 
/// Shows loading, error, empty, and data states appropriately.
/// Includes a time range selector (Week/Month) that triggers provider rebuilds.
class WorkoutMetricsCard extends ConsumerWidget {
  const WorkoutMetricsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(workoutMetricsProvider);
    final timeRange = ref.watch(metricsTimeRangeProvider);

    // DEBUG: Print metrics state to console
    metricsAsync.when(
      loading: () => print('🔍 [METRICS] Loading...'),
      error: (error, stack) {
        print('❌ [METRICS] Error: $error');
        print('Stack: ${stack.toString().split('\n').take(3).join('\n')}');
      },
      data: (metrics) {
        print('✅ [METRICS] Data loaded - Workouts: ${metrics.totalWorkouts}, HasData: ${metrics.hasData}');
        if (!metrics.hasData) {
          print('⚠️  [METRICS] Empty state will be shown - no workouts found');
        }
      },
    );

    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: Colors.grey.shade300),
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title and time range selector
            Row(
              children: [
                const Text(
                  'Workout History',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                SegmentedButton<MetricTimeRange>(
                  segments: const [
                    ButtonSegment<MetricTimeRange>(
                      value: MetricTimeRange.week,
                      label: Text('This Week'),
                    ),
                    ButtonSegment<MetricTimeRange>(
                      value: MetricTimeRange.month,
                      label: Text('This Month'),
                    ),
                  ],
                  selected: {timeRange},
                  onSelectionChanged: (Set<MetricTimeRange> selection) {
                    ref.read(metricsTimeRangeProvider.notifier).state = selection.first;
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Content based on provider state
            metricsAsync.when(
              loading: () => const SizedBox(
                height: 300,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stackTrace) => SizedBox(
                height: 300,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Unable to load metrics',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.invalidate(workoutMetricsProvider);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (metrics) {
                if (!metrics.hasData) {
                  return _buildEmptyState(context, timeRange);
                }
                
                return WorkoutMetricsGrid(metrics: metrics);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the empty state widget when user has no workouts
  Widget _buildEmptyState(BuildContext context, MetricTimeRange timeRange) {
    return SizedBox(
      height: 300,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              timeRange == MetricTimeRange.week 
                  ? 'No workouts this week'
                  : 'No workouts this month',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start your first workout to see your metrics here',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Navigate to workout start screen
                // TODO: Implement navigation based on app structure
                Navigator.of(context).pushNamed('/workout');
              },
              child: const Text('Start Workout'),
            ),
          ],
        ),
      ),
    );
  }
}
