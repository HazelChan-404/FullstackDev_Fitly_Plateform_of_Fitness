import 'package:flutter/material.dart';

/// Visual configuration for each metric tile
@immutable
class MetricDisplayConfig {
  final IconData icon;
  final Color color;
  final String label;
  final String Function(dynamic value) formatter;
  final String? unit; // Optional unit suffix (e.g., "kg", "kcal")

  const MetricDisplayConfig({
    required this.icon,
    required this.color,
    required this.label,
    required this.formatter,
    this.unit,
  });
}

/// Predefined configs for core metrics
class MetricConfigs {
  static const workouts = MetricDisplayConfig(
    icon: Icons.fitness_center,
    color: Color(0xFF2196F3), // Blue
    label: 'Workouts',
    formatter: _formatCount,
  );

  static const volume = MetricDisplayConfig(
    icon: Icons.flash_on,
    color: Color(0xFF9C27B0), // Purple
    label: 'Total Volume',
    formatter: _formatVolume,
  );

  static const duration = MetricDisplayConfig(
    icon: Icons.timer,
    color: Color(0xFFFF9800), // Orange
    label: 'Active Time',
    formatter: _formatDuration,
  );

  static const calories = MetricDisplayConfig(
    icon: Icons.local_fire_department,
    color: Color(0xFFF44336), // Red
    label: 'Calories Burned',
    formatter: _formatCalories,
    unit: 'kcal',
  );

  static const streak = MetricDisplayConfig(
    icon: Icons.trending_up,
    color: Color(0xFF4CAF50), // Green
    label: 'Current Streak',
    formatter: _formatDays,
    unit: 'days',
  );

  static const personalRecords = MetricDisplayConfig(
    icon: Icons.emoji_events,
    color: Color(0xFFFFEB3B), // Yellow
    label: 'Personal Records',
    formatter: _formatCount,
  );

  // Formatters
  static String _formatCount(dynamic value) => value.toString();

  static String _formatVolume(dynamic value) {
    final volume = value as double;
    if (volume >= 1000) {
      return '${(volume / 1000).toStringAsFixed(1)}k';
    }
    return volume.toStringAsFixed(0);
  }

  static String _formatDuration(dynamic value) {
    final duration = value as Duration;
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  static String _formatCalories(dynamic value) {
    final cals = value as int;
    if (cals >= 1000) {
      return '${(cals / 1000).toStringAsFixed(1)}k';
    }
    return cals.toString();
  }

  static String _formatDays(dynamic value) => value.toString();
}
