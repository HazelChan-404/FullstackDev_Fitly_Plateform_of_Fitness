# Backend Integration Tasks
**Feature**: Workout Session Persistence & Historical Workout Viewing
**Based On**: BACKEND_IMPLEMENTATION_PLAN.md
**Status**: Ready for Implementation
**Estimated Total Effort**: 4 hours

---

## Executive Summary

This task list implements UI-to-backend integration for the workout tracker app. **90% of backend infrastructure already exists** (database schema, DAOs, services, providers). These tasks focus exclusively on connecting the existing UI components to the working backend services.

**What's Already Complete**:
- ✅ Database schema (Drift/SQLite) with multi-type workout support
- ✅ DAO layer with all CRUD operations
- ✅ WorkoutManager service with full business logic
- ✅ StatisticsService with analytics and caching
- ✅ Riverpod providers for state management

**What Needs Implementation** (The 10%):
- ❌ Connect WorkoutSessionScreen to database
- ❌ Replace mock workout history with real data
- ❌ Load exercises from database instead of hardcoded list

---

## Task Dependency Graph

```
T001 (Setup/Verification)
  │
  ├─→ T002 → T003 → T004 → T005 → T006 → T007 → T008 → T009 (Phase 1: Sequential)
  │     └──────────────────────────────────────────────────────┘
  │                            ↓
  ├─→ T010 → T011 [P]    (Phase 2: Parallel after T010)
  │       ├─→ T012 [P]
  │       └─→ T013 [P]
  │
  └─→ T014 → T015 [P]    (Phase 3: Parallel with Phase 2)
         └──────┴───────→ T016 → T017 → T018 → T019 (Testing: Sequential)
```

**Legend**: `[P]` = Can run in parallel with other `[P]` tasks

---

## Phase 1: Workout Session Persistence (Sequential)

### T001: Verify Backend Infrastructure ⚡ [P]
**File**: Multiple (verification only)
**Time**: 10 min
**Dependencies**: None

**Objective**: Confirm all backend services are accessible and properly configured.

**Verification Steps**:
1. Check files exist and compile:
   ```bash
   flutter analyze lib/database/app_database.dart
   flutter analyze lib/services/workout_manager.dart
   flutter analyze lib/providers/workout_providers.dart
   ```

2. Verify database seeding on first launch:
   ```bash
   flutter run -d macos 2>&1 | grep -i "seeding"
   ```

**Success Criteria**:
- [ ] All backend files compile without errors
- [ ] Database initializes successfully
- [ ] 10 exercises seeded on first run
- [ ] `workoutManagerProvider` accessible in UI

---

### T002: Convert WorkoutSessionScreen to ConsumerStatefulWidget
**File**: `lib/features/workout/screens/workout_session_screen.dart`
**Time**: 15 min
**Dependencies**: T001

**Current Code** (Lines 1-50):
```dart
class WorkoutSessionScreen extends StatefulWidget {
  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  List<ExerciseItem> _exercises = [];
  String _workoutName = 'Morning Workout';
}
```

**Target Code**:
```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/workout_providers.dart';

class WorkoutSessionScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  String? _activeWorkoutId;
  bool _isLoading = true;
  String _workoutName = 'Morning Workout';  // Keep for now
  // Remove: List<ExerciseItem> _exercises = [];
}
```

**Success Criteria**:
- [ ] Class extends `ConsumerStatefulWidget`
- [ ] State extends `ConsumerState<WorkoutSessionScreen>`
- [ ] `ref` accessible in methods
- [ ] Imports `workout_providers.dart`
- [ ] App still compiles and runs

---

### T003: Initialize Active Workout on Screen Load
**File**: `lib/features/workout/screens/workout_session_screen.dart`
**Time**: 20 min
**Dependencies**: T002

**Add to State Class**:
```dart
@override
void initState() {
  super.initState();
  _initializeWorkout();
}

Future<void> _initializeWorkout() async {
  setState(() => _isLoading = true);

  try {
    final workoutManager = ref.read(workoutManagerProvider);
    const userId = 'user123'; // TODO: Replace with auth

    // Check for existing active workout
    final activeWorkout = await workoutManager.getActiveWorkout(userId);

    if (activeWorkout != null) {
      // Resume existing workout
      setState(() {
        _activeWorkoutId = activeWorkout.id;
        _workoutName = activeWorkout.name;
      });
      await _loadWorkoutData(activeWorkout.id);
    } else {
      // Create new workout
      final newWorkout = await workoutManager.createWorkout(userId);
      setState(() {
        _activeWorkoutId = newWorkout.id;
        _workoutName = newWorkout.name;
      });
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to initialize workout: $e')),
    );
  } finally {
    setState(() => _isLoading = false);
  }
}

Future<void> _loadWorkoutData(String workoutId) async {
  final workoutManager = ref.read(workoutManagerProvider);
  final workoutDetails = await workoutManager.getWorkoutWithDetails(workoutId);

  if (workoutDetails != null) {
    // TODO T004: Transform workoutDetails.exerciseEntries to UI state
  }
}
```

