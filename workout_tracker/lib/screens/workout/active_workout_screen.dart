import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/models/exercise_entry.dart';
import 'package:workout_tracker/models/workout_set.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/widgets/common/loading_widget.dart';
import 'package:workout_tracker/widgets/common/error_widget.dart';
import 'package:workout_tracker/widgets/common/primary_button.dart';
import 'package:workout_tracker/widgets/navigation/app_bar.dart';
import 'package:workout_tracker/widgets/workout/workout_timer_widget.dart';
import 'package:workout_tracker/widgets/timer/enhanced_rest_timer_widget.dart';
import 'package:workout_tracker/core/timer/rest_timer_service.dart';
import 'package:workout_tracker/widgets/workout/exercise_entry_card.dart';
import 'package:workout_tracker/widgets/workout/set_editor_widget.dart';

/// Active workout session screen
class ActiveWorkoutScreen extends ConsumerStatefulWidget {
  final String? workoutId;

  const ActiveWorkoutScreen({
    super.key,
    this.workoutId,
  });

  @override
  ConsumerState<ActiveWorkoutScreen> createState() => _ActiveWorkoutScreenState();
}

class _ActiveWorkoutScreenState extends ConsumerState<ActiveWorkoutScreen> {
  Timer? _autoSaveTimer;
  bool _isRestTimerActive = false;
  Duration _restDuration = Duration.zero;
  String? _currentExerciseId;
  String? _currentExerciseCategory;

  @override
  void initState() {
    super.initState();
    _initializeWorkout();
    _startAutoSave();
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    super.dispose();
  }

  void _initializeWorkout() {
    if (widget.workoutId != null) {
      // Load existing workout
      ref.read(workoutSessionProvider.notifier).loadWorkout(widget.workoutId!);
    } else {
      // Start new workout
      ref.read(workoutSessionProvider.notifier).startNewWorkout();
    }
  }

