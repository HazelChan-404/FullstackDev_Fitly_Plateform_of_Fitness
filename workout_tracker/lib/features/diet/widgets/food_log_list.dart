import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/text_styles.dart';
import '../../main/providers/mock_providers.dart';

class FoodLogList extends ConsumerWidget {
  const FoodLogList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dietEntries = ref.watch(todayDietEntriesProvider);
    final dailyNutrition = ref.watch(dailyNutritionProvider);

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
                'Today\'s Food Log',
                style: AppTextStyles.h3(context),
              ),
              TextButton.icon(
                onPressed: () {
                  // Add food functionality
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add Food'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Summary Stats
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _SummaryStat(
                  label: 'Calories',
                  value: '${dailyNutrition.totalCalories}',
                  unit: 'kcal',
                  color: Theme.of(context).colorScheme.primary,
                ),
                _SummaryStat(
                  label: 'Protein',
                  value: '${dailyNutrition.totalProtein.toInt()}',
                  unit: 'g',
                  color: const Color(0xFF2196F3),
                ),
                _SummaryStat(
                  label: 'Items',
                  value: '${dietEntries.length}',
                  unit: 'foods',
                  color: const Color(0xFF9C27B0),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Food Entries List
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: dietEntries.length,
            itemBuilder: (context, index) {
              final entry = dietEntries[index];
              return _FoodEntryCard(
                entry: entry,
                onTap: () {
                  // View food details
                },
                onDelete: () {
                  // Delete food entry
                },
              );
            },
          ),
          const SizedBox(height: 16),

          // Empty state or quick add
          if (dietEntries.isEmpty) _EmptyFoodLog(),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTextStyles.caption(context).copyWith(
            color: color.withValues(alpha: 0.8),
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
                color: color,
                fontSize: 18,
              ),
            ),
            const SizedBox(width: 2),
            Text(
              unit,
              style: AppTextStyles.caption(context).copyWith(
                color: color.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FoodEntryCard extends StatelessWidget {
  const _FoodEntryCard({
    required this.entry,
    required this.onTap,
    required this.onDelete,
  });

  final DietEntry entry;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Food icon or placeholder
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.restaurant,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),

              // Food details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.foodName,
                      style: AppTextStyles.bodyLarge(context).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.servingSize,
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _MacroChip(
                          label: '${entry.calories}',
                          unit: 'kcal',
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 8),
                        _MacroChip(
                          label: '${entry.protein.toStringAsFixed(1)}',
                          unit: 'P',
                          color: const Color(0xFF2196F3),
                        ),
                        const SizedBox(width: 8),
                        _MacroChip(
                          label: '${entry.carbs.toStringAsFixed(1)}',
                          unit: 'C',
                          color: const Color(0xFF9C27B0),
                        ),
                        const SizedBox(width: 8),
                        _MacroChip(
                          label: '${entry.fats.toStringAsFixed(1)}',
                          unit: 'F',
                          color: const Color(0xFFFFEB3B),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Time and actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    _formatTime(entry.timestamp),
                    style: AppTextStyles.caption(context).copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 8),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.more_vert),
                    iconSize: 20,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  const _MacroChip({
    required this.label,
    required this.unit,
    required this.color,
  });

  final String label;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
      child: Text(
        '$label$unit',
        style: AppTextStyles.caption(context).copyWith(
          color: color.withValues(alpha: 0.9),
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _EmptyFoodLog extends StatelessWidget {
  const _EmptyFoodLog();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.no_food,
            size: 64,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No food logged today',
            style: AppTextStyles.bodyLarge(context).copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start tracking your meals to see them here',
            style: AppTextStyles.bodyMedium(context).copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              // Add first food
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Your First Meal'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}