**Success Criteria**:
- [ ] Checks for active workout on init
- [ ] Creates new workout if none exists
- [ ] Stores `_activeWorkoutId`
- [ ] Shows loading state
- [ ] Can resume interrupted workouts

**Test**: Start workout → Force quit → Relaunch → Verify workout restored

---

### T004: Connect "Add Exercise" Flow
**File**: `lib/features/workout/screens/workout_session_screen.dart`
**Time**: 25 min
**Dependencies**: T003

**Replace Existing Method**:
```dart
Future<void> _addExerciseToWorkout(Exercise exercise) async {
  if (_activeWorkoutId == null) return;

  try {
    final workoutManager = ref.read(workoutManagerProvider);

    await workoutManager.addExerciseToWorkout(
      _activeWorkoutId!,
      exercise.id,
    );

    await _loadWorkoutData(_activeWorkoutId!);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${exercise.name} added')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to add exercise: $e'), backgroundColor: Colors.red),
    );
  }
}
```

**Success Criteria**:
- [ ] Calls `workoutManager.addExerciseToWorkout()`
- [ ] Refreshes UI from database
- [ ] Shows success/error messages
- [ ] Exercise persists after app restart

---

### T005: Connect "Add Set" for Strength Exercises
**File**: `lib/features/workout/screens/workout_session_screen.dart`
**Time**: 30 min
**Dependencies**: T004

**Add Method**:
```dart
Future<void> _addStrengthSet(String exerciseEntryId, {
  required double weight,
  required int reps,
}) async {
  try {
    final workoutManager = ref.read(workoutManagerProvider);

    await workoutManager.addSetToExerciseEntry(
      exerciseEntryId,
      weight: weight,
      reps: reps,
      setType: 'strength',
    );

    await _loadWorkoutData(_activeWorkoutId!);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to add set: $e'), backgroundColor: Colors.red),
    );
  }
}
```

**Success Criteria**:
- [ ] Saves weight and reps to database
- [ ] Sets `setType: 'strength'`
- [ ] UI updates with new set
- [ ] Set persists after restart

**Test**: Add "Bench Press" → Add set (80kg × 10) → Verify appears → Restart → Verify persists

---

### T006: Connect "Add Set" for Cardio Exercises
**File**: `lib/features/workout/screens/workout_session_screen.dart`
**Time**: 30 min
**Dependencies**: T005

**Add Method**:
```dart
Future<void> _addCardioSet(String exerciseEntryId, {
  required int duration,  // minutes
  double? distance,       // km
}) async {
  try {
    final workoutManager = ref.read(workoutManagerProvider);

    await workoutManager.addSetToExerciseEntry(
      exerciseEntryId,
      duration: duration,
      distance: distance,
      setType: 'cardio',
    );

    await _loadWorkoutData(_activeWorkoutId!);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to add cardio set: $e'), backgroundColor: Colors.red),
    );
  }
}
```

**Success Criteria**:
- [ ] Saves duration and distance
- [ ] Sets `setType: 'cardio'`
- [ ] Timer controls work
- [ ] Cardio set persists

**Test**: Add "Treadmill" → Add set (30 min, 5 km) → Verify timer → Restart → Verify persists

---

### T007: Connect "Complete Set" Flow
**File**: `lib/features/workout/screens/workout_session_screen.dart`
**Time**: 20 min
**Dependencies**: T005, T006

**Add Method**:
```dart
Future<void> _toggleSetCompletion(String setId, bool currentlyCompleted) async {
  try {
    final workoutManager = ref.read(workoutManagerProvider);

    if (!currentlyCompleted) {
      await workoutManager.completeSet(setId);
    } else {
      // Unmark completion (TODO: Add to WorkoutManager if needed)
      // For now, just toggle in DB
    }

    await _loadWorkoutData(_activeWorkoutId!);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to update set: $e'), backgroundColor: Colors.red),
    );
  }
}
```

