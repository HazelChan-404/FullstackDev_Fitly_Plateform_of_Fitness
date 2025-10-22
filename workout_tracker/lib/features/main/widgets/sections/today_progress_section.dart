import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../shared/metric_tile.dart';
import '../shared/interactive_card.dart';
import '../shared/loading_skeleton.dart';
import '../../models/today_progress_data.dart';
import '../../providers/today_progress_provider.dart';

/// Widget that displays today's workout progress in a 2x2 grid layout
/// Shows sessions, duration, calories, and exercises completed today
class TodayProgressSection extends StatelessWidget {
  const TodayProgressSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            "Today's Progress",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8.0),
        Consumer(
          builder: (context, ref, child) {
            final todayProgressAsync = ref.watch(todayProgressProvider);

            return todayProgressAsync.when(
              loading: () => _buildLoadingState(context),
              error: (error, stack) => _buildErrorState(context),
              data: (todayProgress) => _buildProgressGrid(context, todayProgress),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return const TodayProgressSkeleton();
  }

  Widget _buildErrorState(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 40.0),
      alignment: Alignment.center,
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 12),
          Text(
            'Error loading progress',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressGrid(BuildContext context, TodayProgressData data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  icon: Icons.fitness_center,
                  label: "Sessions",
                  value: data.sessionCount.toString(),
                  color: _getMetricColor('sessions'),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: MetricTile(
                  icon: Icons.schedule,
                  label: "Duration",
                  value: _formatDuration(data.totalDuration),
                  color: _getMetricColor('duration'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12.0),
          Row(
            children: [
              Expanded(
                child: MetricTile(
                  icon: Icons.local_fire_department,
                  label: "Calories",
                  value: data.totalCalories.toString(),
                  color: _getMetricColor('calories'),
                ),
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: MetricTile(
                  icon: Icons.sports,
                  label: "Exercises",
                  value: data.exerciseCount.toString(),
                  color: _getMetricColor('exercises'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inSeconds == 0) return "0m";
    
    final hours = duration.inHours;
    final minutes = duration.inMinutes;
    
    if (hours > 0) {
      final displayMinutes = minutes - (hours * 60);
      return "${hours}h ${displayMinutes}m";
    } else {
      return "${minutes}m";
    }
  }

  Color _getMetricColor(String metricType) {
    switch (metricType.toLowerCase()) {
      case 'sessions':
        return Colors.blue;
      case 'duration':
        return Colors.orange;
      case 'calories':
        return Colors.red;
      case 'exercises':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
