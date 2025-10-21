# Debug Data Generator Contract

## Overview
Debug-only service to inject random historical workout data for testing workout metrics feature.

---

## Purpose

Generate realistic workout history data including:
- Mixed-category workouts (Weight + Cardio combinations)
- Various exercise types (Strength, Cardio, Bodyweight, HIIT)
- Personal records across different exercises
- Workout streaks and gaps
- Different time periods (last 30 days)

---

## Service Definition

### Location
`lib/features/workout/services/debug_data_generator.dart` (NEW)

### Class Signature
```dart
import 'dart:math';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/models/exercise_entry.dart';
import 'package:workout_tracker/models/workout_set.dart';

class DebugDataGenerator {
  final AppDatabase database;
  final Random _random = Random();

  DebugDataGenerator({required this.database});

  /// Generate and insert random workout history
  Future<void> generateWorkoutHistory({
    required String userId,
    int numberOfWorkouts = 20,
    int daysBack = 30,
  }) async;

  /// Clear all workout data for user (for resetting)
  Future<void> clearWorkoutHistory({required String userId}) async;

  /// Check if running in debug mode
  static bool get isDebugMode;
}
```

---

## Method Specifications

### 1. `generateWorkoutHistory()`

**Purpose**: Generate random historical workouts with realistic data

**Signature**:
```dart
Future<void> generateWorkoutHistory({
  required String userId,
  int numberOfWorkouts = 20,
  int daysBack = 30,
}) async
```

**Parameters**:
- `userId`: User ID to assign workouts to
- `numberOfWorkouts`: Number of workout sessions to generate (default: 20)
- `daysBack`: How far back in time to generate workouts (default: 30 days)

**Behavior**:
1. Generate `numberOfWorkouts` workout sessions
2. Distribute workouts randomly across last `daysBack` days
3. Create some consecutive day workouts (for streaks)
4. Mix exercise categories (50% strength, 30% cardio, 20% mixed)
5. Generate realistic sets, reps, weights, duration, calories
6. Insert all data into database (within transaction)

**Workout Distribution Pattern**:
```dart
// Example distribution over 30 days for 20 workouts:
// Week 1: 6 workouts (5 consecutive days for streak)
// Week 2: 5 workouts (spread out)
// Week 3: 4 workouts (some gaps)
// Week 4: 5 workouts (recent activity)
```

**Exercise Categories Mix**:
- 50% Strength workouts (3-5 exercises, 3-4 sets each)
- 30% Cardio workouts (1-2 exercises, duration-based)
- 20% Mixed workouts (2 strength + 1 cardio)

**Realistic Data Ranges**:
```dart
// Strength exercises
final weights = [20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0, 100.0]; // kg
final reps = [8, 10, 12, 15];
final sets = [3, 4, 5];

// Cardio exercises
final durations = [10, 15, 20, 25, 30, 40, 45]; // minutes
final distances = [2.0, 3.0, 5.0, 8.0, 10.0]; // km
final calories = [100, 150, 200, 250, 300, 400]; // kcal

// Workout duration
final workoutDuration = Duration(minutes: 30 + _random.nextInt(60)); // 30-90 min
```

**Sample Exercise Pool**:
```dart
// Strength exercises (pre-existing in database)
final strengthExercises = [
  'Bench Press',
  'Squat',
  'Deadlift',
  'Overhead Press',
  'Barbell Row',
  'Pull-ups',
  'Dumbbell Curl',
  'Tricep Dips',
];

// Cardio exercises
final cardioExercises = [
  'Running',
  'Cycling',
  'Rowing',
  'Elliptical',
  'Treadmill',
  'Jump Rope',
];

// Bodyweight exercises
final bodyweightExercises = [
  'Push-ups',
  'Sit-ups',
  'Burpees',
  'Mountain Climbers',
  'Plank',
];
```

**Transaction Example**:
```dart
Future<void> generateWorkoutHistory({
  required String userId,
  int numberOfWorkouts = 20,
  int daysBack = 30,
}) async {
  await database.transaction(() async {
    final now = DateTime.now();

    for (int i = 0; i < numberOfWorkouts; i++) {
      // Calculate workout date (distributed over daysBack period)
      final daysAgo = _generateDayOffset(i, numberOfWorkouts, daysBack);
      final workoutDate = now.subtract(Duration(days: daysAgo));

      // Generate workout
      final workout = await _generateWorkout(userId, workoutDate);

      // Determine workout type
      final workoutType = _random.nextDouble();
      if (workoutType < 0.5) {
        // Strength workout (50%)
        await _generateStrengthWorkout(workout);
      } else if (workoutType < 0.8) {
        // Cardio workout (30%)
        await _generateCardioWorkout(workout);
      } else {
        // Mixed workout (20%)
        await _generateMixedWorkout(workout);
      }

      // Mark workout as completed
      await _completeWorkout(workout);
    }
  });
}
```

