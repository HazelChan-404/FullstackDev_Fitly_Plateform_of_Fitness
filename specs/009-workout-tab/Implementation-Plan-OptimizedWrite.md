# Implementation Plan: Optimized Write Operations

**Status**: 🟡 In Progress (40% Complete - Foundation Done, Fixes In Progress)
**Started**: 2025-10-26
**Last Updated**: 2025-10-27
**Feature Doc**: Fea-OptimizingWrite.md

## 🚨 CRITICAL FEEDBACK INCORPORATED

Based on code review feedback, the following critical fixes must be applied before continuing:

1. ✅ **createdAt column** - Added to draft table (v5 migration)
2. ✅ **Size cap** - 128KB warning in saveDraft()
3. ⏳ **CRC32 dirty detection** - Replace unstable hashCode (TODO)
4. ⏳ **Table name verification** - Ensure indexes match schema (TODO)
5. ⏳ **Set move detection** - Handle parent changes properly (TODO)
6. ⏳ **Temp ID mapping** - Stable UUID generation (TODO)
7. ⏳ **cancelDebounce()** - Prevent race conditions (TODO)
8. ⏳ **Max wait debounce** - Add 2-3s max for constant typing (TODO)
9. ⏳ **Lifecycle hooks** - Flush on app pause (TODO)
10. ⏳ **Transaction ordering** - Specific order of operations (TODO)

See "Critical Fixes" section below for details.

## Overview

Implement a "Draft + Diff → Single Transaction" strategy for workout editing that:
- Keeps database writes minimal and atomic
- Provides crash recovery for unsaved edits
- Maintains current "always editable" UX with auto-save for small changes
- Uses explicit Save for bulk operations (add/remove exercises)

## Architecture Decision

**Hybrid Approach** (combining best of both worlds):
- Small changes (name, date, set fields, status) → Auto-save to draft layer only
- Bulk changes (add/remove exercise) → Trigger diff + commit to canonical tables
- Draft persisted with debounce (500ms) for crash recovery
- Original snapshot maintained for Cancel and dirty detection

---

## 🔧 Critical Fixes (From Code Review Feedback)

### ✅ Fix 1 & 2: createdAt Column + Size Cap (COMPLETED)

**Issue**: Draft table needs creation timestamp for recovery UI and size validation.

**Solution Applied**:
- Added `createdAt` column to `WorkoutDraftsTable`
- Migration v4→v5 adds column and backfills with `updatedAt`
- Added 128KB size check in `saveDraft()` with warning
- Updated schema version to 5

**Files Modified**:
- `lib/models/workout_draft.dart`
- `lib/database/daos.dart`
- `lib/database/app_database.dart`

---

### ⏳ Fix 3: CRC32 Dirty Detection (TODO - HIGH PRIORITY)

**Issue**: Dart's `hashCode` is not stable across runs and can have collisions. Current dirty detection is unreliable.

**Solution Required**:
```dart
// In WorkoutDraftState class
import 'dart:convert';
import 'package:archive/archive.dart'; // Add to pubspec.yaml

String toCanonicalJson() {
  // Ensure consistent JSON ordering
  final json = {
    'workout': _sortedMap(workout.toJson()),
    'exercises': exercises.map((e) => {
      'entry': _sortedMap(e.entry.toJson()),
      'sets': e.sets.map((s) => _sortedMap(s.toJson())).toList(),
    }).toList(),
    'setStatuses': Map.fromEntries(
      setStatuses.entries.toList()..sort((a, b) => a.key.compareTo(b.key))
    ).map((k, v) => MapEntry(k, v.name)),
  };
  return jsonEncode(json);
}

Map<String, dynamic> _sortedMap(Map<String, dynamic> map) {
  return Map.fromEntries(
    map.entries.toList()..sort((a, b) => a.key.compareTo(b.key))
  );
}

int get stableHash {
  final bytes = utf8.encode(toCanonicalJson());
  return getCrc32(bytes);
}

bool isDirtyComparedTo(WorkoutDraftState original) {
  return stableHash != original.stableHash;
}
```

