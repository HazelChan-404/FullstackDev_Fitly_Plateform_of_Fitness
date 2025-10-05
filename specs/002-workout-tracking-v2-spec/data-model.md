# Data Model: Enhanced Workout Tracking System

**Feature**: Enhanced Workout Tracking System
**Version**: 2.0
**Created**: 2025-10-05
**Based on**: Functional requirements from spec.md

## Entity Definitions

### WorkoutSession
**Purpose**: Represents a complete workout session containing multiple exercises

**Fields**:
- `id`: String (UUID) - Unique identifier for the workout session
- `name`: String - User-defined workout name
- `date`: DateTime - When the workout was performed
- `duration`: Duration - Total workout time
- `notes`: String? - Optional user notes about the workout
- `exercises`: List<WorkoutExercise> - Exercises performed in this workout
- `totalVolume`: double - Sum of all exercise volumes (weight × reps × sets)
- `totalExercises`: int - Number of unique exercises performed
- `totalSets`: int - Total number of sets across all exercises
- `status`: WorkoutStatus - Current state (planned, in_progress, completed, paused)

**Validation Rules**:
- `name` must not be empty (min 1 character, max 100 characters)
- `date` cannot be in the future
- `duration` must be positive
- `totalVolume` must be non-negative

**State Transitions**:
- planned → in_progress → completed
- in_progress → paused → in_progress
- paused → completed

---

### WorkoutExercise
**Purpose**: Represents a specific exercise performed within a workout session

**Fields**:
- `id`: String (UUID) - Unique identifier for this exercise instance
- `exerciseId`: String - Reference to the base Exercise definition
- `workoutId`: String - Reference to the containing WorkoutSession
- `name`: String - Exercise name (copied from Exercise for historical accuracy)
- `category`: ExerciseCategory - Type of exercise (strength, cardio, bodyweight, flexibility)
- `sets`: List<ExerciseSet> - All sets performed for this exercise
- `notes`: String? - User notes specific to this exercise instance
- `restTime`: Duration - Rest time between sets
- `totalVolume`: double - Sum of all set volumes
- `personalRecord`: bool - Whether this exercise achieved a new PR

**Validation Rules**:
- `exerciseId` must reference valid Exercise
- `workoutId` must reference valid WorkoutSession
- `sets` list cannot be empty
- `restTime` must be positive

---

### ExerciseSet
**Purpose**: Represents a single set of an exercise with specific performance metrics

**Fields**:
- `id`: String (UUID) - Unique identifier
- `workoutExerciseId`: String - Reference to containing WorkoutExercise
- `setNumber`: int - Order within the exercise (1-based)
- `weight`: double - Weight used (kg or lbs), 0 for bodyweight
- `reps`: int - Number of repetitions performed
- `volume`: double - Calculated as weight × reps
- `rpe`: int? - Rate of Perceived Exertion (1-10 scale)
- `restTime`: Duration - Rest time after this set
- `completed`: bool - Whether the set was successfully completed

**Validation Rules**:
- `setNumber` must be positive and sequential
- `weight` must be non-negative
- `reps` must be positive
- `rpe` must be 1-10 if provided
- `restTime` must be non-negative

---

### Exercise
**Purpose**: Base definition of an exercise available in the exercise library

**Fields**:
- `id`: String (UUID) - Unique identifier
- `name`: String - Exercise name
- `category`: ExerciseCategory - Primary exercise type
- `muscleGroups`: List<MuscleGroup> - Targeted muscle groups
- `equipment`: List<Equipment> - Required equipment
- `instructions`: String - Step-by-step exercise instructions
- `formTips`: String? - Tips for proper form
- `difficulty`: DifficultyLevel - Relative difficulty (beginner, intermediate, advanced)
- `isFavorite`: bool - User's favorite status
- `timesPerformed`: int - Total times this exercise has been performed
- `lastPerformed`: DateTime? - Most recent performance date

**Validation Rules**:
- `name` must be unique, non-empty (max 100 characters)
- `category` must be valid enum value
- `muscleGroups` list cannot be empty
- `instructions` must not be empty
- `difficulty` must be valid enum value

---

### ExerciseStatistics
**Purpose**: Aggregated performance data for a specific exercise across all workouts

**Fields**:
- `exerciseId`: String - Reference to Exercise
- `exerciseName`: String - Exercise name (copied for consistency)
- `totalWorkouts`: int - Number of workouts containing this exercise
- `personalRecordWeight`: double - Maximum weight ever lifted
- `personalRecordReps`: int - Maximum reps ever performed
- `personalRecordVolume`: double - Maximum volume in a single session
- `averageWeight`: double - Average weight across all sessions
- `averageReps`: double - Average reps across all sessions
- `totalVolume`: double - Sum of all volumes across all sessions
- `sessions`: List<ExerciseSession> - Individual session performances
- `trends`: ExerciseTrend - Performance trend data
- `lastUpdated`: DateTime - When statistics were last calculated

