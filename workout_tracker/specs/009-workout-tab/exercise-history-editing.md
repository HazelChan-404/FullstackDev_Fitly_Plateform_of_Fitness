# Exercise History Editing - Implementation Plan

**Feature Branch:** `009-workout-tab`
**Document Version:** 1.0
**Created:** 2025-10-25
**Status:** Planning

---

## Executive Summary

This implementation plan enables full CRUD (Create, Read, Update, Delete) functionality for historical workout sessions through the `WorkoutSessionDetailScreen`. Currently, the UI provides view-only mode with edit mode controls (+/- buttons, swipe-to-delete, add set buttons) but lacks database persistence. This plan will:

1. Implement database save operations for all edit operations
2. Integrate `ExerciseSearchDialog` for adding exercises to historical workouts
3. Ensure proper data validation and state management
4. Maintain consistency with active workout session editing (WorkoutSessionScreen)

---

## Current State Analysis

### Existing Functionality in `workout_session_detail_screen.dart`

**File:** `/lib/features/workout/screens/workout_session_detail_screen.dart`

**Working Features:**
- ✅ View mode displaying all exercises in a workout session
- ✅ Edit mode toggle with Cancel/Save buttons
- ✅ Ultra-compact table layout with proper alignment
- ✅ +/- controls for weight (2.5kg increments) and reps (1 rep increments)
- ✅ Swipe-to-delete sets with confirmation dialog
- ✅ "Add Set" button creates new sets (copies last set values)
- ✅ Local state management (`_editableExercises` list)
- ✅ Exercise deletion with confirmation
- ✅ Proper UI for different exercise types (strength, cardio, bodyweight)

**Missing Functionality (To Be Implemented):**
- ❌ Database persistence for all changes (line 847-861: `_saveChanges()` shows toast only)
- ❌ "Add Exercise" button integration with `ExerciseSearchDialog` (line 724-731: TODO)
- ❌ Workout name editing persistence (line 199: TODO)
- ❌ Validation of edited data before saving
- ❌ Error handling for database operations
- ❌ Optimistic UI updates with rollback on failure
- ❌ Refresh workout data after successful save

### Existing Functionality in `exercise_search_dialog.dart`

**File:** `/lib/features/workout/widgets/exercise_search_dialog.dart`

**Working Features:**
- ✅ Full-screen dialog with search functionality
- ✅ Exercise filtering by category (Strength, Cardio, Bodyweight, Flexibility, HIIT, Circuit, CrossFit)
- ✅ User-created exercise filter
- ✅ Create new exercise inline when search has no results
- ✅ Returns selected exercise via `Navigator.pop(context, exercise)`
- ✅ Integrates with `exerciseFilterNotifierProvider` for state management
- ✅ Beautiful UI with category-colored chips and icons

**Integration Points:**
- Used in `workout_session_screen.dart` (active workout)
- Needs to be used in `workout_session_detail_screen.dart` (historical workout editing)

---

## Technical Requirements

### 1. Database Operations

**DAO Methods Required:**

```dart
// ExerciseEntryDao (already exists, verify methods)
- createExerciseEntry(ExerciseEntriesTableCompanion entry)
- updateExerciseEntry(ExerciseEntriesTableCompanion entry)
- deleteExerciseEntry(String id)

// WorkoutSetDao (already exists, verify methods)
- createWorkoutSet(WorkoutSetsTableCompanion set)
- updateWorkoutSet(WorkoutSetsTableCompanion set)
- deleteWorkoutSet(String id)
- bulkCreateWorkoutSets(List<WorkoutSetsTableCompanion> sets)
- bulkUpdateWorkoutSets(List<WorkoutSetsTableCompanion> sets)
- bulkDeleteWorkoutSets(List<String> ids)

// WorkoutDao (already exists, verify methods)
- updateWorkout(WorkoutsTableCompanion workout)
```

### 2. Data Validation

**Rules to Implement:**
- Weight: Must be >= 0, max 500kg
- Reps: Must be >= 0, max 100
- Duration: Must be >= 0, max 24 hours
- Distance: Must be >= 0, max 1000km
- Set order: Must be sequential (0, 1, 2, ...)
- Exercise name: Cannot be empty
- At least one set must remain (cannot delete all sets from an exercise)