**Personal Record Generation**:
- Gradually increase weights over time (progressive overload)
- Occasionally insert PRs (heaviest weight, most reps, longest duration)
- Ensure early workouts have lower values, recent workouts have higher values

**Example Implementation**:
```dart
Future<Workout> _generateWorkout(String userId, DateTime date) async {
  final workout = Workout(
    id: uuid.v4(),
    userId: userId,
    name: _generateWorkoutName(date),
    startTime: date,
    endTime: null, // Will be set when completed
    status: WorkoutStatus.active,
    notes: null,
    totalVolume: 0.0,
    totalExercises: 0,
    totalSets: 0,
    duration: null,
    createdAt: date,
    updatedAt: date,
  );

  await database.workoutDao.insertWorkout(workout);
  return workout;
}

Future<void> _generateStrengthWorkout(Workout workout) async {
  final numberOfExercises = 3 + _random.nextInt(3); // 3-5 exercises

  for (int i = 0; i < numberOfExercises; i++) {
    final exerciseName = _strengthExercises[_random.nextInt(_strengthExercises.length)];
    final exercise = await database.exerciseDao.getExerciseByName(exerciseName);

    if (exercise != null) {
      final entry = await _createExerciseEntry(workout.id, exercise.id, i);
      await _generateStrengthSets(entry);
    }
  }
}

Future<void> _generateStrengthSets(ExerciseEntry entry) async {
  final numberOfSets = 3 + _random.nextInt(2); // 3-4 sets
  final weight = [20.0, 30.0, 40.0, 50.0, 60.0, 70.0][_random.nextInt(6)];
  final reps = [8, 10, 12, 15][_random.nextInt(4)];

  for (int i = 0; i < numberOfSets; i++) {
    final set = WorkoutSet(
      id: uuid.v4(),
      exerciseEntryId: entry.id,
      type: SetType.strength,
      weight: weight,
      reps: reps,
      duration: null,
      distance: null,
      workTime: null,
      restTime: null,
      perceivedExertion: null,
      completed: true,
      order: i,
      timestamp: DateTime.now(),
      notes: null,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await database.workoutSetDao.insertWorkoutSet(set);
  }
}

Future<void> _generateCardioWorkout(Workout workout) async {
  final numberOfExercises = 1 + _random.nextInt(2); // 1-2 cardio exercises

  for (int i = 0; i < numberOfExercises; i++) {
    final exerciseName = _cardioExercises[_random.nextInt(_cardioExercises.length)];
    final exercise = await database.exerciseDao.getExerciseByName(exerciseName);

    if (exercise != null) {
      final entry = await _createExerciseEntry(workout.id, exercise.id, i);
      await _generateCardioSets(entry);
    }
  }
}

Future<void> _generateCardioSets(ExerciseEntry entry) async {
  final durationMinutes = [10, 15, 20, 25, 30][_random.nextInt(5)];
  final distance = [2.0, 3.0, 5.0, 8.0][_random.nextInt(4)];
  final calories = durationMinutes * 8; // ~8 cal/min

  final set = WorkoutSet(
    id: uuid.v4(),
    exerciseEntryId: entry.id,
    type: SetType.cardio,
    weight: null,
    reps: null,
    duration: Duration(minutes: durationMinutes),
    distance: distance,
    workTime: null,
    restTime: null,
    perceivedExertion: null,
    completed: true,
    order: 0,
    timestamp: DateTime.now(),
    notes: null,
    calories: calories,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  );

  await database.workoutSetDao.insertWorkoutSet(set);
}

Future<void> _generateMixedWorkout(Workout workout) async {
  // 2 strength exercises + 1 cardio
  await _generateStrengthWorkout(workout); // Adds 2-3 strength exercises

  // Add 1 cardio exercise
  final exerciseName = _cardioExercises[_random.nextInt(_cardioExercises.length)];
  final exercise = await database.exerciseDao.getExerciseByName(exerciseName);

  if (exercise != null) {
    final entry = await _createExerciseEntry(workout.id, exercise.id, 99); // Order at end
    await _generateCardioSets(entry);
  }
}

Future<void> _completeWorkout(Workout workout) async {
  // Calculate totals
  final entries = await database.exerciseEntryDao.getWorkoutExerciseEntries(workout.id);
  double totalVolume = 0.0;
  int totalSets = 0;
  int totalDuration = 0;

  for (final entry in entries) {
    final sets = await database.workoutSetDao.getExerciseEntrySets(entry.id);
    totalSets += sets.length;

    for (final set in sets) {
      if (set.weight != null && set.reps != null) {
        totalVolume += set.weight! * set.reps!;
      }
      if (set.duration != null) {
        totalDuration += set.duration!.inSeconds;
      }
    }
  }

  final workoutDuration = Duration(minutes: 30 + _random.nextInt(60)); // 30-90 min

  final updatedWorkout = workout.copyWith(
    endTime: workout.startTime.add(workoutDuration),
    status: WorkoutStatus.completed,
    totalVolume: totalVolume,
    totalExercises: entries.length,
    totalSets: totalSets,
    duration: workoutDuration.inSeconds,
    updatedAt: DateTime.now(),
  );

  await database.workoutDao.updateWorkout(updatedWorkout);
}

int _generateDayOffset(int index, int total, int daysBack) {
  // Distribute workouts across time period
  // Ensure some consecutive days for streaks
  if (index < 5) {
    // First 5 workouts in consecutive days (for streak)
    return daysBack - index;
  } else {
    // Remaining workouts distributed randomly
    return _random.nextInt(daysBack - 5);
  }
}

String _generateWorkoutName(DateTime date) {
  final timeOfDay = date.hour < 12 ? 'Morning' : date.hour < 17 ? 'Afternoon' : 'Evening';
  final workoutTypes = ['Upper Body', 'Lower Body', 'Full Body', 'Cardio', 'HIIT'];
  return '$timeOfDay ${workoutTypes[_random.nextInt(workoutTypes.length)]}';
}
```

