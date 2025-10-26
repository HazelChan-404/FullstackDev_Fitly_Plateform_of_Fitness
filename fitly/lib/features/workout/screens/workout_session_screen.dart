import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/workout_providers.dart';
import '../../../providers/database_providers.dart';
import '../../../features/main/providers/workout_metrics_provider.dart';
import '../../../features/main/providers/today_workouts_provider.dart';
import '../widgets/exercise_search_dialog.dart';
import '../widgets/bodyweight_set_row.dart';
import '../widgets/interval_set_row.dart';
import '../../../database/app_database.dart';
import '../../../models/exercise.dart' as exercise_model;

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  final String? routineName;

  const WorkoutSessionScreen({
    super.key,
    this.routineName,
  });

  @override
  ConsumerState<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  final List<WorkoutExercise> _exercises = [];
  bool _isPaused = false;
  Duration _elapsedTime = Duration.zero;
  Timer? _timer;
  final TextEditingController _workoutNameController = TextEditingController();
  String? _activeWorkoutId; // Track workout ID for saving
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _workoutNameController.text = widget.routineName ?? _getDefaultWorkoutName();
    _initializeWorkout();
    _startTimer();
  }

  Future<void> _initializeWorkout() async {
    try {
      final workoutManager = ref.read(workoutManagerProvider);
      final userId = ref.read(currentUserIdProvider) ?? 'user123';

      // Check for existing active workout or create new one
      var activeWorkout = await workoutManager.getActiveWorkout(userId);
      activeWorkout ??= await workoutManager.createWorkout(userId);

      setState(() {
        _activeWorkoutId = activeWorkout!.id;
        _workoutNameController.text = activeWorkout.name;
      });
    } catch (e) {
      debugPrint('Error initializing workout: $e');
    }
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
    final exercise_model.Exercise? selectedExercise = await showDialog<exercise_model.Exercise>(
      context: context,
      builder: (context) => const ExerciseSearchDialog(),
    );

    if (selectedExercise != null && _activeWorkoutId != null) {
      try {
        // Update UI state - DON'T save to database yet, only save when workout is completed
        setState(() {
          // Determine the default set based on exercise type
          final exerciseType = exercise_model.ExerciseType.fromJson(selectedExercise.exerciseType);
          ExerciseSet defaultSet;
          switch (exerciseType) {
            case exercise_model.ExerciseType.cardio:
              defaultSet = ExerciseSet(
                reps: 1,
                weight: 0,
                isCompleted: false,
                duration: 30.0, // Default 30 minutes
                calories: 200, // Default 200 calories
              );
              break;
            case exercise_model.ExerciseType.hiit:
              defaultSet = ExerciseSet(
                reps: 1,
                weight: 0,
                isCompleted: false,
                rounds: 3,
                workDuration: 30.0, // 30 seconds work
                restDuration: 15.0, // 15 seconds rest
              );
              break;
            case exercise_model.ExerciseType.bodyweight:
              defaultSet = ExerciseSet(
                reps: 10,
                weight: 0,
                isCompleted: false,
              );
              break;
            case exercise_model.ExerciseType.strength:
            default:
              defaultSet = ExerciseSet(
                reps: 10,
                weight: 0,
                isCompleted: false,
              );
              break;
          }

          // Create a hybrid exercise object that has both database and UI properties
          final hybridExercise = HybridExercise(
            id: selectedExercise.id,
            name: selectedExercise.name,
            category: selectedExercise.category,
            equipment: selectedExercise.equipment ?? 'None',
            type: exerciseType,
          );

          _exercises.add(WorkoutExercise(
            exercise: hybridExercise,
            sets: [defaultSet],
            exerciseEntryId: null, // Don't set database ID until workout is completed
          ));
        });
      } catch (e) {
        debugPrint('Error adding exercise: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to add exercise: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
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
      final exerciseType = _exercises[exerciseIndex].exercise.type;

      // Create set based on exercise type
      switch (exerciseType) {
        case exercise_model.ExerciseType.cardio:
          _exercises[exerciseIndex].sets.add(ExerciseSet(
            reps: 1,
            weight: 0,
            isCompleted: false,
            duration: previousSet?.duration ?? 30.0,
            calories: previousSet?.calories ?? 200,
          ));
          break;
        case exercise_model.ExerciseType.hiit:
          _exercises[exerciseIndex].sets.add(ExerciseSet(
            reps: 1,
            weight: 0,
            isCompleted: false,
            rounds: previousSet?.rounds ?? 3,
            workDuration: previousSet?.workDuration ?? 30.0,
            restDuration: previousSet?.restDuration ?? 15.0,
          ));
          break;
        case exercise_model.ExerciseType.bodyweight:
          _exercises[exerciseIndex].sets.add(ExerciseSet(
            reps: previousSet?.reps ?? 10,
            weight: 0,
            isCompleted: false,
          ));
          break;
        case exercise_model.ExerciseType.strength:
        default:
          _exercises[exerciseIndex].sets.add(ExerciseSet(
            reps: previousSet?.reps ?? 10,
            weight: previousSet?.weight ?? 0,
            isCompleted: false,
          ));
          break;
      }
    });
  }

  void _removeSet(int exerciseIndex, int setIndex) {
    setState(() {
      _exercises[exerciseIndex].sets.removeAt(setIndex);
    });
  }

  void _toggleSetCompletion(int exerciseIndex, int setIndex) async {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].isCompleted =
          !_exercises[exerciseIndex].sets[setIndex].isCompleted;
    });

    // Update exercise entry completion in database
    if (_exercises[exerciseIndex].exerciseEntryId != null) {
      try {
        final workoutManager = ref.read(workoutManagerProvider);
        final exerciseEntryId = _exercises[exerciseIndex].exerciseEntryId!;
        
        // Get all sets for this exercise entry to check completion status
        final database = ref.read(databaseProvider);
        final allSets = await database.workoutSetDao.getExerciseEntrySets(exerciseEntryId);
        final completedSets = allSets.where((s) => s.completed).length;
        
        // Update exercise entry completion based on whether any sets are completed
        if (completedSets > 0) {
          // Mark the specific set as completed in database
          final set = _exercises[exerciseIndex].sets[setIndex];
          final workoutSets = await database.workoutSetDao.getExerciseEntrySets(exerciseEntryId);
          final matchingSet = workoutSets.isNotEmpty ? workoutSets[setIndex] : null;
          
          if (matchingSet != null) {
            await workoutManager.completeSet(matchingSet.id);
          }
        }
      } catch (e) {
        debugPrint('Error updating exercise completion: $e');
      }
    }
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

  void _updateSetDuration(int exerciseIndex, int setIndex, double? duration) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].duration = duration;
    });
  }

  void _updateSetCalories(int exerciseIndex, int setIndex, int? calories) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].calories = calories;
    });
  }

  void _updateSetRounds(int exerciseIndex, int setIndex, int? rounds) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].rounds = rounds;
    });
  }

  void _updateSetWorkDuration(int exerciseIndex, int setIndex, double? duration) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].workDuration = duration;
    });
  }

  void _updateSetRestDuration(int exerciseIndex, int setIndex, double? duration) {
    setState(() {
      _exercises[exerciseIndex].sets[setIndex].restDuration = duration;
    });
  }

  Future<void> _finishWorkout() async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      PageRouteBuilder<Map<String, dynamic>>(
        pageBuilder: (context, animation, secondaryAnimation) => _FinishWorkoutDialog(
          workoutName: _workoutNameController.text,
          elapsedTime: _elapsedTime,
          exercises: _exercises,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 1.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          );
        },
      ),
    );

    if (result != null && result['confirmed'] == true && mounted) {
      setState(() => _isSaving = true);

      try {
        // Get the final workout name from dialog
        final finalWorkoutName = result['workoutName'] as String?;
        debugPrint('🏋️ Final workout name from dialog: $finalWorkoutName');
        debugPrint('🏋️ Current workout name in controller: ${_workoutNameController.text}');
        
        if (finalWorkoutName != null && finalWorkoutName.isNotEmpty) {
          // Update the controller and database with the final name
          _workoutNameController.text = finalWorkoutName;
          
          if (_activeWorkoutId != null) {
            final workoutManager = ref.read(workoutManagerProvider);
            debugPrint('🏋️ Updating workout name in database: $_activeWorkoutId -> "$finalWorkoutName"');
            await workoutManager.updateWorkoutName(_activeWorkoutId!, finalWorkoutName);
            debugPrint('🏋️ Workout name updated successfully');
          }
        }

        // Save workout to database
        await _saveWorkoutToDatabase();

        // Invalidate workout history provider to refresh UI
        ref.invalidate(workoutHistoryProvider);

        // Invalidate workout metrics provider to refresh metrics on Main tab
        ref.invalidate(workoutMetricsProvider);

        // Invalidate today's workouts providers to refresh Home tab
        ref.invalidate(todayWorkoutsProvider);
        ref.invalidate(todayCaloriesProvider);
        ref.invalidate(todayWorkoutStatsProvider);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Workout saved successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          context.pop();
        }
      } catch (e) {
        debugPrint('❌ Error finishing workout: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to save workout: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isSaving = false);
        }
      }
    }
  }

  Future<void> _saveWorkoutToDatabase() async {
    if (_activeWorkoutId == null) {
      throw Exception('No active workout to save');
    }

    final workoutManager = ref.read(workoutManagerProvider);

    // First save all exercises to database (only when workout is completed)
    for (int i = 0; i < _exercises.length; i++) {
      final workoutExercise = _exercises[i];
      
      // Save exercise to database and get the exercise entry ID
      final exerciseEntry = await workoutManager.addExerciseToWorkout(
        _activeWorkoutId!,
        workoutExercise.exercise.id,
      );
      
      // Update the exercise with the database ID
      _exercises[i] = WorkoutExercise(
        exercise: workoutExercise.exercise,
        sets: workoutExercise.sets,
        exerciseEntryId: exerciseEntry.id,
      );
    }

    // Now save all sets for each exercise
    for (final workoutExercise in _exercises) {
      if (workoutExercise.exerciseEntryId == null) continue;

      // Add each set
      for (final set in workoutExercise.sets) {
        if (!set.isCompleted) continue; // Only save completed sets

        // Determine set type based on exercise
        String setType = 'strength';
        if (workoutExercise.exercise.type == exercise_model.ExerciseType.cardio) {
          setType = 'cardio';
        } else if (workoutExercise.exercise.type == exercise_model.ExerciseType.hiit) {
          setType = 'hiit';
        } else if (workoutExercise.exercise.type == exercise_model.ExerciseType.bodyweight) {
          setType = 'bodyweight';
        }

        // Add set with appropriate parameters
        final workoutSet = await workoutManager.addSetToExerciseEntry(
          workoutExercise.exerciseEntryId!,
          weight: set.weight,
          reps: set.reps,
          duration: set.duration?.toInt(),
          workTime: set.workDuration?.toInt(),
          restTime: set.restDuration?.toInt(),
          setType: setType,
        );

        // Mark as completed
        await workoutManager.completeSet(workoutSet.id);
      }
    }

    // Complete the workout
    await workoutManager.completeWorkout(
      _activeWorkoutId!,
      notes: null,
    );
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
      // Discard the workout in database
      if (_activeWorkoutId != null) {
        try {
          final workoutManager = ref.read(workoutManagerProvider);
          await workoutManager.discardWorkout(_activeWorkoutId!);
        } catch (e) {
          debugPrint('Error discarding workout: $e');
        }
      }

      if (mounted) {
        context.pop();
      }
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

  // NOTE: Old exercise matching logic removed - now using direct database lookup
  // These methods are no longer needed since we use the database as single source of truth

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
          title: Text(
            _workoutNameController.text,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: Column(
          children: [
            // Stats section (simplified, no timer/title)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.blue.shade200,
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
            // Exercise list - Compact Table Layout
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
                  : Column(
                      children: [
                        // Table Header
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                            border: Border(
                              bottom: BorderSide(
                                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(width: 40), // Exercise number
                              Expanded(
                                flex: 3,
                                child: Text(
                                  'Exercise',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Sets',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'Details',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                              SizedBox(
                                width: 80,
                                child: Text(
                                  'Duration',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(width: 40), // Actions
                            ],
                          ),
                        ),
                        // Exercise Rows - Table Style
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.only(
                              bottom: 80, // Extra space for bottom buttons
                            ),
                            itemCount: _exercises.length,
                            itemBuilder: (context, index) {
                              return _CompactExerciseRow(
                                exercise: _exercises[index],
                                exerciseIndex: index,
                                onRemove: () => _removeExercise(index),
                                onAddSet: () => _addSet(index),
                                onRemoveSet: (setIndex) => _removeSet(index, setIndex),
                                onToggleSet: (setIndex) => _toggleSetCompletion(index, setIndex),
                                onUpdateReps: (setIndex, reps) => _updateSetReps(index, setIndex, reps),
                                onUpdateWeight: (setIndex, weight) => _updateSetWeight(index, setIndex, weight),
                                onUpdateDuration: (setIndex, duration) => _updateSetDuration(index, setIndex, duration),
                                onUpdateCalories: (setIndex, calories) => _updateSetCalories(index, setIndex, calories),
                                onUpdateRounds: (setIndex, rounds) => _updateSetRounds(index, setIndex, rounds),
                                onUpdateWorkDuration: (setIndex, duration) => _updateSetWorkDuration(index, setIndex, duration),
                                onUpdateRestDuration: (setIndex, duration) => _updateSetRestDuration(index, setIndex, duration),
                              );
                            },
                          ),
                        ),
                      ],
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
  final Function(int, double?) onUpdateDuration;
  final Function(int, int?) onUpdateCalories;
  final Function(int, int?) onUpdateRounds;
  final Function(int, double?) onUpdateWorkDuration;
  final Function(int, double?) onUpdateRestDuration;

  const _ExerciseCard({
    required this.exercise,
    required this.exerciseIndex,
    required this.onRemove,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onToggleSet,
    required this.onUpdateReps,
    required this.onUpdateWeight,
    required this.onUpdateDuration,
    required this.onUpdateCalories,
    required this.onUpdateRounds,
    required this.onUpdateWorkDuration,
    required this.onUpdateRestDuration,
  });

  // Static method to format equipment text
  static String _formatEquipment(String? equipment) {
    if (equipment == null || equipment.isEmpty || equipment == 'None') {
      return 'None';
    }
    
    // Try to parse as JSON array
    try {
      // Remove brackets and quotes, split by comma
      if (equipment.startsWith('[') && equipment.endsWith(']')) {
        final cleanEquipment = equipment.substring(1, equipment.length - 1);
        final items = cleanEquipment.split(',').map((item) => 
          item.trim().replaceAll('"', '').replaceAll("'", '')
        ).where((item) => item.isNotEmpty).toList();
        
        if (items.isNotEmpty) {
          return items.join(', ');
        }
      }
    } catch (e) {
      debugPrint('Error parsing equipment: $e');
    }
    
    // If parsing fails, return as is
    return equipment;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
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
                          Flexible(
                            child: Container(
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
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              _formatEquipment(exercise.exercise.equipment),
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey.shade600,
                                  ),
                              overflow: TextOverflow.ellipsis,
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
            const SizedBox(height: 12),
            // Sets header (only for strength exercises)
            if (exercise.sets.isNotEmpty && exercise.exercise.type == exercise_model.ExerciseType.strength) ...[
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
                  SizedBox(
                    width: 70,
                    child: Text(
                      'Subtotal',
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
              final exerciseType = exercise.exercise.type;

              // Render different set row based on exercise type
              Widget setWidget;
              switch (exerciseType) {
                case exercise_model.ExerciseType.hiit:
                  // HIIT interval set
                  setWidget = IntervalSetRow(
                    key: ValueKey('${exerciseIndex}_hiit_$setIndex'),
                    setNumber: setIndex + 1,
                    set: set,
                    onToggle: () => onToggleSet(setIndex),
                    onRemove: () => onRemoveSet(setIndex),
                    onUpdateRounds: (rounds) => onUpdateRounds(setIndex, rounds),
                    onUpdateWorkDuration: (duration) => onUpdateWorkDuration(setIndex, duration),
                    onUpdateRestDuration: (duration) => onUpdateRestDuration(setIndex, duration),
                  );
                  break;
                case exercise_model.ExerciseType.cardio:
                  // Cardio set
                  setWidget = _CardioSetRow(
                    key: ValueKey('${exerciseIndex}_cardio_$setIndex'),
                    setNumber: setIndex + 1,
                    set: set,
                    onToggle: () => onToggleSet(setIndex),
                    onRemove: () => onRemoveSet(setIndex),
                    onUpdateDuration: (duration) => onUpdateDuration(setIndex, duration),
                    onUpdateCalories: (calories) => onUpdateCalories(setIndex, calories),
                  );
                  break;
                case exercise_model.ExerciseType.bodyweight:
                  // Bodyweight set (reps only)
                  setWidget = BodyweightSetRow(
                    key: ValueKey('${exerciseIndex}_bodyweight_$setIndex'),
                    setNumber: setIndex + 1,
                    set: set,
                    onToggle: () => onToggleSet(setIndex),
                    onRemove: () => onRemoveSet(setIndex),
                    onUpdateReps: (reps) => onUpdateReps(setIndex, reps),
                  );
                  break;
                case exercise_model.ExerciseType.strength:
                default:
                  // Strength/Resistance set (reps + weight)
                  setWidget = _SetRow(
                    key: ValueKey('${exerciseIndex}_strength_$setIndex'),
                    setNumber: setIndex + 1,
                    set: set,
                    onToggle: () => onToggleSet(setIndex),
                    onRemove: () => onRemoveSet(setIndex),
                    onUpdateReps: (reps) => onUpdateReps(setIndex, reps),
                    onUpdateWeight: (weight) => onUpdateWeight(setIndex, weight),
                  );
                  break;
              }
              return setWidget;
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

class _SetRow extends StatefulWidget {
  final int setNumber;
  final ExerciseSet set;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final Function(int) onUpdateReps;
  final Function(double) onUpdateWeight;

  const _SetRow({
    Key? key,
    required this.setNumber,
    required this.set,
    required this.onToggle,
    required this.onRemove,
    required this.onUpdateReps,
    required this.onUpdateWeight,
  }) : super(key: key);

  @override
  State<_SetRow> createState() => _SetRowState();
}

class _SetRowState extends State<_SetRow> {
  late TextEditingController _repsController;
  late TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    _repsController = TextEditingController(text: widget.set.reps.toString());
    _weightController = TextEditingController(
      text: widget.set.weight % 1 == 0 
        ? widget.set.weight.toInt().toString()
        : widget.set.weight.toString(),
    );
  }

  @override
  void dispose() {
    _repsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _onRepsChanged(String value) {
    final newValue = int.tryParse(value) ?? widget.set.reps;
    if (newValue > 0) {
      widget.onUpdateReps(newValue);
    }
  }

  void _onWeightChanged(String value) {
    final newValue = double.tryParse(value) ?? widget.set.weight;
    if (newValue >= 0) {
      widget.onUpdateWeight(newValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4), // Reduced spacing
      child: Row(
        children: [
          // Set number and checkbox - increased width
          SizedBox(
            width: 48,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Checkbox(
                  value: widget.set.isCompleted,
                  onChanged: (_) => widget.onToggle(),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ],
            ),
          ),
          // Reps input
          Expanded(
            flex: 2,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: widget.set.isCompleted ? Colors.green.shade50 : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _repsController,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  decoration: widget.set.isCompleted ? TextDecoration.lineThrough : null,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  hintText: 'Reps',
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                onChanged: _onRepsChanged,
                enabled: !widget.set.isCompleted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Weight input
          Expanded(
            flex: 2,
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: widget.set.isCompleted ? Colors.green.shade50 : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: TextField(
                controller: _weightController,
                textAlign: TextAlign.center,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  decoration: widget.set.isCompleted ? TextDecoration.lineThrough : null,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  hintText: 'Weight',
                  hintStyle: TextStyle(color: Colors.grey),
                  suffixText: 'kg',
                  suffixStyle: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                onChanged: _onWeightChanged,
                enabled: !widget.set.isCompleted,
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Subtotal (reps x weight)
          SizedBox(
            width: 60,
            child: Text(
              '${(widget.set.reps * widget.set.weight).toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          // Remove set button
          SizedBox(
            width: 32,
            child: IconButton(
              icon: const Icon(Icons.close, size: 16),
              onPressed: widget.onRemove,
              color: Colors.grey.shade600,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ),
        ],
      ),
    );
  }
}

// Hybrid exercise class that combines database Exercise properties with ExerciseType
class HybridExercise {
  final String id;
  final String name;
  final String category;
  final String equipment;
  final exercise_model.ExerciseType type;

  HybridExercise({
    required this.id,
    required this.name,
    required this.category,
    required this.equipment,
    required this.type,
  });
}

class WorkoutExercise {
  final HybridExercise exercise;
  final List<ExerciseSet> sets;
  final String? exerciseEntryId; // Database exercise entry ID

  WorkoutExercise({
    required this.exercise,
    required this.sets,
    this.exerciseEntryId,
  });
}

class ExerciseSet {
  int reps;
  double weight;
  bool isCompleted;
  // Cardio-specific metrics
  double? duration; // in minutes
  int? calories;
  Duration? currentTimer; // Current timer for active cardio session
  // HIIT/Circuit-specific metrics
  int? rounds; // number of rounds
  double? workDuration; // work period in seconds
  double? restDuration; // rest period in seconds

  ExerciseSet({
    required this.reps,
    required this.weight,
    required this.isCompleted,
    this.duration,
    this.calories,
    this.currentTimer,
    this.rounds,
    this.workDuration,
    this.restDuration,
  });

  bool get isCardio => duration != null && calories != null;
  bool get isInterval => rounds != null && workDuration != null;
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

  bool _hasCardioExercises() {
    return widget.exercises.any((exercise) =>
      exercise.exercise.category.toLowerCase() == 'cardio' &&
      exercise.sets.any((set) => set.isCompleted)
    );
  }

  double _getTotalCardioDuration() {
    double total = 0;
    for (var exercise in widget.exercises) {
      if (exercise.exercise.category.toLowerCase() == 'cardio') {
        for (var set in exercise.sets) {
          if (set.isCompleted && set.duration != null) {
            total += set.duration!;
          }
        }
      }
    }
    return total;
  }


  int _getTotalCardioCalories() {
    int total = 0;
    for (var exercise in widget.exercises) {
      if (exercise.exercise.category.toLowerCase() == 'cardio') {
        for (var set in exercise.sets) {
          if (set.isCompleted && set.calories != null) {
            total += set.calories!;
          }
        }
      }
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Workout Complete!',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.green.shade50,
        foregroundColor: Colors.green.shade700,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Header with workout name
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              border: Border(
                bottom: BorderSide(color: Colors.green.shade200, width: 1),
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
                      'Great job! Workout completed!',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                  decoration: InputDecoration(
                    labelText: 'Workout Name',
                    labelStyle: TextStyle(color: Colors.grey.shade700),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.blue.shade400),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Summary stats with improved background
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade200, width: 1),
            ),
            child: Column(
              children: [
                Text(
                  'Workout Summary',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade700,
                      ),
                ),
                const SizedBox(height: 16),
                Row(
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
                // Add cardio metrics if there are cardio exercises
                if (_hasCardioExercises()) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _SummaryStatCard(
                        icon: Icons.timer,
                        label: 'Cardio Time',
                        value: '${_getTotalCardioDuration().toStringAsFixed(0)} min',
                        color: Colors.pink,
                      ),
                      _SummaryStatCard(
                        icon: Icons.local_fire_department,
                        label: 'Calories',
                        value: '${_getTotalCardioCalories()}',
                        color: Colors.red,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const Divider(height: 1),
          // Exercise list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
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
                                Expanded(
                                  child: Text(
                                    set.isCardio
                                        ? 'Duration: ${set.duration?.toStringAsFixed(0)} min | Calories: ${set.calories}'
                                        : 'Set ${setIndex + 1}: ${set.reps} reps @ ${set.weight} kg',
                                    style: TextStyle(
                                      color: Colors.grey.shade700,
                                      decoration: set.isCompleted ? null : TextDecoration.lineThrough,
                                    ),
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
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(
                top: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Continue Workout'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.blue.shade600,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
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
          ),
        ],
      ),
    );
  }
}

class _CardioSetRow extends StatefulWidget {
  final int setNumber;
  final ExerciseSet set;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final Function(double?) onUpdateDuration;
  final Function(int?) onUpdateCalories;

  const _CardioSetRow({
    Key? key,
    required this.setNumber,
    required this.set,
    required this.onToggle,
    required this.onRemove,
    required this.onUpdateDuration,
    required this.onUpdateCalories,
  }) : super(key: key);

  @override
  State<_CardioSetRow> createState() => _CardioSetRowState();
}

class _CardioSetRowState extends State<_CardioSetRow> {
  Timer? _timer;
  Duration _currentDuration = Duration.zero;
  bool _isTimerRunning = false;
  late TextEditingController _durationController;
  late TextEditingController _caloriesController;

  @override
  void initState() {
    super.initState();
    _durationController = TextEditingController(
      text: (widget.set.duration ?? 0).toStringAsFixed(0),
    );
    _caloriesController = TextEditingController(
      text: (widget.set.calories ?? 0).toString(),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _durationController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  void _toggleTimer() {
    setState(() {
      _isTimerRunning = !_isTimerRunning;
    });

    if (_isTimerRunning) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _currentDuration = Duration(seconds: _currentDuration.inSeconds + 1);
          // Update the set duration in real-time
          final newDuration = _currentDuration.inMinutes.toDouble();
          widget.onUpdateDuration(newDuration);
          _durationController.text = newDuration.toStringAsFixed(0);
        });
      });
    } else {
      _timer?.cancel();
    }
  }

  void _onDurationChanged(String value) {
    final newValue = double.tryParse(value) ?? 0;
    if (newValue >= 0) {
      widget.onUpdateDuration(newValue);
      // Update timer display if not running
      if (!_isTimerRunning) {
        setState(() {
          _currentDuration = Duration(minutes: newValue.toInt());
        });
      }
    }
  }

  void _onCaloriesChanged(String value) {
    final newValue = int.tryParse(value) ?? 0;
    if (newValue >= 0) {
      widget.onUpdateCalories(newValue);
    }
  }

  String _formatTimer(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timer display
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.pink.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.pink.shade200, width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.timer, color: Colors.pink.shade600, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      _formatTimer(_currentDuration),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.pink.shade700,
                            fontFeatures: [const FontFeature.tabularFigures()],
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: ElevatedButton.icon(
                        onPressed: _toggleTimer,
                        icon: Icon(_isTimerRunning ? Icons.pause : Icons.play_arrow),
                        label: Text(_isTimerRunning ? 'Pause' : 'Start'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _isTimerRunning ? Colors.orange : Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          _timer?.cancel();
                          setState(() {
                            _isTimerRunning = false;
                            _currentDuration = Duration.zero;
                          });
                          widget.onUpdateDuration(0.0);
                          _durationController.text = '0';
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey.shade600,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Duration and Calories row with keyboard input
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                // Checkbox
                SizedBox(
                  width: 40,
                  child: Checkbox(
                    value: widget.set.isCompleted,
                    onChanged: (_) => widget.onToggle(),
                  ),
                ),
                // Duration input with keyboard
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.set.isCompleted ? Colors.green.shade50 : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      controller: _durationController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        decoration: widget.set.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        hintText: 'Min',
                        hintStyle: TextStyle(color: Colors.grey),
                        suffixText: 'min',
                        suffixStyle: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      onChanged: _onDurationChanged,
                      enabled: !widget.set.isCompleted,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Calories input with keyboard
                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: widget.set.isCompleted ? Colors.green.shade50 : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: TextField(
                      controller: _caloriesController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        decoration: widget.set.isCompleted ? TextDecoration.lineThrough : null,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        hintText: 'Cal',
                        hintStyle: TextStyle(color: Colors.grey),
                        suffixText: 'cal',
                        suffixStyle: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                      onChanged: _onCaloriesChanged,
                      enabled: !widget.set.isCompleted,
                    ),
                  ),
                ),
                // Remove set button
                SizedBox(
                  width: 40,
                  child: IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: widget.onRemove,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactExerciseRow extends StatelessWidget {
  final WorkoutExercise exercise;
  final int exerciseIndex;
  final VoidCallback onRemove;
  final VoidCallback onAddSet;
  final Function(int) onRemoveSet;
  final Function(int) onToggleSet;
  final Function(int, int) onUpdateReps;
  final Function(int, double) onUpdateWeight;
  final Function(int, double?) onUpdateDuration;
  final Function(int, int?) onUpdateCalories;
  final Function(int, int?) onUpdateRounds;
  final Function(int, double?) onUpdateWorkDuration;
  final Function(int, double?) onUpdateRestDuration;

  const _CompactExerciseRow({
    required this.exercise,
    required this.exerciseIndex,
    required this.onRemove,
    required this.onAddSet,
    required this.onRemoveSet,
    required this.onToggleSet,
    required this.onUpdateReps,
    required this.onUpdateWeight,
    required this.onUpdateDuration,
    required this.onUpdateCalories,
    required this.onUpdateRounds,
    required this.onUpdateWorkDuration,
    required this.onUpdateRestDuration,
  });

  // Static method to format equipment text
  static String _formatEquipment(String? equipment) {
    if (equipment == null || equipment.isEmpty || equipment == 'None') {
      return 'None';
    }
    
    // Try to parse as JSON array
    try {
      // Remove brackets and quotes, split by comma
      if (equipment.startsWith('[') && equipment.endsWith(']')) {
        final cleanEquipment = equipment.substring(1, equipment.length - 1);
        final items = cleanEquipment.split(',').map((item) => 
          item.trim().replaceAll('"', '').replaceAll("'", '')
        ).where((item) => item.isNotEmpty).toList();
        
        if (items.isNotEmpty) {
          return items.join(', ');
        }
      }
    } catch (e) {
      debugPrint('Error parsing equipment: $e');
    }
    
    // If parsing fails, return as is
    return equipment;
  }

  String _getCompactSetDetails(List<ExerciseSet> sets) {
    if (sets.isEmpty) return 'No sets';
    
    // Get representative set info
    final firstSet = sets.first;
    final parts = <String>[];
    
    if (sets.length > 1) {
      parts.add('${sets.length} sets');
    }
    
    if (firstSet.weight != null && firstSet.weight! > 0) {
      parts.add('${firstSet.weight!.toStringAsFixed(0)}kg');
    }
    if (firstSet.reps != null && firstSet.reps! > 0) {
      parts.add('${firstSet.reps} reps');
    }
    if (firstSet.duration != null && firstSet.duration! > 0) {
      parts.add('Duration ${firstSet.duration}s');
    }
    
    return parts.isEmpty ? 'No data' : parts.join(' • ');
  }

  String _getTotalDuration() {
    double totalMinutes = 0;
    for (var set in exercise.sets) {
      if (set.duration != null) {
        totalMinutes += set.duration!;
      }
    }
    return '${totalMinutes.toStringAsFixed(0)} min';
  }

  @override
  Widget build(BuildContext context) {
    final completedSets = exercise.sets.where((s) => s.isCompleted).length;

    return Container(
      width: double.infinity, // Full width
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: InkWell(
        onTap: () {
          // Show exercise details in a bottom sheet or dialog
          _showExerciseDetails(context);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4), // Further reduced vertical padding
          child: Row(
            children: [
              // Exercise Number
              SizedBox(
                width: 40,
                child: Text(
                  '${exerciseIndex + 1}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              
              // Exercise Name
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min, // Reduce height
                  children: [
                    Text(
                      exercise.exercise.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      exercise.exercise.category,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              
              // Sets Count
              Expanded(
                child: Text(
                  '$completedSets/${exercise.sets.length}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: completedSets == exercise.sets.length 
                            ? Colors.green 
                            : Colors.orange,
                        fontWeight: FontWeight.w600,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              
              // Details (compact set info)
              Expanded(
                flex: 2,
                child: Text(
                  _getCompactSetDetails(exercise.sets),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              
              // Duration with label inline
              SizedBox(
                width: 100,
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: Theme.of(context).textTheme.bodySmall,
                    children: [
                      TextSpan(
                        text: 'Duration ',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          fontSize: 11,
                        ),
                      ),
                      TextSpan(
                        text: _getTotalDuration(),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Actions
              SizedBox(
                width: 40,
                child: PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (value) {
                    if (value == 'remove') {
                      onRemove();
                    } else if (value == 'add_set') {
                      onAddSet();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'add_set',
                      child: Row(
                        children: [
                          Icon(Icons.add, size: 16),
                          SizedBox(width: 8),
                          Text('Add Set'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'remove',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 16, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Remove Exercise', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExerciseDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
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
                              _formatEquipment(exercise.exercise.equipment),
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
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Add set button
              OutlinedButton.icon(
                onPressed: onAddSet,
                icon: const Icon(Icons.add),
                label: const Text('Add Set'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactSetsSection extends StatelessWidget {
  final WorkoutExercise exercise;
  final int exerciseIndex;
  final Function(int) onRemoveSet;
  final Function(int) onToggleSet;
  final Function(int, int) onUpdateReps;
  final Function(int, double) onUpdateWeight;
  final Function(int, double?) onUpdateDuration;
  final Function(int, int?) onUpdateCalories;
  final Function(int, int?) onUpdateRounds;
  final Function(int, double?) onUpdateWorkDuration;
  final Function(int, double?) onUpdateRestDuration;

  const _CompactSetsSection({
    required this.exercise,
    required this.exerciseIndex,
    required this.onRemoveSet,
    required this.onToggleSet,
    required this.onUpdateReps,
    required this.onUpdateWeight,
    required this.onUpdateDuration,
    required this.onUpdateCalories,
    required this.onUpdateRounds,
    required this.onUpdateWorkDuration,
    required this.onUpdateRestDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sets (${exercise.sets.length})',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          ...exercise.sets.asMap().entries.map((entry) {
            final setIndex = entry.key;
            final set = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  // Set number
                  SizedBox(
                    width: 24,
                    child: Text(
                      '${setIndex + 1}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Set details
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: set.isCompleted 
                            ? Colors.green.withOpacity(0.1)
                            : Colors.grey.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getSetDisplayText(set),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              decoration: set.isCompleted ? TextDecoration.lineThrough : null,
                            ),
                      ),
                    ),
                  ),
                  // Checkbox
                  Checkbox(
                    value: set.isCompleted,
                    onChanged: (_) => onToggleSet(setIndex),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  // Remove button
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () => onRemoveSet(setIndex),
                    color: Colors.grey.shade600,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _getSetDisplayText(ExerciseSet set) {
    final parts = <String>[];
    
    if (set.weight != null && set.weight! > 0) {
      parts.add('${set.weight!.toStringAsFixed(1)} kg');
    }
    if (set.reps != null && set.reps! > 0) {
      parts.add('${set.reps} reps');
    }
    if (set.duration != null && set.duration! > 0) {
      parts.add('${set.duration!.toStringAsFixed(0)} min');
    }
    if (set.calories != null && set.calories! > 0) {
      parts.add('${set.calories} cal');
    }
    if (set.rounds != null && set.rounds! > 0) {
      parts.add('${set.rounds} rounds');
    }
    if (set.workDuration != null && set.workDuration! > 0) {
      parts.add('${set.workDuration!.toStringAsFixed(0)}s work');
    }
    if (set.restDuration != null && set.restDuration! > 0) {
      parts.add('${set.restDuration!.toStringAsFixed(0)}s rest');
    }
    
    return parts.isEmpty ? 'No data' : parts.join(' • ');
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