**Success Criteria**:
- [ ] Marks set as completed
- [ ] Updates workout totals automatically
- [ ] UI reflects completion state
- [ ] Can toggle on/off

**Test**: Add 3 sets → Check set 1 → Verify total shows "1/3" → Check set 2 → Verify "2/3"

---

### T008: Connect "Finish Workout" Button
**File**: `lib/features/workout/screens/workout_session_screen.dart`
**Time**: 20 min
**Dependencies**: T007

**Add Method**:
```dart
Future<void> _finishWorkout() async {
  if (_activeWorkoutId == null) return;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Finish Workout?'),
      content: Text('Complete "$_workoutName"?\n\nThis will save your workout to history.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Finish'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  try {
    final workoutManager = ref.read(workoutManagerProvider);
    await workoutManager.completeWorkout(_activeWorkoutId!);

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Workout completed!')),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to complete workout: $e'), backgroundColor: Colors.red),
    );
  }
}
```

**Success Criteria**:
- [ ] Shows confirmation dialog
- [ ] Completes workout in database
- [ ] Navigates to Workout tab
- [ ] Workout appears in history

**Test**: Complete workout → Tap "Finish" → Confirm → Verify in history

---

### T009: Connect "Discard Workout" Button
**File**: `lib/features/workout/screens/workout_session_screen.dart`
**Time**: 15 min
**Dependencies**: T008

**Add Method**:
```dart
Future<void> _discardWorkout() async {
  if (_activeWorkoutId == null) {
    Navigator.pop(context);
    return;
  }

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Discard Workout?'),
      content: const Text('This will delete all exercises and sets. This cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Discard'),
        ),
      ],
    ),
  );

  if (confirmed != true) return;

  try {
    final workoutManager = ref.read(workoutManagerProvider);
    await workoutManager.discardWorkout(_activeWorkoutId!);

    if (mounted) Navigator.pop(context);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to discard workout: $e'), backgroundColor: Colors.red),
    );
  }
}
```

**Success Criteria**:
- [ ] Shows confirmation
- [ ] Discards workout
- [ ] Does NOT appear in history

**Test**: Start workout → Tap back → Choose "Discard" → Verify NOT in history

---

## Phase 2: Historical Workout Viewing (Parallel after T009)

### T010: Replace Mock History with Real Provider
**File**: `lib/features/workout/ui/workout_page.dart`
**Time**: 30 min
**Dependencies**: T001

**Replace Lines 41-44, 67**:
```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final twoWeeksAgo = DateTime.now().subtract(const Duration(days: 14));
  final now = DateTime.now();

  final workoutHistory = ref.watch(workoutHistoryProvider(
    WorkoutHistoryParams(
      userId: 'user123', // TODO: Replace with auth
      startDate: twoWeeksAgo,
      endDate: now,
    ),
  ));

  return workoutHistory.when(
    data: (workouts) {
      final sessions = workouts.map(_transformToSession).toList();
      final workoutDates = workouts.map((w) => w.startTime).toList();

      return SingleChildScrollView(
        child: Column(
          children: [
            // ... existing widgets
            WorkoutHistoryCalendar(
              workoutDates: workoutDates,
              onDateSelected: (date) => _showWorkoutsForDate(context, date, workouts),
            ),
            WorkoutHistoryPanel(
              sessions: sessions,
              onWorkoutTapped: (session) => _showWorkoutDetails(context, session),
            ),
          ],
        ),
      );
    },
    loading: () => const Center(child: CircularProgressIndicator()),
    error: (error, stack) => Center(child: Text('Error: $error')),
  );
}

WorkoutSession _transformToSession(Workout workout) {
  return WorkoutSession(
    id: workout.id,
    name: workout.name,
    date: workout.startTime,
    duration: workout.duration != null
        ? Duration(seconds: workout.duration!)
        : workout.endTime?.difference(workout.startTime) ?? Duration.zero,
    totalVolume: workout.totalVolume,
    estimatedCaloriesBurned: (workout.totalVolume * 5).round(),
    exercises: [],
  );
}
```

**Success Criteria**:
- [ ] Removes `mock_providers.dart` import
- [ ] Uses `workoutHistoryProvider` with 2-week range
- [ ] Handles loading/error states
- [ ] Passes data to child widgets

---

### T011: Update WorkoutHistoryPanel [P]
**File**: `lib/features/workout/widgets/workout_history_panel.dart`
**Time**: 15 min
**Dependencies**: T010

