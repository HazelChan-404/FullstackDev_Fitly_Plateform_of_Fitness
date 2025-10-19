import 'package:flutter/material.dart';
import '../screens/workout_session_screen.dart';

/// UI component for bodyweight calisthenics sets (reps only, no weight)
class BodyweightSetRow extends StatefulWidget {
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
  State<BodyweightSetRow> createState() => _BodyweightSetRowState();
}

class _BodyweightSetRowState extends State<BodyweightSetRow> {
  late TextEditingController _repsController;

  @override
  void initState() {
    super.initState();
    _repsController = TextEditingController(text: widget.set.reps.toString());
  }

  @override
  void dispose() {
    _repsController.dispose();
    super.dispose();
  }

  void _onRepsChanged(String value) {
    final newValue = int.tryParse(value) ?? widget.set.reps;
    if (newValue > 0) {
      widget.onUpdateReps(newValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Checkbox (compact, no fixed width to avoid overflow)
          Checkbox(
            value: widget.set.isCompleted,
            onChanged: (_) => widget.onToggle(),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 4),
          // Set number label
          Text(
            'Set ${widget.setNumber}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
          ),
          const SizedBox(width: 8),
          // Reps input with keyboard
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: widget.set.isCompleted ? Colors.green.shade50 : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _repsController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      decoration: widget.set.isCompleted ? TextDecoration.lineThrough : null,
                      color: widget.set.isCompleted ? Colors.green.shade700 : Colors.black87,
                    ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  hintText: 'Reps',
                  hintStyle: const TextStyle(color: Colors.grey),
                  suffixText: 'reps',
                  suffixStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade600,
                      ),
                ),
                onChanged: _onRepsChanged,
                enabled: !widget.set.isCompleted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Remove set button
          IconButton(
            icon: const Icon(Icons.close, size: 16),
            onPressed: widget.onRemove,
            color: Colors.grey.shade600,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ],
      ),
    );
  }
}
