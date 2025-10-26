import 'package:flutter/material.dart';
import '../../../shared/theme/text_styles.dart';

class CalorieProgressBar extends StatelessWidget {
  const CalorieProgressBar({
    super.key,
    required this.consumedCalories,
    required this.dailyCalorieGoal,
    this.showLabels = true,
    this.height = 8.0,
    this.borderRadius = const BorderRadius.all(Radius.circular(4.0)),
    this.backgroundColor,
    this.progressColor,
    this.isOverGoal = false,
  });

  final int consumedCalories;
  final int dailyCalorieGoal;
  final bool showLabels;
  final double height;
  final BorderRadius borderRadius;
  final Color? backgroundColor;
  final Color? progressColor;
  final bool isOverGoal;

  double get progressPercentage {
    if (dailyCalorieGoal <= 0) return 0.0;
    final percentage = consumedCalories / dailyCalorieGoal;
    return percentage.clamp(0.0, 1.0);
  }

  int get remainingCalories => dailyCalorieGoal - consumedCalories;

  String get progressText {
    if (isOverGoal) {
      return 'Goal reached!';
    } else if (remainingCalories > 0) {
      return '$remainingCalories left';
    } else {
      return 'Goal exceeded';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultBackgroundColor = isOverGoal
        ? Colors.red.withValues(alpha: 0.3)
        : theme.colorScheme.primary.withValues(alpha: 0.3);
    final defaultProgressColor = isOverGoal
        ? Colors.red
        : theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabels) ...[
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
                '$consumedCalories / $dailyCalorieGoal',
                style: AppTextStyles.bodyMedium(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: progressPercentage,
                backgroundColor: backgroundColor ?? defaultBackgroundColor,
                valueColor: AlwaysStoppedAnimation<Color>(
                  progressColor ?? defaultProgressColor,
                ),
                minHeight: height,
                borderRadius: borderRadius,
              ),
            ),
            if (showLabels) ...[
              const SizedBox(width: 12),
              Text(
                progressText,
                style: AppTextStyles.bodySmall(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: progressColor ?? defaultProgressColor,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class CompactCalorieProgressBar extends StatelessWidget {
  const CompactCalorieProgressBar({
    super.key,
    required this.consumedCalories,
    required this.dailyCalorieGoal,
    this.showPercentage = false,
    this.height = 6.0,
  });

  final int consumedCalories;
  final int dailyCalorieGoal;
  final bool showPercentage;
  final double height;

  double get progressPercentage {
    if (dailyCalorieGoal <= 0) return 0.0;
    return (consumedCalories / dailyCalorieGoal).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOverGoal = consumedCalories > dailyCalorieGoal;
    final backgroundColor = isOverGoal
        ? Colors.red.withValues(alpha: 0.3)
        : theme.colorScheme.primary.withValues(alpha: 0.3);
    final progressColor = isOverGoal ? Colors.red : theme.colorScheme.primary;

    return Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: progressPercentage,
            backgroundColor: backgroundColor,
            valueColor: AlwaysStoppedAnimation<Color>(progressColor),
            minHeight: height,
            borderRadius: BorderRadius.circular(height / 2),
          ),
        ),
        if (showPercentage) ...[
          const SizedBox(width: 8),
          Text(
            '${(progressPercentage * 100).toInt()}%',
            style: AppTextStyles.bodySmall(context).copyWith(
              fontWeight: FontWeight.w600,
              color: progressColor,
            ),
          ),
        ],
      ],
    );
  }
}