# UI-First Data Models (Mock Structure)

## Overview
Simplified data structures for UI-first development. These represent the shape of data that UI components will consume, implemented as mock providers for now.

## Mock Provider Strategy
Each feature will have Riverpod providers that return static mock data matching these models, enabling UI development without backend implementation.

## Mock Data Models

### Main Metrics
```dart
class MainMetrics {
  final int remainingCalories;
  final int consumedCalories;
  final int dailyCalorieGoal;
  final double proteinPercentage;
  final double carbsPercentage;
  final double fatsPercentage;
  final bool isOverCalorieGoal;
}
```

### Diet Entry
```dart
class DietEntry {
  final String foodName;
  final int calories;
  final double protein;
  final double carbs;
  final double fats;
  final DateTime timestamp;
  final String servingSize;
}
```

### Daily Nutrition
```dart
class DailyNutrition {
  final int totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFats;
  final int proteinGoal;
  final int carbsGoal;
  final int fatsGoal;
}
```

### Workout Session
```dart
class WorkoutSession {
  final String id;
  final String name;
  final DateTime date;
  final Duration duration;
  final List<ExerciseSet> exercises;
  final int estimatedCaloriesBurned;
  final double totalVolume;
}
```

### Exercise Set
```dart
class ExerciseSet {
  final String exerciseName;
  final int reps;
  final double weight;
  final int sets;
}
```

### Workout Routine
```dart
class WorkoutRoutine {
  final String id;
  final String name;
  final String description;
  final List<String> exerciseNames;
  final String iconEmoji;
}
```

### UserProfile
```dart
class UserProfile {
  final String name;
  final String profilePictureUrl;
  final Gender gender;
  final DateTime birthday;
  final double currentWeight;
  final double targetWeight;
  final String units;
}
```

### Feedback
```dart
class Feedback {
  final String id;
  final String message;
  final DateTime timestamp;
  final String userEmail;
}
```

## UI State Models

### Tab Navigation State
```dart
enum AppTab { main, diet, workout, settings }

class NavigationState {
  final AppTab currentTab;
}
```

### Quick Entry Options
```dart
enum QuickEntryType { food, snack, workout, weight }

class QuickEntryState {
  final bool isVisible;
  final QuickEntryType? selectedType;
}
```

## Database Schema (Reference Only)
*Note: This comprehensive schema is for reference when implementing data persistence later. For UI-first development, use the mock models above.*

### Overview: Polymorphic Workout System
This document defines a flexible, future-proof model for tracking workouts that can mix preset and custom exercises (e.g., Weightlifting, Cycling) in the same session.
It uses a single "entries" table with a type discriminator and a data_json payload for subtype-specific fields, plus first-class columns for stats-critical data (fast queries).

### Polymorphic Design Concept
This approach uses one unified table (entries) to store all "set-level" logs (weight sets, cardio segments, etc.) while differentiating them with:
- A type discriminator ('weight_set', 'cardio_segment', 'rowing_segment', etc.)
- A data_json column that holds subtype-specific data in flexible JSON
- Shared indexed columns (reps, weight_kg, duration_sec, distance_km) for fast queries

This design balances performance and flexibility, allowing new entry types to be added without schema migrations.

### Abstraction Layers
Each entity layer represents a level of user interaction and data granularity.

| Level | Entity | Description | Relationships |
|-------|--------|-------------|---------------|
| 1 | ExerciseDef | Catalog of all exercises (preset or user-created) | Referenced by Routines and Workouts |
| 2 | Routine / RoutineExercise | Templates for future workouts | Use ExerciseDef as reference |
| 3 | Workout / WorkoutExercise | Actual workout sessions | Spawned from routines or custom |
| 4 | Entry (Polymorphic) | Individual log entries for sets, segments, etc. | Belongs to a WorkoutExercise |

### Goals & Principles
- **Polymorphic**: One workout can include different exercise types with different attributes
- **Stable identifiers**: Every record has an id (UUID string) and a human-readable name (user-renamable)
- **Local-first**: Designed for Drift/SQLite; cloud sync can mirror schema
- **Queryability**: Common metrics (reps, weight, duration, distance) are columns (fast charts); subtype extras live in data_json
- **Auditability**: Each record has createdDate and lastModifiedDate
- **Evolvable**: Adding new entry types requires no DB migration

