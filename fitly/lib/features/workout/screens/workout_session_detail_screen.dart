import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitly/database/app_database.dart';
import 'package:fitly/models/exercise.dart' as exercise_model;
import 'package:fitly/providers/database_providers.dart';
import 'package:fitly/services/workout_manager.dart';
import 'package:fitly/features/workout/widgets/exercise_search_dialog.dart';
import 'package:fitly/models/workout_draft_state.dart';
import 'package:fitly/services/workout_draft_manager.dart';
import 'package:fitly/services/optimized_workout_saver.dart';

// SetStatus enum is now imported from workout_draft_state.dart

class WorkoutSessionDetailScreen extends ConsumerStatefulWidget {
  final WorkoutWithDetails workoutDetails;

  const WorkoutSessionDetailScreen({
    super.key,
    required this.workoutDetails,
  });

  @override
  ConsumerState<WorkoutSessionDetailScreen> createState() =>
      _WorkoutSessionDetailScreenState();
}

class _WorkoutSessionDetailScreenState
    extends ConsumerState<WorkoutSessionDetailScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {

  // Draft system state
  late WorkoutDraftState _originalSnapshot;
  late WorkoutDraftState _currentDraft;
  late WorkoutDraftManager _draftManager;
  late OptimizedWorkoutSaver _saver;

  // Legacy UI state (kept for compatibility)
  late Workout _editableWorkout;
  late List<ExerciseEntryWithSets> _editableExercises;
  late TextEditingController _nameController;
  DateTime? _editableStartTime;
  DateTime? _editableEndTime;

  // Track title field focus state
  bool _isTitleFocused = false;

  // Animation controllers for pump effect
  final Map<String, AnimationController> _pumpAnimations = {};

  // Set status tracking (setId -> status) - now sourced from draft
  Map<String, SetStatus> get _setStatuses => _currentDraft.setStatuses;

  @override
  void initState() {
    super.initState();

    // Initialize draft system
    final database = ref.read(databaseProvider);
    _draftManager = WorkoutDraftManager(database);
    _saver = OptimizedWorkoutSaver(database);

    // Create original snapshot from database state
    _originalSnapshot = WorkoutDraftState.fromWorkoutDetails(widget.workoutDetails);

    // Start with original as current (will check for draft in async)
    _currentDraft = _originalSnapshot;

    // Initialize legacy UI state from draft
    _editableWorkout = _currentDraft.workout;
    _editableExercises = List.from(_currentDraft.exercises);
    _nameController = TextEditingController(text: _editableWorkout.name);
    _editableStartTime = _editableWorkout.startTime;
    _editableEndTime = _editableWorkout.endTime;

    // Register lifecycle observer
    WidgetsBinding.instance.addObserver(this);

    // Load draft asynchronously and show restore dialog if found
    _loadDraftIfExists();
  }

  @override
  void dispose() {
    // Unregister lifecycle observer
    WidgetsBinding.instance.removeObserver(this);

    // Dispose draft manager (cancels pending saves)
    _draftManager.dispose();

    // Dispose UI controllers
    _nameController.dispose();
    for (final controller in _pumpAnimations.values) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Flush draft when app goes to background
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      debugPrint('📱 App pausing - flushing draft');
      _draftManager.flushNow(_editableWorkout.id, _currentDraft);
    }
  }

  /// Load draft from database and show restore dialog if found
  Future<void> _loadDraftIfExists() async {
    try {
      final draft = await _draftManager.loadDraft(_editableWorkout.id);

      if (draft == null || !mounted) return;

      // Show restore dialog
      final shouldRestore = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Restore Unsaved Changes?'),
          content: Text(
            'You have unsaved changes from a previous session. '
            'Would you like to restore them?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                // Delete draft and use original
                _draftManager.deleteDraft(_editableWorkout.id);
                Navigator.pop(context, false);
              },
              child: const Text('Discard'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Restore'),
            ),
          ],
        ),
      );

      if (shouldRestore == true && mounted) {
        setState(() {
          _currentDraft = draft;
          _editableWorkout = draft.workout;
          _editableExercises = List.from(draft.exercises);
          _nameController.text = draft.workout.name;
          _editableStartTime = draft.workout.startTime;
          _editableEndTime = draft.workout.endTime;
        });
        debugPrint('✅ Draft restored');
      }
    } catch (e) {
      debugPrint('❌ Error loading draft: $e');
    }
  }

  /// Update draft and schedule autosave
  void _updateDraft() {
    setState(() {
      _currentDraft = WorkoutDraftState(
        workout: _editableWorkout,
        exercises: _editableExercises,
        setStatuses: Map.from(_currentDraft.setStatuses),
      );
    });

    // Schedule debounced save
    _draftManager.scheduleDraftSave(_editableWorkout.id, _currentDraft);
  }

  /// Check if there are unsaved changes
  bool get _isDirty => _currentDraft.isDirtyComparedTo(_originalSnapshot);

  // Status management
  void _toggleSetStatus(int exerciseIndex, int setIndex) {
    final set = _editableExercises[exerciseIndex].sets[setIndex];
    final currentStatus = _setStatuses[set.id] ?? SetStatus.notStarted;

    // Simple toggle: incomplete/in-progress → complete, complete → incomplete
    final newStatus = (currentStatus == SetStatus.completed)
        ? SetStatus.notStarted
        : SetStatus.completed;

    setState(() {
      final updatedStatuses = Map<String, SetStatus>.from(_currentDraft.setStatuses);
      updatedStatuses[set.id] = newStatus;

      // Update set's completed field
      final updatedSet = WorkoutSetsTableData(
        id: set.id,
        exerciseEntryId: set.exerciseEntryId,
        type: set.type,
        weight: set.weight,
        reps: set.reps,
        duration: set.duration,
        distance: set.distance,
        workTime: set.workTime,
        restTime: set.restTime,
        perceivedExertion: set.perceivedExertion,
        completed: newStatus.toBool(),
        order: set.order,
        timestamp: set.timestamp,
        notes: set.notes,
        createdAt: set.createdAt,
        updatedAt: DateTime.now(),
      );

      _editableExercises[exerciseIndex].sets[setIndex] = updatedSet;

      // If completing a set, mark next incomplete set in same exercise as in-progress
      if (newStatus == SetStatus.completed) {
        final sets = _editableExercises[exerciseIndex].sets;
        for (int i = setIndex + 1; i < sets.length; i++) {
          final nextSetStatus = updatedStatuses[sets[i].id] ?? SetStatus.notStarted;
          if (nextSetStatus == SetStatus.notStarted) {
            updatedStatuses[sets[i].id] = SetStatus.inProgress;
            _startPumpAnimation(sets[i].id);
            break; // Only mark the next incomplete set
          }
        }
      }

      // Stop animation for current set if it was in-progress
      if (currentStatus == SetStatus.inProgress) {
        _stopPumpAnimation(set.id);
      }

      // Update draft with new state
      _currentDraft = WorkoutDraftState(
        workout: _editableWorkout,
        exercises: _editableExercises,
        setStatuses: updatedStatuses,
      );
    });

    // Save draft (debounced)
    _draftManager.scheduleDraftSave(_editableWorkout.id, _currentDraft);
  }

  void _startPumpAnimation(String setId) {
    if (_pumpAnimations.containsKey(setId)) return;

    final controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    controller.addListener(() {
      if (mounted) setState(() {});
    });

    controller.repeat(reverse: true);
    _pumpAnimations[setId] = controller;
  }

  void _stopPumpAnimation(String setId) {
    final controller = _pumpAnimations.remove(setId);
    controller?.dispose();
  }

  // Validation methods
  String? _validateWorkoutData() {
    // Check workout has at least one exercise
    if (_editableExercises.isEmpty) {
      return 'Workout must have at least one exercise';
    }

    // Check each exercise has at least one set
    for (final exercise in _editableExercises) {
      if (exercise.sets.isEmpty) {
        return 'Each exercise must have at least one set';
      }

      // Validate each set
      for (final set in exercise.sets) {
        final error = _validateSet(set);
        if (error != null) return error;
      }
    }

    return null; // No errors
  }

  String? _validateSet(WorkoutSet set) {
    if (set.weight != null && (set.weight! < 0 || set.weight! > 500)) {
      return 'Weight must be between 0 and 500 kg';
    }
    if (set.reps != null && (set.reps! < 0 || set.reps! > 100)) {
      return 'Reps must be between 0 and 100';
    }
    // Duration is stored in SECONDS in the database
    if (set.duration != null && (set.duration! < 0 || set.duration! > 86400)) {
      return 'Duration must be between 0 and 24 hours (86400 seconds)';
    }
    if (set.distance != null && (set.distance! < 0 || set.distance! > 1000)) {
      return 'Distance must be between 0 and 1000 km';
    }
    return null;
  }


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (!_isDirty) return true;


        final shouldLeave = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Unsaved Changes'),
            content: const Text('You have unsaved changes. Do you want to leave without saving?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Stay'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Leave'),
              ),
            ],
          ),
        );

        return shouldLeave ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          toolbarHeight: 70,
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              // Back button
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).pop(),
                tooltip: 'Back',
              ),
              // Title - takes all remaining space
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _isTitleFocused
                        ? Colors.grey.shade300.withOpacity(0.5)
                        : Colors.transparent,
                  ),
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Workout Name',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      isDense: false,
                      contentPadding: EdgeInsets.zero,
                      filled: false,
                      fillColor: Colors.transparent,
                    ),
                    onChanged: (value) {
                      // Update workout name in editable state
                      setState(() {
                        _editableWorkout = WorkoutsTableData(
                          id: _editableWorkout.id,
                          userId: _editableWorkout.userId,
                          name: value.trim(),
                          startTime: _editableWorkout.startTime,
                          endTime: _editableWorkout.endTime,
                          status: _editableWorkout.status,
                          notes: _editableWorkout.notes,
                          totalVolume: _editableWorkout.totalVolume,
                          totalExercises: _editableWorkout.totalExercises,
                          totalSets: _editableWorkout.totalSets,
                          duration: _editableWorkout.duration,
                          createdAt: _editableWorkout.createdAt,
                          updatedAt: DateTime.now(),
                        );
                      });
                      _updateDraft();
                    },
                    onTap: () {
                      setState(() {
                        _isTitleFocused = true;
                      });
                    },
                    onSubmitted: (value) {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        _isTitleFocused = false;
                      });
                    },
                    onTapOutside: (event) {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        _isTitleFocused = false;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
          // Workout Header
          _buildWorkoutHeader(),

          // Exercises List
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Exercise cards
                  ..._editableExercises.asMap().entries.map((entry) {
                    final index = entry.key;
                    final exerciseWithSets = entry.value;
                    return _buildExerciseCard(index, exerciseWithSets);
                  }),
                  // Add Exercise button at bottom
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _addExercise,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Exercise'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.green.shade700,
                      side: BorderSide(color: Colors.green.shade700.withOpacity(0.5)),
                      minimumSize: const Size.fromHeight(48),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Save/Discard buttons at bottom (only show when dirty)
          if (_isDirty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _handleCancel,
                        icon: const Icon(Icons.cancel),
                        label: const Text('Discard'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red.shade700,
                          side: BorderSide(color: Colors.red.shade700),
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _saveWorkout,
                        icon: const Icon(Icons.save),
                        label: const Text('Save'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.green.shade700,
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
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

  Widget _buildWorkoutHeader() {
    final duration = _editableEndTime != null && _editableStartTime != null
        ? _editableEndTime!.difference(_editableStartTime!)
        : Duration.zero;
    final durationMinutes = duration.inMinutes;
    final durationStr = duration.inHours > 0
        ? '${duration.inHours}h ${duration.inMinutes.remainder(60)}m'
        : '${duration.inMinutes}m';
    final exerciseCount = _editableExercises.length;

    return Container(
      width: double.infinity,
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Date column
          Expanded(
            child: InkWell(
              onTap: () => _pickDate(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _formatDate(_editableStartTime ?? DateTime.now()),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade700,
                            fontSize: 13,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Duration column
          Expanded(
            child: InkWell(
              onTap: () => _pickDuration(durationMinutes),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    durationStr,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey.shade700,
                          fontSize: 13,
                        ),
                  ),
                ],
              ),
            ),
          ),
          // Exercise count column
          Expanded(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                    Icons.fitness_center,
                    size: 14,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$exerciseCount ${exerciseCount == 1 ? 'Exercise' : 'Exercises'}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey.shade700,
                        fontSize: 13,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(int index, ExerciseEntryWithSets exerciseWithSets) {
    return FutureBuilder<exercise_model.Exercise?>(
      future: _getExerciseDetails(exerciseWithSets.entry.exerciseId),
      builder: (context, snapshot) {
        final exerciseDetails = snapshot.data;
        final exerciseName = exerciseDetails?.name ?? 'Loading...';
        final exerciseType = exerciseDetails?.typeEnum ?? exercise_model.ExerciseType.strength;
        final typeColor = exerciseType.color;
        final typeIcon = exerciseType.icon;

        return Dismissible(
          key: Key(exerciseWithSets.entry.id),
          direction: DismissDirection.endToStart,
          background: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white, size: 32),
          ),
          confirmDismiss: (direction) async {
            return await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Remove Exercise'),
                content: Text('Remove $exerciseName from workout?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Remove'),
                  ),
                ],
              ),
            );
          },
          onDismissed: (direction) => _removeExercise(index),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: typeColor.withOpacity(0.3),
                width: 2,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Exercise Header - Compact row with type on right
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        typeColor.withOpacity(0.15),
                        typeColor.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: typeColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          typeIcon,
                          size: 16,
                          color: typeColor.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          exerciseName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        exerciseType.displayName,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: typeColor.withOpacity(0.8),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),
                ),
                // Sets Table - STANDARDIZED 5-COLUMN LAYOUT
                _buildSetsTable(index, exerciseWithSets, exerciseType),
                // Add Set Button (Edit Mode)
                if (true)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: OutlinedButton.icon(
                      onPressed: () => _addSet(index),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Set', style: TextStyle(fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: typeColor,
                        side: BorderSide(color: typeColor.withOpacity(0.5)),
                        minimumSize: const Size.fromHeight(36),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSetsTable(int exerciseIndex, ExerciseEntryWithSets exerciseWithSets, exercise_model.ExerciseType exerciseType) {
    final sets = exerciseWithSets.sets;
    if (sets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'No sets recorded',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
        ),
      );
    }

    return Column(
      children: [
        // Table Header - STANDARDIZED 5-COLUMN HEADER
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
            border: Border(
              top: BorderSide(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
            ),
          ),
          child: Row(
            children: [
              // Sets column
              const SizedBox(width: 40),
              // Weights column
              Expanded(
                flex: 2,
                child: Text(
                  'Weights',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              // Reps column
              Expanded(
                flex: 2,
                child: Text(
                  'Reps',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              // Volume column
              Expanded(
                flex: 2,
                child: Text(
                  'Volume',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              // Status column
              const SizedBox(width: 50),
            ],
          ),
        ),
        // Table Rows
        ...sets.asMap().entries.map((entry) {
          final setIndex = entry.key;
          final set = entry.value;
          final isLast = setIndex == sets.length - 1;
          return _buildSetRow(exerciseIndex, setIndex, set, exerciseType, isLast);
        }),
      ],
    );
  }

  Widget _buildSetRow(int exerciseIndex, int setIndex, WorkoutSet set, exercise_model.ExerciseType exerciseType, bool isLast) {
    final rowContent = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: isLast ? null : Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.1),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // Set Number column
          SizedBox(
            width: 40,
            child: Text(
              '${setIndex + 1}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
          // Weights column - CENTERED
          Expanded(
            flex: 2,
            child: _buildWeightColumn(exerciseIndex, setIndex, set, exerciseType),
          ),
          // Reps column - CENTERED
          Expanded(
            flex: 2,
            child: _buildRepsColumn(exerciseIndex, setIndex, set, exerciseType),
          ),
          // Volume column - CENTERED
          Expanded(
            flex: 2,
            child: _buildVolumeColumn(exerciseIndex, setIndex, set, exerciseType),
          ),
          const SizedBox(width: 8),
          // Status Icon column - CENTERED
          _buildStatusIcon(exerciseIndex, setIndex, set),
        ],
      ),
    );

    // Wrap in Dismissible only in edit mode
    if (true) {
      return Dismissible(
        key: ValueKey('set_${set.id}_${exerciseIndex}_$setIndex'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          color: Colors.red,
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        confirmDismiss: (direction) async {
          return await showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: const Text('Delete Set'),
                content: const Text('Are you sure you want to delete this set?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                    child: const Text('Delete'),
                  ),
                ],
              );
            },
          );
        },
        onDismissed: (direction) {
          _removeSetAt(exerciseIndex, setIndex);
        },
        child: rowContent,
      );
    }

    return rowContent;
  }

  Widget _buildWeightColumn(int exerciseIndex, int setIndex, WorkoutSet set, exercise_model.ExerciseType exerciseType) {
    final cellStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12);

    switch (exerciseType) {
      case exercise_model.ExerciseType.cardio:
        // Cardio exercises don't use weight, show "--"
        return Center(
          child: Text(
            '--',
            style: cellStyle?.copyWith(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        );
      case exercise_model.ExerciseType.bodyweight:
        // Bodyweight exercises don't use weight, show "BW"
        return Center(
          child: Text(
            'BW',
            style: cellStyle?.copyWith(
              color: Colors.orange.shade700,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        );
      case exercise_model.ExerciseType.strength:
      default:
        // Strength exercises show weight with controls
        return Center(
          child: true
              ? _buildWeightControl(exerciseIndex, setIndex, set.weight ?? 0)
              : Text(
                  '${set.weight?.toStringAsFixed(1) ?? 0} kg',
                  style: cellStyle,
                  textAlign: TextAlign.center,
                ),
        );
    }
  }

  Widget _buildRepsColumn(int exerciseIndex, int setIndex, WorkoutSet set, exercise_model.ExerciseType exerciseType) {
    final cellStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12);

    switch (exerciseType) {
      case exercise_model.ExerciseType.cardio:
        // Cardio exercises don't use reps, show "--"
        return Center(
          child: Text(
            '--',
            style: cellStyle?.copyWith(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        );
      case exercise_model.ExerciseType.bodyweight:
      case exercise_model.ExerciseType.strength:
      default:
        // Strength and bodyweight exercises show reps with controls
        return Center(
          child: true
              ? _buildRepsControl(exerciseIndex, setIndex, set.reps ?? 0)
              : Text(
                  '${set.reps ?? 0}',
                  style: cellStyle,
                  textAlign: TextAlign.center,
                ),
        );
    }
  }

  Widget _buildVolumeColumn(int exerciseIndex, int setIndex, WorkoutSet set, exercise_model.ExerciseType exerciseType) {
    final cellStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12);

    switch (exerciseType) {
      case exercise_model.ExerciseType.cardio:
        // For cardio, show distance or duration as "volume"
        final distance = set.distance ?? 0;
        final durationMinutes = ((set.duration ?? 0) / 60).round();
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (distance > 0)
                Text(
                  '${distance.toStringAsFixed(1)} km',
                  style: cellStyle?.copyWith(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              if (durationMinutes > 0)
                Text(
                  '$durationMinutes min',
                  style: cellStyle?.copyWith(
                    color: Colors.blue.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        );
      case exercise_model.ExerciseType.bodyweight:
        // For bodyweight, volume is just reps × 1
        final volume = (set.reps ?? 0);
        return Center(
          child: Text(
            '$volume',
            style: cellStyle?.copyWith(
              color: Colors.orange.shade700,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        );
      case exercise_model.ExerciseType.strength:
      default:
        // For strength, calculate volume as weight × reps
        final volume = (set.weight ?? 0) * (set.reps ?? 0);
        return Center(
          child: Text(
            '${volume.toStringAsFixed(0)} kg',
            style: cellStyle?.copyWith(
              color: Colors.blue.shade700,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        );
    }
  }

  Widget _buildStatusIcon(int exerciseIndex, int setIndex, WorkoutSet set) {
    final status = _setStatuses[set.id] ?? SetStatus.notStarted;
    final controller = _pumpAnimations[set.id];

    // Calculate scale for pump animation
    double scale = 1.0;
    if (status == SetStatus.inProgress && controller != null) {
      scale = 1.0 + (controller.value * 0.15); // Scales from 1.0 to 1.15
    }

    // Select icon based on status
    IconData iconData;
    switch (status) {
      case SetStatus.notStarted:
        iconData = Icons.circle_outlined;
        break;
      case SetStatus.inProgress:
        iconData = Icons.play_circle_outline;
        break;
      case SetStatus.completed:
        iconData = Icons.check_circle;
        break;
    }

    return GestureDetector(
      onTap: () => _toggleSetStatus(exerciseIndex, setIndex),
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: status.backgroundColor,
            border: Border.all(
              color: status.borderColor,
              width: 2,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            iconData,
            size: 22,
            color: status.iconColor,
          ),
        ),
      ),
    );
  }

  Widget _buildRepsControl(int exerciseIndex, int setIndex, int currentReps) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: () {
            if (currentReps > 0) {
              _updateSetReps(exerciseIndex, setIndex, currentReps - 1);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.remove, size: 14),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$currentReps',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: () {
            _updateSetReps(exerciseIndex, setIndex, currentReps + 1);
          },
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.green.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.add, size: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildWeightControl(int exerciseIndex, int setIndex, double currentWeight) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: () {
            if (currentWeight >= 2.5) {
              _updateSetWeight(exerciseIndex, setIndex, currentWeight - 2.5);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.remove, size: 14),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '${currentWeight.toStringAsFixed(1)}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: () {
            _updateSetWeight(exerciseIndex, setIndex, currentWeight + 2.5);
          },
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.green.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.add, size: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDistanceControl(int exerciseIndex, int setIndex, double currentDistance) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: () {
            if (currentDistance >= 0.5) {
              _updateSetDistance(exerciseIndex, setIndex, currentDistance - 0.5);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.remove, size: 14),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '${currentDistance.toStringAsFixed(1)} km',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: () {
            _updateSetDistance(exerciseIndex, setIndex, currentDistance + 0.5);
          },
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.green.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.add, size: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDurationControl(int exerciseIndex, int setIndex, int currentMinutes) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: () {
            if (currentMinutes >= 5) {
              _updateSetDuration(exerciseIndex, setIndex, currentMinutes - 5);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.remove, size: 14),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$currentMinutes min',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 4),
        InkWell(
          onTap: () {
            _updateSetDuration(exerciseIndex, setIndex, currentMinutes + 5);
          },
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: Colors.green.shade200,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Icon(Icons.add, size: 14),
          ),
        ),
      ],
    );
  }

  Future<exercise_model.Exercise?> _getExerciseDetails(String exerciseId) async {
    try {
      final database = ref.read(databaseProvider);
      final exerciseTableData = await database.exerciseDao.getExerciseById(exerciseId);
      if (exerciseTableData != null) {
        return exercise_model.Exercise.fromTableData(exerciseTableData);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String _formatDate(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
        return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _editableStartTime ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        // Keep the same time of day
        final oldTime = _editableStartTime ?? DateTime.now();
        _editableStartTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          oldTime.hour,
          oldTime.minute,
          oldTime.second,
        );

        // Update end time to maintain the same duration
        if (_editableEndTime != null) {
          final duration = _editableEndTime!.difference(oldTime);
          _editableEndTime = _editableStartTime!.add(duration);
        }

        // Update workout with new times
        _editableWorkout = WorkoutsTableData(
          id: _editableWorkout.id,
          userId: _editableWorkout.userId,
          name: _editableWorkout.name,
          startTime: _editableStartTime!,
          endTime: _editableEndTime,
          status: _editableWorkout.status,
          notes: _editableWorkout.notes,
          totalVolume: _editableWorkout.totalVolume,
          totalExercises: _editableWorkout.totalExercises,
          totalSets: _editableWorkout.totalSets,
          duration: _editableEndTime != null && _editableStartTime != null
              ? _editableEndTime!.difference(_editableStartTime!).inMinutes
              : null,
          createdAt: _editableWorkout.createdAt,
          updatedAt: DateTime.now(),
        );
      });

      _updateDraft();
    }
  }

  Future<void> _pickDuration(int currentMinutes) async {
    final result = await showDialog<Map<String, TimeOfDay>>(
      context: context,
      builder: (context) => _TimePickerDialog(
        initialStartTime: TimeOfDay.fromDateTime(_editableStartTime ?? DateTime.now()),
        initialEndTime: _editableEndTime != null
            ? TimeOfDay.fromDateTime(_editableEndTime!)
            : null,
      ),
    );

    if (result != null && _editableStartTime != null) {
      final startTime = result['start']!;
      final endTime = result['end']!;

      setState(() {
        // Update start time while keeping the date
        _editableStartTime = DateTime(
          _editableStartTime!.year,
          _editableStartTime!.month,
          _editableStartTime!.day,
          startTime.hour,
          startTime.minute,
        );

        // Update end time
        _editableEndTime = DateTime(
          _editableStartTime!.year,
          _editableStartTime!.month,
          _editableStartTime!.day,
          endTime.hour,
          endTime.minute,
        );

        // If end time is before start time, assume it's next day
        if (_editableEndTime!.isBefore(_editableStartTime!)) {
          _editableEndTime = _editableEndTime!.add(const Duration(days: 1));
        }

        // Calculate duration in minutes
        final durationMinutes = _editableEndTime!.difference(_editableStartTime!).inMinutes;

        // Update workout with new times
        _editableWorkout = WorkoutsTableData(
          id: _editableWorkout.id,
          userId: _editableWorkout.userId,
          name: _editableWorkout.name,
          startTime: _editableStartTime!,
          endTime: _editableEndTime,
          status: _editableWorkout.status,
          notes: _editableWorkout.notes,
          totalVolume: _editableWorkout.totalVolume,
          totalExercises: _editableWorkout.totalExercises,
          totalSets: _editableWorkout.totalSets,
          duration: durationMinutes,
          createdAt: _editableWorkout.createdAt,
          updatedAt: DateTime.now(),
        );
      });

      _updateDraft();
    }
  }

  Future<void> _handleCancel() async {
    if (!_isDirty) {
      // No changes to discard
      return;
    }

    // Show confirmation dialog
    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text('You have unsaved changes. Are you sure you want to discard them?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continue Editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Discard'),
          ),
        ],
      ),
    );

    if (shouldDiscard == true) {
      // Cancel pending draft saves
      _draftManager.cancelDebounce();

      // Delete draft
      await _draftManager.deleteDraft(_editableWorkout.id);

      // Restore original state
      setState(() {
        _currentDraft = _originalSnapshot;
        _editableWorkout = _originalSnapshot.workout;
        _editableExercises = List.from(_originalSnapshot.exercises);
        _nameController.text = _originalSnapshot.workout.name;
        _editableStartTime = _originalSnapshot.workout.startTime;
        _editableEndTime = _originalSnapshot.workout.endTime;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Changes discarded')),
        );
      }
    }
  }

  void _addExercise() async {
    // Show exercise search dialog
    final exercise = await showDialog<exercise_model.Exercise>(
      context: context,
      builder: (context) => const ExerciseSearchDialog(),
    );

    // User cancelled
    if (exercise == null) return;

    // Generate IDs for new exercise entry
    final now = DateTime.now().millisecondsSinceEpoch;
    final exerciseEntryId = 'temp_ex_entry_$now';
    final firstSetId = 'temp_set_$now';

    // Create new exercise entry with one default set
    final newExerciseEntry = ExerciseEntriesTableData(
      id: exerciseEntryId,
      workoutId: _editableWorkout.id,
      exerciseId: exercise.id,
      notes: null,
      completed: false,
      order: _editableExercises.length,
      totalVolume: 0,
      totalSets: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Create default first set based on exercise type
    final exerciseType = exercise.typeEnum;
    final defaultSet = WorkoutSetsTableData(
      id: firstSetId,
      exerciseEntryId: exerciseEntryId,
      type: exerciseType.toJson,
      weight: exerciseType == exercise_model.ExerciseType.strength ? 0.0 : null,
      reps: exerciseType == exercise_model.ExerciseType.strength ||
             exerciseType == exercise_model.ExerciseType.bodyweight ? 0 : null,
      duration: exerciseType == exercise_model.ExerciseType.cardio ? 0 : null,
      distance: exerciseType == exercise_model.ExerciseType.cardio ? 0.0 : null,
      workTime: null,
      restTime: null,
      perceivedExertion: null,
      completed: false,
      order: 0,
      timestamp: DateTime.now(),
      notes: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // Add to editable exercises list
    setState(() {
      _editableExercises.add(ExerciseEntryWithSets(
        entry: newExerciseEntry,
        sets: [defaultSet],
      ));
    });

    // Update draft
    _updateDraft();
  }

  void _removeExercise(int index) {
    setState(() {
      _editableExercises.removeAt(index);
    });

    // Update draft
    _updateDraft();
  }

  void _addSet(int exerciseIndex) {
    if (exerciseIndex >= _editableExercises.length) return;

    final exerciseWithSets = _editableExercises[exerciseIndex];
    final sets = exerciseWithSets.sets;

    // Create a new set based on the last set's values or default values
    final lastSet = sets.isNotEmpty ? sets.last : null;
    final newSetId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final newSet = WorkoutSetsTableData(
      id: newSetId,
      exerciseEntryId: exerciseWithSets.entry.id,
      type: lastSet?.type ?? 'strength', // Get type from last set or default to strength
      weight: lastSet?.weight ?? 0,
      reps: lastSet?.reps ?? 0,
      duration: lastSet?.duration ?? 0,
      distance: lastSet?.distance ?? 0,
      workTime: lastSet?.workTime,
      restTime: lastSet?.restTime,
      perceivedExertion: lastSet?.perceivedExertion,
      completed: false,
      order: sets.length,
      timestamp: DateTime.now(),
      notes: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    setState(() {
      _editableExercises[exerciseIndex] = ExerciseEntryWithSets(
        entry: exerciseWithSets.entry,
        sets: [...sets, newSet],
      );
    });

    // Update draft
    _updateDraft();
  }

  void _removeSetAt(int exerciseIndex, int setIndex) {
    setState(() {
      final exerciseWithSets = _editableExercises[exerciseIndex];
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);
      newSets.removeAt(setIndex);
      _editableExercises[exerciseIndex] = ExerciseEntryWithSets(
        entry: exerciseWithSets.entry,
        sets: newSets,
      );
    });

    // Update draft
    _updateDraft();
  }

  void _updateSetReps(int exerciseIndex, int setIndex, int newReps) {
    final exerciseWithSets = _editableExercises[exerciseIndex];
    final oldSet = exerciseWithSets.sets[setIndex];

    setState(() {
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);

      newSets[setIndex] = WorkoutSetsTableData(
        id: oldSet.id,
        exerciseEntryId: oldSet.exerciseEntryId,
        type: oldSet.type,
        weight: oldSet.weight,
        reps: newReps,
        duration: oldSet.duration,
        distance: oldSet.distance,
        workTime: oldSet.workTime,
        restTime: oldSet.restTime,
        perceivedExertion: oldSet.perceivedExertion,
        completed: oldSet.completed,
        order: oldSet.order,
        timestamp: oldSet.timestamp,
        notes: oldSet.notes,
        createdAt: oldSet.createdAt,
        updatedAt: DateTime.now(),
      );
      _editableExercises[exerciseIndex] = ExerciseEntryWithSets(
        entry: exerciseWithSets.entry,
        sets: newSets,
      );
    });

    _updateDraft();
  }

  void _updateSetWeight(int exerciseIndex, int setIndex, double newWeight) {
    final exerciseWithSets = _editableExercises[exerciseIndex];
    final oldSet = exerciseWithSets.sets[setIndex];

    setState(() {
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);

      newSets[setIndex] = WorkoutSetsTableData(
        id: oldSet.id,
        exerciseEntryId: oldSet.exerciseEntryId,
        type: oldSet.type,
        weight: newWeight,
        reps: oldSet.reps,
        duration: oldSet.duration,
        distance: oldSet.distance,
        workTime: oldSet.workTime,
        restTime: oldSet.restTime,
        perceivedExertion: oldSet.perceivedExertion,
        completed: oldSet.completed,
        order: oldSet.order,
        timestamp: oldSet.timestamp,
        notes: oldSet.notes,
        createdAt: oldSet.createdAt,
        updatedAt: DateTime.now(),
      );
      _editableExercises[exerciseIndex] = ExerciseEntryWithSets(
        entry: exerciseWithSets.entry,
        sets: newSets,
      );
    });

    _updateDraft();
  }

  void _updateSetDistance(int exerciseIndex, int setIndex, double newDistance) {
    final exerciseWithSets = _editableExercises[exerciseIndex];
    final oldSet = exerciseWithSets.sets[setIndex];

    setState(() {
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);

      newSets[setIndex] = WorkoutSetsTableData(
        id: oldSet.id,
        exerciseEntryId: oldSet.exerciseEntryId,
        type: oldSet.type,
        weight: oldSet.weight,
        reps: oldSet.reps,
        duration: oldSet.duration,
        distance: newDistance,
        workTime: oldSet.workTime,
        restTime: oldSet.restTime,
        perceivedExertion: oldSet.perceivedExertion,
        completed: oldSet.completed,
        order: oldSet.order,
        timestamp: oldSet.timestamp,
        notes: oldSet.notes,
        createdAt: oldSet.createdAt,
        updatedAt: DateTime.now(),
      );
      _editableExercises[exerciseIndex] = ExerciseEntryWithSets(
        entry: exerciseWithSets.entry,
        sets: newSets,
      );
    });

    _updateDraft();
  }

  void _updateSetDuration(int exerciseIndex, int setIndex, int newMinutes) {
    final exerciseWithSets = _editableExercises[exerciseIndex];
    final oldSet = exerciseWithSets.sets[setIndex];

    // Convert minutes to seconds for storage
    final newDurationSeconds = newMinutes * 60;

    setState(() {
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);

      newSets[setIndex] = WorkoutSetsTableData(
        id: oldSet.id,
        exerciseEntryId: oldSet.exerciseEntryId,
        type: oldSet.type,
        weight: oldSet.weight,
        reps: oldSet.reps,
        duration: newDurationSeconds,
        distance: oldSet.distance,
        workTime: oldSet.workTime,
        restTime: oldSet.restTime,
        perceivedExertion: oldSet.perceivedExertion,
        completed: oldSet.completed,
        order: oldSet.order,
        timestamp: oldSet.timestamp,
        notes: oldSet.notes,
        createdAt: oldSet.createdAt,
        updatedAt: DateTime.now(),
      );
      _editableExercises[exerciseIndex] = ExerciseEntryWithSets(
        entry: exerciseWithSets.entry,
        sets: newSets,
      );
    });

    _updateDraft();
  }

  /// Save workout changes with optimized diff-based writes
  Future<void> _saveWorkout() async {
    debugPrint('💾 Saving workout...');

    // Validate
    final validationError = _validateWorkoutData();
    if (validationError != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(validationError),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Cancel debounce to prevent race condition
    _draftManager.cancelDebounce();

    try {
      // Save with optimized saver
      final result = await _saver.saveWorkoutChanges(
        workoutId: _editableWorkout.id,
        original: _originalSnapshot,
        draft: _currentDraft,
      );

      if (!result.success) {
        throw Exception(result.error);
      }

      debugPrint('✅ Saved: ${result.rowsAffected} rows in ${result.duration?.inMilliseconds}ms');

      // Update original snapshot to current state
      setState(() {
        _originalSnapshot = _currentDraft;
      });

      // Delete draft from database
      await _draftManager.deleteDraft(_editableWorkout.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Saved ${result.rowsAffected} changes in ${result.duration?.inMilliseconds}ms'
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e, stack) {
      debugPrint('❌ Save failed: $e');
      debugPrint('Stack: $stack');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Save failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

// Time Picker Dialog for Start and End Times
class _TimePickerDialog extends StatefulWidget {
  final TimeOfDay initialStartTime;
  final TimeOfDay? initialEndTime;

  const _TimePickerDialog({
    required this.initialStartTime,
    this.initialEndTime,
  });

  @override
  State<_TimePickerDialog> createState() => _TimePickerDialogState();
}

class _TimePickerDialogState extends State<_TimePickerDialog> {
  late TextEditingController _startHourController;
  late TextEditingController _startMinuteController;
  late TextEditingController _endHourController;
  late TextEditingController _endMinuteController;

  @override
  void initState() {
    super.initState();
    final endTime = widget.initialEndTime ??
        TimeOfDay(
          hour: (widget.initialStartTime.hour + 1) % 24,
          minute: widget.initialStartTime.minute,
        );

    _startHourController = TextEditingController(
      text: widget.initialStartTime.hour.toString().padLeft(2, '0'),
    );
    _startMinuteController = TextEditingController(
      text: widget.initialStartTime.minute.toString().padLeft(2, '0'),
    );
    _endHourController = TextEditingController(
      text: endTime.hour.toString().padLeft(2, '0'),
    );
    _endMinuteController = TextEditingController(
      text: endTime.minute.toString().padLeft(2, '0'),
    );
  }

  @override
  void dispose() {
    _startHourController.dispose();
    _startMinuteController.dispose();
    _endHourController.dispose();
    _endMinuteController.dispose();
    super.dispose();
  }

  int _calculateDurationMinutes() {
    final startHour = int.tryParse(_startHourController.text) ?? 0;
    final startMin = int.tryParse(_startMinuteController.text) ?? 0;
    final endHour = int.tryParse(_endHourController.text) ?? 0;
    final endMin = int.tryParse(_endMinuteController.text) ?? 0;

    final startMinutes = startHour * 60 + startMin;
    var endMinutes = endHour * 60 + endMin;

    // If end is before start, assume it's next day
    if (endMinutes <= startMinutes) {
      endMinutes += 24 * 60;
    }

    return endMinutes - startMinutes;
  }

  String _formatDuration(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours > 0) {
      return '${hours}h ${mins}m';
    }
    return '${mins}m';
  }

  Widget _buildTimeInput(TextEditingController controller, String hint, int maxValue) {
    return SizedBox(
      width: 50,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          filled: false,
          fillColor: Colors.transparent,
        ),
        onChanged: (value) {
          final num = int.tryParse(value);
          if (num != null && num > maxValue) {
            controller.text = maxValue.toString().padLeft(2, '0');
            controller.selection = TextSelection.fromPosition(
              TextPosition(offset: controller.text.length),
            );
          }
          setState(() {}); // Update duration
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final durationMinutes = _calculateDurationMinutes();

    return AlertDialog(
      title: const Text('Set Session Times'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Start Time Column
              Expanded(
                child: Column(
                  children: [
                    // Time input fields
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildTimeInput(_startHourController, 'HH', 23),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Text(':', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        ),
                        _buildTimeInput(_startMinuteController, 'MM', 59),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Label
                    const Text(
                      'Start Time',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // End Time Column
              Expanded(
                child: Column(
                  children: [
                    // Time input fields
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildTimeInput(_endHourController, 'HH', 23),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4),
                          child: Text(':', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        ),
                        _buildTimeInput(_endMinuteController, 'MM', 59),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Label
                    const Text(
                      'End Time',
                      style: TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Duration Display
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.timer_outlined, color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  'Duration: ${_formatDuration(durationMinutes)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final startHour = int.tryParse(_startHourController.text) ?? 0;
            final startMin = int.tryParse(_startMinuteController.text) ?? 0;
            final endHour = int.tryParse(_endHourController.text) ?? 0;
            final endMin = int.tryParse(_endMinuteController.text) ?? 0;

            Navigator.pop(context, {
              'start': TimeOfDay(hour: startHour, minute: startMin),
              'end': TimeOfDay(hour: endHour, minute: endMin),
            });
          },
          child: const Text('Set'),
        ),
      ],
    );
  }
}
