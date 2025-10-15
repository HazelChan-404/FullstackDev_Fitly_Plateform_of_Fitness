# Backend Implementation Plan
**UI-First MVP - Workout Session Persistence & History**

## Executive Summary

This document outlines the backend integration plan to enable workout session persistence supporting multiple exercise types (strength, cardio, bodyweight, HIIT) with different measurement approaches, and historical workout viewing for the past 2 weeks.

**Current Status**: 90% Complete - Most backend infrastructure exists
**Gap**: UI integration with existing backend services
**Estimated Effort**: 2-3 hours (integration only)

---

## Table of Contents
1. [Architecture Overview](#architecture-overview)
2. [Gap Analysis](#gap-analysis)
3. [Data Model](#data-model)
4. [Integration Requirements](#integration-requirements)
5. [Historical Workout Viewing](#historical-workout-viewing)
6. [Implementation Steps](#implementation-steps)

---

## Architecture Overview

### Existing Infrastructure (Already Implemented)

#### Database Layer (Drift/SQLite)
- **Location**: `lib/database/app_database.dart`
- **Status**: ✅ Fully implemented
- **Features**:
  - Foreign key constraints enabled
  - WAL mode for performance
  - Automatic exercise library seeding (10 exercises)
  - Migration support (schema version 1)
  - Comprehensive indexes for query performance

#### Data Models
All models support multiple workout types with nullable fields for different measurements:

1. **WorkoutsTable** (`lib/models/workout.dart`) - ✅ Complete
   - Stores workout sessions with metadata
   - Fields: id, userId, name, startTime, endTime, status, totalVolume, totalExercises, totalSets, duration
   - Indexes: userId, startTime, status
   - Supports WorkoutStatus enum: active, paused, completed, discarded

2. **ExerciseEntriesTable** (`lib/models/exercise_entry.dart`) - ✅ Complete
   - Links exercises to workouts
   - Fields: id, workoutId, exerciseId, notes, completed, order, totalVolume, totalSets
   - Foreign keys to workouts and exercises

3. **WorkoutSetsTable** (`lib/models/workout_set.dart`) - ✅ Complete
   - **Critical**: Supports ALL exercise types via nullable fields
   - Strength: weight, reps
   - Cardio: duration, distance
   - HIIT: workTime, restTime
   - Common: perceivedExertion, completed, timestamp, notes, order
   - SetType enum: strength, bodyweight, cardio, hiit

4. **ExercisesTable** (`lib/models/exercise.dart`) - ✅ Complete
   - Exercise library with metadata
   - Fields: id, name, category, muscleGroups (JSON), equipment (JSON), instructions, difficulty, isCustom

#### Data Access Layer (DAOs)
**Location**: `lib/database/daos.dart` - ✅ Fully implemented

Key methods already available:
```dart
// WorkoutDao
- getUserWorkouts(userId, {limit}) // Get recent workouts
- getActiveWorkout(userId) // Get current active workout
- getWorkoutsByDateRange(userId, startDate, endDate) // ⭐ Critical for history
- createWorkout(workout)
- updateWorkout(workoutId, updates)
- completeWorkout(workoutId)
- deleteWorkout(workoutId)

// ExerciseEntryDao
- getWorkoutExerciseEntries(workoutId)
- createExerciseEntry(entry)
- updateExerciseEntry(entryId, updates)
- getExerciseEntriesForUser(userId, exerciseId, startDate, endDate)

// WorkoutSetDao
- getExerciseEntrySets(exerciseEntryId)
- createWorkoutSet(set)
- updateWorkoutSet(setId, updates)
- getCompletedSetsCount(exerciseEntryId)
```

#### Service Layer

1. **WorkoutManager** (`lib/services/workout_manager.dart`) - ✅ Complete
   - Full business logic for workout session management
   - Auto-save timer (30 second intervals)
   - Intelligent workout naming
   - Methods:
     - `createWorkout(userId)` - Creates new workout with auto-naming
     - `addExerciseToWorkout(workoutId, exerciseId, {notes})` - Adds exercise
     - `addSetToExerciseEntry(...)` - Supports all set types (strength, cardio, bodyweight, HIIT)
     - `completeSet(setId)` - Marks set completed, updates totals
     - `completeWorkout(workoutId, {notes})` - Finalizes workout
     - `pauseWorkout(workoutId)` / `resumeWorkout(workoutId)` - State management
     - `getWorkoutHistory(userId, {limit, startDate, endDate})` - ⭐ History retrieval
     - `getWorkoutWithDetails(workoutId)` - Full workout with exercises and sets

2. **StatisticsService** (`lib/services/statistics_service.dart`) - ✅ Complete
   - Advanced analytics with intelligent caching (15-60 min TTL)
   - Methods:
     - `getWorkoutStatistics(userId, {startDate, endDate})` - Comprehensive stats
     - `getExerciseStatistics(userId, exerciseId, {startDate, endDate})` - Per-exercise analytics
     - `getPersonalRecords(userId)` - PRs for all exercises
     - `getWorkoutTrends(userId, {period, startDate, endDate})` - Daily/weekly/monthly trends
     - `getWorkoutStreak(userId)` - Current and longest streaks
     - `comparePeriods(...)` - Period-over-period comparison

3. **ExportService** (`lib/services/export_service.dart`) - ✅ Complete
   - JSON export with statistics
   - Date range validation
   - Local file storage

#### Provider Layer (Riverpod)
**Location**: `lib/providers/workout_providers.dart` - ✅ Fully implemented

Existing providers:
```dart
- workoutManagerProvider // Access to WorkoutManager service
- activeWorkoutProvider // FutureProvider for current active workout
- workoutHistoryProvider // FutureProvider.family<List<Workout>, WorkoutHistoryParams>
- workoutSessionNotifierProvider // StateNotifier for session state management

class WorkoutSessionNotifier {
  - createWorkout()
  - addExercise(exerciseId, {notes})
  - addSet(exerciseEntryId, {weight, reps, duration, distance, workTime, restTime, ...})
  - updateSet(setId, {...})
  - deleteSet(setId)
  - completeWorkout({notes})
  - discardWorkout()
  - pauseWorkout()
  - resumeWorkout()
}
```

---

## Gap Analysis

### ✅ What Already Works
1. **Database schema** - Fully supports multi-type workouts
2. **DAO layer** - All CRUD operations implemented
3. **Service layer** - WorkoutManager, StatisticsService, ExportService complete
4. **Provider layer** - Riverpod providers for state management
5. **2-week history query** - `getWorkoutsByDateRange()` already exists

### ❌ What Needs Implementation

#### 1. UI Integration (Primary Gap)
**Problem**: WorkoutSessionScreen uses local state, doesn't persist to database

**Current State** (`lib/features/workout/screens/workout_session_screen.dart`):
- Line 1-200: Uses local state variables (`_exercises`, `_workoutName`, `_isTimerRunning`)
- No connection to WorkoutManager service
- No database persistence on set completion
- No workout save on finish

**Required Changes**:
- Replace local state with `WorkoutSessionNotifier` from providers
- Call `addExercise()` when user adds exercise
- Call `addSet()` when user adds set
- Call `completeSet()` when user checks set checkbox
- Call `completeWorkout()` when user finishes workout
- Call `pauseWorkout()` / `resumeWorkout()` on timer controls

#### 2. Historical Workout Display (Secondary Gap)
**Problem**: WorkoutHistoryPanel uses mock data instead of real database

**Current State** (`lib/features/workout/ui/workout_page.dart`):
- Line 41-44: Uses `workoutSessionsProvider` (mock provider)
- Line 67: Reads from mock provider
- Mock data in `lib/features/workout/providers/mock_providers.dart`

**Required Changes**:
- Replace mock `workoutSessionsProvider` with real `workoutHistoryProvider`
- Pass date range params (past 2 weeks: `DateTime.now().subtract(Duration(days: 14))` to `DateTime.now()`)
- Update `WorkoutHistoryPanel` and `WorkoutHistoryCalendar` to consume real data
- Transform `Workout` model to display format

#### 3. Exercise Library Integration
**Problem**: ExerciseSearchDialog uses hardcoded exercises

**Current State** (`lib/features/workout/widgets/exercise_search_dialog.dart`):
- Lines 15-59: Hardcoded `_allExercises` list
- Not using database exercise library

**Required Changes**:
- Read exercises from `ExerciseDao.getAllExercises()`
- Database already seeded with 10 exercises (app_database.dart:200-300)
- Support custom exercises via `ExerciseDao.createExercise()`

---

## Data Model

### Multi-Type Workout Support (Already Implemented)

The `WorkoutSetsTable` schema elegantly handles all exercise types through nullable fields:

```dart
class WorkoutSetsTable extends Table {
  TextColumn get id => text()();
  TextColumn get exerciseEntryId => text()();
  TextColumn get type => text()(); // 'strength', 'bodyweight', 'cardio', 'hiit'

  // Strength & Bodyweight
  RealColumn get weight => real().nullable()();  // kg/lbs (null for bodyweight)
  IntColumn get reps => integer().nullable()();  // repetitions

  // Cardio
  IntColumn get duration => integer().nullable()();  // minutes
  RealColumn get distance => real().nullable()();    // km/miles

  // HIIT
  IntColumn get workTime => integer().nullable()();  // seconds
  IntColumn get restTime => integer().nullable()();  // seconds

  // Common
  RealColumn get perceivedExertion => real().nullable()(); // RPE 1-10
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get notes => text().nullable()();
  IntColumn get order => integer()(); // set order within exercise
}
```

**Example Usage**:

```dart
// Strength set: Bench Press
addSet(entryId, weight: 80.0, reps: 10, setType: 'strength')

// Cardio set: Treadmill Running
addSet(entryId, duration: 30, distance: 5.0, setType: 'cardio')

// Bodyweight set: Pull-ups
addSet(entryId, reps: 12, setType: 'bodyweight') // weight is null

// HIIT set: Burpees
addSet(entryId, workTime: 45, restTime: 15, setType: 'hiit')
```

---

## Integration Requirements

### Phase 1: Workout Session Persistence (Priority 1)

#### File: `lib/features/workout/screens/workout_session_screen.dart`

**Current Architecture**:
```dart
class WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  List<ExerciseItem> _exercises = [];
  String _workoutName = 'Morning Workout';
  bool _isTimerRunning = false;
  // ... local state only
}
```

**Target Architecture**:
```dart
class WorkoutSessionScreenState extends ConsumerState<WorkoutSessionScreen> {
  String? _activeWorkoutId;

  @override
  void initState() {
    super.initState();
    _initializeWorkout();
  }

  Future<void> _initializeWorkout() async {
    final workoutManager = ref.read(workoutManagerProvider);
    final userId = 'user123'; // TODO: Get from auth

    // Check for existing active workout or create new
    final activeWorkout = await workoutManager.getActiveWorkout(userId);
    if (activeWorkout != null) {
      setState(() => _activeWorkoutId = activeWorkout.id);
      _loadWorkoutData(activeWorkout.id);
    } else {
      final newWorkout = await workoutManager.createWorkout(userId);
      setState(() => _activeWorkoutId = newWorkout.id);
    }
  }

  Future<void> _addExercise(Exercise exercise) async {
    if (_activeWorkoutId == null) return;

    final workoutManager = ref.read(workoutManagerProvider);
    final exerciseEntry = await workoutManager.addExerciseToWorkout(
      _activeWorkoutId!,
      exercise.id,
    );

    // Refresh UI from database
    _loadWorkoutData(_activeWorkoutId!);
  }

  Future<void> _addSet(String exerciseEntryId, {
    double? weight,
    int? reps,
    int? duration,
    double? distance,
    String setType = 'strength',
  }) async {
    final workoutManager = ref.read(workoutManagerProvider);
    await workoutManager.addSetToExerciseEntry(
      exerciseEntryId,
      weight: weight,
      reps: reps,
      duration: duration,
      distance: distance,
      setType: setType,
    );

    // Refresh UI
    _loadWorkoutData(_activeWorkoutId!);
  }

  Future<void> _completeSet(String setId) async {
    final workoutManager = ref.read(workoutManagerProvider);
    await workoutManager.completeSet(setId);

    // Refresh UI (totals will auto-update)
    _loadWorkoutData(_activeWorkoutId!);
  }

  Future<void> _finishWorkout() async {
    if (_activeWorkoutId == null) return;

    final workoutManager = ref.read(workoutManagerProvider);
    await workoutManager.completeWorkout(_activeWorkoutId!);

    // Navigate back
    Navigator.pop(context);
  }
}
```

**Key Changes**:
1. Store `_activeWorkoutId` instead of local exercise list
2. Load workout data from `getWorkoutWithDetails()` on init
3. Call service methods for all mutations (add exercise, add set, complete set)
4. Refresh UI from database after mutations (ensures consistency)
5. Auto-save happens via WorkoutManager's 30-second timer

**Exercise Type Detection**:
```dart
String _detectSetType(Exercise exercise) {
  switch (exercise.type) {
    case ExerciseType.strength:
      return 'strength';
    case ExerciseType.bodyweight:
      return 'bodyweight';
    case ExerciseType.cardio:
      return 'cardio';
    case ExerciseType.hiit:
      return 'hiit';
    default:
      return 'strength';
  }
}
```

### Phase 2: Historical Workout Viewing (Priority 2)

#### File: `lib/features/workout/ui/workout_page.dart`

**Current Implementation** (Lines 67-73):
```dart
final allSessions = ref.read(workoutSessionsProvider); // Mock data
```

**Target Implementation**:
```dart
// Replace mock provider with real history provider
final twoWeeksAgo = DateTime.now().subtract(const Duration(days: 14));
final now = DateTime.now();

final workoutHistory = ref.watch(workoutHistoryProvider(
  WorkoutHistoryParams(
    userId: 'user123', // TODO: Get from auth
    startDate: twoWeeksAgo,
    endDate: now,
  ),
));

return workoutHistory.when(
  data: (workouts) {
    // Transform Workout to WorkoutSession for display
    final sessions = workouts.map((workout) => _transformToSession(workout)).toList();

    // Build UI with real data
    return WorkoutHistoryPanel(sessions: sessions);
  },
  loading: () => const CircularProgressIndicator(),
  error: (error, stack) => Text('Error: $error'),
);

// Transformation helper
WorkoutSession _transformToSession(Workout workout) {
  return WorkoutSession(
    id: workout.id,
    name: workout.name,
    date: workout.startTime,
    duration: workout.duration != null
        ? Duration(seconds: workout.duration!)
        : workout.endTime?.difference(workout.startTime) ?? Duration.zero,
    totalVolume: workout.totalVolume,
    estimatedCaloriesBurned: _estimateCalories(workout.totalVolume, workout.duration),
    exercises: [], // Load via getWorkoutWithDetails() if needed
  );
}
```

#### File: `lib/features/workout/widgets/workout_history_panel.dart`

**Required Changes**:
1. Accept `List<WorkoutSession>` as parameter (not ConsumerWidget reading provider)
2. Parent (WorkoutPage) passes filtered data
3. Handle loading/error states in parent

#### File: `lib/features/workout/widgets/workout_history_calendar.dart`

**Required Changes**:
1. Accept `List<DateTime>` workout dates as parameter
2. Highlight dates with workouts
3. Parent extracts dates from history: `workouts.map((w) => w.startTime).toList()`

### Phase 3: Exercise Library Integration (Priority 3)

#### File: `lib/features/workout/widgets/exercise_search_dialog.dart`

**Current Implementation** (Lines 15-59):
```dart
final List<Exercise> _allExercises = [
  Exercise('Bench Press', 'Chest', 'Barbell', ExerciseType.strength),
  // ... hardcoded list
];
```

**Target Implementation**:
```dart
class _ExerciseSearchDialogState extends State<ExerciseSearchDialog> {
  List<Exercise> _allExercises = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  Future<void> _loadExercises() async {
    try {
      final database = ref.read(databaseProvider);
      final exercises = await database.exerciseDao.getAllExercises();
      setState(() {
        _allExercises = exercises;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      // Show error
    }
  }

  // Rest of implementation stays the same
}
```

**Benefits**:
- Uses seeded exercise library (10 exercises already in database)
- Supports custom exercises
- Can add exercises via `ExerciseDao.createExercise()`

---

## Historical Workout Viewing

### Requirement: View Past 2 Weeks

**DAO Method** (Already exists in `lib/database/daos.dart`):
```dart
Future<List<Workout>> getWorkoutsByDateRange(
  String userId,
  DateTime startDate,
  DateTime endDate,
) {
  return (select(workoutsTable)
    ..where((t) => t.userId.equals(userId))
    ..where((t) => t.startTime.isBiggerOrEqualValue(startDate))
    ..where((t) => t.startTime.isSmallerOrEqualValue(endDate))
    ..orderBy([(t) => OrderingTerm.desc(t.startTime)]))
    .get();
}
```

**Provider Usage**:
```dart
// In workout_page.dart
final twoWeeksAgo = DateTime.now().subtract(const Duration(days: 14));
final history = ref.watch(workoutHistoryProvider(
  WorkoutHistoryParams(
    userId: currentUserId,
    startDate: twoWeeksAgo,
    endDate: DateTime.now(),
  ),
));
```

**UI Components**:
1. **WorkoutHistoryCalendar**: Shows 2-week calendar with workout dates highlighted
2. **WorkoutHistoryPanel**: Lists recent workouts (10 most recent by default)
3. **Workout Details Modal**: Shows full workout breakdown on tap

**Data Flow**:
```
WorkoutPage
  → workoutHistoryProvider(params)
  → WorkoutManager.getWorkoutHistory(userId, startDate, endDate)
  → WorkoutDao.getWorkoutsByDateRange(userId, startDate, endDate)
  → SQLite query
  → Transform to UI models
  → Display in WorkoutHistoryPanel/Calendar
```

---

## Implementation Steps

### Step 1: Workout Session Persistence (2 hours)

1. **Add database provider to WorkoutSessionScreen**
   - Import `workout_providers.dart`
   - Change to `ConsumerStatefulWidget`
   - Add `ref` access

2. **Initialize active workout**
   - In `initState()`: Check for active workout or create new
   - Store `_activeWorkoutId`
   - Load workout details from database

3. **Connect "Add Exercise" flow**
   - When exercise selected: Call `workoutManager.addExerciseToWorkout()`
   - Refresh UI from database

4. **Connect "Add Set" flow**
   - When user adds set: Call `workoutManager.addSetToExerciseEntry()`
   - Pass correct parameters based on exercise type (weight+reps vs duration+distance)
   - Detect set type from Exercise.type field

5. **Connect "Complete Set" flow**
   - When checkbox tapped: Call `workoutManager.completeSet(setId)`
   - Totals auto-update via DAO triggers

6. **Connect "Finish Workout" button**
   - Call `workoutManager.completeWorkout(workoutId)`
   - Navigate back to WorkoutPage
   - History should show new workout

7. **Connect "Discard Workout" button**
   - Call `workoutManager.discardWorkout(workoutId)`
   - Navigate back

8. **Add loading states**
   - Show spinner while loading workout details
   - Disable buttons during mutations

### Step 2: Historical Workout Viewing (1 hour)

1. **Update WorkoutPage to use real provider**
   - Replace `workoutSessionsProvider` with `workoutHistoryProvider`
   - Pass 2-week date range params
   - Handle loading/error states

2. **Update WorkoutHistoryPanel**
   - Accept `List<WorkoutSession>` parameter
   - Remove provider reads
   - Parent passes data

3. **Update WorkoutHistoryCalendar**
   - Accept `List<DateTime>` workout dates
   - Highlight dates with workouts
   - Parent extracts dates from history

4. **Update workout details modal**
   - Load full details via `getWorkoutWithDetails()` on tap
   - Show all exercises and sets
   - Handle multi-type workouts (show duration for cardio, weight for strength)

### Step 3: Exercise Library Integration (30 minutes)

1. **Update ExerciseSearchDialog**
   - Change to ConsumerWidget
   - Load exercises from database in `initState()`
   - Add loading spinner
   - Keep existing search/filter logic

2. **Test with seeded exercises**
   - Verify 10 seeded exercises load
   - Test search functionality

3. **Add custom exercise support (future)**
   - Add "Create Custom Exercise" button
   - Call `ExerciseDao.createExercise()`

### Step 4: Testing (30 minutes)

1. **Test workout persistence**
   - Create workout, add exercises, add sets
   - Force quit app (kill process)
   - Relaunch → Verify active workout restored

2. **Test multi-type workouts**
   - Add strength exercise (Bench Press)
   - Add cardio exercise (Treadmill)
   - Verify correct input fields shown
   - Complete workout → Verify all data saved

3. **Test history viewing**
   - Complete 3 workouts over 2 days
   - Navigate to WorkoutPage
   - Verify calendar shows workout dates
   - Verify history panel shows 3 workouts
   - Tap workout → Verify details correct

4. **Test 2-week range**
   - Create workouts 15 days ago (via direct DB insert)
   - Verify they don't show in history
   - Create workouts 13 days ago
   - Verify they DO show

---

## Technical Notes

### User ID Handling
Currently hardcoded as `'user123'`. In production:
- Add authentication service
- Pass userId from auth provider
- Update all service calls

### Auto-Save
WorkoutManager includes 30-second auto-save timer (workout_manager.dart:369-391):
- Starts when workout created
- Updates workout totals every 30s
- Stops when workout completed/discarded
- Prevents data loss if app crashes

### Performance Considerations
1. **Caching**: StatisticsService has intelligent 15-60 min caching
2. **Indexes**: Database has indexes on userId, startTime, status
3. **WAL Mode**: Enables concurrent reads during writes
4. **Pagination**: `getUserWorkouts(userId, limit: 10)` for recent history

### Error Handling
All service methods should wrap database calls in try-catch:
```dart
try {
  await workoutManager.addSetToExerciseEntry(...);
} catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Failed to add set: $e')),
  );
}
```

---

## Appendix: API Reference

### WorkoutManager Key Methods

```dart
// Workout lifecycle
Future<Workout> createWorkout(String userId)
Future<void> completeWorkout(String workoutId, {String? notes})
Future<void> pauseWorkout(String workoutId)
Future<void> resumeWorkout(String workoutId)
Future<void> discardWorkout(String workoutId)

// Exercise management
Future<ExerciseEntry> addExerciseToWorkout(
  String workoutId,
  String exerciseId, {
  String? notes,
})

// Set management
Future<WorkoutSet> addSetToExerciseEntry(
  String exerciseEntryId, {
  double? weight,        // For strength
  int? reps,             // For strength/bodyweight
  int? duration,         // For cardio (minutes)
  double? distance,      // For cardio (km)
  int? workTime,         // For HIIT (seconds)
  int? restTime,         // For HIIT (seconds)
  double? perceivedExertion,  // RPE 1-10
  String? notes,
  String setType = 'strength',
})

Future<void> completeSet(String setId)

// Data retrieval
Future<Workout?> getActiveWorkout(String userId)
Future<WorkoutWithDetails?> getWorkoutWithDetails(String workoutId)
Future<List<Workout>> getWorkoutHistory(
  String userId, {
  int? limit,
  DateTime? startDate,
  DateTime? endDate,
})
```

### Provider Usage

```dart
// Get service instances
final workoutManager = ref.read(workoutManagerProvider);
final statisticsService = ref.read(statisticsServiceProvider);

// Watch active workout
final activeWorkout = ref.watch(activeWorkoutProvider);

// Watch workout history (past 2 weeks)
final history = ref.watch(workoutHistoryProvider(
  WorkoutHistoryParams(
    userId: userId,
    startDate: DateTime.now().subtract(Duration(days: 14)),
    endDate: DateTime.now(),
  ),
));
```

---

## Conclusion

The backend infrastructure for workout persistence is **90% complete**. The remaining 10% is UI integration:

1. **Connect WorkoutSessionScreen to WorkoutManager** (2 hours)
2. **Replace mock history with real database queries** (1 hour)
3. **Load exercises from database** (30 minutes)
4. **Testing** (30 minutes)

**Total Estimated Effort**: 4 hours

All data models support multi-type workouts through nullable fields. The 2-week history query already exists. The implementation is straightforward UI-to-service wiring with no architectural changes needed.