  void _startAutoSave() {
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      ref.read(workoutSessionProvider.notifier).saveWorkout();
    });
  }

  void _startRestTimer(Duration duration) {
    setState(() {
      _isRestTimerActive = true;
      _restDuration = duration;
    });
  }

  void _completeRestTimer() {
    setState(() {
      _isRestTimerActive = false;
      _restDuration = Duration.zero;
      _currentExerciseId = null;
      _currentExerciseCategory = null;
    });
  }

  void _addExercise() {
    // Navigate to exercise selection
    Navigator.pushNamed(context, '/exercise_selection').then((selectedExercise) {
      if (selectedExercise != null) {
        ref.read(workoutSessionProvider.notifier).addExercise(selectedExercise as String);
      }
    });
  }

  void _addSet(String exerciseEntryId) {
    ref.read(workoutSessionProvider.notifier).addSet(exerciseEntryId);
  }

  void _updateSet(String exerciseEntryId, WorkoutSet updatedSet) {
    ref.read(workoutSessionProvider.notifier).updateSet(exerciseEntryId, updatedSet);
  }

  void _completeSet(String exerciseEntryId, String setId) {
    ref.read(workoutSessionProvider.notifier).completeSet(exerciseEntryId, setId);

    // Get exercise information for rest timer
    final workoutSession = ref.read(workoutSessionProvider);
    final exerciseEntry = workoutSession.currentWorkout?.exercises
        .where((e) => e.id == exerciseEntryId)
        .firstOrNull;

    if (exerciseEntry != null) {
      final restTimerService = ref.read(restTimerServiceProvider);
      final recommendedDuration = restTimerService.getRecommendedRestTime(
        exerciseId: exerciseEntry.exerciseId,
        exerciseCategory: exerciseEntry.exerciseType ?? 'strength',
        exerciseType: exerciseEntry.exerciseType ?? 'strength',
      );

      setState(() {
        _currentExerciseId = exerciseEntry.exerciseId;
        _currentExerciseCategory = exerciseEntry.exerciseType;
        _restDuration = recommendedDuration;
        _isRestTimerActive = true;
      });

      // Start the rest timer using the service
      restTimerService.startRestTimer(
        duration: recommendedDuration,
        exerciseId: exerciseEntry.exerciseId,
        onComplete: _completeRestTimer,
      );
    }
  }

  void _deleteSet(String exerciseEntryId, String setId) {
    ref.read(workoutSessionProvider.notifier).deleteSet(exerciseEntryId, setId);
  }

  void _deleteExercise(String exerciseEntryId) {
    _showDeleteConfirmation(exerciseEntryId);
  }

  void _showDeleteConfirmation(String exerciseEntryId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Exercise'),
        content: const Text('Are you sure you want to delete this exercise and all its sets?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(workoutSessionProvider.notifier).removeExercise(exerciseEntryId);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _finishWorkout() {
    _showFinishWorkoutDialog();
  }

  void _showFinishWorkoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Finish Workout'),
        content: const Text('Are you sure you want to finish this workout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue Workout'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(workoutSessionProvider.notifier).finishWorkout();
              Navigator.pushReplacementNamed(context, '/workout_complete');
            },
            child: const Text('Finish'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(workoutSessionProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Active Workout',
        actions: [
          IconButton(
            onPressed: () => ref.read(workoutSessionProvider.notifier).saveWorkout(),
            icon: const Icon(Icons.save),
            tooltip: 'Save Workout',
          ),
        ],
      ),
      body: sessionState.when(
        data: (workoutSession) {
          if (workoutSession == null) {
            return const Center(child: Text('No active workout'));
          }

          return Column(
            children: [
              // Workout Timer Header
              Container(
                margin: const EdgeInsets.all(16),
                child: WorkoutTimerWidget(
                  duration: workoutSession.duration ?? Duration.zero,
                  isActive: true,
                  label: 'Workout Duration',
                  onPause: () => ref.read(workoutSessionProvider.notifier).pauseWorkout(),
                  onResume: () => ref.read(workoutSessionProvider.notifier).resumeWorkout(),
                ),
              ),

              // Enhanced Rest Timer (overlay)
              if (_isRestTimerActive)
                EnhancedRestTimerWidget(
                  exerciseId: _currentExerciseId,
                  exerciseCategory: _currentExerciseCategory,
                  customDuration: _restDuration,
                  onComplete: _completeRestTimer,
                  onSkip: _completeRestTimer,
                ),

              // Exercise List
              Expanded(
                child: workoutSession.exercises.isEmpty
                    ? _buildEmptyState(context)
                    : _buildExerciseList(context, workoutSession),
              ),

              // Bottom Actions
              _buildBottomActions(context, workoutSession),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Loading workout...'),
        error: (error, stack) => ErrorDisplayWidget(
          message: 'Failed to load workout',
          details: error.toString(),
          onRetry: () => ref.refresh(workoutSessionProvider),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No exercises added yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first exercise to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            text: 'Add Exercise',
            icon: const Icon(Icons.add),
            onPressed: _addExercise,
            isFullWidth: false,
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseList(BuildContext context, workoutSession) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: workoutSession.exercises.length,
      itemBuilder: (context, index) {
        final exerciseEntry = workoutSession.exercises[index];
        return ExerciseEntryCard(
          exerciseEntry: exerciseEntry,
          sets: exerciseEntry.sets,
          onTap: () => _showExerciseDetails(exerciseEntry),
          onAddSet: () => _addSet(exerciseEntry.id),
          onDelete: () => _deleteExercise(exerciseEntry.id),
        );
      },
    );
  }

  Widget _buildBottomActions(BuildContext context, workoutSession) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Add Exercise Button
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _addExercise,
                icon: const Icon(Icons.add),
                label: const Text('Add Exercise'),
              ),
            ),
            const SizedBox(width: 12),
            // Finish Workout Button
            Expanded(
              child: PrimaryButton(
                text: 'Finish Workout',
                onPressed: workoutSession.exercises.isNotEmpty ? _finishWorkout : null,
                icon: const Icon(Icons.check_circle),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showExerciseDetails(ExerciseEntry exerciseEntry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(
                      exerciseEntry.exerciseId,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Sets List
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: exerciseEntry.sets.length,
                  itemBuilder: (context, index) {
                    final set = exerciseEntry.sets[index];
                    final isCompleted = set.completed;
                    final isCurrentRest = _isRestTimerActive &&
                        index > 0 &&
                        !exerciseEntry.sets[index - 1].completed;

                    return SetEditorWidget(
                      set: set,
                      setNumber: index + 1,
                      onChanged: (updatedSet) => _updateSet(exerciseEntry.id, updatedSet),
                      onDelete: set.id != null
                          ? () => _deleteSet(exerciseEntry.id, set.id!)
                          : null,
                      onComplete: set.id != null && !isCompleted
                          ? () => _completeSet(exerciseEntry.id, set.id!)
                          : null,
                      isCompleted: isCompleted,
                      isResting: isCurrentRest,
                    );
                  },
                ),
              ),

              // Add Set Button
              PrimaryButton(
                text: 'Add Set',
                icon: const Icon(Icons.add),
                onPressed: () => _addSet(exerciseEntry.id),
                isFullWidth: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}