**Files to Modify**:
- `lib/models/workout_draft_state.dart`
- `pubspec.yaml` (add `archive` package)

**Usage**:
```dart
// In UI:
final dirty = _currentDraft.isDirtyComparedTo(_originalSnapshot);
```

---

### ⏳ Fix 4: Verify Table Names in Indexes (TODO - MEDIUM PRIORITY)

**Issue**: Indexes reference `exercise_entries_table` / `workout_sets_table` but actual Drift table names may differ.

**Action Required**:
1. Check generated schema for actual table names:
```bash
sqlite3 app.db ".schema" | grep "CREATE TABLE"
```

2. If tables are named differently (e.g., `workout_exercises`, `entries`), update indexes in `_addPerformanceIndexes()`:
```dart
await customStatement(
  'CREATE INDEX IF NOT EXISTS idx_exercise_entries_workout_order '
  'ON exercise_entries_table(workout_id, "order")' // Verify table name!
);
```

3. Verify indexes created:
```sql
SELECT name, sql FROM sqlite_master WHERE type='index';
```

**Files to Check**:
- `lib/database/app_database.dart` (`_addPerformanceIndexes()`)

---

### ⏳ Fix 5: Handle Set Moves Between Exercises (TODO - HIGH PRIORITY)

**Issue**: Current diff doesn't detect when a set is moved from one exercise to another (parent change).

**Solution Required**:
```dart
// In computeWorkoutDiff() - modify set detection logic:

// Detect set parent changes (moves between exercises)
for (final draftSet in draftSetMap.values) {
  final originalSet = originalSetMap[draftSet.id];

  if (originalSet != null &&
      originalSet.exerciseEntryId != draftSet.exerciseEntryId) {
    // Parent changed - treat as delete + insert
    setsRemoved.add(originalSet.id);
    setsAdded.add(draftSet);
    continue; // Skip update check
  }

  // ... existing update logic for same-parent sets
}
```

**Files to Modify**:
- `lib/services/workout_diff.dart` (in `computeWorkoutDiff()`)

**Why**: Moving a set between exercises is semantically a delete+insert, not an update. This ensures proper foreign key handling.

---

### ⏳ Fix 6: Stable Temp ID Mapping (TODO - HIGH PRIORITY)

**Issue**: Temporary IDs (`temp_*`) need stable mapping to real UUIDs within transaction, with cascading to child entities.

**Solution Required**:
```dart
// In OptimizedWorkoutSaver class (to be created in Phase 5):

Future<void> saveWorkoutChanges({
  required WorkoutDraftState original,
  required WorkoutDraftState draft,
}) async {
  final diff = computeWorkoutDiff(original, draft);
  final idMap = <String, String>{}; // temp -> real

  await _db.transaction(() async {
    // 1. Generate real IDs for new exercises
    for (final exerciseEntry in diff.exercisesAdded) {
      if (exerciseEntry.entry.id.startsWith('temp_')) {
        final realId = 'ex_${DateTime.now().millisecondsSinceEpoch}_${Uuid().v4()}';
        idMap[exerciseEntry.entry.id] = realId;
      }
    }

    // 2. Insert exercises with mapped IDs
    for (final exerciseEntry in diff.exercisesAdded) {
      final realExId = idMap[exerciseEntry.entry.id] ?? exerciseEntry.entry.id;
      await _db.exerciseEntryDao.createExerciseEntry(
        exerciseEntry.entry.copyWith(id: realExId)
      );

      // 3. Insert sets with mapped parent IDs
      for (final set in exerciseEntry.sets) {
        final realSetId = set.id.startsWith('temp_')
          ? 'set_${DateTime.now().millisecondsSinceEpoch}_${Uuid().v4()}'
          : set.id;

        await _db.workoutSetDao.createWorkoutSet(
          set.copyWith(
            id: realSetId,
            exerciseEntryId: realExId, // Use mapped parent
          )
        );
      }
    }

    // ... rest of transaction
  });
}
```