## Data Classes (Dart)
*Note: Fields are modifiable (not final) as requested*

```dart
enum ExerciseType { weightlifting, cycling /* extend later */ }

class ExerciseDef {
  String id;                 // uuid
  String name;               // user can rename (preset/custom)
  ExerciseType type;         // behavior/metrics
  bool isCustom;             // true if user-created
  String? primaryMuscle;     // weightlifting
  Map<String, dynamic>? meta; // tags/equipment/metrics spec (optional)
  DateTime createdDate;
  DateTime lastModifiedDate;

  ExerciseDef({
    required this.id,
    required this.name,
    required this.type,
    required this.isCustom,
    this.primaryMuscle,
    this.meta,
    required this.createdDate,
    required this.lastModifiedDate,
  });
}

class Routine {
  String id;
  String name;
  String? notes;
  DateTime createdDate;
  DateTime lastModifiedDate;

  List<RoutineExercise> items = []; // ordered template items

  Routine({
    required this.id,
    required this.name,
    this.notes,
    required this.createdDate,
    required this.lastModifiedDate,
  });
}

class RoutineExercise {
  String id;
  String routineId;        // FK -> Routine.id
  String exerciseDefId;    // FK -> ExerciseDef.id
  int position;            // order
  Map<String, dynamic>? plan; // e.g., {sets:4, reps:10, rir:2}
  DateTime createdDate;
  DateTime lastModifiedDate;

  RoutineExercise({
    required this.id,
    required this.routineId,
    required this.exerciseDefId,
    required this.position,
    this.plan,
    required this.createdDate,
    required this.lastModifiedDate,
  });
}

class Workout {
  String id;
  String name;             // optional session title (user can rename)
  DateTime startedAt;
  DateTime? completedAt;
  String? notes;
  DateTime createdDate;
  DateTime lastModifiedDate;

  List<WorkoutExercise> items = [];

  Workout({
    required this.id,
    required this.name,
    required this.startedAt,
    this.completedAt,
    this.notes,
    required this.createdDate,
    required this.lastModifiedDate,
  });
}

class WorkoutExercise {
  String id;
  String workoutId;        // FK -> Workout.id
  String exerciseDefId;    // FK -> ExerciseDef.id
  String name;             // snapshot of exercise name (rename-safe)
  int position;            // order within workout
  String? notes;
  DateTime createdDate;
  DateTime lastModifiedDate;

  List<Entry> entries = [];

  WorkoutExercise({
    required this.id,
    required this.workoutId,
    required this.exerciseDefId,
    required this.name,
    required this.position,
    this.notes,
    required this.createdDate,
    required this.lastModifiedDate,
  });
}

// Polymorphic base
abstract class Entry {
  String id;
  String workoutExerciseId; // FK -> WorkoutExercise.id
  String type;              // 'weight_set' | 'cardio_segment' | ...
  DateTime at;
  DateTime createdDate;
  DateTime lastModifiedDate;

  Entry({
    required this.id,
    required this.workoutExerciseId,
    required this.type,
    required this.at,
    required this.createdDate,
    required this.lastModifiedDate,
  });
}

class WeightSet extends Entry {
  int? reps;               // column
  double? weightKg;        // column (canonical kg)
  int? rir;                // json
  String? tempo;           // json

  WeightSet({
    required super.id,
    required super.workoutExerciseId,
    required DateTime at,
    super.createdDate = const DateTime.fromMillisecondsSinceEpoch(0),
    super.lastModifiedDate = const DateTime.fromMillisecondsSinceEpoch(0),
    this.reps,
    this.weightKg,
    this.rir,
    this.tempo,
  }) : super(type: 'weight_set', at: at);
}

class CardioSegment extends Entry {
  int? durationSec;        // column
  double? distanceKm;      // column
  int? avgHr;              // json
  double? avgPower;        // json
  double? avgCadence;      // json

  CardioSegment({
    required super.id,
    required super.workoutExerciseId,
    required DateTime at,
    super.createdDate = const DateTime.fromMillisecondsSinceEpoch(0),
    super.lastModifiedDate = const DateTime.fromMillisecondsSinceEpoch(0),
    this.durationSec,
    this.distanceKm,
    this.avgHr,
    this.avgPower,
    this.avgCadence,
  }) : super(type: 'cardio_segment', at: at);
}
```

