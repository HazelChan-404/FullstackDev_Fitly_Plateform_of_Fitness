import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/training_breakdown_data.dart';
import '../../providers/training_breakdown_provider.dart';
import '../../providers/metrics_time_range_provider.dart';
import '../../models/metric_time_range.dart';

/// Training Breakdown Section
/// Shows exercise type mix, muscle group distribution, and focus areas
class TrainingBreakdownSection extends ConsumerWidget {
  const TrainingBreakdownSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timeRange = ref.watch(metricsTimeRangeProvider);
    final breakdownDataAsync = ref.watch(trainingBreakdownProvider);

    return breakdownDataAsync.when(
      loading: () => _buildLoadingState(context),
      error: (_, __) => _buildErrorState(context),
      data: (breakdownData) => _buildContent(context, ref, breakdownData, timeRange),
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
            'Error loading breakdown data',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, TrainingBreakdownData breakdownData, MetricTimeRange timeRange) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(20.0),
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
          // Header
          Text(
            'Training Breakdown',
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

          // Exercise Type Mix
          _SectionHeader(
            icon: Icons.fitness_center,
            title: 'Exercise Type Mix',
            color: Colors.blue,
          ),
          const SizedBox(height: 12.0),
          ...breakdownData.exerciseTypes.map(
            (type) => _ExerciseTypeBar(exerciseType: type),
          ),

          const SizedBox(height: 24.0),

          // Muscle Group Distribution
          _SectionHeader(
            icon: Icons.accessibility_new,
            title: 'Muscle Group Distribution',
            color: Colors.green,
          ),
          const SizedBox(height: 12.0),
          ...breakdownData.muscleGroups.map(
            (group) => _MuscleGroupBar(muscleGroup: group),
          ),

          const SizedBox(height: 24.0),

          // Focus Areas
          _SectionHeader(
            icon: Icons.track_changes,
            title: 'Focus Areas This Week',
            color: Colors.orange,
          ),
          const SizedBox(height: 12.0),
          ...breakdownData.focusAreas.map(
            (area) => _FocusAreaCard(focusArea: area),
          ),

          const SizedBox(height: 16.0),

          // Overall Balance Score
          _BalanceScoreCard(
            score: breakdownData.balanceScore,
            status: breakdownData.balanceStatus,
          ),
        ],
      ),
    );
  }
}

/// Section header with icon and title
class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20.0),
        const SizedBox(width: 8.0),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }
}

/// Exercise type horizontal bar
class _ExerciseTypeBar extends StatelessWidget {
  final ExerciseTypeBreakdown exerciseType;

  const _ExerciseTypeBar({required this.exerciseType});

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(exerciseType.colorHex);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                exerciseType.typeName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Row(
                children: [
                  Text(
                    '${exerciseType.exerciseCount} exercises',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(width: 8.0),
                  Text(
                    '${exerciseType.percentage.toInt()}%',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4.0),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.0),
            child: LinearProgressIndicator(
              value: exerciseType.percentage / 100,
              backgroundColor: color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8.0,
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    return Color(int.parse(hex.substring(1), radix: 16) + 0xFF000000);
  }
}

/// Muscle group horizontal bar
class _MuscleGroupBar extends StatelessWidget {
  final MuscleGroupBreakdown muscleGroup;

  const _MuscleGroupBar({required this.muscleGroup});

  @override
  Widget build(BuildContext context) {
    final color = _parseColor(muscleGroup.colorHex);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                muscleGroup.groupName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              Row(
                children: [
                  Text(
                    '${muscleGroup.setCount} sets',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(width: 8.0),
                  Text(
                    '${muscleGroup.percentage.toInt()}%',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4.0),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.0),
            child: LinearProgressIndicator(
              value: muscleGroup.percentage / 100,
              backgroundColor: color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8.0,
            ),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    return Color(int.parse(hex.substring(1), radix: 16) + 0xFF000000);
  }
}

/// Focus area status card
class _FocusAreaCard extends StatelessWidget {
  final FocusArea focusArea;

  const _FocusAreaCard({required this.focusArea});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(focusArea.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: statusColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Text(
            focusArea.status.icon,
            style: const TextStyle(fontSize: 24.0),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  focusArea.areaName,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  '${focusArea.exerciseCount} exercises, ${focusArea.sessionCount} sessions',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                ),
                if (focusArea.recommendation.isNotEmpty) ...[
                  const SizedBox(height: 4.0),
                  Text(
                    focusArea.recommendation,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(FocusAreaStatus status) {
    switch (status) {
      case FocusAreaStatus.wellTrained:
        return Colors.green;
      case FocusAreaStatus.undertrained:
        return Colors.orange;
      case FocusAreaStatus.overtrained:
        return Colors.red;
    }
  }
}

/// Overall balance score display
class _BalanceScoreCard extends StatelessWidget {
  final double score;
  final String status;

  const _BalanceScoreCard({
    required this.score,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final color = _getScoreColor(score);

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.2),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 24.0,
            ),
          ),
          const SizedBox(width: 16.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Progress: $status',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
                const SizedBox(height: 4.0),
                Text(
                  'Balance Score: ${score.toInt()}%',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 40) return Colors.orange;
    return Colors.red;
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