**Files to Implement**:
- `lib/services/optimized_workout_saver.dart` (Phase 5)

---

### ⏳ Fix 7: Add cancelDebounce() and flushNow() (TODO - HIGH PRIORITY)

**Issue**: Race condition where debounce timer writes stale draft after Save/Cancel completes.

**Solution Required**:
```dart
// In WorkoutDraftManager class (Phase 4):

class WorkoutDraftManager {
  Timer? _debounceTimer;
  Timer? _maxWaitTimer;

  void cancelDebounce() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
    _maxWaitTimer?.cancel();
    _maxWaitTimer = null;
  }

  Future<void> flushNow(String workoutId, WorkoutDraftState draft) async {
    cancelDebounce(); // Cancel pending timers
    await _saveDraftToDb(workoutId, draft);
  }

  void scheduleDraftSave(String workoutId, WorkoutDraftState draft) {
    _debounceTimer?.cancel();

    // Start max wait timer on first edit
    _maxWaitTimer ??= Timer(Duration(seconds: 3), () {
      _saveDraftToDb(workoutId, draft);
      _maxWaitTimer = null;
    });

    // Normal debounce timer
    _debounceTimer = Timer(Duration(milliseconds: 500), () {
      _saveDraftToDb(workoutId, draft);
      _maxWaitTimer?.cancel();
      _maxWaitTimer = null;
    });
  }
}
```

**Usage in UI**:
```dart
Future<void> _saveChanges() async {
  _draftManager.cancelDebounce(); // CRITICAL: Cancel before save
  // ... compute diff and save
}

void _onCancel() {
  _draftManager.cancelDebounce(); // CRITICAL: Cancel before cancel
  // ... delete draft and restore
}
```

---

### ⏳ Fix 8: Add Lifecycle Hooks (TODO - MEDIUM PRIORITY)

**Issue**: Draft should flush when app goes to background to prevent data loss.

**Solution Required**:
```dart
// In WorkoutSessionDetailScreen:

class _WorkoutSessionDetailScreenState extends ConsumerState<WorkoutSessionDetailScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // ... existing init
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      // App going to background - flush draft immediately
      if (_currentDraft != null) {
        _draftManager.flushNow(widget.workoutDetails.workout.id, _currentDraft!);
      }
    }
  }
}
```

---

### ⏳ Fix 9: Transaction Operation Ordering (TODO - HIGH PRIORITY)

**Issue**: Transaction must execute operations in specific order to avoid foreign key violations.

**Correct Order**:
```dart
await _db.transaction(() async {
  // 1. Update workout scalars (no dependencies)
  if (diff.workoutModified) { ... }

  // 2. DELETE in reverse dependency order
  for (final setId in diff.setsRemoved) {
    await _db.workoutSetDao.deleteWorkoutSet(setId);
  }
  for (final exId in diff.exercisesRemoved) {
    await _db.exerciseEntryDao.deleteExerciseEntry(exId);
    // Sets cascade automatically (if FK ON DELETE CASCADE set)
  }

  // 3. INSERT in dependency order
  for (final exercise in diff.exercisesAdded) {
    final realExId = idMap[exercise.entry.id] ?? exercise.entry.id;
    await _db.exerciseEntryDao.createExerciseEntry(...);

    for (final set in exercise.sets) {
      await _db.workoutSetDao.createWorkoutSet(...);
    }
  }

  // 4. UPDATE existing (no order issues)
  for (final update in diff.exercisesUpdated) {
    await _db.exerciseEntryDao.updateExerciseEntry(...);
  }
  for (final set in diff.setsUpdated) {
    await _db.workoutSetDao.updateWorkoutSet(...);
  }

  // 5. Delete draft AFTER canonical commit succeeds
  await _db.workoutDraftDao.deleteDraft(workoutId);
});
```

