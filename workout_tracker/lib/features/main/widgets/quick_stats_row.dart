import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/text_styles.dart';
import '../../../shared/theme/colors.dart';
import '../providers/mock_providers.dart';
import '../../diet/providers/mock_providers.dart';
import '../../workout/providers/mock_providers.dart';

class QuickStatsRow extends StatelessWidget {
  const QuickStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: _QuickStatItem(
              icon: Icons.local_fire_department,
              label: 'Calories',
              value: '1,850',
              unit: 'kcal',
              color: Colors.orange,
              onTap: () {
                // Navigate to diet details
              },
            ),
          ),
          Expanded(
            child: _QuickStatItem(
              icon: Icons.fitness_center,
              label: 'Workouts',
              value: '3',
              unit: 'this week',
              color: Colors.blue,
              onTap: () {
                // Navigate to workout details
              },
            ),
          ),
          Expanded(
            child: _QuickStatItem(
              icon: Icons.water_drop,
              label: 'Water',
              value: '6',
              unit: 'glasses',
              color: Colors.cyan,
              onTap: () {
                // Navigate to water tracking
              },
            ),
          ),
          Expanded(
            child: _QuickStatItem(
              icon: Icons.monitor_weight,
              label: 'Weight',
              value: '165',
              unit: 'lbs',
              color: Colors.green,
              onTap: () {
                // Navigate to weight tracking
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickStatItem extends StatelessWidget {
  const _QuickStatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.metricValue(context).copyWith(
                color: color,
                fontSize: 18,
              ),
            ),
            Text(
              unit,
              style: AppTextStyles.metricLabel(context).copyWith(
                color: color.withValues(alpha: 0.8),
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.caption(context).copyWith(
                color: color.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailedQuickStatsRow extends ConsumerWidget {
  const DetailedQuickStatsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mainMetrics = ref.watch(mainMetricsProvider);
    final nutritionTargets = ref.watch(nutritionTargetsProvider);
    final workoutStats = ref.watch(workoutStatsProvider);
    final waterIntake = ref.watch(waterIntakeProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Today\'s Quick Stats',
            style: AppTextStyles.h3(context),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _DetailedStatItem(
                  icon: Icons.local_fire_department,
                  label: 'Calories',
                  value: '${mainMetrics.consumedCalories}',
                  unit: '/ ${mainMetrics.dailyCalorieGoal} kcal',
                  color: mainMetrics.isOverCalorieGoal ? Colors.red : Colors.orange,
                  progress: mainMetrics.dailyCalorieGoal > 0
                      ? mainMetrics.consumedCalories / mainMetrics.dailyCalorieGoal
                      : 0.0,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DetailedStatItem(
                  icon: Icons.fitness_center,
                  label: 'Workouts',
                  value: '${workoutStats.workoutsThisWeek}',
                  unit: 'completed',
                  color: Colors.blue,
                  subtitle: '${workoutStats.totalWorkoutTimeThisMonth.inMinutes} mins this week',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DetailedStatItem(
                  icon: Icons.water_drop,
                  label: 'Water',
                  value: '${waterIntake['currentGlasses']}',
                  unit: '/ ${waterIntake['goalGlasses']} glasses',
                  color: Colors.cyan,
                  progress: (waterIntake['goalGlasses'] as int) > 0
                      ? (waterIntake['currentGlasses'] as int) / (waterIntake['goalGlasses'] as int)
                      : 0.0,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DetailedStatItem(
                  icon: Icons.egg,
                  label: 'Protein',
                  value: '${nutritionTargets.firstWhere((target) => target.name == 'Protein').current.toInt()}',
                  unit: 'g',
                  color: AppColors.proteinBlue,
                  subtitle: '${(mainMetrics.proteinPercentage * 100).toInt()}% of goal',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailedStatItem extends StatelessWidget {
  const _DetailedStatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    this.progress,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;
  final double? progress;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: AppTextStyles.metricValue(context).copyWith(
                  color: color,
                  fontSize: 24,
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  unit,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    color: color.withValues(alpha: 0.8),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: AppTextStyles.caption(context).copyWith(
                color: color.withValues(alpha: 0.7),
              ),
            ),
          ],
          if (progress != null) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress!.clamp(0.0, 1.0),
              backgroundColor: color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
            ),
          ],
        ],
      ),
    );
  }
}