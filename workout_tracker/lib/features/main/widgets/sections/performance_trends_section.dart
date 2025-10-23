import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/performance_trends_data.dart';
import '../../models/metric_time_range.dart';
import '../../providers/performance_trends_provider.dart';
import '../../providers/metrics_time_range_provider.dart';

/// Performance Trends Section - Shows universal metrics for all user types
///
/// Displays:
/// - Activity frequency (workouts per week/month)
/// - Consistency score (workout regularity 0-100%)
/// - Overall progress trend (up/down/stable)
/// - Time range selector (week/month)
class PerformanceTrendsSection extends ConsumerWidget {
  const PerformanceTrendsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeRange = ref.watch(metricsTimeRangeProvider);
    final trendsDataAsync = timeRange == MetricTimeRange.lastWeek
        ? ref.watch(performanceTrendsProvider)
        : ref.watch(monthlyPerformanceTrendsProvider);

    return trendsDataAsync.when(
      loading: () => _buildLoadingState(context),
      error: (_, __) => _buildErrorState(context),
      data: (trendsData) => _buildContent(context, ref, trendsData, timeRange),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(40.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.0),
      ),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'Error loading trends data',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    PerformanceTrendsData trendsData,
    MetricTimeRange timeRange,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 8.0),
      padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 20.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10.0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title
          Text(
            'Performance Trends',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12.0),

          // Time range selector below title
          _TimeRangeSelector(
            currentRange: timeRange,
            onRangeChanged: (newRange) {
              ref.read(metricsTimeRangeProvider.notifier).state = newRange;
            },
          ),
          const SizedBox(height: 16.0),

          // Compact Universal Metrics Cards
          _CompactMetricCard(
            icon: Icons.fitness_center,
            title: 'Activity Frequency',
            value: '${trendsData.activityFrequency}',
            subtitle: timeRange == MetricTimeRange.lastWeek ? 'this week' : 'this month',
            target: timeRange == MetricTimeRange.lastWeek ? '3-5' : '12-20',
            color: Colors.blue,
            timeRange: timeRange,
          ),
          const SizedBox(height: 8.0),

          _CompactMetricCard(
            icon: Icons.calendar_today,
            title: 'Consistency Score',
            value: '${trendsData.consistencyScore.toInt()}%',
            subtitle: timeRange == MetricTimeRange.lastWeek ? 'this week' : 'last 4 weeks',
            progressValue: trendsData.consistencyScore / 100,
            color: Colors.green,
            message: _getConsistencyMessage(trendsData.consistencyScore),
            timeRange: timeRange,
          ),
          const SizedBox(height: 8.0),

          _CompactMetricCard(
            icon: _getTrendIcon(trendsData.overallProgressTrend),
            title: 'Overall Progress',
            value: _getTrendLabel(trendsData.overallProgressTrend),
            subtitle: 'Last 8 weeks',
            color: _getTrendColor(trendsData.overallProgressTrend),
            showArrow: true,
            trendDirection: trendsData.overallProgressTrend,
          ),
        ],
      ),
    );
  }

  String _getConsistencyMessage(double score) {
    if (score >= 90) return 'Excellent consistency!';
    if (score >= 75) return 'Great consistency!';
    if (score >= 60) return 'Good consistency!';
    if (score >= 40) return 'Keep building your routine!';
    return 'Let\'s establish a routine!';
  }

  IconData _getTrendIcon(ProgressTrend trend) {
    switch (trend) {
      case ProgressTrend.up:
        return Icons.trending_up;
      case ProgressTrend.down:
        return Icons.trending_down;
      case ProgressTrend.stable:
        return Icons.trending_flat;
    }
  }

  String _getTrendLabel(ProgressTrend trend) {
    switch (trend) {
      case ProgressTrend.up:
        return 'Improving';
      case ProgressTrend.down:
        return 'Declining';
      case ProgressTrend.stable:
        return 'Maintaining';
    }
  }

  Color _getTrendColor(ProgressTrend trend) {
    switch (trend) {
      case ProgressTrend.up:
        return Colors.green;
      case ProgressTrend.down:
        return Colors.orange;
      case ProgressTrend.stable:
        return Colors.blue;
    }
  }
}

/// Time Range Selector Widget
class _TimeRangeSelector extends StatelessWidget {
  final MetricTimeRange currentRange;
  final ValueChanged<MetricTimeRange> onRangeChanged;

  const _TimeRangeSelector({
    required this.currentRange,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RangeButton(
            label: 'Week',
            isSelected: currentRange == MetricTimeRange.lastWeek,
            onTap: () => onRangeChanged(MetricTimeRange.lastWeek),
          ),
          _RangeButton(
            label: 'Month',
            isSelected: currentRange == MetricTimeRange.lastMonth,
            onTap: () => onRangeChanged(MetricTimeRange.lastMonth),
          ),
        ],
      ),
    );
  }
}