**Files to Implement**:
- `lib/services/optimized_workout_saver.dart` (Phase 5)

---

## Tasks

### ✅ Phase 1: Database Layer (COMPLETED)

#### ✅ Task 1.1: Create Draft Storage Table
**File**: `lib/models/workout_draft.dart`
**Status**: ✅ DONE

Created `WorkoutDraftsTable` with:
- `workoutId` (PK, TEXT) - Links to workout being edited
- `draftJson` (TEXT) - Complete draft state as JSON blob
- `updatedAt` (DATETIME) - For crash recovery

```dart
class WorkoutDraftsTable extends Table {
  TextColumn get workoutId => text()();
  TextColumn get draftJson => text()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {workoutId};
}
```

#### ✅ Task 1.2: Create Draft DAO
**File**: `lib/database/daos.dart`
**Status**: ✅ DONE

Created `WorkoutDraftDao` with methods:
- `getDraft(workoutId)` - Load draft for workout
- `saveDraft(workoutId, draftJson)` - Upsert draft
- `deleteDraft(workoutId)` - Cleanup after save/cancel
- `getAllDrafts()` - List all drafts (for recovery UI)
- `cleanupOldDrafts()` - Remove drafts older than 7 days

#### ✅ Task 1.3: Add Performance Indexes
**File**: `lib/database/app_database.dart`
**Status**: ✅ DONE

Added three performance indexes:
```sql
CREATE INDEX idx_exercise_entries_workout_order
  ON exercise_entries_table(workout_id, "order");

CREATE INDEX idx_workout_sets_entry_order
  ON workout_sets_table(exercise_entry_id, "order");

CREATE INDEX idx_workout_sets_timestamp
  ON workout_sets_table(timestamp);
```

#### ✅ Task 1.4: Database Migration
**File**: `lib/database/app_database.dart`
**Status**: ✅ DONE

- Bumped schema version from 3 → 4
- Added migration logic to create draft table and indexes
- Implemented `_addPerformanceIndexes()` helper
- Added `WorkoutDraft` type alias
- Ran `build_runner` successfully

---

### ✅ Phase 2: Draft State Models (COMPLETED)

#### ✅ Task 2.1: Create WorkoutDraftState Model
**File**: `lib/models/workout_draft_state.dart` (NEW)
**Status**: ✅ DONE

Create an immutable model to represent in-memory draft state:

```dart
class WorkoutDraftState {
  final Workout workout;
  final List<ExerciseEntryWithSets> exercises;
  final Map<String, SetStatus> setStatuses;

  // Serialization
  String toJson() { ... }
  static WorkoutDraftState fromJson(String json) { ... }

  // Deep copy for immutability
  WorkoutDraftState copyWith({...}) { ... }

  // Hash for dirty detection
  int get hashCode { ... }
}
```

**Requirements**:
- Must be JSON serializable (for draft persistence)
- Include all editable state (workout metadata, exercises, sets, status)
- Support deep copy for immutability
- Implement hash for dirty detection

**Context**:
- Current `workout_session_detail_screen.dart` uses mutable lists
- Need to preserve current structure but make it serializable
- SetStatus enum already exists (line 11-67 of detail screen)

---

### ⏳ Phase 3: Diff Computation Engine

#### ⏳ Task 3.1: Create Diff Data Structures
**File**: `lib/services/workout_diff.dart` (NEW)
**Status**: ⏳ TODO

Define diff result structures:

```dart
class WorkoutDiff {
  final bool workoutModified;
  final List<ExerciseEntryWithSets> exercisesAdded;
  final List<String> exercisesRemoved;
  final List<ExerciseEntryUpdate> exercisesUpdated;
  final List<WorkoutSet> setsAdded;
  final List<String> setsRemoved;
  final List<WorkoutSet> setsUpdated;
}

class ExerciseEntryUpdate {
  final String id;
  final Map<String, dynamic> changedFields;
  final bool orderChanged;
}
```

