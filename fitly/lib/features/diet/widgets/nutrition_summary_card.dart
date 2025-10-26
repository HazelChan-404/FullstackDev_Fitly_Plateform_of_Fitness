import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/text_styles.dart';
import '../../../shared/theme/colors.dart';
import '../providers/mock_providers.dart';
import '../../main/providers/mock_providers.dart' show DailyNutrition, MainMetrics, dailyNutritionProvider, mainMetricsProvider;

class NutritionSummaryCard extends ConsumerWidget {
  const NutritionSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyNutrition = ref.watch(dailyNutritionProvider);
    final mainMetrics = ref.watch(mainMetricsProvider);
    final nutritionTargets = ref.watch(nutritionTargetsProvider);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today\'s Nutrition',
                      style: AppTextStyles.h3(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Track your daily macros',
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: mainMetrics.isOverCalorieGoal
                        ? Colors.red.withValues(alpha: 0.1)
                        : AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: mainMetrics.isOverCalorieGoal
                          ? Colors.red.withValues(alpha: 0.3)
                          : AppColors.success.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    mainMetrics.isOverCalorieGoal ? 'Over Goal' : 'On Track',
                    style: AppTextStyles.bodySmall(context).copyWith(
                      color: mainMetrics.isOverCalorieGoal ? Colors.red : AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Calories Section
            _buildCalorieSection(context, dailyNutrition, mainMetrics),
            const SizedBox(height: 24),

            // Macros Grid
            _buildMacrosGrid(context, nutritionTargets),
            const SizedBox(height: 24),

            // Nutrient Breakdown
            _buildNutrientBreakdown(context, dailyNutrition),
          ],
        ),
      ),
    );
  }

  Widget _buildCalorieSection(BuildContext context, DailyNutrition dailyNutrition, MainMetrics mainMetrics) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Calories',
                style: AppTextStyles.bodyLarge(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${dailyNutrition.totalCalories} / ${mainMetrics.dailyCalorieGoal}',
                style: AppTextStyles.bodyLarge(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: mainMetrics.dailyCalorieGoal > 0
                ? dailyNutrition.totalCalories / mainMetrics.dailyCalorieGoal
                : 0,
            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(
              mainMetrics.isOverCalorieGoal ? Colors.red : Theme.of(context).colorScheme.primary,
            ),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${mainMetrics.remainingCalories} kcal remaining',
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: mainMetrics.remainingCalories > 0
                      ? AppColors.success
                      : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(dailyNutrition.totalCalories / mainMetrics.dailyCalorieGoal * 100).clamp(0, 100).toInt()}% of daily goal',
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacrosGrid(BuildContext context, List<NutritionTarget> nutritionTargets) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Macronutrients',
          style: AppTextStyles.bodyLarge(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          childAspectRatio: 1.2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: nutritionTargets.skip(1).map((target) => _MacroCard(
            label: target.name,
            current: target.current,
            goal: target.goal,
            unit: target.unit,
            color: target.color,
            percentage: target.percentage,
          )).toList(),
        ),
      ],
    );
  }

  Widget _buildNutrientBreakdown(BuildContext context, DailyNutrition dailyNutrition) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nutrient Breakdown',
          style: AppTextStyles.bodyLarge(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _NutrientItem(
                label: 'Protein',
                value: '${dailyNutrition.totalProtein.toStringAsFixed(1)}g',
                percentage: dailyNutrition.proteinGoal > 0
                    ? dailyNutrition.totalProtein / dailyNutrition.proteinGoal
                    : 0.0,
                color: AppColors.proteinBlue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _NutrientItem(
                label: 'Carbs',
                value: '${dailyNutrition.totalCarbs.toStringAsFixed(1)}g',
                percentage: dailyNutrition.carbsGoal > 0
                    ? dailyNutrition.totalCarbs / dailyNutrition.carbsGoal
                    : 0.0,
                color: AppColors.carbsPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _NutrientItem(
                label: 'Fats',
                value: '${dailyNutrition.totalFats.toStringAsFixed(1)}g',
                percentage: dailyNutrition.fatsGoal > 0
                    ? dailyNutrition.totalFats / dailyNutrition.fatsGoal
                    : 0.0,
                color: AppColors.fatsYellow,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _NutrientItem(
                label: 'Fiber',
                value: '24g',
                percentage: 0.8,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ],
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: AppTextStyles.bodySmall(context).copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${current.toInt()}g',
            style: AppTextStyles.metricValue(context).copyWith(
              color: color,
              fontSize: 20,
            ),
          ),
          Text(
            '/ ${goal.toInt()}g',
            style: AppTextStyles.caption(context).copyWith(
              color: color.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: percentage.clamp(0.0, 1.0),
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 3,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }
}

class _NutrientItem extends StatelessWidget {
  const _NutrientItem({
    required this.label,
    required this.value,
    required this.percentage,
    required this.color,
  });

  final String label;
  final String value;
  final double percentage;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyMedium(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${(percentage * 100).toInt()}%',
                  style: AppTextStyles.caption(context).copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.bodyLarge(context).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage.clamp(0.0, 1.0),
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }
}
