import 'package:flutter/material.dart';
import 'package:workout_tracker/models/exercise.dart';

/// Exercise card widget for displaying exercise information
class ExerciseCard extends StatelessWidget {
  final Exercise exercise;
  final VoidCallback? onTap;
  final bool isSelected;

  const ExerciseCard({
    super.key,
    required this.exercise,
    this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isSelected
            ? BorderSide(color: colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Exercise Icon/Image placeholder
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _getCategoryColor().withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getCategoryIcon(),
                  size: 30,
                  color: _getCategoryColor(),
                ),
              ),

              const SizedBox(width: 16),

              // Exercise Information
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getCategoryDisplay(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                    if (exercise.muscleGroups.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: exercise.muscleGroups
                            .take(3)
                            .map((muscle) => Chip(
                                  label: Text(
                                    muscle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 10,
                                    ),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ))
                            .toList(),
                      ),
                    ],
                  ],
                ),
              ),

              // Selection indicator or arrow
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: colorScheme.primary,
                  size: 24,
                )
              else
                Icon(
                  Icons.arrow_forward_ios,
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                  size: 16,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor() {
    switch (exercise.category.toLowerCase()) {
      case 'strength':
        return Colors.blue;
      case 'cardio':
        return Colors.green;
      case 'hiit':
        return Colors.orange;
      case 'flexibility':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon() {
    switch (exercise.category.toLowerCase()) {
      case 'strength':
        return Icons.fitness_center;
      case 'cardio':
        return Icons.directions_run;
      case 'hiit':
        return Icons.timer;
      case 'flexibility':
        return Icons.self_improvement;
      default:
        return Icons.sports;
    }
  }

  String _getCategoryDisplay() {
    switch (exercise.category.toLowerCase()) {
      case 'strength':
        return 'Strength Training';
      case 'cardio':
        return 'Cardio Exercise';
      case 'hiit':
        return 'HIIT Training';
      case 'flexibility':
        return 'Flexibility & Mobility';
      default:
        return 'Exercise';
    }
  }
}