#### ⏳ Task 3.2: Implement computeDiff() Function
**File**: `lib/services/workout_diff.dart`
**Status**: ⏳ TODO

```dart
WorkoutDiff computeDiff(
  WorkoutDraftState original,
  WorkoutDraftState draft,
) {
  // Compare workout scalar fields
  // Detect added/removed/updated exercises
  // Detect reordered exercises (only flag moved ones)
  // Detect added/removed/updated sets
  // Return minimal diff
}
```

**Algorithm**:
1. Compare workout fields (name, startTime, endTime, status, notes)
2. Build ID maps for exercises in original vs draft
3. Detect added (in draft, not in original or id starts with temp_)
4. Detect removed (in original, not in draft)
5. Detect updated (same id, different fields or order)
6. Repeat for sets within each exercise
7. Return `WorkoutDiff` with only changed items

**Context**:
- Current implementation tracks changes with Set<String> (_newSetIds, etc.)
- New approach compares entire snapshots
- Must handle temporary IDs (temp_*) for new items

---

### ⏳ Phase 4: Draft Persistence Service

#### ⏳ Task 4.1: Create DraftManager Service
**File**: `lib/services/workout_draft_manager.dart` (NEW)
**Status**: ⏳ TODO

```dart
class WorkoutDraftManager {
  final AppDatabase _db;
  Timer? _debounceTimer;

  // Debounced save (500ms)
  void scheduleDraftSave(String workoutId, WorkoutDraftState draft) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(Duration(milliseconds: 500), () {
      _saveDraftToDb(workoutId, draft);
    });
  }

  Future<void> _saveDraftToDb(String workoutId, WorkoutDraftState draft);
  Future<WorkoutDraftState?> loadDraft(String workoutId);
  Future<void> deleteDraft(String workoutId);
  Future<List<DraftMetadata>> listAllDrafts();
}
```

**Requirements**:
- Debounce draft saves to avoid excessive writes (500ms)
- Serialize `WorkoutDraftState` to JSON
- Store via `WorkoutDraftDao`
- Provide crash recovery listing

---

### ⏳ Phase 5: Refactor Save Logic

#### ⏳ Task 5.1: Create OptimizedWorkoutSaver Service
**File**: `lib/services/optimized_workout_saver.dart` (NEW)
**Status**: ⏳ TODO

```dart
class OptimizedWorkoutSaver {
  final AppDatabase _db;

  Future<void> saveWorkoutChanges({
    required WorkoutDraftState original,
    required WorkoutDraftState draft,
  }) async {
    final diff = computeDiff(original, draft);

    await _db.transaction(() async {
      // 1. Update workout scalars if changed
      if (diff.workoutModified) { ... }

      // 2. Delete removed exercises (cascades sets)
      for (final id in diff.exercisesRemoved) { ... }

      // 3. Insert new exercises and their sets
      for (final ex in diff.exercisesAdded) { ... }

      // 4. Update modified exercises
      for (final upd in diff.exercisesUpdated) { ... }

      // 5. Delete removed sets
      for (final id in diff.setsRemoved) { ... }

      // 6. Insert new sets
      for (final set in diff.setsAdded) { ... }

      // 7. Update modified sets
      for (final set in diff.setsUpdated) { ... }
    });
  }
}
```

**Context**:
- Replaces current `_saveChanges()` method (line 1671+ in detail screen)
- Uses computed diff instead of tracking sets
- All operations in single transaction
- Handles temp ID → real UUID conversion

---

### ⏳ Phase 6: Update UI Screen

#### ⏳ Task 6.1: Refactor WorkoutSessionDetailScreen State
**File**: `lib/features/workout/screens/workout_session_detail_screen.dart`
**Status**: ⏳ TODO

**Changes needed**:

1. **Add state variables**:
```dart
WorkoutDraftState? _originalSnapshot;  // Immutable original
WorkoutDraftState? _currentDraft;      // Mutable draft
final WorkoutDraftManager _draftManager = ...;
bool get _isDirty => _originalSnapshot?.hashCode != _currentDraft?.hashCode;
```

