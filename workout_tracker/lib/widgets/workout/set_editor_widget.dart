import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:workout_tracker/database/app_database.dart';

/// Set editor widget for managing exercise sets
class SetEditorWidget extends ConsumerStatefulWidget {
  final WorkoutSet set;
  final int setNumber;
  final ValueChanged<WorkoutSet> onChanged;
  final VoidCallback? onDelete;
  final VoidCallback? onComplete;
  final bool isCompleted;
  final bool isResting;

  const SetEditorWidget({
    super.key,
    required this.set,
    required this.setNumber,
    required this.onChanged,
    this.onDelete,
    this.onComplete,
    this.isCompleted = false,
    this.isResting = false,
  });

  @override
  ConsumerState<SetEditorWidget> createState() => _SetEditorWidgetState();
}

class _SetEditorWidgetState extends ConsumerState<SetEditorWidget> {
  late TextEditingController _weightController;
  late TextEditingController _repsController;
  late TextEditingController _durationController;
  late TextEditingController _distanceController;
  late TextEditingController _workTimeController;
  late TextEditingController _restTimeController;

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void didUpdateWidget(SetEditorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.set != widget.set) {
      _updateControllersFromSet();
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _durationController.dispose();
    _distanceController.dispose();
    _workTimeController.dispose();
    _restTimeController.dispose();
    super.dispose();
  }

  void _initializeControllers() {
    _weightController = TextEditingController();
    _repsController = TextEditingController();
    _durationController = TextEditingController();
    _distanceController = TextEditingController();
    _workTimeController = TextEditingController();
    _restTimeController = TextEditingController();

    _updateControllersFromSet();
  }

  void _updateControllersFromSet() {
    _weightController.text = widget.set.weight?.toStringAsFixed(1) ?? '';
    _repsController.text = widget.set.reps?.toString() ?? '';
    _durationController.text = widget.set.duration?.toString() ?? '';
    _distanceController.text = widget.set.distance?.toStringAsFixed(1) ?? '';
    _workTimeController.text = widget.set.workTime?.toString() ?? '';
    _restTimeController.text = widget.set.restTime?.toString() ?? '';
  }

  void _updateSet() {
    final updatedSet = widget.set.copyWith(
      weight: Value(_weightController.text.isNotEmpty
          ? double.tryParse(_weightController.text)
          : null),
      reps: Value(_repsController.text.isNotEmpty
          ? int.tryParse(_repsController.text)
          : null),
      duration: Value(_durationController.text.isNotEmpty
          ? int.tryParse(_durationController.text)
          : null),
      distance: Value(_distanceController.text.isNotEmpty
          ? double.tryParse(_distanceController.text)
          : null),
      workTime: Value(_workTimeController.text.isNotEmpty
          ? int.tryParse(_workTimeController.text)
          : null),
      restTime: Value(_restTimeController.text.isNotEmpty
          ? int.tryParse(_restTimeController.text)
          : null),
    );

    if (updatedSet != widget.set) {
      widget.onChanged(updatedSet);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.isCompleted
            ? Colors.green.withValues(alpha: 0.1)
            : widget.isResting
                ? Colors.orange.withValues(alpha: 0.1)
                : colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.isCompleted
              ? Colors.green.withValues(alpha: 0.3)
              : widget.isResting
                  ? Colors.orange.withValues(alpha: 0.3)
                  : colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              // Set number
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: widget.isCompleted
                      ? Colors.green
                      : widget.isResting
                          ? Colors.orange
                          : colorScheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    '${widget.setNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Set type and title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Set ${widget.setNumber}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _getSetTypeDisplay(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),

              // Actions
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!widget.isCompleted && widget.onComplete != null) ...[
                    IconButton.filled(
                      onPressed: widget.onComplete,
                      icon: const Icon(Icons.check),
                      tooltip: 'Complete Set',
                    ),
                  ],
                  if (widget.onDelete != null) ...[
                    const SizedBox(width: 4),
                    IconButton.filledTonal(
                      onPressed: widget.onDelete,
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Delete Set',
                    ),
                  ],
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Set fields based on type
          _buildSetFields(context),

          // Status indicator
          if (widget.isCompleted || widget.isResting) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  widget.isCompleted ? Icons.check_circle : Icons.hourglass_empty,
                  size: 16,
                  color: widget.isCompleted ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.isCompleted ? 'Completed' : 'Rest Period',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: widget.isCompleted ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSetFields(BuildContext context) {
    switch (widget.set.type.toLowerCase()) {
      case 'strength':
        return _buildStrengthFields(context);
      case 'cardio':
      case 'time_based':
        return _buildCardioFields(context);
      case 'hiit':
        return _buildHIITFields(context);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildStrengthFields(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _weightController,
            decoration: const InputDecoration(
              labelText: 'Weight (kg)',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _updateSet(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _repsController,
            decoration: const InputDecoration(
              labelText: 'Reps',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _updateSet(),
          ),
        ),
      ],
    );
  }

  Widget _buildCardioFields(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _durationController,
            decoration: const InputDecoration(
              labelText: 'Duration (sec)',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _updateSet(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextFormField(
            controller: _distanceController,
            decoration: const InputDecoration(
              labelText: 'Distance (m)',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _updateSet(),
          ),
        ),
      ],
    );
  }

  Widget _buildHIITFields(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _workTimeController,
                decoration: const InputDecoration(
                  labelText: 'Work Time (sec)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _updateSet(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                controller: _restTimeController,
                decoration: const InputDecoration(
                  labelText: 'Rest Time (sec)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onChanged: (_) => _updateSet(),
              ),
            ),
          ],
        ),
        if (widget.set.reps != null) ...[
          const SizedBox(height: 12),
          TextFormField(
            controller: _repsController,
            decoration: const InputDecoration(
              labelText: 'Rounds',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onChanged: (_) => _updateSet(),
          ),
        ],
      ],
    );
  }

  String _getSetTypeDisplay() {
    switch (widget.set.type.toLowerCase()) {
      case 'strength':
        return 'Strength Training';
      case 'cardio':
        return 'Cardio Exercise';
      case 'time_based':
        return 'Time Based';
      case 'hiit':
        return 'HIIT Training';
      default:
        return 'Exercise Set';
    }
  }
}