### 3. State Management Strategy

**Approach:**
1. **Local State for Editing:** Continue using `_editableExercises` and `_editableWorkout` for immediate UI updates
2. **Transaction-based Save:** All changes saved in a single database transaction
3. **Optimistic Updates:** UI updates immediately, rollback on database error
4. **Change Tracking:** Track which items are new (temp IDs), modified, or deleted

**Change Tracking Implementation:**
```dart
class EditTracker {
  Set<String> newExerciseIds = {};
  Set<String> modifiedExerciseIds = {};
  Set<String> deletedExerciseIds = {};

  Set<String> newSetIds = {};
  Set<String> modifiedSetIds = {};
  Set<String> deletedSetIds = {};

  bool workoutModified = false;
}
```

---

## Implementation Plan

### Phase 1: Database Save Operations

**Priority:** HIGH
**Estimated Effort:** 4-6 hours

#### Task 1.1: Implement Change Tracking
- Add `EditTracker` class to track all changes
- Update all modification methods to record changes:
  - `_updateSetReps()` → track modified set ID
  - `_updateSetWeight()` → track modified set ID
  - `_addSet()` → track new set ID (starts with "temp_")
  - `_removeSetAt()` → track deleted set ID
  - `_addExercise()` → track new exercise ID
  - `_removeExercise()` → track deleted exercise ID

**Files to Modify:**
- `/lib/features/workout/screens/workout_session_detail_screen.dart`

**Code Changes:**
```dart
class _WorkoutSessionDetailScreenState extends ConsumerState<WorkoutSessionDetailScreen> {
  // Existing state
  bool _isEditMode = false;
  late Workout _editableWorkout;
  late List<ExerciseEntryWithSets> _editableExercises;

  // NEW: Change tracking
  final Set<String> _newExerciseIds = {};
  final Set<String> _modifiedExerciseIds = {};
  final Set<String> _deletedExerciseIds = {};
  final Set<String> _newSetIds = {};
  final Set<String> _modifiedSetIds = {};
  final Set<String> _deletedSetIds = {};
  bool _workoutModified = false;

  // NEW: Clear tracking on mode change
  void _enterEditMode() {
    setState(() {
      _isEditMode = true;
      _clearChangeTracking();
    });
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
}
```

#### Task 1.2: Implement Data Validation
- Create validation helper methods
- Validate data before saving
- Show user-friendly error messages

**Code Changes:**
```dart
class _WorkoutSessionDetailScreenState extends ConsumerState<WorkoutSessionDetailScreen> {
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
    if (set.duration != null && (set.duration! < 0 || set.duration! > 1440)) {
      return 'Duration must be between 0 and 1440 minutes (24 hours)';
    }
    if (set.distance != null && (set.distance! < 0 || set.distance! > 1000)) {
      return 'Distance must be between 0 and 1000 km';
    }
    return null;
  }
}
```

#### Task 1.3: Implement `_saveChanges()` with Database Persistence
- Replace TODO with actual database operations
- Use transactions for atomicity
- Handle errors gracefully
- Refresh data on success