2. **Load draft on init**:
```dart
@override
void initState() {
  super.initState();
  _loadWorkoutAndDraft();
}

Future<void> _loadWorkoutAndDraft() async {
  // Try to load draft first
  final draft = await _draftManager.loadDraft(widget.workoutDetails.workout.id);

  if (draft != null) {
    // Show restore dialog
    final shouldRestore = await _showRestoreDraftDialog();
    if (shouldRestore) {
      _currentDraft = draft;
      _originalSnapshot = _snapshotFromWorkoutDetails(widget.workoutDetails);
    } else {
      await _draftManager.deleteDraft(widget.workoutDetails.workout.id);
      _initFromWorkoutDetails();
    }
  } else {
    _initFromWorkoutDetails();
  }
}
```

3. **Auto-save draft on small changes**:
```dart
void _onFieldChanged() {
  setState(() {
    // Update _currentDraft
  });

  // Debounced save to draft layer
  _draftManager.scheduleDraftSave(
    widget.workoutDetails.workout.id,
    _currentDraft!,
  );
}
```

4. **Keep explicit Save for bulk operations**:
- Keep the FAB or save button visible only when `_isDirty`
- On Save: compute diff and call `OptimizedWorkoutSaver`
- On Cancel: revert to `_originalSnapshot`

**Context**:
- Current implementation has auto-save for status toggles (line 193-219)
- Need to route those through draft layer instead of direct DB writes
- Current _saveChanges() at line 1671 will be replaced

#### ⏳ Task 6.2: Add Dirty Indicator UI
**File**: `lib/features/workout/screens/workout_session_detail_screen.dart`
**Status**: ⏳ TODO

1. **Update AppBar**:
```dart
appBar: AppBar(
  title: Row(
    children: [
      Expanded(child: _buildTitleField()),
      if (_isDirty) Icon(Icons.edit, color: Colors.orange),
    ],
  ),
  actions: [
    if (_isDirty) IconButton(
      icon: Icon(Icons.undo),
      onPressed: _confirmDiscard,
    ),
  ],
)
```

2. **Update FAB**:
```dart
floatingActionButton: _isDirty ? FloatingActionButton.extended(
  onPressed: _saveChanges,
  icon: Icon(Icons.save),
  label: Text('Save'),
) : null,
```

3. **Add WillPopScope**:
```dart
WillPopScope(
  onWillPop: () async {
    if (_isDirty) {
      return await _showDiscardDialog() ?? false;
    }
    return true;
  },
  child: Scaffold(...),
)
```

#### ⏳ Task 6.3: Add Crash Recovery Dialog
**File**: `lib/features/workout/screens/workout_session_detail_screen.dart`
**Status**: ⏳ TODO

```dart
Future<bool> _showRestoreDraftDialog() async {
  return await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Unsaved Changes Found'),
      content: Text('Would you like to restore your unsaved edits?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Discard'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Restore'),
        ),
      ],
    ),
  ) ?? false;
}
```

---

### ⏳ Phase 7: Testing & Cleanup

#### ⏳ Task 7.1: Manual Testing Checklist
**Status**: ⏳ TODO

Test scenarios:
- [ ] Edit workout name → draft auto-saves
- [ ] Edit set weight → draft auto-saves
- [ ] Toggle set status → draft auto-saves
- [ ] Add new exercise → dirty indicator appears
- [ ] Remove exercise → dirty indicator appears
- [ ] Save changes → diff computed, minimal DB writes, draft deleted
- [ ] Cancel changes → reverts to original, draft deleted
- [ ] Force quit app mid-edit → draft persists
- [ ] Reopen workout → restore dialog appears
- [ ] Navigate away when dirty → discard dialog appears

#### ⏳ Task 7.2: Verify Database Operations
**Status**: ⏳ TODO