## Database Schema (SQLite / Drift)

### Tables
```sql
-- 1) Exercise catalog (preset + custom)
CREATE TABLE exercise_defs (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  type TEXT NOT NULL,                  -- 'weightlifting' | 'cycling' | ...
  is_custom INTEGER NOT NULL DEFAULT 0,
  primary_muscle TEXT,
  meta_json TEXT NOT NULL DEFAULT '{}',
  created_date TEXT NOT NULL,          -- ISO-8601
  last_modified_date TEXT NOT NULL
);

CREATE INDEX idx_exdefs_type ON exercise_defs(type);
CREATE INDEX idx_exdefs_name ON exercise_defs(name);

-- 2) Routines (templates)
CREATE TABLE routines (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  notes TEXT,
  created_date TEXT NOT NULL,
  last_modified_date TEXT NOT NULL
);

CREATE TABLE routine_exercises (
  id TEXT PRIMARY KEY,
  routine_id TEXT NOT NULL REFERENCES routines(id) ON DELETE CASCADE,
  exercise_def_id TEXT NOT NULL REFERENCES exercise_defs(id),
  position INTEGER NOT NULL,
  plan_json TEXT NOT NULL DEFAULT '{}',
  created_date TEXT NOT NULL,
  last_modified_date TEXT NOT NULL
);

CREATE INDEX idx_routine_items ON routine_exercises(routine_id, position);

-- 3) Workouts (sessions)
CREATE TABLE workouts (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  started_at TEXT NOT NULL,
  completed_at TEXT,
  notes TEXT,
  created_date TEXT NOT NULL,
  last_modified_date TEXT NOT NULL
);

-- 4) Exercises used within a workout
CREATE TABLE workout_exercises (
  id TEXT PRIMARY KEY,
  workout_id TEXT NOT NULL REFERENCES workouts(id) ON DELETE CASCADE,
  exercise_def_id TEXT NOT NULL REFERENCES exercise_defs(id),
  name TEXT NOT NULL,             -- snapshot for rename independence
  position INTEGER NOT NULL,
  notes TEXT,
  created_date TEXT NOT NULL,
  last_modified_date TEXT NOT NULL
);

CREATE INDEX idx_wk_items ON workout_exercises(workout_id, position);

-- 5) Polymorphic entries
CREATE TABLE entries (
  id TEXT PRIMARY KEY,
  workout_exercise_id TEXT NOT NULL REFERENCES workout_exercises(id) ON DELETE CASCADE,
  exercise_def_id TEXT NOT NULL REFERENCES exercise_defs(id),  -- denormalized helper
  type TEXT NOT NULL,                   -- 'weight_set' | 'cardio_segment' | ...
  at TEXT NOT NULL,                     -- ISO-8601

  -- Common, query-critical fields (nullable):
  reps INTEGER,
  weight_kg REAL,
  duration_sec INTEGER,
  distance_km REAL,

  -- Free-form subtype extras:
  data_json TEXT NOT NULL DEFAULT '{}',

  created_date TEXT NOT NULL,
  last_modified_date TEXT NOT NULL
);

-- Query performance indexes
CREATE INDEX idx_entries_ex_type_time ON entries(exercise_def_id, type, at);
CREATE INDEX idx_entries_wkex ON entries(workout_exercise_id);
CREATE INDEX idx_entries_type_time ON entries(type, at);
```

### Optional Views (Clean Queries)
```sql
CREATE VIEW weight_sets AS
SELECT id, workout_exercise_id, exercise_def_id, at, reps, weight_kg, data_json,
       created_date, last_modified_date
FROM entries WHERE type='weight_set';

CREATE VIEW cardio_segments AS
SELECT id, workout_exercise_id, exercise_def_id, at, duration_sec, distance_km, data_json,
       created_date, last_modified_date
FROM entries WHERE type='cardio_segment';
```