/// Individual Range Button
class _RangeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _RangeButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isSelected
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurface,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
        ),
      ),
    );
  }
}

/// Metric Card Widget
class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final String? target;
  final String? message;
  final double? progressValue;
  final bool showArrow;
  final ProgressTrend? trendDirection;

  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    this.target,
    this.message,
    this.progressValue,
    this.showArrow = false,
    this.trendDirection,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon and Title Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 20.0,
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),

          // Value and Target
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
              ),
              if (target != null) ...[
                const SizedBox(width: 8.0),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Text(
                    'Target: $target',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color.withValues(alpha: 0.7),
                        ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4.0),

          // Subtitle
          Text(
            subtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
          ),

          // Progress Bar (if provided)
          if (progressValue != null) ...[
            const SizedBox(height: 12.0),
            ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: LinearProgressIndicator(
                value: progressValue,
                backgroundColor: color.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 8.0,
              ),
            ),
          ],

          // Message (if provided)
          if (message != null) ...[
            const SizedBox(height: 8.0),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],

          // Arrow indicator (if trend is shown)
          if (showArrow && trendDirection != null) ...[
            const SizedBox(height: 8.0),
            Row(
              children: [
                Icon(
                  _getArrowIcon(trendDirection!),
                  color: color,
                  size: 20.0,
                ),
                const SizedBox(width: 4.0),
                Text(
                  _getTrendPercentage(trendDirection!),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  IconData _getArrowIcon(ProgressTrend trend) {
    switch (trend) {
      case ProgressTrend.up:
        return Icons.arrow_upward;
      case ProgressTrend.down:
        return Icons.arrow_downward;
      case ProgressTrend.stable:
        return Icons.arrow_forward;
    }
  }

  String _getTrendPercentage(ProgressTrend trend) {
    switch (trend) {
      case ProgressTrend.up:
        return '+15% improvement';
      case ProgressTrend.down:
        return '-8% decline';
      case ProgressTrend.stable:
        return 'Consistent performance';
    }
  }
}

/// Compact Metric Card Widget - more compact version of _MetricCard
class _CompactMetricCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final String? target;
  final String? message;
  final double? progressValue;
  final bool showArrow;
  final ProgressTrend? trendDirection;
  final MetricTimeRange? timeRange;

  const _CompactMetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    this.target,
    this.message,
    this.progressValue,
    this.showArrow = false,
    this.trendDirection,
    this.timeRange,
  });

  @override
  Widget build(BuildContext context) {
    final isActivityFrequency = title == 'Activity Frequency';
    final isConsistencyScore = title == 'Consistency Score';
    
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          // Icon - made bigger
          Container(
            padding: const EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Icon(
              icon,
              color: color,
              size: 24.0,
            ),
          ),
          const SizedBox(width: 12.0),
          
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title and Value on same line
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                    ),
                    Row(
                      children: [
                        Text(
                          value,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                        ),
                        if (showArrow && trendDirection != null) ...[
                          const SizedBox(width: 8.0),
                          Icon(
                            _getArrowIcon(trendDirection!),
                            color: color,
                            size: 16.0,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                
                // Target on next line for Activity Frequency
                if (isActivityFrequency && target != null) ...[
                  const SizedBox(height: 2.0),
                  Text(
                    'Target: $target',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color.withValues(alpha: 0.7),
                        ),
                  ),
                ],
                
                const SizedBox(height: 4.0),
                
                // Progress Bar and Message for Consistency Score
                if (isConsistencyScore && progressValue != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2.0),
                          child: LinearProgressIndicator(
                            value: progressValue,
                            backgroundColor: color.withValues(alpha: 0.2),
                            valueColor: AlwaysStoppedAnimation<Color>(color),
                            minHeight: 4.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                      Text(
                        value,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                      ),
                    ],
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 4.0),
                    Text(
                      message!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ] else if (!isActivityFrequency) ...[
                  // Subtitle in normal position for other cards (not Activity Frequency)
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                        ),
                  ),
                ],
                
                // Progress Bar and Message for non-Consistency Score cards
                if (!isConsistencyScore) ...[
                  // Progress Bar (if provided)
                  if (progressValue != null) ...[
                    const SizedBox(height: 6.0),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2.0),
                      child: LinearProgressIndicator(
                        value: progressValue,
                        backgroundColor: color.withValues(alpha: 0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 4.0,
                      ),
                    ),
                  ],
                  
                  // Message (if provided)
                  if (message != null) ...[
                    const SizedBox(height: 4.0),
                    Text(
                      message!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getArrowIcon(ProgressTrend trend) {
    switch (trend) {
      case ProgressTrend.up:
        return Icons.arrow_upward;
      case ProgressTrend.down:
        return Icons.arrow_downward;
      case ProgressTrend.stable:
        return Icons.arrow_forward;
    }
  }
}
