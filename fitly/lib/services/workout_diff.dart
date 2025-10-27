import 'package:fitly/database/app_database.dart';
import 'package:fitly/models/workout_draft_state.dart';
import 'package:fitly/services/workout_manager.dart';

/// Represents changes to an exercise entry
class ExerciseEntryUpdate {
  final String id;
  final Map<String, dynamic> changedFields;
  final bool orderChanged;

  ExerciseEntryUpdate({
    required this.id,
    required this.changedFields,
    required this.orderChanged,
  });

  @override
  String toString() => 'ExerciseEntryUpdate(id: $id, fields: ${changedFields.keys}, orderChanged: $orderChanged)';
}

/// Represents the minimal diff between two workout states
class WorkoutDiff {
  // Workout-level changes
  final bool workoutModified;
  final Map<String, dynamic> workoutChangedFields;

  // Exercise-level changes
  final List<ExerciseEntryWithSets> exercisesAdded;
  final List<String> exercisesRemoved;
  final List<ExerciseEntryUpdate> exercisesUpdated;

  // Set-level changes
  final List<WorkoutSet> setsAdded;
  final List<String> setsRemoved;
  final List<WorkoutSet> setsUpdated;

  WorkoutDiff({
    required this.workoutModified,
    required this.workoutChangedFields,
    required this.exercisesAdded,
    required this.exercisesRemoved,
    required this.exercisesUpdated,
    required this.setsAdded,
    required this.setsRemoved,
    required this.setsUpdated,
  });

  bool get hasChanges =>
      workoutModified ||
      exercisesAdded.isNotEmpty ||
      exercisesRemoved.isNotEmpty ||
      exercisesUpdated.isNotEmpty ||
      setsAdded.isNotEmpty ||
      setsRemoved.isNotEmpty ||
      setsUpdated.isNotEmpty;

  @override
  String toString() {
    return 'WorkoutDiff(\n'
        '  workoutModified: $workoutModified,\n'
        '  exercisesAdded: ${exercisesAdded.length},\n'
        '  exercisesRemoved: ${exercisesRemoved.length},\n'
        '  exercisesUpdated: ${exercisesUpdated.length},\n'
        '  setsAdded: ${setsAdded.length},\n'
        '  setsRemoved: ${setsRemoved.length},\n'
        '  setsUpdated: ${setsUpdated.length}\n'
        ')';
  }
}