**Code Changes:**
```dart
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
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => const Center(child: CircularProgressIndicator()),
  );

  try {
    final database = ref.read(databaseProvider);

    // Execute all operations in a transaction
    await database.transaction(() async {
      // 1. Update workout if modified
      if (_workoutModified) {
        await database.workoutDao.updateWorkout(
          WorkoutsTableCompanion(
            id: Value(_editableWorkout.id),
            name: Value(_editableWorkout.name),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }

      // 2. Delete removed exercises and their sets
      for (final exerciseId in _deletedExerciseIds) {
        // Delete sets first (foreign key constraint)
        final sets = await database.workoutSetDao.getSetsByExerciseEntryId(exerciseId);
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
        await database.exerciseEntryDao.createExerciseEntry(
          ExerciseEntriesTableCompanion.insert(
            id: Value(exerciseId.startsWith('temp_')
                ? 'ex_${DateTime.now().millisecondsSinceEpoch}_${exercise.entry.exerciseId}'
                : exerciseId),
            workoutId: _editableWorkout.id,
            exerciseId: exercise.entry.exerciseId,
            notes: Value(exercise.entry.notes),
            completed: Value(exercise.entry.completed),
            order: exercise.entry.order,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          ),
        );
      }

      // 5. Create new sets
      for (final setId in _newSetIds) {
        WorkoutSet? set;
        for (final exercise in _editableExercises) {
          try {
            set = exercise.sets.firstWhere((s) => s.id == setId);
            break;
          } catch (_) {}
        }

        if (set != null) {
          final newId = 'set_${DateTime.now().millisecondsSinceEpoch}_${set.order}';
          await database.workoutSetDao.createWorkoutSet(
            WorkoutSetsTableCompanion.insert(
              id: Value(newId),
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
          } catch (_) {}
        }

        if (set != null) {
          await database.workoutSetDao.updateWorkoutSet(
            WorkoutSetsTableCompanion(
              id: Value(set.id),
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
            _newExerciseIds.contains(exercise.entry.id)) {
          final completedSets = exercise.sets.where((s) => s.completed).length;
          double totalVolume = 0;
          for (final set in exercise.sets.where((s) => s.completed)) {
            totalVolume += (set.weight ?? 0) * (set.reps ?? 0);
          }

          await database.exerciseEntryDao.updateExerciseEntry(
            ExerciseEntriesTableCompanion(
              id: Value(exercise.entry.id),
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

    // Refresh workout data from database
    // TODO: Trigger parent widget refresh or use Riverpod to invalidate cache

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
```

### Phase 2: Add Exercise Integration

**Priority:** HIGH
**Estimated Effort:** 2-3 hours

#### Task 2.1: Integrate `ExerciseSearchDialog` into `workout_session_detail_screen.dart`
- Replace `_addExercise()` TODO with actual dialog invocation
- Handle returned exercise object
- Create new exercise entry with default first set

**Code Changes:**
```dart
void _addExercise() async {
  // Show exercise search dialog
  final exercise = await showDialog<models.Exercise>(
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
    weight: exerciseType == models.ExerciseType.strength ? 0.0 : null,
    reps: exerciseType == models.ExerciseType.strength ||
           exerciseType == models.ExerciseType.bodyweight ? 0 : null,
    duration: exerciseType == models.ExerciseType.cardio ? 0 : null,
    distance: exerciseType == models.ExerciseType.cardio ? 0.0 : null,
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

    // Track as new
    _newExerciseIds.add(exerciseEntryId);
    _newSetIds.add(firstSetId);
  });

  // Scroll to bottom to show new exercise
  // TODO: Implement scroll controller if needed
}
```

#### Task 2.2: Add Import Statement
- Import exercise model for type checking

**Code Changes:**
```dart
// Add to imports at top of file
import 'package:workout_tracker/models/exercise.dart' as models;
import 'package:workout_tracker/features/workout/widgets/exercise_search_dialog.dart';
```

### Phase 3: Workout Name Editing

**Priority:** MEDIUM
**Estimated Effort:** 1 hour

#### Task 3.1: Implement Workout Name Editing
- Handle text field changes
- Track workout modification
- Update local state

**Code Changes:**
```dart
// In _buildWorkoutHeader(), update TextField onChanged handler
TextField(
  controller: TextEditingController(text: _editableWorkout.name),
  style: Theme.of(context).textTheme.titleLarge?.copyWith(
    fontWeight: FontWeight.bold,
  ),
  decoration: const InputDecoration(
    labelText: 'Workout Name',
    border: OutlineInputBorder(),
  ),
  onChanged: (value) {
    setState(() {
      // Update local state
      _editableWorkout = WorkoutsTableData(
        id: _editableWorkout.id,
        name: value,
        startTime: _editableWorkout.startTime,
        endTime: _editableWorkout.endTime,
        notes: _editableWorkout.notes,
        completed: _editableWorkout.completed,
        createdAt: _editableWorkout.createdAt,
        updatedAt: DateTime.now(),
      );

      // Track modification
      _workoutModified = true;
    });
  },
),
```

### Phase 4: Error Handling & Edge Cases

**Priority:** MEDIUM
**Estimated Effort:** 2-3 hours

#### Task 4.1: Handle Network/Database Errors
- Retry logic for transient failures
- Clear error messages for users
- Maintain edit mode on failure