## Relationships Overview
```
ExerciseDef (id,name,type)
   ▲                 ▲
   │                 │
RoutineExercise ──▶ Routine
   │
   ▼
WorkoutExercise ──▶ Workout
   │
   ▼
Entries (polymorphic rows per set/segment)
```

- **ExerciseDef** can be renamed; **WorkoutExercise.name** stores a snapshot so old sessions keep their original label
- **Routine** is a template (no logs). **Workout** is a real session

## Sample CRUD Queries

### Exercise Level (Catalog)
```sql
-- Create
INSERT INTO exercise_defs (id, name, type, is_custom, primary_muscle, meta_json, created_date, last_modified_date)
VALUES (:id, :name, :type, :is_custom, :primary_muscle, :meta_json, :created, :modified);

-- Read by id
SELECT * FROM exercise_defs WHERE id = :id;

-- Search by name
SELECT * FROM exercise_defs WHERE name LIKE :q ORDER BY name LIMIT :limit OFFSET :offset;

-- Update
UPDATE exercise_defs
SET name = :name,
    type = :type,
    primary_muscle = :pm,
    meta_json = :meta,
    last_modified_date = :modified
WHERE id = :id;
```

### Workout Entry Level (Polymorphic)
```sql
-- Create weight set
INSERT INTO entries (
  id, workout_exercise_id, exercise_def_id, type, at,
  reps, weight_kg, duration_sec, distance_km,
  data_json, created_date, last_modified_date
)
VALUES (
  :id, :wk_ex_id, :exercise_def_id, 'weight_set', :at,
  :reps, :weight_kg, NULL, NULL,
  :data_json, :created, :modified
);

-- Create cardio segment
INSERT INTO entries (
  id, workout_exercise_id, exercise_def_id, type, at,
  reps, weight_kg, duration_sec, distance_km,
  data_json, created_date, last_modified_date
)
VALUES (
  :id, :wk_ex_id, :exercise_def_id, 'cardio_segment', :at,
  NULL, NULL, :duration_sec, :distance_km,
  :data_json, :created, :modified
);
```

### Performance Queries
```sql
-- Weightlifting: last 12 months daily volume for one exercise
SELECT date(at) AS day,
       SUM(weight_kg * reps) AS volume_kg
FROM entries
WHERE exercise_def_id = :ex_id
  AND type = 'weight_set'
  AND at >= date('now','-12 months')
GROUP BY day
ORDER BY day;

-- Weightlifting: heaviest single set (PR)
SELECT MAX(weight_kg) AS pr_kg
FROM entries
WHERE exercise_def_id = :ex_id
  AND type = 'weight_set';

-- Cycling: weekly totals
SELECT strftime('%Y-%W', at) AS year_week,
       SUM(distance_km) AS km,
       SUM(duration_sec) AS secs
FROM entries
WHERE exercise_def_id = :ex_id
  AND type = 'cardio_segment'
  AND at >= date('now','-12 months')
GROUP BY year_week
ORDER BY year_week;
```

## Rename Strategy (User-Editable Names)
- **ExerciseDef.name** — User can rename a catalog exercise any time
- **WorkoutExercise.name** — Snapshot taken when adding to a session, so historical logs keep their label even if the catalog name changes later
- **Routine.name** and **Workout.name** — Freely rename via UPDATE
- Every record has createdDate and lastModifiedDate to support auditing and sort orders

## Performance Notes
- Index (exercise_def_id, type, at) → Fast per-exercise, per-type time-series
- Store canonical units in columns (kg, km, sec); do display conversions in UI
- For very large histories, consider a daily rollup table maintained on writes; screens query rollups first

## Drift Integration Tips
- Use a TypeConverter<Map<String,dynamic>, String> for meta_json / plan_json / data_json
- Represent weight_sets and cardio_segments as Drift views to keep DAOs simple
- Hydrate typed Dart classes by switching on type in your repository layer

**This comprehensive schema is for reference when implementing data persistence in later phases.**
