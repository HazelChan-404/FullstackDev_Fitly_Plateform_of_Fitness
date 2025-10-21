import 'package:flutter/material.dart';
import 'package:workout_tracker/features/main/models/workout_metrics_data.dart';
import 'package:workout_tracker/features/main/models/metric_display_config.dart';
import 'package:workout_tracker/features/main/widgets/workout_metric_tile.dart';

/// A grid widget displaying 6 workout metrics in a 2×3 layout
/// 
/// Uses WorkoutMetricTile widgets to display each metric with appropriate
/// icons, colors, and formatting based on MetricDisplayConfig.
class WorkoutMetricsGrid extends StatelessWidget {
  const WorkoutMetricsGrid({
    super.key,
    required this.metrics,
  });

  /// The metrics data to display
  final WorkoutMetricsData metrics;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        // Workouts
        WorkoutMetricTile(
          icon: MetricConfigs.workouts.icon,
          value: MetricConfigs.workouts.formatter(metrics.totalWorkouts),
          label: MetricConfigs.workouts.label,
          color: MetricConfigs.workouts.color,
          unit: MetricConfigs.workouts.unit,
        ),
        
        // Total Volume
        WorkoutMetricTile(
          icon: MetricConfigs.volume.icon,
          value: MetricConfigs.volume.formatter(metrics.totalVolume),
          label: MetricConfigs.volume.label,
          color: MetricConfigs.volume.color,
          unit: MetricConfigs.volume.unit,
        ),
        
        // Active Time
        WorkoutMetricTile(
          icon: MetricConfigs.duration.icon,
          value: MetricConfigs.duration.formatter(metrics.totalDuration),
          label: MetricConfigs.duration.label,
          color: MetricConfigs.duration.color,
          unit: MetricConfigs.duration.unit,
        ),
        
        // Calories Burned
        WorkoutMetricTile(
          icon: MetricConfigs.calories.icon,
          value: MetricConfigs.calories.formatter(metrics.caloriesBurned),
          label: MetricConfigs.calories.label,
          color: MetricConfigs.calories.color,
          unit: MetricConfigs.calories.unit,
        ),
        
        // Current Streak
        WorkoutMetricTile(
          icon: MetricConfigs.streak.icon,
          value: MetricConfigs.streak.formatter(metrics.currentStreak),
          label: MetricConfigs.streak.label,
          color: MetricConfigs.streak.color,
          unit: MetricConfigs.streak.unit,
        ),
        
        // Personal Records
        WorkoutMetricTile(
          icon: MetricConfigs.personalRecords.icon,
          value: MetricConfigs.personalRecords.formatter(metrics.personalRecordsCount),
          label: MetricConfigs.personalRecords.label,
          color: MetricConfigs.personalRecords.color,
          unit: MetricConfigs.personalRecords.unit,
        ),
      ],
    );
  }
}
