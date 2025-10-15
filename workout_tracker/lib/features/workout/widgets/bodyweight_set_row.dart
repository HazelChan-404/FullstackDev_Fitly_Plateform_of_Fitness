import 'package:flutter/material.dart';
import '../screens/workout_session_screen.dart';

/// UI component for bodyweight calisthenics sets (reps only, no weight)
class BodyweightSetRow extends StatelessWidget {
  final int setNumber;
  final ExerciseSet set;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final Function(int) onUpdateReps;

  const BodyweightSetRow({
    Key? key,
    required this.setNumber,
    required this.set,
    required this.onToggle,
    required this.onRemove,
    required this.onUpdateReps,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Set number and checkbox
          SizedBox(
            width: 40,
            child: Row(
              children: [
                Checkbox(
                  value: set.isCompleted,
                  onChanged: (_) => onToggle(),
                ),
              ],
            ),
          ),
          // Set number label
          SizedBox(
            width: 60,
            child: Text(
              'Set $setNumber',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
            ),
          ),
          // Reps input (takes full width)
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: set.isCompleted ? Colors.green.shade50 : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, size: 20),
                    onPressed: set.reps > 1 ? () => onUpdateReps(set.reps - 1) : null,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${set.reps}',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              decoration: set.isCompleted ? TextDecoration.lineThrough : null,
                              color: set.isCompleted ? Colors.green.shade700 : null,
                            ),
                      ),
                      Text(
                        'reps',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                              decoration: set.isCompleted ? TextDecoration.lineThrough : null,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add, size: 20),
                    onPressed: () => onUpdateReps(set.reps + 1),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                ],
              ),
            ),
          ),
          // Remove set button
          SizedBox(
            width: 40,
            child: IconButton(
              icon: const Icon(Icons.close, size: 16),
              onPressed: onRemove,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