**Convert to Stateless Widget**:
```dart
class WorkoutHistoryPanel extends StatelessWidget {
  final List<WorkoutSession> sessions;
  final Function(WorkoutSession) onWorkoutTapped;

  const WorkoutHistoryPanel({
    super.key,
    required this.sessions,
    required this.onWorkoutTapped,
  });

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No workouts yet'),
        ),
      );
    }

    // Use passed sessions instead of reading provider
    return ListView.builder(
      itemCount: sessions.length,
      itemBuilder: (context, index) => _buildWorkoutCard(sessions[index]),
    );
  }
}
```

**Success Criteria**:
- [ ] Accepts `sessions` as parameter
- [ ] Shows empty state when no workouts
- [ ] No provider reads

---

### T012: Update WorkoutHistoryCalendar [P]
**File**: `lib/features/workout/widgets/workout_history_calendar.dart`
**Time**: 20 min
**Dependencies**: T010

**Update to Accept Dates**:
```dart
class WorkoutHistoryCalendar extends StatelessWidget {
  final List<DateTime> workoutDates;
  final Function(DateTime) onDateSelected;

  const WorkoutHistoryCalendar({
    super.key,
    required this.workoutDates,
    required this.onDateSelected,
  });

  bool _hasWorkoutOnDate(DateTime date) {
    return workoutDates.any((workoutDate) =>
      workoutDate.year == date.year &&
      workoutDate.month == date.month &&
      workoutDate.day == date.day,
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final twoWeeksAgo = today.subtract(const Duration(days: 14));

    // Build 14-day calendar
    // Highlight dates using _hasWorkoutOnDate()
    // ...
  }
}
```

**Success Criteria**:
- [ ] Accepts `workoutDates` parameter
- [ ] Highlights workout dates
- [ ] Shows 14-day range

---

### T013: Load Full Workout Details on Tap [P]
**File**: `lib/features/workout/ui/workout_page.dart`
**Time**: 25 min
**Dependencies**: T010

**Update _showWorkoutDetails Method**:
```dart
Future<void> _showWorkoutDetails(BuildContext context, WorkoutSession session) async {
  final workoutManager = ref.read(workoutManagerProvider);
  final workoutDetails = await workoutManager.getWorkoutWithDetails(session.id);

  if (workoutDetails == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Workout not found')),
    );
    return;
  }

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(workoutDetails.workout.name),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow(Icons.calendar_today, 'Date', _formatDate(session.date)),
            _buildDetailRow(Icons.fitness_center, 'Volume', '${workoutDetails.workout.totalVolume.toStringAsFixed(0)} kg'),
            _buildDetailRow(Icons.trending_up, 'Sets', '${workoutDetails.completedSets}/${workoutDetails.totalSets}'),
            const SizedBox(height: 16),
            const Text('Exercises:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...workoutDetails.exerciseEntries.map((entry) => _buildExerciseCard(entry)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

Widget _buildExerciseCard(ExerciseEntryWithSets entry) {
  return Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(entry.entry.exerciseId, style: const TextStyle(fontWeight: FontWeight.w600)),
        ...entry.sets.map((set) => _buildSetRow(set)),
      ],
    ),
  );
}

Widget _buildSetRow(WorkoutSet set) {
  String info;
  if (set.weight != null && set.reps != null) {
    info = '${set.weight!.toStringAsFixed(1)} kg × ${set.reps} reps';
  } else if (set.duration != null) {
    info = '${set.duration} min';
    if (set.distance != null) info += ' • ${set.distance!.toStringAsFixed(1)} km';
  } else {
    info = 'Unknown';
  }

  return Row(
    children: [
      Icon(set.completed ? Icons.check_circle : Icons.circle_outlined, size: 16),
      const SizedBox(width: 8),
      Text(info),
    ],
  );
}
```

**Success Criteria**:
- [ ] Loads full workout details
- [ ] Shows all exercises and sets
- [ ] Formats strength vs cardio differently

---

## Phase 3: Exercise Library (Parallel with Phase 2)

### T014: Load Exercises from Database [P]
**File**: `lib/features/workout/widgets/exercise_search_dialog.dart`
**Time**: 25 min
**Dependencies**: T001

