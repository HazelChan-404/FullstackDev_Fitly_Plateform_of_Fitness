import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/exercise.dart' as exercise_model;
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/services/workout_manager.dart';
import 'package:workout_tracker/features/workout/widgets/exercise_search_dialog.dart';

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
    extends ConsumerState<WorkoutSessionDetailScreen> {
  bool _isEditMode = false;
  late Workout _editableWorkout;
  late List<ExerciseEntryWithSets> _editableExercises;
  late TextEditingController _nameController;
  DateTime? _editableStartTime;
  DateTime? _editableEndTime;

  // Change tracking
  final Set<String> _newExerciseIds = {};
  final Set<String> _modifiedExerciseIds = {};
  final Set<String> _deletedExerciseIds = {};
  final Set<String> _newSetIds = {};
  final Set<String> _modifiedSetIds = {};
  final Set<String> _deletedSetIds = {};
  bool _workoutModified = false;

  @override
  void initState() {
    super.initState();
    _editableWorkout = widget.workoutDetails.workout;
    _editableExercises = List.from(widget.workoutDetails.exerciseEntries);
    _nameController = TextEditingController(text: _editableWorkout.name);
    _editableStartTime = _editableWorkout.startTime;
    _editableEndTime = _editableWorkout.endTime;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _clearChangeTracking() {
    _newExerciseIds.clear();
    _modifiedExerciseIds.clear();
    _deletedExerciseIds.clear();
    _newSetIds.clear();
    _modifiedSetIds.clear();
    _deletedSetIds.clear();
    _workoutModified = false;
  }

  void _trackSetModified(String setId) {
    if (!setId.startsWith('temp_')) {
      _modifiedSetIds.add(setId);
    }
  }

  void _trackSetAdded(String setId) {
    _newSetIds.add(setId);
  }

  void _trackSetDeleted(String setId) {
    _newSetIds.remove(setId);
    _modifiedSetIds.remove(setId);
    if (!setId.startsWith('temp_')) {
      _deletedSetIds.add(setId);
    }
  }

  void _trackExerciseAdded(String exerciseId) {
    _newExerciseIds.add(exerciseId);
  }

  void _trackExerciseDeleted(String exerciseId) {
    _newExerciseIds.remove(exerciseId);
    _modifiedExerciseIds.remove(exerciseId);
    if (!exerciseId.startsWith('temp_')) {
      _deletedExerciseIds.add(exerciseId);
    }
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _editableWorkout.name,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          if (!_isEditMode)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditMode = true;
                  _clearChangeTracking();
                });
              },
              tooltip: 'Edit Workout',
            ),
        ],
      ),
      body: Column(
        children: [
          // Workout Header
          _buildWorkoutHeader(),

          // Exercises List
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.fitness_center,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Exercises (${_editableExercises.length})',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (_isEditMode) ...[
                        const Spacer(),
                        IconButton.filled(
                          icon: const Icon(Icons.add, size: 20),
                          onPressed: _addExercise,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(36, 36),
                          ),
                          tooltip: 'Add Exercise',
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  ..._editableExercises.asMap().entries.map((entry) {
                    final index = entry.key;
                    final exerciseWithSets = entry.value;
                    return _buildExerciseCard(index, exerciseWithSets);
                  }),
                ],
              ),
            ),
          ),

          // Edit Mode Actions
          if (_isEditMode)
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
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _handleCancel,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _saveChanges,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          minimumSize: const Size.fromHeight(48),
                        ),
                        child: const Text('Save Changes'),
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

  Widget _buildWorkoutHeader() {
    final duration = _editableEndTime != null && _editableStartTime != null
        ? _editableEndTime!.difference(_editableStartTime!)
        : Duration.zero;
    final durationMinutes = duration.inMinutes;
    final durationStr = duration.inHours > 0
        ? '${duration.inHours}h ${duration.inMinutes.remainder(60)}m'
        : '${duration.inMinutes}m';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isEditMode)
            TextField(
              controller: _nameController,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              decoration: const InputDecoration(
                labelText: 'Session',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                // Track modification without calling setState
                _workoutModified = true;
              },
              onTapOutside: (event) {
                // Auto-save when clicking outside
                FocusScope.of(context).unfocus();
                if (_workoutModified && _nameController.text.trim().isNotEmpty) {
                  _autoSaveWorkoutName();
                }
              },
              onEditingComplete: () {
                // Auto-save when pressing enter/done
                FocusScope.of(context).unfocus();
                if (_workoutModified && _nameController.text.trim().isNotEmpty) {
                  _autoSaveWorkoutName();
                }
              },
            )
          else
            Text(
              _editableWorkout.name,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Date (left, aligned left)
              Expanded(
                child: _isEditMode
                    ? InkWell(
                        onTap: () => _pickDate(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _formatDate(_editableStartTime ?? DateTime.now()),
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey.shade700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: Colors.grey.shade600,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(_editableStartTime ?? DateTime.now()),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey.shade700,
                                ),
                          ),
                        ],
                      ),
              ),
              const SizedBox(width: 16),
              // Duration (right, aligned right)
              _isEditMode
                  ? InkWell(
                      onTap: () => _pickDuration(durationMinutes),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: Colors.grey.shade600,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              durationStr,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey.shade700,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          durationStr,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey.shade700,
                              ),
                        ),
                      ],
                    ),
            ],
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

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: typeColor.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Exercise Header
              Container(
                padding: const EdgeInsets.all(8),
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
                        size: 18,
                        color: typeColor.withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exerciseName,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            exerciseType.displayName,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: typeColor.withOpacity(0.8),
                                ),
                          ),
                        ],
                      ),
                    ),
                    if (_isEditMode)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _removeExercise(index),
                        tooltip: 'Remove Exercise',
                      ),
                  ],
                ),
              ),
              // Sets Table
              _buildSetsTable(index, exerciseWithSets, exerciseType),
              // Add Set Button (Edit Mode)
              if (_isEditMode)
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
        // Table Header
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
              const SizedBox(width: 40), // Set number
              ..._buildTableHeaders(exerciseType),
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

  List<Widget> _buildTableHeaders(exercise_model.ExerciseType exerciseType) {
    final headerStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.bold,
          fontSize: 10,
        );

    switch (exerciseType) {
      case exercise_model.ExerciseType.cardio:
        return [
          Expanded(
            flex: 2,
            child: Text('Data', style: headerStyle, textAlign: TextAlign.left),
          ),
          Expanded(
            child: Text('Duration', style: headerStyle, textAlign: TextAlign.right),
          ),
        ];
      case exercise_model.ExerciseType.bodyweight:
        return [
          Expanded(
            flex: 2,
            child: Text('Reps', style: headerStyle, textAlign: TextAlign.left),
          ),
        ];
      case exercise_model.ExerciseType.strength:
      default:
        return [
          Expanded(
            flex: 2,
            child: Text('Weight x Reps', style: headerStyle, textAlign: TextAlign.left),
          ),
          Expanded(
            child: Text('Volume', style: headerStyle, textAlign: TextAlign.right),
          ),
        ];
    }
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
          // Set Number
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
          ..._buildSetFields(exerciseIndex, setIndex, set, exerciseType),
        ],
      ),
    );

    // Wrap in Dismissible only in edit mode
    if (_isEditMode) {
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

  List<Widget> _buildSetFields(int exerciseIndex, int setIndex, WorkoutSet set, exercise_model.ExerciseType exerciseType) {
    final cellStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12);

    switch (exerciseType) {
      case exercise_model.ExerciseType.cardio:
        // Convert seconds to minutes for display
        final durationMinutes = ((set.duration ?? 0) / 60).round();
        return [
          Expanded(
            flex: 2,
            child: _isEditMode
                ? _buildDistanceControl(exerciseIndex, setIndex, set.distance ?? 0.0)
                : Text(
                    '${set.distance?.toStringAsFixed(1) ?? 0} km',
                    style: cellStyle,
                    textAlign: TextAlign.left,
                  ),
          ),
          Expanded(
            child: _isEditMode
                ? _buildDurationControl(exerciseIndex, setIndex, durationMinutes)
                : Text(
                    '$durationMinutes min',
                    style: cellStyle,
                    textAlign: TextAlign.right,
                  ),
          ),
        ];
      case exercise_model.ExerciseType.bodyweight:
        return [
          Expanded(
            flex: 2,
            child: _isEditMode
                ? _buildRepsControl(exerciseIndex, setIndex, set.reps ?? 0)
                : Text(
                    '${set.reps ?? 0} reps',
                    style: cellStyle,
                    textAlign: TextAlign.left,
                  ),
          ),
        ];
      case exercise_model.ExerciseType.strength:
      default:
        final volume = (set.weight ?? 0) * (set.reps ?? 0);
        return [
          Expanded(
            flex: 2,
            child: _isEditMode
                ? Row(
                    children: [
                      Expanded(
                        child: _buildWeightControl(exerciseIndex, setIndex, set.weight ?? 0),
                      ),
                      const SizedBox(width: 4),
                      const Text('x', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _buildRepsControl(exerciseIndex, setIndex, set.reps ?? 0),
                      ),
                    ],
                  )
                : Text(
                    '${set.weight?.toStringAsFixed(1) ?? 0} kg x ${set.reps ?? 0}',
                    style: cellStyle,
                    textAlign: TextAlign.left,
                  ),
          ),
          Expanded(
            child: Text(
              '${volume.toStringAsFixed(0)} kg',
              style: cellStyle?.copyWith(
                color: Colors.blue.shade700,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ];
    }
  }

  Widget _buildRepsControl(int exerciseIndex, int setIndex, int currentReps) {
    return Row(
      mainAxisSize: MainAxisSize.min,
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

        _workoutModified = true;
      });

      // Auto-save the date change
      _autoSaveDateAndDuration();
    }
  }

  Future<void> _pickDuration(int currentMinutes) async {
    final result = await showDialog<int>(
      context: context,
      builder: (context) => _DurationPickerDialog(initialMinutes: currentMinutes),
    );

    if (result != null && _editableStartTime != null) {
      setState(() {
        _editableEndTime = _editableStartTime!.add(Duration(minutes: result));
        _workoutModified = true;
      });

      // Auto-save the duration change
      _autoSaveDateAndDuration();
    }
  }

  Future<void> _autoSaveDateAndDuration() async {
    if (_editableStartTime == null) return;

    try {
      final database = ref.read(databaseProvider);
      await database.workoutDao.updateWorkout(
        _editableWorkout.id,
        WorkoutsTableCompanion(
          startTime: _editableStartTime != null ? Value(_editableStartTime!) : const Value.absent(),
          endTime: _editableEndTime != null ? Value(_editableEndTime!) : const Value.absent(),
          duration: Value(_editableEndTime != null && _editableStartTime != null
              ? _editableEndTime!.difference(_editableStartTime!).inMinutes
              : null),
          updatedAt: Value(DateTime.now()),
        ),
      );

      // Update local state
      _editableWorkout = WorkoutsTableData(
        id: _editableWorkout.id,
        userId: _editableWorkout.userId,
        name: _editableWorkout.name,
        startTime: _editableStartTime!,  // Safe because we check for null at start of method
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

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Date/Duration saved'),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save date/duration: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleCancel() {
    // Check if any changes were made
    final hasChanges = _newExerciseIds.isNotEmpty ||
                       _modifiedExerciseIds.isNotEmpty ||
                       _deletedExerciseIds.isNotEmpty ||
                       _newSetIds.isNotEmpty ||
                       _modifiedSetIds.isNotEmpty ||
                       _deletedSetIds.isNotEmpty ||
                       _workoutModified;

    if (!hasChanges) {
      // No changes, just exit edit mode
      setState(() {
        _isEditMode = false;
        _editableWorkout = widget.workoutDetails.workout;
        _editableExercises = List.from(widget.workoutDetails.exerciseEntries);
        _nameController.text = _editableWorkout.name;
        _clearChangeTracking();
      });
      return;
    }

    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text('You have unsaved changes. Are you sure you want to discard them?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue Editing'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _isEditMode = false;
                _editableWorkout = widget.workoutDetails.workout;
                _editableExercises = List.from(widget.workoutDetails.exerciseEntries);
                _nameController.text = _editableWorkout.name;
                _clearChangeTracking();
              });
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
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

    // Track as new
    _trackExerciseAdded(exerciseEntryId);
    _trackSetAdded(firstSetId);

    // Add to editable exercises list
    setState(() {
      _editableExercises.add(ExerciseEntryWithSets(
        entry: newExerciseEntry,
        sets: [defaultSet],
      ));
    });
  }

  void _removeExercise(int index) {
    setState(() {
      final removedExercise = _editableExercises[index];

      // Track the deleted exercise
      _trackExerciseDeleted(removedExercise.entry.id);

      // Also track all its sets as deleted
      for (final set in removedExercise.sets) {
        _trackSetDeleted(set.id);
      }

      _editableExercises.removeAt(index);
    });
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

    // Track the new set
    _trackSetAdded(newSetId);

    setState(() {
      _editableExercises[exerciseIndex] = ExerciseEntryWithSets(
        entry: exerciseWithSets.entry,
        sets: [...sets, newSet],
      );
    });
  }

  void _removeSetAt(int exerciseIndex, int setIndex) {
    setState(() {
      final exerciseWithSets = _editableExercises[exerciseIndex];
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);
      final removedSet = newSets[setIndex];

      // Track the deletion
      _trackSetDeleted(removedSet.id);

      newSets.removeAt(setIndex);
      _editableExercises[exerciseIndex] = ExerciseEntryWithSets(
        entry: exerciseWithSets.entry,
        sets: newSets,
      );
    });
  }

  void _updateSetReps(int exerciseIndex, int setIndex, int newReps) {
    final exerciseWithSets = _editableExercises[exerciseIndex];
    final oldSet = exerciseWithSets.sets[setIndex];
    final setId = oldSet.id;

    setState(() {
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);

      // Track the modification
      _trackSetModified(oldSet.id);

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

    // Auto-save the set change
    _autoSaveSet(setId, newReps: newReps);
  }

  void _updateSetWeight(int exerciseIndex, int setIndex, double newWeight) {
    final exerciseWithSets = _editableExercises[exerciseIndex];
    final oldSet = exerciseWithSets.sets[setIndex];
    final setId = oldSet.id;

    setState(() {
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);

      // Track the modification
      _trackSetModified(oldSet.id);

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

    // Auto-save the set change
    _autoSaveSet(setId, newWeight: newWeight);
  }

  void _updateSetDistance(int exerciseIndex, int setIndex, double newDistance) {
    final exerciseWithSets = _editableExercises[exerciseIndex];
    final oldSet = exerciseWithSets.sets[setIndex];
    final setId = oldSet.id;

    setState(() {
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);

      // Track the modification
      _trackSetModified(oldSet.id);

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

    // Auto-save the set change
    _autoSaveSet(setId, newDistance: newDistance);
  }

  void _updateSetDuration(int exerciseIndex, int setIndex, int newMinutes) {
    final exerciseWithSets = _editableExercises[exerciseIndex];
    final oldSet = exerciseWithSets.sets[setIndex];
    final setId = oldSet.id;

    // Convert minutes to seconds for storage
    final newDurationSeconds = newMinutes * 60;

    setState(() {
      final newSets = List<WorkoutSet>.from(exerciseWithSets.sets);

      // Track the modification
      _trackSetModified(oldSet.id);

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

    // Auto-save the set change
    _autoSaveSet(setId, newDuration: newDurationSeconds);
  }

  Future<void> _autoSaveSet(String setId, {int? newReps, double? newWeight, double? newDistance, int? newDuration}) async {
    // Skip temp IDs (newly added sets that haven't been saved yet)
    if (setId.startsWith('temp_')) return;

    try {
      final database = ref.read(databaseProvider);

      // Find the set to get current values
      WorkoutSet? set;
      for (final exercise in _editableExercises) {
        try {
          set = exercise.sets.firstWhere((s) => s.id == setId);
          break;
        } catch (_) {
          // Continue searching
        }
      }

      if (set == null) return;

      // Update the set in the database
      await database.workoutSetDao.updateWorkoutSet(
        setId,
        WorkoutSetsTableCompanion(
          weight: Value(newWeight ?? set.weight),
          reps: Value(newReps ?? set.reps),
          distance: Value(newDistance ?? set.distance),
          duration: Value(newDuration ?? set.duration),
          updatedAt: Value(DateTime.now()),
        ),
      );

      debugPrint('Auto-saved set $setId: weight=${newWeight ?? set.weight}, reps=${newReps ?? set.reps}, distance=${newDistance ?? set.distance}, duration=${newDuration ?? set.duration}');
    } catch (e) {
      debugPrint('Failed to auto-save set: $e');
      // Silently fail - the user can still use "Save Changes" button
    }
  }

  Future<void> _autoSaveWorkoutName() async {
    if (_nameController.text.trim().isEmpty) return;

    try {
      final database = ref.read(databaseProvider);
      await database.workoutDao.updateWorkout(
        _editableWorkout.id,
        WorkoutsTableCompanion(
          name: Value(_nameController.text.trim()),
          updatedAt: Value(DateTime.now()),
        ),
      );

      // Update local state
      _editableWorkout = WorkoutsTableData(
        id: _editableWorkout.id,
        userId: _editableWorkout.userId,
        name: _nameController.text.trim(),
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

      // Reset workout modified flag since we just saved
      _workoutModified = false;

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Session name saved'),
            duration: Duration(seconds: 1),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save session name: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveChanges() async {
    // Validate before saving
    final validationError = _validateWorkoutData();
    if (validationError != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(validationError),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    // Show loading indicator
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    try {
      final database = ref.read(databaseProvider);

      // Execute all operations in a transaction for atomicity
      await database.transaction(() async {
        // 1. Update workout if modified
        if (_workoutModified) {
          await database.workoutDao.updateWorkout(
            _editableWorkout.id,
            WorkoutsTableCompanion(
              name: Value(_nameController.text.trim()),
              updatedAt: Value(DateTime.now()),
            ),
          );
        }

        // 2. Delete removed exercises and their sets
        for (final exerciseId in _deletedExerciseIds) {
          // Delete sets first (foreign key constraint)
          final sets = await database.workoutSetDao.getExerciseEntrySets(exerciseId);
          for (final set in sets) {
            await database.workoutSetDao.deleteWorkoutSet(set.id);
          }
          // Then delete exercise entry
          await database.exerciseEntryDao.deleteExerciseEntry(exerciseId);
        }

        // 3. Delete removed sets
        for (final setId in _deletedSetIds) {
          if (!setId.startsWith('temp_')) {
            await database.workoutSetDao.deleteWorkoutSet(setId);
          }
        }

        // 4. Create new exercises
        for (final exerciseId in _newExerciseIds) {
          final exercise = _editableExercises.firstWhere(
            (e) => e.entry.id == exerciseId,
          );

          // Generate a proper ID for the exercise entry
          final newExerciseId = exerciseId.startsWith('temp_')
              ? 'ex_${DateTime.now().millisecondsSinceEpoch}_${exercise.entry.exerciseId}'
              : exerciseId;

          await database.exerciseEntryDao.createExerciseEntry(
            ExerciseEntriesTableCompanion.insert(
              id: newExerciseId,
              workoutId: _editableWorkout.id,
              exerciseId: exercise.entry.exerciseId,
              notes: Value(exercise.entry.notes),
              completed: Value(exercise.entry.completed),
              order: exercise.entry.order,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );

          // Update sets to reference the new exercise ID
          if (exerciseId.startsWith('temp_')) {
            for (int i = 0; i < _editableExercises.length; i++) {
              if (_editableExercises[i].entry.id == exerciseId) {
                final updatedSets = _editableExercises[i].sets.map((set) {
                  return WorkoutSetsTableData(
                    id: set.id,
                    exerciseEntryId: newExerciseId,
                    type: set.type,
                    weight: set.weight,
                    reps: set.reps,
                    duration: set.duration,
                    distance: set.distance,
                    workTime: set.workTime,
                    restTime: set.restTime,
                    perceivedExertion: set.perceivedExertion,
                    completed: set.completed,
                    order: set.order,
                    timestamp: set.timestamp,
                    notes: set.notes,
                    createdAt: set.createdAt,
                    updatedAt: set.updatedAt,
                  );
                }).toList();

                _editableExercises[i] = ExerciseEntryWithSets(
                  entry: ExerciseEntriesTableData(
                    id: newExerciseId,
                    workoutId: exercise.entry.workoutId,
                    exerciseId: exercise.entry.exerciseId,
                    notes: exercise.entry.notes,
                    completed: exercise.entry.completed,
                    order: exercise.entry.order,
                    totalVolume: exercise.entry.totalVolume,
                    totalSets: exercise.entry.totalSets,
                    createdAt: exercise.entry.createdAt,
                    updatedAt: exercise.entry.updatedAt,
                  ),
                  sets: updatedSets,
                );
                break;
              }
            }
          }
        }

        // 5. Create new sets
        for (final setId in _newSetIds) {
          WorkoutSet? set;
          for (final exercise in _editableExercises) {
            try {
              set = exercise.sets.firstWhere((s) => s.id == setId);
              break;
            } catch (_) {
              // Continue searching
            }
          }

          if (set != null) {
            final newId = setId.startsWith('temp_')
                ? 'set_${DateTime.now().millisecondsSinceEpoch}_${set.order}'
                : setId;

            await database.workoutSetDao.createWorkoutSet(
              WorkoutSetsTableCompanion.insert(
                id: newId,
                exerciseEntryId: set.exerciseEntryId,
                type: set.type,
                weight: Value(set.weight),
                reps: Value(set.reps),
                duration: Value(set.duration),
                distance: Value(set.distance),
                workTime: Value(set.workTime),
                restTime: Value(set.restTime),
                perceivedExertion: Value(set.perceivedExertion),
                completed: Value(set.completed),
                order: set.order,
                timestamp: DateTime.now(),
                notes: Value(set.notes),
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
            );
          }
        }

        // 6. Update modified sets
        for (final setId in _modifiedSetIds) {
          if (setId.startsWith('temp_')) continue; // Skip temp IDs

          WorkoutSet? set;
          for (final exercise in _editableExercises) {
            try {
              set = exercise.sets.firstWhere((s) => s.id == setId);
              break;
            } catch (_) {
              // Continue searching
            }
          }

          if (set != null) {
            await database.workoutSetDao.updateWorkoutSet(
              set.id,
              WorkoutSetsTableCompanion(
                weight: Value(set.weight),
                reps: Value(set.reps),
                duration: Value(set.duration),
                distance: Value(set.distance),
                completed: Value(set.completed),
                updatedAt: Value(DateTime.now()),
              ),
            );
          }
        }

        // 7. Update exercise entry metadata (total volume, sets count)
        for (final exercise in _editableExercises) {
          if (_modifiedExerciseIds.contains(exercise.entry.id) ||
              _newExerciseIds.contains(exercise.entry.id) ||
              exercise.sets.any((s) => _modifiedSetIds.contains(s.id)) ||
              exercise.sets.any((s) => _newSetIds.contains(s.id))) {
            final completedSets = exercise.sets.where((s) => s.completed).length;
            double totalVolume = 0;
            for (final set in exercise.sets.where((s) => s.completed)) {
              totalVolume += (set.weight ?? 0) * (set.reps ?? 0);
            }

            await database.exerciseEntryDao.updateExerciseEntry(
              exercise.entry.id,
              ExerciseEntriesTableCompanion(
                totalSets: Value(completedSets),
                totalVolume: Value(totalVolume),
                updatedAt: Value(DateTime.now()),
              ),
            );
          }
        }
      });

      // Close loading dialog
      if (mounted) Navigator.of(context).pop();

      // Update the editable workout with the new name
      if (_workoutModified) {
        _editableWorkout = WorkoutsTableData(
          id: _editableWorkout.id,
          userId: _editableWorkout.userId,
          name: _nameController.text.trim(),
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
      }

      // Exit edit mode and clear tracking
      setState(() {
        _isEditMode = false;
        _clearChangeTracking();
      });

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Workout updated successfully'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (error) {
      // Close loading dialog
      if (mounted) Navigator.of(context).pop();

      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save changes: ${error.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }
}

// Duration Picker Dialog
class _DurationPickerDialog extends StatefulWidget {
  final int initialMinutes;

  const _DurationPickerDialog({required this.initialMinutes});

  @override
  State<_DurationPickerDialog> createState() => _DurationPickerDialogState();
}

class _DurationPickerDialogState extends State<_DurationPickerDialog> {
  late int _hours;
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _hours = widget.initialMinutes ~/ 60;
    _minutes = widget.initialMinutes % 60;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Set Duration'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Hours
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_drop_up),
                    onPressed: () => setState(() => _hours++),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _hours.toString().padLeft(2, '0'),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_drop_down),
                    onPressed: () => setState(() {
                      if (_hours > 0) _hours--;
                    }),
                  ),
                  const Text('hours'),
                ],
              ),
              const SizedBox(width: 16),
              const Text(':', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(width: 16),
              // Minutes
              Column(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_drop_up),
                    onPressed: () => setState(() {
                      _minutes += 5;
                      if (_minutes >= 60) {
                        _minutes = 0;
                        _hours++;
                      }
                    }),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _minutes.toString().padLeft(2, '0'),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_drop_down),
                    onPressed: () => setState(() {
                      _minutes -= 5;
                      if (_minutes < 0) {
                        if (_hours > 0) {
                          _minutes = 55;
                          _hours--;
                        } else {
                          _minutes = 0;
                        }
                      }
                    }),
                  ),
                  const Text('minutes'),
                ],
              ),
            ],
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
            final totalMinutes = (_hours * 60) + _minutes;
            Navigator.pop(context, totalMinutes);
          },
          child: const Text('Set'),
        ),
      ],
    );
  }
}
