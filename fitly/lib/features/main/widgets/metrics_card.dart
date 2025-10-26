import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/text_styles.dart';
import '../../../shared/theme/colors.dart';
import '../providers/mock_providers.dart';
import '../../settings/providers/mock_providers.dart';

class MetricsCard extends ConsumerWidget {
  const MetricsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mainMetrics = ref.watch(mainMetricsProvider);
    final userProfile = ref.watch(userProfileProvider);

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
                      'Today\'s Overview',
                      style: AppTextStyles.h3(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Good ${_getTimeOfDay()}!',
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                // User avatar placeholder
                CircleAvatar(
                  radius: 24,
                  backgroundImage: userProfile.profilePictureUrl.isNotEmpty
                      ? NetworkImage(userProfile.profilePictureUrl)
                      : null,
                  child: userProfile.profilePictureUrl.isEmpty
                      ? Icon(
                          Icons.person,
                          color: Theme.of(context).colorScheme.onPrimary,
                        )
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Calorie Summary
            _buildCalorieSection(context, mainMetrics),

            const SizedBox(height: 24),

            // Macros Summary
            _buildMacrosSection(context, mainMetrics),
          ],
        ),
      ),
    );
  }

  Widget _buildCalorieSection(BuildContext context, MainMetrics metrics) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: metrics.isOverCalorieGoal
            ? Colors.red.withValues(alpha: 0.1)
            : Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: metrics.isOverCalorieGoal
              ? Colors.red.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                '${metrics.consumedCalories} / ${metrics.dailyCalorieGoal}',
                style: AppTextStyles.bodyMedium(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: metrics.dailyCalorieGoal > 0
                      ? metrics.consumedCalories / metrics.dailyCalorieGoal
                      : 0,
                  backgroundColor: metrics.isOverCalorieGoal
                      ? Colors.red.withValues(alpha: 0.3)
                      : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    metrics.isOverCalorieGoal ? Colors.red : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                metrics.remainingCalories > 0
                    ? '${metrics.remainingCalories} left'
                    : 'Goal reached!',
                style: AppTextStyles.bodySmall(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: metrics.isOverCalorieGoal
                      ? Colors.red
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMacrosSection(BuildContext context, MainMetrics metrics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Macros',
          style: AppTextStyles.bodyLarge(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MacroItem(
                label: 'Protein',
                percentage: metrics.proteinPercentage,
                color: AppColors.proteinBlue,
                context: context,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _MacroItem(
                label: 'Carbs',
                percentage: metrics.carbsPercentage,
                color: AppColors.carbsPurple,
                context: context,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _MacroItem(
                label: 'Fats',
                percentage: metrics.fatsPercentage,
                color: AppColors.fatsYellow,
                context: context,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _MacroItem({
    required String label,
    required double percentage,
    required Color color,
    required BuildContext context,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall(context),
        ),
        const SizedBox(height: 4),
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${(percentage * 100).toInt()}%',
          style: AppTextStyles.caption(context),
        ),
      ],
    );
  }

  String _getTimeOfDay() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }
}