**Validation Rules**:
- `exerciseId` must reference valid Exercise
- All record fields must be non-negative
- `totalWorkouts` must match sessions list length

---

### ExerciseSession
**Purpose**: Represents a single performance instance of an exercise within a workout

**Fields**:
- `id`: String (UUID) - Unique identifier
- `workoutId`: String - Reference to WorkoutSession
- `workoutName`: String - Workout name for display
- `date`: DateTime - When this session occurred
- `sessionWeight`: double - Average weight used in this session
- `sessionReps`: int - Total reps performed in this session
- `sessionVolume`: double - Total volume for this session
- `setsPerformed`: int - Number of sets completed
- `isPersonalRecord`: bool - Whether any PR was achieved in this session
- `notes`: String? - Session-specific notes

**Validation Rules**:
- `workoutId` must reference valid WorkoutSession
- `date` cannot be in the future
- All performance metrics must be non-negative

---

### ExerciseTrend
**Purpose**: Time-series data showing performance progression over time

**Fields**:
- `exerciseId`: String - Reference to Exercise
- `period`: String - Time period covered (e.g., "Last 30 Days")
- `volumeTrend`: List<TrendDataPoint> - Volume progression over time
- `weightTrend`: List<TrendDataPoint> - Weight progression over time
- `repsTrend`: List<TrendDataPoint> - Reps progression over time
- `volumeChange`: double - Percentage change in volume
- `weightChange`: double - Percentage change in weight
- `repsChange`: double - Percentage change in reps

**Validation Rules**:
- `period` must be descriptive
- Trend lists must be chronological
- Percentage changes must be calculated correctly

---

### TrendDataPoint
**Purpose**: Single data point in a time series

**Fields**:
- `date`: DateTime - When this data point was recorded
- `value`: double - The measured value
- `label`: String - Display label (e.g., "Oct 5")

**Validation Rules**:
- `date` must be valid
- `value` must be non-negative
- `label` must be user-friendly

---

## Enums

### ExerciseCategory
```dart
enum ExerciseCategory {
  strength,    // Weighted exercises
  cardio,      // Cardiovascular exercises
  bodyweight,  // Bodyweight exercises
  flexibility  // Stretching and mobility
}
```

### MuscleGroup
```dart
enum MuscleGroup {
  chest, back, shoulders, biceps, triceps,
  legs, core, glutes, calves, forearms,
  full_body, upper_body, lower_body
}
```

### Equipment
```dart
enum Equipment {
  none, barbell, dumbbells, kettlebell, machine,
  cables, resistance_bands, pull_up_bar, bench,
  yoga_mat, foam_roller, treadmill, stationary_bike
}
```

### DifficultyLevel
```dart
enum DifficultyLevel {
  beginner, intermediate, advanced
}
```

### WorkoutStatus
```dart
enum WorkoutStatus {
  planned, in_progress, completed, paused
}
```

---

## Relationships

### Primary Relationships
1. **WorkoutSession** 1→* **WorkoutExercise** (Composition)
2. **WorkoutExercise** 1→* **ExerciseSet** (Composition)
3. **Exercise** 1→* **WorkoutExercise** (Reference)
4. **Exercise** 1→1 **ExerciseStatistics** (Aggregation)
5. **ExerciseStatistics** 1→* **ExerciseSession** (Aggregation)
6. **ExerciseTrend** 1→* **TrendDataPoint** (Composition)

### Key Constraints
- Exercise definitions are immutable once created (preserve historical accuracy)
- WorkoutExercise copies exercise data at time of workout
- Statistics are calculated asynchronously and cached
- Trend data is limited to recent periods for performance

---

## Data Access Patterns

### Read Patterns
1. **Workout History**: List of WorkoutSessions with exercise summaries
2. **Exercise Details**: Exercise info + recent sessions + statistics
3. **Statistics Dashboard**: Aggregated data across multiple exercises
4. **Trend Analysis**: Time-series data for specific metrics

### Write Patterns
1. **Workout Creation**: New WorkoutSession + WorkoutExercise + ExerciseSet records
2. **Exercise Management**: Create/update Exercise definitions
3. **Workout Updates**: Modify in-progress workout data
4. **Statistics Refresh**: Recalculate aggregated performance data

### Caching Strategy
- Exercise library cached in memory (read-only)
- Workout history cached with 50-item limit
- Statistics calculated on-demand with 24-hour cache
- Trend data cached for 7-day periods

---

## Performance Considerations

### Indexing Strategy
- Exercise.id (unique)
- WorkoutSession.date (descending)
- Exercise.name (full-text search)
- Exercise.category, muscleGroup (filtered queries)
- ExerciseStatistics.exerciseId (foreign key)

### Query Optimization
- Lazy loading of exercise details
- Pagination for workout history (> 100 workouts)
- Incremental statistics calculation
- Background trend data updates

### Storage Optimization
- Compress historical trend data
- Archive workouts older than 2 years
- Compact statistics storage format
- Efficient date encoding for trend data