**Convert to ConsumerStatefulWidget**:
```dart
class ExerciseSearchDialog extends ConsumerStatefulWidget {
  @override
  ConsumerState<ExerciseSearchDialog> createState() => _ExerciseSearchDialogState();
}

class _ExerciseSearchDialogState extends ConsumerState<ExerciseSearchDialog> {
  List<Exercise> _allExercises = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    setState(() => _isLoading = true);

    try {
      final database = ref.read(databaseProvider);
      final exercises = await database.exerciseDao.getAllExercises();

      setState(() {
        _allExercises = exercises;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load exercises: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(title: const Text('Add Exercise')),
          body: const Center(child: CircularProgressIndicator()),
        ),
      );
    }

    // ... rest of existing UI
  }
}
```

**Success Criteria**:
- [ ] Loads from `exerciseDao.getAllExercises()`
- [ ] Shows loading state
- [ ] Works with 10 seeded exercises

---

### T015: Add Custom Exercise Support [P]
**File**: `lib/features/workout/widgets/exercise_search_dialog.dart`
**Time**: 30 min
**Dependencies**: T014

**(Optional - Future Enhancement)**

**Add "+" Button**:
```dart
AppBar(
  actions: [
    IconButton(
      icon: const Icon(Icons.add),
      onPressed: _showCreateExerciseDialog,
    ),
  ],
)

Future<void> _showCreateExerciseDialog() async {
  // Show form dialog
  // Call exerciseDao.createExercise()
  // Reload exercises
}
```

**Success Criteria**:
- [ ] Can create custom exercises
- [ ] Validates required fields
- [ ] Persists to database

---

## Phase 4: Testing (Sequential)

### T016: Test Workout Persistence
**Time**: 15 min
**Dependencies**: T009

**Test Cases**:
1. Start workout → Add exercises → Force quit → Relaunch → Verify restored
2. Complete workout → Force quit → Relaunch → Verify in history
3. Discard workout → Force quit → Relaunch → Verify NOT in history

---

### T017: Test Multi-Type Workouts
**Time**: 20 min
**Dependencies**: T009

**Test Cases**:
1. Add strength exercise → Verify weight/reps saved
2. Add cardio exercise → Verify duration/distance saved
3. Add bodyweight exercise → Verify reps only
4. Mixed workout → Complete → View details → Verify all types display correctly

---

### T018: Test 2-Week History Range
**Time**: 15 min
**Dependencies**: T013

**Test Cases**:
1. Complete 3 workouts → Verify all appear
2. Set workout date to 15 days ago (DB edit) → Verify NOT shown
3. Set workout date to 13 days ago → Verify IS shown

---

### T019: Test Performance & Error Handling
**Time**: 15 min
**Dependencies**: T018

**Test Cases**:
1. Large workout (10 exercises, 50 sets) → Verify performance < 1s
2. Auto-save → Wait 31 seconds → Force quit → Verify saved
3. Error handling → Corrupt DB → Verify graceful error

---

## Success Criteria

**Feature is complete when all tests pass**:
- ✅ T016: Workouts persist across restarts
- ✅ T017: Multi-type workouts save correctly
- ✅ T018: 2-week history filter works
- ✅ T019: Performance acceptable, errors handled

---

## Parallel Execution Strategy

**Optimal parallelization**:

```
Round 1 (Setup):
  T001 ⚡

Round 2 (Phase 1 - Sequential):
  T002 → T003 → T004 → T005 → T006 → T007 → T008 → T009

Round 3 (Phases 2 & 3 - Parallel):
  T010 + T014 (parallel)

Round 4 (Parallel after T010 & T014):
  T011 + T012 + T013 + T015 (all parallel)

Round 5 (Testing - Sequential):
  T016 → T017 → T018 → T019
```

**Total Time** (with parallelization):
- Setup: 10 min
- Phase 1: 185 min (sequential)
- Phases 2+3: 55 min (parallel longest path)
- Testing: 65 min
- **Total: ~315 min (~5 hours)**

---

## Rollback Plan

If implementation fails, revert:
1. `workout_session_screen.dart` → Local state (pre-T002)
2. `workout_page.dart` → Mock provider (pre-T010)
3. `exercise_search_dialog.dart` → Hardcoded list (pre-T014)

**All backend services remain functional** (zero impact on existing code).

---

## Technical Notes

- **User ID**: Hardcoded as `'user123'` (add auth in future)
- **Auto-Save**: WorkoutManager saves every 30 seconds automatically
- **Database**: 10 exercises seeded on first launch
- **Caching**: StatisticsService caches for 15-60 min

---

*Generated: 2025-10-14*
*Source: BACKEND_IMPLEMENTATION_PLAN.md*
*Backend Status: 90% Complete*
