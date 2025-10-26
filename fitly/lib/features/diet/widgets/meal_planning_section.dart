import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/text_styles.dart';
import '../providers/mock_providers.dart';

class MealPlanningSection extends ConsumerWidget {
  const MealPlanningSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mealPlans = ref.watch(mealPlansProvider);

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Meal Planning',
                style: AppTextStyles.h3(context),
              ),
              TextButton.icon(
                onPressed: () {
                  // View full meal plan
                },
                icon: const Icon(Icons.calendar_today, size: 18),
                label: const Text('Weekly'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Meal plan summary
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.restaurant_menu,
                      color: Theme.of(context).colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Today\'s Plan',
                      style: AppTextStyles.bodyLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _MealPlanSummary(mealPlans: mealPlans),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Scheduled meals list
          Text(
            'Scheduled Meals',
            style: AppTextStyles.bodyLarge(context).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: mealPlans.length,
            itemBuilder: (context, index) {
              final meal = mealPlans[index];
              return _MealPlanCard(
                meal: meal,
                onTap: () {
                  // View meal details
                },
                onToggle: () {
                  // Mark meal as completed
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // Quick actions
          Row(
            children: [
              Expanded(
                child: _PlanningActionButton(
                  icon: Icons.auto_awesome,
                  label: 'Suggest Meal',
                  color: Theme.of(context).colorScheme.primary,
                  onTap: () {
                    // AI meal suggestion
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PlanningActionButton(
                  icon: Icons.shopping_cart,
                  label: 'Grocery List',
                  color: Colors.green,
                  onTap: () {
                    // View grocery list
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

class _MealPlanSummary extends StatelessWidget {
  const _MealPlanSummary({required this.mealPlans});

  final List<MealPlan> mealPlans;

  @override
  Widget build(BuildContext context) {
    final totalCalories = mealPlans.fold<int>(
      0, (sum, meal) => sum + meal.calories,
    );
    final totalProtein = mealPlans.fold<double>(
      0, (sum, meal) => sum + meal.protein,
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _SummaryItem(
          label: 'Calories',
          value: '$totalCalories',
          unit: 'kcal',
        ),
        _SummaryItem(
          label: 'Protein',
          value: '${totalProtein.toInt()}',
          unit: 'g',
        ),
        _SummaryItem(
          label: 'Meals',
          value: '${mealPlans.length}',
          unit: 'planned',
        ),
      ],
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.caption(context).copyWith(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              value,
              style: AppTextStyles.metricValue(context).copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontSize: 16,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              unit,
              style: AppTextStyles.caption(context).copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MealPlanCard extends StatefulWidget {
  const _MealPlanCard({
    required this.meal,
    required this.onTap,
    required this.onToggle,
  });

  final MealPlan meal;
  final VoidCallback onTap;
  final VoidCallback onToggle;

  @override
  State<_MealPlanCard> createState() => _MealPlanCardState();
}

class _MealPlanCardState extends State<_MealPlanCard> {
  bool _isCompleted = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _isCompleted
              ? Colors.green.withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Checkbox
              Checkbox(
                value: _isCompleted,
                onChanged: (value) {
                  setState(() {
                    _isCompleted = value ?? false;
                  });
                  widget.onToggle();
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 12),

              // Meal icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getMealColor(widget.meal.name).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getMealIcon(widget.meal.name),
                  color: _getMealColor(widget.meal.name),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),

              // Meal details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          widget.meal.name,
                          style: AppTextStyles.bodyLarge(context).copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: _isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer
                                .withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.meal.time,
                            style: AppTextStyles.caption(context).copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.meal.foods.join(' • '),
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _MealMacroChip(
                          label: '${widget.meal.calories}',
                          unit: 'kcal',
                        ),
                        const SizedBox(width: 6),
                        _MealMacroChip(
                          label: '${widget.meal.protein.toStringAsFixed(1)}',
                          unit: 'P',
                        ),
                        const SizedBox(width: 6),
                        _MealMacroChip(
                          label: '${widget.meal.carbs.toStringAsFixed(1)}',
                          unit: 'C',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action button
              IconButton(
                onPressed: widget.onTap,
                icon: const Icon(Icons.chevron_right),
                iconSize: 20,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getMealColor(String mealName) {
    switch (mealName.toLowerCase()) {
      case 'breakfast':
        return Colors.orange;
      case 'lunch':
        return Colors.green;
      case 'dinner':
        return Colors.purple;
      case 'snack':
        return Colors.blue;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  IconData _getMealIcon(String mealName) {
    switch (mealName.toLowerCase()) {
      case 'breakfast':
        return Icons.free_breakfast;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      case 'snack':
        return Icons.cookie;
      default:
        return Icons.restaurant;
    }
  }
}

class _MealMacroChip extends StatelessWidget {
  const _MealMacroChip({
    required this.label,
    required this.unit,
  });

  final String label;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '$label$unit',
        style: AppTextStyles.caption(context).copyWith(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _PlanningActionButton extends StatelessWidget {
  const _PlanningActionButton({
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