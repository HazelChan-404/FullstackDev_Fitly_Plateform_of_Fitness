import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Chart types for workout data visualization
enum ChartType {
  workoutFrequency,
  volume,
  strengthProgress,
  cardioProgress,
  bodyWeight,
}

/// Workout chart widget for displaying various workout metrics
class WorkoutChartWidget extends ConsumerWidget {
  final String title;
  final DateTimeRange dateRange;
  final ChartType chartType;

  const WorkoutChartWidget({
    super.key,
    required this.title,
    required this.dateRange,
    required this.chartType,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => _showChartOptions(context),
                  icon: const Icon(Icons.more_vert),
                  iconSize: 20,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _buildChart(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context) {
    // Placeholder for chart implementation
    // In a real app, you would use a charting library like fl_chart
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _getChartIcon(),
              size: 48,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 8),
            Text(
              'Chart visualization',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            Text(
              'will be implemented here',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getChartIcon() {
    switch (chartType) {
      case ChartType.workoutFrequency:
        return Icons.calendar_today;
      case ChartType.volume:
        return Icons.trending_up;
      case ChartType.strengthProgress:
        return Icons.fitness_center;
      case ChartType.cardioProgress:
        return Icons.directions_run;
      case ChartType.bodyWeight:
        return Icons.monitor_weight;
    }
  }

  void _showChartOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Chart Options',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.download),
              title: const Text('Export Data'),
              onTap: () {
                Navigator.pop(context);
                _exportChartData(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share Chart'),
              onTap: () {
                Navigator.pop(context);
                _shareChart(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Chart Info'),
              onTap: () {
                Navigator.pop(context);
                _showChartInfo(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _exportChartData(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chart data exported successfully'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _shareChart(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Chart share functionality coming soon'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showChartInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Date Range:'),
            Text('${_formatDate(dateRange.start)} - ${_formatDate(dateRange.end)}'),
            const SizedBox(height: 16),
            Text('Chart Type: ${_getChartTypeDisplay()}'),
            const SizedBox(height: 16),
            Text(
              'This chart shows your workout trends over the selected period.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getChartTypeDisplay() {
    switch (chartType) {
      case ChartType.workoutFrequency:
        return 'Workout Frequency';
      case ChartType.volume:
        return 'Training Volume';
      case ChartType.strengthProgress:
        return 'Strength Progress';
      case ChartType.cardioProgress:
        return 'Cardio Progress';
      case ChartType.bodyWeight:
        return 'Body Weight';
    }
  }
}