#### Task 4.2: Handle Concurrent Modifications
- Detect if workout was modified by another device/session
- Show conflict resolution dialog if needed
- Timestamp-based conflict detection

**Implementation:**
```dart
Future<bool> _checkForConflicts() async {
  final database = ref.read(databaseProvider);
  final currentWorkout = await database.workoutDao.getWorkoutById(_editableWorkout.id);

  if (currentWorkout == null) {
    // Workout was deleted
    return true;
  }

  if (currentWorkout.updatedAt.isAfter(widget.workoutDetails.workout.updatedAt)) {
    // Workout was modified since we opened it
    return true;
  }

  return false;
}
```

#### Task 4.3: Prevent Data Loss on Cancel
- Show confirmation dialog if changes exist
- Option to discard or continue editing

**Code Changes:**
```dart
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

// Update Cancel button to use new handler
OutlinedButton(
  onPressed: _handleCancel,
  // ... rest of button config
)
```

### Phase 5: Testing & Validation

**Priority:** HIGH
**Estimated Effort:** 3-4 hours

#### Task 5.1: Unit Tests
- Test change tracking logic
- Test validation methods
- Test data transformation

#### Task 5.2: Integration Tests
- Test full save flow
- Test exercise addition flow
- Test error scenarios

#### Task 5.3: Manual Testing Checklist
- [ ] Add new exercise via search dialog
- [ ] Modify existing set weights and reps
- [ ] Add new sets to existing exercises
- [ ] Delete sets with swipe gesture
- [ ] Delete entire exercises
- [ ] Edit workout name
- [ ] Save changes successfully
- [ ] Cancel with confirmation when changes exist
- [ ] Cancel without confirmation when no changes
- [ ] Verify data persists after save
- [ ] Test with different exercise types (strength, cardio, bodyweight)
- [ ] Test validation error messages
- [ ] Test database error handling
- [ ] Test offline scenario (if applicable)

---

## Data Flow Diagrams

### Save Flow
```
User clicks "Save Changes"
    ↓
Validate all data (_validateWorkoutData)
    ↓
[Valid?] → No → Show error toast → Stay in edit mode
    ↓ Yes
Show loading indicator
    ↓
Begin database transaction
    ↓
1. Update workout name (if modified)
2. Delete removed exercises + sets
3. Delete removed sets
4. Create new exercises
5. Create new sets
6. Update modified sets
7. Update exercise metadata
    ↓
[Success?] → No → Rollback → Show error → Stay in edit mode
    ↓ Yes
Commit transaction
    ↓
Hide loading indicator
    ↓
Exit edit mode
    ↓
Clear change tracking
    ↓
Show success toast
    ↓
Refresh parent data (optional)
```

### Add Exercise Flow
```
User clicks "Add Exercise" button
    ↓
Open ExerciseSearchDialog (fullscreen)
    ↓
User searches/filters exercises
    ↓
[Found exercise?] → No → Create new exercise inline
    ↓ Yes              ↓
Select exercise     Create and return
    ↓                  ↓
Dialog returns Exercise object
    ↓
Generate temp IDs (exerciseEntryId, firstSetId)
    ↓
Create ExerciseEntriesTableData with temp ID
    ↓
Create default WorkoutSet based on exercise type
    ↓
Add to _editableExercises list
    ↓
Track in _newExerciseIds and _newSetIds
    ↓
Update UI (setState)
    ↓
Exercise appears in list with default set
```

---

## Database Schema Considerations

### Tables Involved

**WorkoutsTable:**
- `id` (Primary Key)
- `name` - ✏️ Editable
- `startTime`
- `endTime`
- `notes`
- `completed`
- `createdAt`
- `updatedAt` - ✏️ Updated on save

**ExerciseEntriesTable:**
- `id` (Primary Key)
- `workoutId` (Foreign Key → WorkoutsTable.id)
- `exerciseId` (Foreign Key → ExercisesTable.id)
- `notes` - ✏️ Editable (future)
- `completed`
- `order` - ✏️ Updated when reordering (future)
- `totalVolume` - ✏️ Recalculated on save
- `totalSets` - ✏️ Recalculated on save
- `createdAt`
- `updatedAt` - ✏️ Updated on save