---

### 2. `clearWorkoutHistory()`

**Purpose**: Delete all workout data for a user (for resetting test data)

**Signature**:
```dart
Future<void> clearWorkoutHistory({required String userId}) async
```

**Behavior**:
1. Delete all workout sets for user's workouts
2. Delete all exercise entries for user's workouts
3. Delete all workouts for user
4. Execute in transaction for atomicity

**Example Implementation**:
```dart
Future<void> clearWorkoutHistory({required String userId}) async {
  await database.transaction(() async {
    // Get all user workouts
    final workouts = await database.workoutDao.getUserWorkouts(userId);

    for (final workout in workouts) {
      // Delete all exercise entries and their sets
      final entries = await database.exerciseEntryDao.getWorkoutExerciseEntries(workout.id);

      for (final entry in entries) {
        // Delete sets for this entry
        await database.workoutSetDao.deleteExerciseEntrySets(entry.id);
      }

      // Delete exercise entries
      await database.exerciseEntryDao.deleteWorkoutExerciseEntries(workout.id);

      // Delete workout
      await database.workoutDao.deleteWorkout(workout.id);
    }
  });
}
```

---

### 3. `isDebugMode` (Static Getter)

**Purpose**: Check if app is running in debug mode

**Signature**:
```dart
static bool get isDebugMode
```

**Implementation**:
```dart
import 'package:flutter/foundation.dart';

static bool get isDebugMode => kDebugMode;
```

**Usage**:
- Used to conditionally show debug button in UI
- Only available in debug builds (returns false in release)

---

## UI Integration: Debug Button in Workout Tab

### Location
`lib/features/workout/ui/workout_tab.dart` (UPDATE)

### Button Placement

```dart
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: Text('Workouts')),
    body: Column(
      children: [
        // DEBUG ONLY: Data injection buttons
        if (DebugDataGenerator.isDebugMode)
          _DebugDataControls(),

        // Existing content
        SizedBox(height: 16),

        // Start New Workout button (existing)
        ElevatedButton(
          onPressed: () => _startNewWorkout(context),
          child: Text('Start New Workout'),
        ),

        // Rest of workout tab content
        Expanded(
          child: WorkoutList(),
        ),
      ],
    ),
  );
}
```

### Debug Controls Widget