Use SQLite inspector to verify:
- [ ] Indexes created correctly
- [ ] Draft table exists
- [ ] Only changed rows updated on save
- [ ] Transaction atomicity (all or nothing)
- [ ] Foreign key cascades work

#### ⏳ Task 7.3: Performance Testing
**Status**: ⏳ TODO

Measure:
- [ ] Time to save 10-exercise workout (should be <100ms)
- [ ] Time to compute diff for large edit (should be <50ms)
- [ ] Draft save frequency (should not exceed 2/sec)
- [ ] Memory usage (draft should be small)

#### ⏳ Task 7.4: Cleanup Old Code
**File**: `lib/features/workout/screens/workout_session_detail_screen.dart`
**Status**: ⏳ TODO

Remove obsolete code:
- [ ] Remove `_newExerciseIds`, `_modifiedSetIds`, etc. tracking sets
- [ ] Remove `_trackSetModified()` and related helpers
- [ ] Remove direct DB writes from `_toggleSetStatus()` (line 193)
- [ ] Remove `_autoSaveSetStatus()` (line 219)
- [ ] Replace `_saveChanges()` body (line 1671) with new implementation

---

## Current Status Summary

**Phase 1**: ✅ Complete (Database layer ready)
**Phase 2**: ⏳ Not started (Draft state models)
**Phase 3**: ⏳ Not started (Diff computation)
**Phase 4**: ⏳ Not started (Draft persistence)
**Phase 5**: ⏳ Not started (Optimized saver)
**Phase 6**: ⏳ Not started (UI refactor)
**Phase 7**: ⏳ Not started (Testing)

**Estimated Time Remaining**: 4-6 hours

---

## Key Files Reference

### Existing Files to Modify
- `lib/features/workout/screens/workout_session_detail_screen.dart` (main UI, 1800+ lines)
- `lib/database/app_database.dart` (already updated)
- `lib/database/daos.dart` (already updated)

### New Files to Create
- `lib/models/workout_draft_state.dart` - Draft state model
- `lib/services/workout_diff.dart` - Diff computation
- `lib/services/workout_draft_manager.dart` - Draft persistence
- `lib/services/optimized_workout_saver.dart` - Minimal write logic

### Related Models (for reference)
- `lib/models/workout.dart` - Workout table
- `lib/models/exercise_entry.dart` - ExerciseEntry table
- `lib/models/workout_set.dart` - WorkoutSet table

---

## Design Decisions Log

1. **Why hybrid auto-save + explicit save?**
   - User just implemented "always editable" UX
   - Don't want to break that for small field edits
   - But bulk operations (add/remove exercise) benefit from explicit save
   - Draft layer provides crash recovery for both

2. **Why 500ms debounce?**
   - Balance between responsiveness and DB load
   - Fast enough that user won't notice lag
   - Slow enough to batch rapid edits (typing)

3. **Why JSON blob instead of granular draft tables?**
   - Simpler schema (one table vs mirroring 3 tables)
   - Faster writes (one upsert vs many)
   - Easier to serialize/deserialize entire state
   - Draft is temporary, doesn't need query optimization

4. **Why keep tracking sets vs pure snapshot diff?**
   - Snapshot diff is cleaner and less error-prone
   - No risk of forgetting to track a change
   - Easier to add new editable fields later
   - Performance is fine for workout-sized data

---

## Future Enhancements (Deferred)

- **Optimistic Concurrency (OCC)**: Add `version` column for multi-device sync
- **Soft Deletes**: Add `is_deleted` flag for sync-friendly tombstones
- **Undo/Redo**: Use draft history stack
- **Collaborative Editing**: Operational transform on drafts
- **Compression**: GZIP draft JSON if >10KB

---

## Notes

- All DB writes go through Drift DAOs (no raw SQL outside migrations)
- Transaction isolation prevents partial saves
- Draft cleanup runs on app start (async, non-blocking)
- Temp IDs use format: `temp_{timestamp}_{uuid}`
- Real IDs use format: `ex_{timestamp}_{exerciseId}` or UUID v4
