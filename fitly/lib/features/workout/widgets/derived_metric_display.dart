import 'package:flutter/material.dart';
import '../../../services/unit_converter.dart';
import '../../../utils/derived_metrics.dart';
import '../../../models/distance_unit.dart';

/// Read-only display widget for derived metrics
class DerivedMetricDisplay extends StatelessWidget {
  final String label;
  final dynamic value;
  final String Function(dynamic)? formatter;
  final IconData? icon;
  final Color? color;

  const DerivedMetricDisplay({
    Key? key,
    required this.label,
    required this.value,
    this.formatter,
    this.icon,
    this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final displayValue = formatter?.call(value) ?? (value?.toString() ?? 'N/A');
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 20,
                  color: color ?? Colors.grey.shade600,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
          Text(
            displayValue,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color ?? Colors.blue.shade700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Specialized derived metric display for different metric types
class VolumeDisplay extends StatelessWidget {
  final double? volume;

  const VolumeDisplay({
    Key? key,
    required this.volume,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DerivedMetricDisplay(
      label: 'Volume',
      value: volume,
      formatter: (v) => DerivedMetrics.formatVolume(v as double?),
      icon: Icons.scale,
      color: Colors.green.shade600,
    );
  }
}

class SpeedDisplay extends StatelessWidget {
  final double? speed;
  final DistanceUnit distanceUnit;

  const SpeedDisplay({
    Key? key,
    required this.speed,
    this.distanceUnit = DistanceUnit.km,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DerivedMetricDisplay(
      label: 'Speed',
      value: speed,
      formatter: (v) {
        if (v == null) return 'N/A';
        return UnitConverter.formatSpeed(v, distanceUnit);
      },
      icon: Icons.speed,
      color: Colors.orange.shade600,
    );
  }
}

class PaceDisplay extends StatelessWidget {
  final double? pace;
  final DistanceUnit distanceUnit;

  const PaceDisplay({
    Key? key,
    required this.pace,
    this.distanceUnit = DistanceUnit.km,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DerivedMetricDisplay(
      label: 'Pace',
      value: pace,
      formatter: (v) {
        if (v == null) return 'N/A';
        return UnitConverter.formatPace(v, distanceUnit);
      },
      icon: Icons.timer,
      color: Colors.purple.shade600,
    );
  }
}

class TotalWorkTimeDisplay extends StatelessWidget {
  final int? totalWorkSec;

  const TotalWorkTimeDisplay({
    Key? key,
    required this.totalWorkSec,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DerivedMetricDisplay(
      label: 'Total Work Time',
      value: totalWorkSec,
      formatter: (v) => v != null ? '${v}s' : 'N/A',
      icon: Icons.fitness_center,
      color: Colors.red.shade600,
    );
  }
}

class TotalDurationDisplay extends StatelessWidget {
  final int? totalDurationSec;

  const TotalDurationDisplay({
    Key? key,
    required this.totalDurationSec,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DerivedMetricDisplay(
      label: 'Total Duration',
      value: totalDurationSec,
      formatter: (v) => v != null ? DerivedMetrics.formatDuration(v) : 'N/A',
      icon: Icons.schedule,
      color: Colors.indigo.shade600,
    );
  }
}

class TotalStretchTimeDisplay extends StatelessWidget {
  final int? totalStretchTime;

  const TotalStretchTimeDisplay({
    Key? key,
    required this.totalStretchTime,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DerivedMetricDisplay(
      label: 'Total Stretch Time',
      value: totalStretchTime,
      formatter: (v) => v != null ? DerivedMetrics.formatDuration(v) : 'N/A',
      icon: Icons.self_improvement,
      color: Colors.teal.shade600,
    );
  }
}

class TotalRepsDisplay extends StatelessWidget {
  final int? totalReps;

  const TotalRepsDisplay({
    Key? key,
    required this.totalReps,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DerivedMetricDisplay(
      label: 'Total Reps',
      value: totalReps,
      formatter: (v) => v?.toString() ?? 'N/A',
      icon: Icons.format_list_numbered,
      color: Colors.blue.shade600,
    );
  }
}

/// Grid layout for multiple derived metrics
class DerivedMetricsGrid extends StatelessWidget {
  final Map<String, dynamic> data;
  final Map<String, String> fieldLabels;

  const DerivedMetricsGrid({
    Key? key,
    required this.data,
    this.fieldLabels = const {},
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final metrics = [
      if (data.containsKey('weight') && data.containsKey('reps'))
        'volume',
      if (data.containsKey('distanceKm') && data.containsKey('duration'))
        ...['speedKmh', 'paceMinPerKm'],
      if (data.containsKey('rounds') && data.containsKey('workSec'))
        'totalWorkSec',
      if (data.containsKey('duration'))
        'totalDurationSec',
      if (data.containsKey('reps'))
        'totalReps',
    ];

    if (metrics.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Derived Metrics',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade700,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 2.5,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            children: metrics.map((metric) => _buildMetricWidget(metric)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricWidget(String metric) {
    switch (metric) {
      case 'volume':
        return VolumeDisplay(
          volume: DerivedMetrics.calculateVolume(
            data['weight'] as double?,
            data['reps'] as int?,
          ),
        );
      
      case 'speedKmh':
        return SpeedDisplay(
          speed: DerivedMetrics.calculateSpeed(
            data['distanceKm'] as double?,
            data['duration'] as int?,
          ),
        );
      
      case 'paceMinPerKm':
        return PaceDisplay(
          pace: DerivedMetrics.calculatePace(
            data['distanceKm'] as double?,
            data['duration'] as int?,
          ),
        );
      
      case 'totalWorkSec':
        return TotalWorkTimeDisplay(
          totalWorkSec: DerivedMetrics.calculateTotalWorkSec(
            data['rounds'] as int?,
            data['workSec'] as int?,
          ),
        );
      
      case 'totalDurationSec':
        return TotalDurationDisplay(
          totalDurationSec: DerivedMetrics.calculateTotalDurationSec(
            data['rounds'] as int?,
            data['workSec'] as int?,
            data['restSec'] as int?,
          ),
        );
      
      case 'totalStretchTime':
        return TotalStretchTimeDisplay(
          totalStretchTime: DerivedMetrics.calculateTotalStretchTime(
            data['duration'] as int?,
          ),
        );
      
      case 'totalReps':
        return TotalRepsDisplay(
          totalReps: DerivedMetrics.calculateTotalReps(
            data['reps'] as int?,
          ),
        );
      
      default:
        return DerivedMetricDisplay(
          label: fieldLabels[metric] ?? metric,
          value: 'Unknown metric',
          icon: Icons.help_outline,
          color: Colors.grey.shade500,
        );
    }
  }
}
