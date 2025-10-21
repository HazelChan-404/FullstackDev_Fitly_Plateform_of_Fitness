import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/features/main/providers/workout_duration_graph_provider.dart';
import 'package:workout_tracker/features/main/providers/metrics_time_range_provider.dart';
import 'package:workout_tracker/features/main/models/metric_time_range.dart';

/// A bar chart showing workout duration for each workout session
///
/// X-axis: Two-row labels - date of month (top) and 3-letter month (bottom)
/// Y-axis: Duration in minutes with "minute" label
/// Only shows days with workouts (no gaps for days without workouts)
/// Includes data range selector for live updates
class WorkoutDurationGraph extends ConsumerWidget {
  const WorkoutDurationGraph({
    super.key,
    required this.dataPoints,
  });

  final List<WorkoutDurationPoint> dataPoints;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeRange = ref.watch(metricsTimeRangeProvider);
    
    if (dataPoints.isEmpty) {
      return _buildEmptyState(context);
    }

    return Container(
      height: 280,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header with title and time range selector
          Row(
            children: [
              Text(
                'Workout Duration',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              PopupMenuButton<MetricTimeRange>(
                tooltip: 'Select time range',
                onSelected: (MetricTimeRange selected) {
                  ref.read(metricsTimeRangeProvider.notifier).state = selected;
                },
                itemBuilder: (BuildContext context) {
                  return MetricTimeRange.values.map((MetricTimeRange range) {
                    return PopupMenuItem<MetricTimeRange>(
                      value: range,
                      child: Row(
                        children: [
                          if (timeRange == range)
                            Icon(Icons.check, size: 16, color: Theme.of(context).colorScheme.primary)
                          else
                            SizedBox(width: 16),
                          const SizedBox(width: 8),
                          Text(range.displayName),
                        ],
                      ),
                    );
                  }).toList();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        timeRange.displayName,
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_drop_down, size: 14),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Chart
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _getMaxY(),
                minY: 0,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) => Colors.black87,
                    tooltipPadding: const EdgeInsets.all(8),
                    tooltipMargin: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final point = dataPoints[groupIndex];
                      return BarTooltipItem(
                        '${point.workoutName}\n',
                        TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                        children: [
                          TextSpan(
                            text: '${point.durationMinutes} min\n',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                          TextSpan(
                            text: point.fullDateLabel,
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 10,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 60,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= dataPoints.length) {
                          return const SizedBox.shrink();
                        }
                        final point = dataPoints[index];
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 2),
                              child: Text(
                                point.dateLabel,
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            Text(
                              point.monthLabel,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                                fontSize: 9,
                                fontWeight: FontWeight.w400,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      interval: _getYInterval(),
                      getTitlesWidget: (value, meta) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Text(
                            '${value.toInt()}',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              fontSize: 11,
                            ),
                          ),
                        );
                      },
                    ),
                    axisNameWidget: Text(
                      'minute',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    axisNameSize: 20,
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: _getYInterval(),
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
                      strokeWidth: 1,
                    );
                  },
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                      width: 1,
                    ),
                    left: BorderSide(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                ),
                barGroups: _createBarGroups(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      height: 230,
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bar_chart,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              'No workout data to display',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  List<BarChartGroupData> _createBarGroups(BuildContext context) {
    return dataPoints.asMap().entries.map((entry) {
      final index = entry.key;
      final point = entry.value;

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: point.durationMinutes.toDouble(),
            color: Theme.of(context).colorScheme.primary,
            width: 16,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(4),
              topRight: Radius.circular(4),
            ),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: _getMaxY(),
              color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
            ),
          ),
        ],
      );
    }).toList();
  }

  double _getMaxY() {
    if (dataPoints.isEmpty) return 100;
    final maxDuration = dataPoints.map((p) => p.durationMinutes).reduce((a, b) => a > b ? a : b);
    // Round up to nearest 10
    return ((maxDuration / 10).ceil() * 10).toDouble() + 10;
  }

  double _getYInterval() {
    final maxY = _getMaxY();
    if (maxY <= 50) return 10;
    if (maxY <= 100) return 20;
    if (maxY <= 200) return 30;
    return 50;
  }
}
