import 'package:flutter/material.dart';
import 'package:workout_tracker/database/app_database.dart';

/// Exercise entry card for active workout
class ExerciseEntryCard extends StatelessWidget {
  final ExerciseEntry exerciseEntry;
  final List<WorkoutSet> sets;
  final VoidCallback? onTap;
  final VoidCallback? onAddSet;
  final VoidCallback? onDelete;

  const ExerciseEntryCard({
    super.key,
    required this.exerciseEntry,
    required this.sets,
    this.onTap,
    this.onAddSet,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final completedSets = sets.where((set) => set.completed).length;
    final totalSets = sets.length;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Exercise Header
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exerciseEntry.exerciseId, // TODO: Get exercise name
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (exerciseEntry.notes != null && exerciseEntry.notes!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            exerciseEntry.notes!,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Completion indicator
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: completedSets == totalSets && totalSets > 0
                          ? Colors.green.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$completedSets/$totalSets',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: completedSets == totalSets && totalSets > 0
                            ? Colors.green
                            : Colors.grey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (onDelete != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: onDelete,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 12),

              // Sets List
              if (sets.isNotEmpty) ...[
                _buildSetsList(context, sets),
                const SizedBox(height: 12),
              ],

              // Add Set Button
              if (onAddSet != null)
                OutlinedButton.icon(
                  onPressed: onAddSet,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Set'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSetsList(BuildContext context, List<WorkoutSet> sets) {
    return Column(
      children: sets.asMap().entries.map((entry) {
        final index = entry.key;
        final set = entry.value;

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: set.completed
                ? Colors.green.withOpacity(0.1)
                : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: set.completed
                  ? Colors.green.withOpacity(0.3)
                  : Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              // Set number
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: set.completed
                      ? Colors.green
                      : Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Set details
              Expanded(
                child: _buildSetDetails(context, set),
              ),

              // Completion status
              Icon(
                set.completed ? Icons.check_circle : Icons.radio_button_unchecked,
                color: set.completed ? Colors.green : Colors.grey,
                size: 20,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSetDetails(BuildContext context, WorkoutSet set) {
    switch (set.type.toLowerCase()) {
      case 'strength':
        return Row(
          children: [
            if (set.weight != null) ...[
              _buildDetailChip(context, '${set.weight?.toStringAsFixed(1)} kg'),
              const SizedBox(width: 8),
            ],
            if (set.reps != null) ...[
              _buildDetailChip(context, '${set.reps} reps'),
            ],
          ],
        );
      case 'cardio':
      case 'time_based':
        if (set.duration != null) {
          return _buildDetailChip(context, _formatDuration(set.duration!));
        }
        if (set.distance != null) {
          return _buildDetailChip(context, '${set.distance?.toStringAsFixed(1)} m');
        }
        break;
      case 'hiit':
        return Row(
          children: [
            if (set.workTime != null) ...[
              _buildDetailChip(context, 'Work: ${set.workTime}s'),
              const SizedBox(width: 8),
            ],
            if (set.restTime != null) ...[
              _buildDetailChip(context, 'Rest: ${set.restTime}s'),
            ],
          ],
        );
    }

    return const SizedBox.shrink();
  }

  Widget _buildDetailChip(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onPrimaryContainer,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
}