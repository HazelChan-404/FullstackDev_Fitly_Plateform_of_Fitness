import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/exercise_search_dialog.dart';

class WorkoutSessionScreen extends StatefulWidget {
  final String? routineName;

  const WorkoutSessionScreen({
    super.key,
    this.routineName,
  });

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  final List<WorkoutExercise> _exercises = [];
  bool _isPaused = false;
  Duration _elapsedTime = Duration.zero;
  Timer? _timer;
  final TextEditingController _workoutNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _workoutNameController.text = widget.routineName ?? _getDefaultWorkoutName();
    _startTimer();
  }

  String _getDefaultWorkoutName() {
    final now = DateTime.now();
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final dayName = weekdays[now.weekday - 1];
    return '$dayName Workout';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _workoutNameController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        setState(() {
          _elapsedTime = Duration(seconds: _elapsedTime.inSeconds + 1);
        });
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  Future<void> _addExercise() async {
    final Exercise? selectedExercise = await showDialog<Exercise>(
      context: context,
      builder: (context) => const ExerciseSearchDialog(),
    );

    if (selectedExercise != null) {
      setState(() {
        _exercises.add(WorkoutExercise(
          exercise: selectedExercise,
          sets: [
            // Add one empty set by default
            ExerciseSet(
              reps: 10,
              weight: 0,
              isCompleted: false,
            ),
          ],
        ));
      });
    }
  }

  void _removeExercise(int index) {
    setState(() {
      _exercises.removeAt(index);
    });
  }

  void _addSet(int exerciseIndex) {
    setState(() {
      final existingSets = _exercises[exerciseIndex].sets;
      // Copy values from previous set if one exists
      final previousSet = existingSets.isNotEmpty ? existingSets.last : null;

      _exercises[exerciseIndex].sets.add(ExerciseSet(
        reps: previousSet?.reps ?? 10,
        weight: previousSet?.weight ?? 0,
        isCompleted: false,
      ));
    });
  }

  void _removeSet(int exerciseIndex, int setIndex) {
    setState(() {
      _exercises[exerciseIndex].sets.removeAt(setIndex);
    });
  }

  void _toggleSetCompletion(int exerciseIndex, int setIndex) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].isCompleted =
          !_exercises[exerciseIndex].sets[setIndex].isCompleted;
    });
  }

  void _updateSetReps(int exerciseIndex, int setIndex, int reps) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].reps = reps;
    });
  }

  void _updateSetWeight(int exerciseIndex, int setIndex, double weight) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].weight = weight;
    });
  }

  Future<void> _finishWorkout() async {
    final result = await showDialog<Map<String, dynamic>?>(
      context: context,
      builder: (context) => _FinishWorkoutDialog(
        workoutName: _workoutNameController.text,
        elapsedTime: _elapsedTime,
        exercises: _exercises,
      ),
    );

    if (result != null && result['confirmed'] == true && mounted) {
      // Update workout name if changed
      if (result['workoutName'] != null) {
        _workoutNameController.text = result['workoutName'];
      }
      context.pop();
      // TODO: Save workout data to storage
    }
  }

  Future<void> _cancelWorkout() async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Workout'),
        content: const Text(
          'Are you sure you want to cancel this workout? All progress will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep Working Out'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Cancel Workout'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      context.pop();
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _cancelWorkout();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              Expanded(
                child: Text(
                  _workoutNameController.text,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _isPaused
                      ? Colors.orange.withOpacity(0.1)
                      : Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _isPaused ? Colors.orange : Colors.green,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  _formatDuration(_elapsedTime),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _isPaused ? Colors.orange : Colors.green,
                        fontFeatures: [const FontFeature.tabularFigures()],
                      ),
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            // Stats section (simplified, no timer/title)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.shade300,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatChip(
                    label: 'Exercises',
                    value: '${_exercises.length}',
                    icon: Icons.fitness_center,
                  ),
                  _StatChip(
                    label: 'Sets',
                    value: '${_exercises.fold<int>(0, (sum, ex) => sum + ex.sets.length)}',
                    icon: Icons.format_list_numbered,
                  ),
                  _StatChip(
                    label: 'Volume',
                    value: '${_calculateTotalVolume().toStringAsFixed(0)} kg',
                    icon: Icons.scale,
                  ),
                ],
              ),
            ),
            // Exercise list
            Expanded(
              child: _exercises.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.fitness_center,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No exercises yet',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap "Add Exercise" below to get started',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey.shade500,
                                ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: 16,
                        bottom: 80, // Extra space for bottom buttons
                      ),
                      itemCount: _exercises.length,
                      itemBuilder: (context, index) {
                        return _ExerciseCard(
                          exercise: _exercises[index],
                          exerciseIndex: index,
                          onRemove: () => _removeExercise(index),
                          onAddSet: () => _addSet(index),
                          onRemoveSet: (setIndex) => _removeSet(index, setIndex),
                          onToggleSet: (setIndex) => _toggleSetCompletion(index, setIndex),
                          onUpdateReps: (setIndex, reps) => _updateSetReps(index, setIndex, reps),
                          onUpdateWeight: (setIndex, weight) => _updateSetWeight(index, setIndex, weight),
                        );
                      },
                    ),
            ),
            // Bottom action buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Add Exercise button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: _addExercise,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Exercise'),
                        style: OutlinedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Cancel, Pause/Resume, Complete buttons
                    Row(
                      children: [
                        // Cancel button
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton(
                              onPressed: _cancelWorkout,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Pause/Resume button (middle)
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _togglePause,
                              icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
                              label: Text(_isPaused ? 'Resume' : 'Pause'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _isPaused ? Colors.green : Colors.orange,
                                side: BorderSide(
                                  color: _isPaused ? Colors.green : Colors.orange,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Complete button
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: FilledButton(
                              onPressed: _exercises.isEmpty ? null : _finishWorkout,
                              style: FilledButton.styleFrom(
                                backgroundColor: Colors.green.shade600,
                                disabledBackgroundColor: Colors.grey.shade300,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Complete'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateTotalVolume() {
    double total = 0;
    for (var exercise in _exercises) {
      for (var set in exercise.sets) {
        if (set.isCompleted) {
          total += set.weight * set.reps;
        }
      }
    }
    return total;
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 22, color: Colors.blue.shade700),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final WorkoutExercise exercise;
  final int exerciseIndex;
  final VoidCallback onRemove;
  final VoidCallback onAddSet;
  final Function(int) onRemoveSet;
  final Function(int) onToggleSet;
  final Function(int, int) onUpdateReps;
  final Function(int, double) onUpdateWeight;

  const _ExerciseCard({
    required this.exercise,
    required this.exerciseIndex,
    required this.onRemove,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onToggleSet,
    required this.onUpdateReps,
    required this.onUpdateWeight,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exercise header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.exercise.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              exercise.exercise.category,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            exercise.exercise.equipment,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey.shade600,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red,
                  onPressed: onRemove,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Sets header
            if (exercise.sets.isNotEmpty) ...[
              Row(
                children: [
                  const SizedBox(width: 40),
                  Expanded(
                    child: Text(
                      'Reps',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Weight (kg)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade600,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
              const SizedBox(height: 8),
            ],
            // Sets list
            ...List.generate(exercise.sets.length, (setIndex) {
              final set = exercise.sets[setIndex];
              return _SetRow(
                setNumber: setIndex + 1,
                set: set,
                onToggle: () => onToggleSet(setIndex),
                onRemove: () => onRemoveSet(setIndex),
                onUpdateReps: (reps) => onUpdateReps(setIndex, reps),
                onUpdateWeight: (weight) => onUpdateWeight(setIndex, weight),
              );
            }),
            const SizedBox(height: 8),
            // Add set button
            OutlinedButton.icon(
              onPressed: onAddSet,
              icon: const Icon(Icons.add),
              label: const Text('Add Set'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 40),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  final int setNumber;
  final ExerciseSet set;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final Function(int) onUpdateReps;
  final Function(double) onUpdateWeight;

  const _SetRow({
    required this.setNumber,
    required this.set,
    required this.onToggle,
    required this.onRemove,
    required this.onUpdateReps,
    required this.onUpdateWeight,
  });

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
          // Reps input
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: set.isCompleted ? Colors.green.withOpacity(0.1) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, size: 16),
                    onPressed: set.reps > 1 ? () => onUpdateReps(set.reps - 1) : null,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                  Text(
                    '${set.reps}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          decoration: set.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, size: 16),
                    onPressed: () => onUpdateReps(set.reps + 1),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Weight input
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: set.isCompleted ? Colors.green.withOpacity(0.1) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove, size: 16),
                    onPressed: set.weight > 0 ? () => onUpdateWeight(set.weight - 2.5) : null,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                  Text(
                    set.weight % 1 == 0 ? '${set.weight.toInt()}' : '${set.weight}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          decoration: set.isCompleted ? TextDecoration.lineThrough : null,
                        ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add, size: 16),
                    onPressed: () => onUpdateWeight(set.weight + 2.5),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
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

class WorkoutExercise {
  final Exercise exercise;
  final List<ExerciseSet> sets;

  WorkoutExercise({
    required this.exercise,
    required this.sets,
  });
}

class ExerciseSet {
  int reps;
  double weight;
  bool isCompleted;

  ExerciseSet({
    required this.reps,
    required this.weight,
    required this.isCompleted,
  });
}

class _FinishWorkoutDialog extends StatefulWidget {
  final String workoutName;
  final Duration elapsedTime;
  final List<WorkoutExercise> exercises;

  const _FinishWorkoutDialog({
    required this.workoutName,
    required this.elapsedTime,
    required this.exercises,
  });

  @override
  State<_FinishWorkoutDialog> createState() => _FinishWorkoutDialogState();
}

class _FinishWorkoutDialogState extends State<_FinishWorkoutDialog> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.workoutName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  double _calculateTotalVolume() {
    double total = 0;
    for (var exercise in widget.exercises) {
      for (var set in exercise.sets) {
        if (set.isCompleted) {
          total += set.weight * set.reps;
        }
      }
    }
    return total;
  }

  int _getTotalSets() {
    return widget.exercises.fold<int>(0, (sum, ex) => sum + ex.sets.length);
  }

  int _getCompletedSets() {
    return widget.exercises.fold<int>(
      0,
      (sum, ex) => sum + ex.sets.where((s) => s.isCompleted).length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final dialogWidth = screenSize.width * 0.8;
    final dialogHeight = screenSize.height * 0.75;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: dialogWidth,
        height: dialogHeight,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade600, size: 32),
                      const SizedBox(width: 12),
                      Text(
                        'Workout Complete!',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Editable workout name
                  TextField(
                    controller: _nameController,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    decoration: InputDecoration(
                      labelText: 'Workout Name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            // Summary stats
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SummaryStatCard(
                    icon: Icons.timer,
                    label: 'Duration',
                    value: _formatDuration(widget.elapsedTime),
                    color: Colors.blue,
                  ),
                  _SummaryStatCard(
                    icon: Icons.fitness_center,
                    label: 'Exercises',
                    value: '${widget.exercises.length}',
                    color: Colors.purple,
                  ),
                  _SummaryStatCard(
                    icon: Icons.format_list_numbered,
                    label: 'Sets',
                    value: '${_getCompletedSets()}/${_getTotalSets()}',
                    color: Colors.orange,
                  ),
                  _SummaryStatCard(
                    icon: Icons.scale,
                    label: 'Volume',
                    value: '${_calculateTotalVolume().toStringAsFixed(0)} kg',
                    color: Colors.green,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Exercise list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: widget.exercises.length,
                itemBuilder: (context, index) {
                  final exercise = widget.exercises[index];
                  final completedSets = exercise.sets.where((s) => s.isCompleted).length;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.fitness_center,
                                color: Colors.blue.shade600,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  exercise.exercise.name,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$completedSets/${exercise.sets.length} sets',
                                  style: TextStyle(
                                    color: Colors.green.shade700,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...exercise.sets.asMap().entries.map((entry) {
                            final setIndex = entry.key;
                            final set = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(left: 28, top: 4),
                              child: Row(
                                children: [
                                  Icon(
                                    set.isCompleted ? Icons.check_circle : Icons.circle_outlined,
                                    size: 16,
                                    color: set.isCompleted ? Colors.green : Colors.grey,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Set ${setIndex + 1}: ${set.reps} reps @ ${set.weight} kg',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      decoration: set.isCompleted ? null : TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                border: Border(
                  top: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Continue Workout'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pop(context, {
                          'confirmed': true,
                          'workoutName': _nameController.text,
                        });
                      },
                      icon: const Icon(Icons.check),
                      label: const Text('Finish Workout'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green.shade600,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
      ],
    );
  }
}