/// Compute minimal diff between original and draft workout states
WorkoutDiff computeWorkoutDiff(
  WorkoutDraftState original,
  WorkoutDraftState draft,
) {
  // 1. Compare workout-level scalar fields
  final workoutChangedFields = <String, dynamic>{};
  bool workoutModified = false;

  if (original.workout.name != draft.workout.name) {
    workoutChangedFields['name'] = draft.workout.name;
    workoutModified = true;
  }
  if (original.workout.startTime != draft.workout.startTime) {
    workoutChangedFields['startTime'] = draft.workout.startTime;
    workoutModified = true;
  }
  if (original.workout.endTime != draft.workout.endTime) {
    workoutChangedFields['endTime'] = draft.workout.endTime;
    workoutModified = true;
  }
  if (original.workout.status != draft.workout.status) {
    workoutChangedFields['status'] = draft.workout.status;
    workoutModified = true;
  }
  if (original.workout.notes != draft.workout.notes) {
    workoutChangedFields['notes'] = draft.workout.notes;
    workoutModified = true;
  }

  // 2. Build ID maps for exercises
  final originalExerciseMap = <String, ExerciseEntryWithSets>{
    for (var e in original.exercises) e.entry.id: e,
  };

  final draftExerciseMap = <String, ExerciseEntryWithSets>{
    for (var e in draft.exercises) e.entry.id: e,
  };

  // 3. Detect added exercises (in draft but not in original, or temp IDs)
  final exercisesAdded = <ExerciseEntryWithSets>[];
  for (final exerciseEntry in draft.exercises) {
    final id = exerciseEntry.entry.id;
    if (id.startsWith('temp_') || !originalExerciseMap.containsKey(id)) {
      exercisesAdded.add(exerciseEntry);
    }
  }

  // 4. Detect removed exercises (in original but not in draft)
  final exercisesRemoved = <String>[];
  for (final id in originalExerciseMap.keys) {
    if (!id.startsWith('temp_') && !draftExerciseMap.containsKey(id)) {
      exercisesRemoved.add(id);
    }
  }

  // 5. Detect updated exercises (same ID, but fields or order changed)
  final exercisesUpdated = <ExerciseEntryUpdate>[];
  for (final draftExercise in draft.exercises) {
    final id = draftExercise.entry.id;

    // Skip temp IDs (they're in added list) and removed ones
    if (id.startsWith('temp_') || !originalExerciseMap.containsKey(id)) {
      continue;
    }

    final originalExercise = originalExerciseMap[id]!;
    final changedFields = <String, dynamic>{};
    bool hasChanges = false;

    // Compare scalar fields
    if (originalExercise.entry.exerciseId != draftExercise.entry.exerciseId) {
      changedFields['exerciseId'] = draftExercise.entry.exerciseId;
      hasChanges = true;
    }
    if (originalExercise.entry.notes != draftExercise.entry.notes) {
      changedFields['notes'] = draftExercise.entry.notes;
      hasChanges = true;
    }
    if (originalExercise.entry.completed != draftExercise.entry.completed) {
      changedFields['completed'] = draftExercise.entry.completed;
      hasChanges = true;
    }

    // Check if order changed
    final originalIndex = original.exercises.indexOf(originalExercise);
    final draftIndex = draft.exercises.indexOf(draftExercise);
    final orderChanged = originalIndex != draftIndex;

    if (orderChanged) {
      changedFields['order'] = draftExercise.entry.order;
      hasChanges = true;
    }

    if (hasChanges) {
      exercisesUpdated.add(ExerciseEntryUpdate(
        id: id,
        changedFields: changedFields,
        orderChanged: orderChanged,
      ));
    }
  }

  // 6. Detect set changes (add/remove/update)
  final setsAdded = <WorkoutSet>[];
  final setsRemoved = <String>[];
  final setsUpdated = <WorkoutSet>[];

  // Build set maps for comparison
  final originalSetMap = <String, WorkoutSet>{};
  for (final exercise in original.exercises) {
    for (final set in exercise.sets) {
      originalSetMap[set.id] = set;
    }
  }

  final draftSetMap = <String, WorkoutSet>{};
  for (final exercise in draft.exercises) {
    for (final set in exercise.sets) {
      draftSetMap[set.id] = set;
    }
  }

  // Detect added sets
  for (final set in draftSetMap.values) {
    if (set.id.startsWith('temp_') || !originalSetMap.containsKey(set.id)) {
      setsAdded.add(set);
    }
  }

  // Detect removed sets
  for (final id in originalSetMap.keys) {
    if (!id.startsWith('temp_') && !draftSetMap.containsKey(id)) {
      setsRemoved.add(id);
    }
  }

  // Detect updated sets (compare all relevant fields)
  for (final draftSet in draftSetMap.values) {
    final id = draftSet.id;

    // Skip temp IDs and removed ones
    if (id.startsWith('temp_') || !originalSetMap.containsKey(id)) {
      continue;
    }

    final originalSet = originalSetMap[id]!;

    // CRITICAL: Check if set was moved to a different exercise (parent change)
    // Treat this as delete + insert, not an update
    if (originalSet.exerciseEntryId != draftSet.exerciseEntryId) {
      setsRemoved.add(originalSet.id);
      setsAdded.add(draftSet);
      continue; // Skip update check
    }

    // Compare set fields for same-parent updates
    if (_isSetModified(originalSet, draftSet, original, draft)) {
      setsUpdated.add(draftSet);
    }
  }

  return WorkoutDiff(
    workoutModified: workoutModified,
    workoutChangedFields: workoutChangedFields,
    exercisesAdded: exercisesAdded,
    exercisesRemoved: exercisesRemoved,
    exercisesUpdated: exercisesUpdated,
    setsAdded: setsAdded,
    setsRemoved: setsRemoved,
    setsUpdated: setsUpdated,
  );
}

/// Check if a set has been modified
bool _isSetModified(
  WorkoutSet originalSet,
  WorkoutSet draftSet,
  WorkoutDraftState original,
  WorkoutDraftState draft,
) {
  // Compare all mutable fields
  if (originalSet.weight != draftSet.weight) return true;
  if (originalSet.reps != draftSet.reps) return true;
  if (originalSet.duration != draftSet.duration) return true;
  if (originalSet.distance != draftSet.distance) return true;
  if (originalSet.workTime != draftSet.workTime) return true;
  if (originalSet.restTime != draftSet.restTime) return true;
  if (originalSet.perceivedExertion != draftSet.perceivedExertion) return true;
  if (originalSet.completed != draftSet.completed) return true;
  if (originalSet.order != draftSet.order) return true;
  if (originalSet.notes != draftSet.notes) return true;

  // Compare set status (from setStatuses map)
  final originalStatus = original.setStatuses[originalSet.id];
  final draftStatus = draft.setStatuses[draftSet.id];
  if (originalStatus != draftStatus) return true;

  return false;
}