```dart
class _DebugDataControls extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        border: Border.all(color: Colors.orange, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.bug_report, color: Colors.orange),
              SizedBox(width: 8),
              Text(
                'DEBUG MODE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade900,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _injectRandomData(context, ref),
                  icon: Icon(Icons.add_circle),
                  label: Text('Inject 20 Workouts'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _clearAllData(context, ref),
                  icon: Icon(Icons.delete_forever),
                  label: Text('Clear All Data'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _injectRandomData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Inject Random Data?'),
        content: Text(
          'This will generate 20 random workout sessions '
          'from the last 30 days with mixed exercises.\n\n'
          'This is useful for testing the workout metrics feature.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Inject Data'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);

      try {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Generating workout data...')),
        );

        final database = ref.read(databaseProvider);
        final userId = ref.read(currentUserIdProvider);
        final generator = DebugDataGenerator(database: database);

        await generator.generateWorkoutHistory(
          userId: userId,
          numberOfWorkouts: 20,
          daysBack: 30,
        );

        // Invalidate metrics provider to refresh
        ref.invalidate(workoutMetricsProvider);

        scaffoldMessenger.hideCurrentSnackBar();
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('✅ Generated 20 workout sessions!'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        scaffoldMessenger.hideCurrentSnackBar();
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _clearAllData(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Clear All Workout Data?'),
        content: Text(
          'This will permanently delete ALL your workout history.\n\n'
          '⚠️ This action cannot be undone!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final scaffoldMessenger = ScaffoldMessenger.of(context);

      try {
        scaffoldMessenger.showSnackBar(
          SnackBar(content: Text('Clearing all data...')),
        );

        final database = ref.read(databaseProvider);
        final userId = ref.read(currentUserIdProvider);
        final generator = DebugDataGenerator(database: database);

        await generator.clearWorkoutHistory(userId: userId);

        // Invalidate metrics provider to refresh
        ref.invalidate(workoutMetricsProvider);

        scaffoldMessenger.hideCurrentSnackBar();
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('✅ All workout data cleared'),
            backgroundColor: Colors.orange,
          ),
        );
      } catch (e) {
        scaffoldMessenger.hideCurrentSnackBar();
        scaffoldMessenger.showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
```

---

## Visual Design

### Debug Controls Appearance

```
┌─────────────────────────────────────────────┐
│ 🐛 DEBUG MODE                               │
│                                             │
│ [Inject 20 Workouts]  [Clear All Data]     │
│     (Green button)      (Red outline)      │
└─────────────────────────────────────────────┘
```

**Styling**:
- Orange border (2px, rounded corners)
- Orange background tint (shade 50)
- Bug icon + "DEBUG MODE" header
- Two buttons side-by-side
- Only visible when `kDebugMode == true`

---

## Testing Contract

### Unit Tests Required

1. **Test: Generate 20 workouts**
   - Given: Empty database
   - When: generateWorkoutHistory(numberOfWorkouts: 20)
   - Then: 20 completed workouts inserted

2. **Test: Workouts distributed over time**
   - Given: Generate 20 workouts over 30 days
   - When: Query workout dates
   - Then: Dates span 30-day period

3. **Test: Mixed exercise categories**
   - Given: Generate 20 workouts
   - When: Analyze exercise types
   - Then: ~50% strength, ~30% cardio, ~20% mixed

4. **Test: Volume calculated correctly**
   - Given: Strength workout with 3×10×50kg
   - When: Workout completed
   - Then: totalVolume = 1500 kg

5. **Test: Clear all data**
   - Given: Database with 20 workouts
   - When: clearWorkoutHistory()
   - Then: 0 workouts in database

6. **Test: Debug mode detection**
   - Given: App in debug mode
   - When: Check isDebugMode
   - Then: Returns true

### Integration Tests Required

1. **Test: Button only visible in debug mode**
   - Given: App in release mode
   - When: Navigate to Workout tab
   - Then: Debug controls not visible

2. **Test: Inject data updates metrics**
   - Given: Empty database, Main tab open
   - When: Inject 20 workouts
   - Then: Metrics update to show data

---

## Performance Requirements

- **Generation Time**: <5 seconds for 20 workouts
- **Transaction Safety**: All inserts in single transaction
- **Memory Usage**: <10MB during generation

---

## Summary

| Component | Purpose | Location |
|-----------|---------|----------|
| DebugDataGenerator | Generate random workout data | lib/features/workout/services/debug_data_generator.dart |
| _DebugDataControls | UI buttons (debug only) | lib/features/workout/ui/workout_tab.dart |
| generateWorkoutHistory() | Create 20 workouts over 30 days | Service method |
| clearWorkoutHistory() | Delete all user workout data | Service method |

---

**Next Step**: Add to task list for implementation

---

**Document Version**: 1.0
**Created**: 2025-10-20
**Status**: Contract Defined (Implementation Pending)