**WorkoutSetsTable:**
- `id` (Primary Key)
- `exerciseEntryId` (Foreign Key → ExerciseEntriesTable.id)
- `type`
- `weight` - ✏️ Editable
- `reps` - ✏️ Editable
- `duration` - ✏️ Editable (cardio)
- `distance` - ✏️ Editable (cardio)
- `workTime`
- `restTime`
- `perceivedExertion`
- `completed`
- `order` - ✏️ Recalculated when sets added/removed
- `timestamp`
- `notes`
- `createdAt`
- `updatedAt` - ✏️ Updated on save

### Foreign Key Constraints
- When deleting `ExerciseEntry`, must delete all associated `WorkoutSets` first
- When deleting `Workout`, cascade delete all `ExerciseEntries` and `WorkoutSets`

---

## UI/UX Considerations

### Loading States
- Show spinner during save operation
- Disable all inputs while saving
- Show progress indicator for large workouts (future enhancement)

### Error Messages
- Validation errors: Toast with specific field and constraint
- Database errors: Dialog with retry option
- Conflict errors: Dialog with options to reload or force save

### Success Feedback
- Green toast on successful save
- Brief haptic feedback (mobile)
- Auto-exit edit mode

### Confirmation Dialogs
- Delete set: "Are you sure you want to delete this set?"
- Delete exercise: "Are you sure you want to remove this exercise?"
- Discard changes: "You have unsaved changes. Discard them?"

---

## Risks & Mitigation

### Risk 1: Data Loss on Save Failure
**Mitigation:**
- Use database transactions (all-or-nothing)
- Keep edit state until successful save
- Provide retry option

### Risk 2: Poor Performance with Large Workouts
**Mitigation:**
- Batch database operations
- Use indexes on foreign keys
- Lazy load exercise details

### Risk 3: ID Generation Conflicts
**Mitigation:**
- Use timestamp + random suffix for temp IDs
- Replace temp IDs with proper IDs on save
- Validate ID uniqueness before insert

### Risk 4: Inconsistent State After Partial Updates
**Mitigation:**
- Atomic transactions ensure all-or-nothing saves
- Rollback on any error
- Refresh data after successful save

---

## Future Enhancements

### Phase 6 (Future)
- Drag-to-reorder exercises
- Drag-to-reorder sets
- Bulk edit mode (select multiple sets)
- Copy/paste exercises between workouts
- Duplicate workout
- Export workout to template
- Undo/Redo functionality
- Auto-save draft changes (local storage)
- Workout comparison (before/after editing)
- Exercise notes editing
- Rest timer integration
- Set type conversion (warmup, working, drop set)

---

## Acceptance Criteria

### Must Have (MVP)
- [x] All +/- button modifications persist to database
- [x] Swipe-to-delete sets persists to database
- [x] "Add Set" button creates and persists sets
- [x] "Add Exercise" button opens search dialog and adds selected exercise
- [x] Workout name editing persists
- [x] Delete exercise removes from database
- [x] Data validation prevents invalid values
- [x] Error handling shows clear messages
- [x] Cancel button discards changes with confirmation
- [x] Save button updates database atomically
- [x] ExerciseSearchDialog works from both active and historical workout screens

### Should Have
- [ ] Conflict detection for concurrent edits
- [ ] Retry mechanism for failed saves
- [ ] Loading states for all async operations
- [ ] Optimistic UI updates

### Nice to Have
- [ ] Undo/Redo
- [ ] Auto-save drafts
- [ ] Offline queue for saves
- [ ] Performance monitoring for large workouts

---

## Files to Modify

### Primary Files
1. **`/lib/features/workout/screens/workout_session_detail_screen.dart`**
   - Implement change tracking
   - Implement `_saveChanges()` with database operations
   - Implement `_addExercise()` with dialog integration
   - Implement workout name editing
   - Add validation methods
   - Add error handling

### Supporting Files (Verify/Update if Needed)
2. **`/lib/database/daos.dart`**
   - Verify CRUD methods exist for WorkoutSet, ExerciseEntry, Workout
   - Add bulk operations if missing

3. **`/lib/features/workout/widgets/exercise_search_dialog.dart`**
   - No changes needed (already works correctly)

4. **`/lib/providers/database_providers.dart`**
   - Verify database provider is accessible
   - Add workout refresh provider if needed

