import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/text_styles.dart';
import '../../../shared/theme/colors.dart';
import '../../main/providers/mock_providers.dart';
import '../../main/widgets/calorie_progress_bar.dart';

class NutritionSummary extends ConsumerWidget {
  const NutritionSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mainMetrics = ref.watch(mainMetricsProvider);
    final dailyNutrition = ref.watch(dailyNutritionProvider);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Today\'s Nutrition',
                style: AppTextStyles.h3(context),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: mainMetrics.isOverCalorieGoal
                      ? Colors.red.withValues(alpha: 0.1)
                      : Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: mainMetrics.isOverCalorieGoal
                        ? Colors.red.withValues(alpha: 0.3)
                        : Colors.green.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  mainMetrics.isOverCalorieGoal ? 'Over Goal' : 'On Track',
                  style: AppTextStyles.caption(context).copyWith(
                    color: mainMetrics.isOverCalorieGoal
                        ? Colors.red
                        : Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Calorie Progress
          CalorieProgressBar(
            consumedCalories: mainMetrics.consumedCalories,
            dailyCalorieGoal: mainMetrics.dailyCalorieGoal,
            isOverGoal: mainMetrics.isOverCalorieGoal,
          ),
          const SizedBox(height: 24),

          // Macros Overview
          Text(
            'Macronutrients',
            style: AppTextStyles.bodyLarge(context).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MacroCard(
                  label: 'Protein',
                  current: dailyNutrition.totalProtein,
                  goal: dailyNutrition.proteinGoal.toDouble(),
                  unit: 'g',
                  color: AppColors.proteinBlue,
                  percentage: mainMetrics.proteinPercentage,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MacroCard(
                  label: 'Carbs',
                  current: dailyNutrition.totalCarbs,
                  goal: dailyNutrition.carbsGoal.toDouble(),
                  unit: 'g',
                  color: AppColors.carbsPurple,
                  percentage: mainMetrics.carbsPercentage,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MacroCard(
                  label: 'Fats',
                  current: dailyNutrition.totalFats,
                  goal: dailyNutrition.fatsGoal.toDouble(),
                  unit: 'g',
                  color: AppColors.fatsYellow,
                  percentage: mainMetrics.fatsPercentage,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Quick Actions
          Row(
            children: [
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.add_circle,
                  label: 'Add Food',
                  color: Theme.of(context).colorScheme.primary,
                  onTap: () {
                    // Navigate to food logging
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.camera_alt,
                  label: 'Scan Food',
                  color: Theme.of(context).colorScheme.secondary,
                  onTap: () {
                    // Open camera for food scanning
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.water_drop,
                  label: 'Water',
                  color: Colors.cyan,
                  onTap: () {
                    // Quick water intake
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroCard extends StatelessWidget {
  const _MacroCard({
    required this.label,
    required this.current,
    required this.goal,
    required this.unit,
    required this.color,
    required this.percentage,
  });

  final String label;
  final double current;
  final double goal;
  final String unit;
  final Color color;
  final double percentage;

  @override
  Widget build(BuildContext context) {
    final isOverGoal = current > goal;
    final displayPercentage = percentage.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall(context).copyWith(
              fontWeight: FontWeight.w600,
              color: color.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${current.toInt()}',
            style: AppTextStyles.metricValue(context).copyWith(
              color: color,
              fontSize: 20,
            ),
          ),
          Text(
            '/ ${goal.toInt()} $unit',
            style: AppTextStyles.caption(context).copyWith(
              color: color.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: displayPercentage,
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(
              isOverGoal ? Colors.red : color,
            ),
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
          const SizedBox(height: 4),
          Text(
            '${(displayPercentage * 100).toInt()}%',
            style: AppTextStyles.caption(context).copyWith(
              color: isOverGoal ? Colors.red : color.withValues(alpha: 0.8),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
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
            const SizedBox(height: 4),
            Text(
              label,
              style: AppTextStyles.caption(context).copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}