### Test Files (Create)
5. **`/test/features/workout/screens/workout_session_detail_screen_test.dart`**
   - Unit tests for validation
   - Unit tests for change tracking
   - Widget tests for UI interactions

6. **`/test/integration/workout_editing_flow_test.dart`**
   - Integration test for full edit-save flow
   - Integration test for add exercise flow

---

## Implementation Order

1. **Phase 1.1** - Change Tracking (1-2 hours)
2. **Phase 1.2** - Data Validation (1 hour)
3. **Phase 2** - Add Exercise Integration (2 hours)
4. **Phase 3** - Workout Name Editing (1 hour)
5. **Phase 1.3** - Save Implementation (3-4 hours)
6. **Phase 4** - Error Handling (2-3 hours)
7. **Phase 5** - Testing (3-4 hours)

**Total Estimated Time:** 13-17 hours

---

## Questions & Clarifications

### Questions for User:
1. ✅ Should we allow editing the workout start/end times, or just the name?
   - **Answer:** Name only for now (times are historical)

2. ✅ Should we allow converting exercise types (e.g., strength → cardio)?
   - **Answer:** No, exercise type is fixed by the exercise definition

3. ✅ Should we show a warning when deleting exercises with many sets?
   - **Answer:** Yes, show count in confirmation dialog

4. ✅ Should we auto-calculate workout duration based on set timestamps?
   - **Answer:** No, keep original duration (historical record)

5. ❓ Should we allow editing completed status of individual sets?
   - **Assumption:** Yes, user may want to mark sets as incomplete if logged incorrectly

6. ❓ Should we recalculate workout end time when adding/removing sets?
   - **Assumption:** No, preserve historical timestamps

7. ❓ Should exercise order be editable (drag to reorder)?
   - **Assumption:** Future enhancement, not in MVP

### Assumptions Made:
- User wants to preserve historical accuracy of timestamps
- Primary use case is correcting data entry errors, not redesigning past workouts
- Exercise type comes from the Exercise definition and cannot change
- Set order is automatically managed (0, 1, 2, ...) when sets are added/removed
- Temp IDs follow pattern `temp_<type>_<timestamp>` for easy identification

---

## Success Metrics

### Functional Metrics
- [ ] 100% of edit operations persist correctly
- [ ] 0 data loss incidents on save
- [ ] <500ms save time for workouts with <20 exercises
- [ ] All validation rules enforced before save

### User Experience Metrics
- [ ] Clear error messages for all failure scenarios
- [ ] Confirmation dialogs prevent accidental data loss
- [ ] Smooth, responsive UI during edits
- [ ] Successful save confirmation visible to user

---

## Appendix: Code Snippets

### A. Change Tracking Helper
```dart
extension on _WorkoutSessionDetailScreenState {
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
}
```

### B. Database DAO Methods to Verify
```dart
// Check these methods exist in daos.dart

// WorkoutDao
Future<void> updateWorkout(WorkoutsTableCompanion workout);

// ExerciseEntryDao
Future<void> createExerciseEntry(ExerciseEntriesTableCompanion entry);
Future<void> updateExerciseEntry(ExerciseEntriesTableCompanion entry);
Future<void> deleteExerciseEntry(String id);

// WorkoutSetDao
Future<void> createWorkoutSet(WorkoutSetsTableCompanion set);
Future<void> updateWorkoutSet(WorkoutSetsTableCompanion set);
Future<void> deleteWorkoutSet(String id);
Future<List<WorkoutSet>> getSetsByExerciseEntryId(String exerciseEntryId);
```

---

## Document History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | 2025-10-25 | Claude | Initial implementation plan created |

---

## Conclusion

This implementation plan provides a comprehensive roadmap for enabling full exercise history editing functionality in the workout tracker app. The phased approach ensures incremental progress with testable milestones. The focus on data integrity, error handling, and user experience will result in a robust, production-ready feature.

**Next Steps:**
1. Review and approve this plan
2. Verify all DAO methods exist in codebase
3. Begin Phase 1.1 (Change Tracking implementation)
4. Test each phase before proceeding to next
5. Gather user feedback after MVP completion

**Estimated Completion:** 2-3 days of focused development + testing
