# Workout Metrics Display - Data Model

## Overview
Data structures and entities for workout history metrics display on Main tab.

---

## 1. Core Data Models

### ⚠️ IMPORTANT: NO NEW DATABASE TABLES
**All metrics are calculated ON-THE-FLY** from existing tables:
- `workouts` table (existing)
- `exercise_entries` table (existing)
- `workout_sets` table (existing)
- `exercises` table (existing)

**WorkoutMetricsData** is a **transient data class** (not persisted), calculated fresh for each time range request.

### WorkoutMetricsData
**Purpose**: In-memory aggregate container for metrics displayed on Main tab
**Location**: `lib/features/main/models/workout_metrics_data.dart` (NEW - Dart class only, NOT a database table)
**Persistence**: NONE - calculated on-demand from existing workout data

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'workout_metrics_data.freezed.dart';

@freezed
class WorkoutMetricsData with _$WorkoutMetricsData {
  const factory WorkoutMetricsData({
    required int totalWorkouts,
    required double totalVolume,        // kg or lbs (strength + bodyweight only)
    required Duration totalDuration,    // All exercise types
    required int caloriesBurned,        // All exercise types
    required int currentStreak,         // Consecutive workout days
    required int longestStreak,         // All-time record
    required int personalRecordsCount,  // Number of PRs in time range
    required double workoutFrequency,   // Workouts per week
    required String mostTrainedMuscleGroup, // Most frequent muscle group
    required int totalExercises,        // Unique exercises performed
    required DateTime? lastWorkoutDate, // Most recent workout
    required MetricTimeRange timeRange, // This Week / This Month
  }) = _WorkoutMetricsData;

  // Computed properties
  const WorkoutMetricsData._();

  /// Check if user has any workout data
  bool get hasData => totalWorkouts > 0;

  /// Get average workout duration
  Duration get averageDuration =>
      totalWorkouts > 0
          ? Duration(seconds: totalDuration.inSeconds ~/ totalWorkouts)
          : Duration.zero;

  /// Get volume per workout
  double get volumePerWorkout =>
      totalWorkouts > 0 ? totalVolume / totalWorkouts : 0.0;

  /// Check if streak is active (last workout within 48 hours)
  bool get isStreakActive {
    if (lastWorkoutDate == null) return false;
    final now = DateTime.now();
    final diff = now.difference(lastWorkoutDate!);
    return diff.inHours <= 48;
  }
}
```

**Field Descriptions**:
- `totalWorkouts`: Count of completed workouts in time range (Status.completed only)
- `totalVolume`: Sum of (weight × reps) from strength/bodyweight sets only
- `totalDuration`: Sum of all exercise durations across all categories
- `caloriesBurned`: Tracked calories (cardio) + estimated calories (strength)
- `currentStreak`: Number of consecutive days with at least 1 workout
- `longestStreak`: Historical maximum streak (all-time)
- `personalRecordsCount`: Number of PRs achieved in time range
- `workoutFrequency`: Average workouts per week (calculated from total workouts / weeks in range)
- `mostTrainedMuscleGroup`: Muscle group with highest set count
- `totalExercises`: Count of unique exercises performed
- `lastWorkoutDate`: Timestamp of most recent completed workout
- `timeRange`: Selected time range for metrics

**Validation Rules**:
- All numeric fields >= 0
- totalVolume only from applicable exercise types
- caloriesBurned >= 0
- currentStreak <= longestStreak (invariant)

---

### MetricTimeRange
**Purpose**: Time range selector for metrics (flexible, extensible)
**Location**: `lib/features/main/models/metric_time_range.dart` (NEW)
**Design**: Easily extensible for future time ranges (Today, Last 30 Days, Year, Custom, etc.)

```dart
enum MetricTimeRange {
  week,   // This Week (Monday to Sunday, ISO week)
  month;  // This Month (1st to last day of month)
  // Future extensibility:
  // today,       // Today only
  // last7Days,   // Rolling 7 days (not calendar week)
  // last30Days,  // Rolling 30 days
  // year,        // This Year (Jan 1 to Dec 31)
  // allTime,     // All historical data
  // custom,      // User-selected date range

  String get displayName {
    switch (this) {
      case MetricTimeRange.week:
        return 'This Week';
      case MetricTimeRange.month:
        return 'This Month';
    }
  }

  /// Get DateTimeRange for this time range
  DateTimeRange getDateRange([DateTime? now]) {
    final current = now ?? DateTime.now();

    switch (this) {
      case MetricTimeRange.week:
        // ISO week: Monday = 1, Sunday = 7
        final weekday = current.weekday;
        final mondayOffset = weekday - 1;
        final monday = current.subtract(Duration(days: mondayOffset));
        final sunday = monday.add(Duration(days: 6));
        return DateTimeRange(
          start: DateTime(monday.year, monday.month, monday.day),
          end: DateTime(sunday.year, sunday.month, sunday.day, 23, 59, 59),
        );

      case MetricTimeRange.month:
        final firstDay = DateTime(current.year, current.month, 1);
        final lastDay = DateTime(current.year, current.month + 1, 0, 23, 59, 59);
        return DateTimeRange(start: firstDay, end: lastDay);
    }
  }

  /// Get number of days in this time range
  int getDayCount([DateTime? now]) {
    final range = getDateRange(now);
    return range.end.difference(range.start).inDays + 1;
  }
}
```

---

### MetricDisplayConfig
**Purpose**: Visual configuration for each metric tile
**Location**: `lib/features/main/models/metric_display_config.dart` (NEW)

```dart
import 'package:flutter/material.dart';

@immutable
class MetricDisplayConfig {
  final IconData icon;
  final Color color;
  final String label;
  final String Function(dynamic value) formatter;
  final String? unit; // Optional unit suffix (e.g., "kg", "kcal")

  const MetricDisplayConfig({
    required this.icon,
    required this.color,
    required this.label,
    required this.formatter,
    this.unit,
  });
}

/// Predefined configs for core metrics
class MetricConfigs {
  static const workouts = MetricDisplayConfig(
    icon: Icons.fitness_center,
    color: Color(0xFF2196F3), // Blue
    label: 'Workouts',
    formatter: _formatCount,
  );

  static const volume = MetricDisplayConfig(
    icon: Icons.flash_on,
    color: Color(0xFF9C27B0), // Purple
    label: 'Total Volume',
    formatter: _formatVolume,
  );

  static const duration = MetricDisplayConfig(
    icon: Icons.timer,
    color: Color(0xFFFF9800), // Orange
    label: 'Active Time',
    formatter: _formatDuration,
  );

  static const calories = MetricDisplayConfig(
    icon: Icons.local_fire_department,
    color: Color(0xFFF44336), // Red
    label: 'Calories Burned',
    formatter: _formatCalories,
    unit: 'kcal',
  );

  static const streak = MetricDisplayConfig(
    icon: Icons.trending_up,
    color: Color(0xFF4CAF50), // Green
    label: 'Current Streak',
    formatter: _formatDays,
    unit: 'days',
  );

  static const personalRecords = MetricDisplayConfig(
    icon: Icons.emoji_events,
    color: Color(0xFFFFEB3B), // Yellow
    label: 'Personal Records',
    formatter: _formatCount,
  );

  // Formatters
  static String _formatCount(dynamic value) => value.toString();

  static String _formatVolume(dynamic value) {
    final volume = value as double;
    if (volume >= 1000) {
      return '${(volume / 1000).toStringAsFixed(1)}k';
    }
    return volume.toStringAsFixed(0);
  }

  static String _formatDuration(dynamic value) {
    final duration = value as Duration;
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  static String _formatCalories(dynamic value) {
    final cals = value as int;
    if (cals >= 1000) {
      return '${(cals / 1000).toStringAsFixed(1)}k';
    }
    return cals.toString();
  }

  static String _formatDays(dynamic value) => value.toString();
}
```

---

## 2. Provider State Models

### WorkoutMetricsState
**Purpose**: Riverpod async state wrapper
**Location**: Part of `lib/features/main/providers/workout_metrics_provider.dart` (NEW)

```dart
// Using AsyncValue<T> from Riverpod
// States: loading, data, error

// Example usage:
AsyncValue<WorkoutMetricsData> state = ref.watch(workoutMetricsProvider);

state.when(
  loading: () => LoadingWidget(),
  error: (error, stackTrace) => ErrorWidget(error),
  data: (metrics) => MetricsDisplay(metrics),
);
```

**State Transitions**:
1. Initial: `AsyncValue.loading()`
2. Success: `AsyncValue.data(WorkoutMetricsData(...))`
3. Error: `AsyncValue.error(exception, stackTrace)`
4. Refresh: Back to loading, then data/error

---

## 3. Data Flow Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                       Main Page UI                          │
└─────────────────────────────────────────────────────────────┘
                           │
                           │ ref.watch(workoutMetricsProvider)
                           ▼
┌─────────────────────────────────────────────────────────────┐
│              WorkoutMetricsProvider                         │
│              (AsyncNotifierProvider)                        │
└─────────────────────────────────────────────────────────────┘
                           │
                           │ Parallel Fetching (Future.wait)
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                  StatisticsService                          │
│    - getWorkoutStatistics(dateRange)                        │
│    - getWorkoutStreak()                                     │
│    - getPersonalRecords(limit)                              │
│    - getMuscleGroupStats(dateRange)                         │
└─────────────────────────────────────────────────────────────┘
                           │
                           │ Database Queries (Drift)
                           ▼
┌─────────────────────────────────────────────────────────────┐
│                    SQLite Database                          │
│    - WorkoutsTable                                          │
│    - ExerciseEntriesTable                                   │
│    - WorkoutSetsTable                                       │
│    - ExercisesTable                                         │
└─────────────────────────────────────────────────────────────┘
```

**Data Transformation Pipeline**:
1. **UI Layer**: User selects time range (This Week / This Month)
2. **Provider Layer**: Provider fetches data from StatisticsService
3. **Service Layer**: StatisticsService queries database (with cache)
4. **Database Layer**: Drift executes SQL queries
5. **Aggregation**: StatisticsService aggregates results
6. **Mapping**: Provider maps to WorkoutMetricsData
7. **Rendering**: UI displays metrics in grid

---

## 4. Aggregation Logic for Mixed Workouts

### ⚠️ FLEXIBLE CATEGORY HANDLING
**Design Philosophy**: Category-aware aggregation that adapts to workout composition

**Supported Scenarios**:
1. **Pure Strength Workout**: Volume, reps, sets calculated
2. **Pure Cardio Workout**: Duration, distance, calories tracked
3. **Mixed Workout (Strength + Cardio)**: Both metrics calculated independently
4. **Pure Bodyweight Workout**: Treated like strength (volume from reps × bodyweight)
5. **HIIT Workout**: Rounds, work/rest intervals tracked
6. **Multi-category Session**: Each category's metrics preserved

**Flexibility**: Metrics display logic can be easily customized:
- Show/hide specific metrics based on workout composition
- Add new metric types for new exercise categories
- Support custom user-defined metrics in future

### Category-Aware Calculations

**Total Volume** (Strength + Bodyweight only):
```dart
double calculateTotalVolume(List<WorkoutSet> sets) {
  return sets
      .where((set) =>
          set.type == SetType.strength ||
          set.type == SetType.bodyweight)
      .where((set) => set.completed)
      .fold(0.0, (sum, set) {
        final weight = set.weight ?? 0.0;
        final reps = set.reps ?? 0;
        return sum + (weight * reps);
      });
}
```

**Total Duration** (All exercise types):
```dart
Duration calculateTotalDuration(List<Workout> workouts) {
  return workouts
      .where((w) => w.status == WorkoutStatus.completed)
      .fold(Duration.zero, (sum, workout) {
        return sum + (workout.duration ?? Duration.zero);
      });
}
```

**Calories Burned** (Tracked + Estimated):
```dart
int calculateCaloriesBurned(List<WorkoutSet> sets) {
  int totalCalories = 0;

  for (final set in sets.where((s) => s.completed)) {
    // Use tracked calories for cardio
    if (set.type == SetType.cardio && set.calories != null) {
      totalCalories += set.calories!;
    }
    // Estimate for strength (3.5 cal/min)
    else if (set.type == SetType.strength || set.type == SetType.bodyweight) {
      final durationMin = (set.duration?.inMinutes ?? 0);
      totalCalories += (durationMin * 3.5).round();
    }
    // Time-based exercises (8 cal/min average)
    else if (set.type == SetType.timeBased) {
      final durationMin = (set.duration?.inMinutes ?? 0);
      totalCalories += (durationMin * 8).round();
    }
  }

  return totalCalories;
}
```

**Personal Records** (Cross-category):
```dart
int calculatePRCount(List<PersonalRecord> allPRs, DateTimeRange range) {
  return allPRs
      .where((pr) =>
          pr.date.isAfter(range.start) &&
          pr.date.isBefore(range.end))
      .length;
}
```

---

## 5. Database Queries (Existing, Optimized, On-The-Fly)

**⚠️ NO NEW TABLES OR MIGRATIONS**
All metrics calculated from existing tables using efficient JOINs:

**Performance Characteristics**:
- **Small Dataset**: Typical user has 10-30 workouts per month (lightweight queries)
- **Indexed Joins**: All foreign keys indexed (userId, workoutId, exerciseEntryId)
- **Cached Results**: StatisticsService caches for 15 minutes (reduces DB hits)
- **No Pre-aggregation**: Data always fresh, never stale
- **Flexible Time Ranges**: Any date range supported (no schema limitations)

**Query Pattern** (3-step JOIN):
1. **Filter Workouts**: Get workouts for userId + date range
2. **JOIN Exercise Entries**: Get exercises performed in those workouts
3. **JOIN Workout Sets**: Get individual sets with reps, weight, duration
4. **Aggregate in Dart**: Calculate metrics in-memory (fast for small datasets)

### Query 1: Workout Statistics
```sql
-- Executed by StatisticsService.getWorkoutStatistics()
SELECT
  COUNT(*) as totalWorkouts,
  SUM(duration) as totalDuration,
  SUM(totalVolume) as totalVolume,
  SUM(totalExercises) as totalExercises,
  SUM(totalSets) as totalSets
FROM workouts
WHERE userId = ? AND status = 'completed'
  AND startTime >= ? AND startTime <= ?;
```

### Query 2: Workout Streak
```sql
-- Executed by StatisticsService.getWorkoutStreak()
SELECT DATE(startTime) as workoutDate
FROM workouts
WHERE userId = ? AND status = 'completed'
ORDER BY startTime DESC;

-- Post-processing in Dart to calculate consecutive days
```

### Query 3: Personal Records
```sql
-- Executed by StatisticsService.getPersonalRecords()
-- Multiple queries per record type:

-- Heaviest Weight:
SELECT e.name, ws.weight, w.startTime
FROM workout_sets ws
JOIN exercise_entries ee ON ws.exerciseEntryId = ee.id
JOIN exercises e ON ee.exerciseId = e.id
JOIN workouts w ON ee.workoutId = w.id
WHERE w.userId = ? AND ws.completed = 1
  AND (ws.type = 'strength' OR ws.type = 'bodyweight')
ORDER BY ws.weight DESC LIMIT 1;

-- Most Reps:
SELECT e.name, ws.reps, w.startTime
FROM workout_sets ws
JOIN exercise_entries ee ON ws.exerciseEntryId = ee.id
JOIN exercises e ON ee.exerciseId = e.id
JOIN workouts w ON ee.workoutId = w.id
WHERE w.userId = ? AND ws.completed = 1
ORDER BY ws.reps DESC LIMIT 1;

-- (Similar for best volume, longest duration)
```

### Query 4: Muscle Group Stats
```sql
-- Executed by StatisticsService.getMuscleGroupStats()
SELECT e.muscleGroups, COUNT(*) as setCount
FROM workout_sets ws
JOIN exercise_entries ee ON ws.exerciseEntryId = ee.id
JOIN exercises e ON ee.exerciseId = e.id
JOIN workouts w ON ee.workoutId = w.id
WHERE w.userId = ? AND ws.completed = 1
  AND w.startTime >= ? AND w.startTime <= ?
GROUP BY e.id;

-- Post-processing in Dart to parse JSON muscleGroups and aggregate
```

---

## 6. Caching Strategy

**Leverage Existing StatisticsService Cache**:
- `getWorkoutStatistics()`: 15-minute TTL
- `getPersonalRecords()`: 60-minute TTL
- `getWorkoutStreak()`: No cache (cheap query)
- `getMuscleGroupStats()`: 15-minute TTL

**Cache Invalidation Triggers**:
- User completes a new workout
- User deletes a workout
- User modifies exercise entry
- Time range selection changes (force refresh)

**Implementation**:
```dart
// Cache key includes userId + timeRange
final cacheKey = '${userId}_${timeRange.name}';

// Provider auto-refreshes on dependency change
@riverpod
class WorkoutMetrics extends _$WorkoutMetrics {
  @override
  Future<WorkoutMetricsData> build() async {
    // Watch dependencies for auto-refresh
    final timeRange = ref.watch(metricsTimeRangeProvider);

    // Fetch will use StatisticsService cache
    return _fetchMetrics(timeRange);
  }
}
```

---

## 7. Entity Relationships

```
WorkoutMetricsData
  ├─ Derived from: WorkoutStatistics (StatisticsService)
  ├─ Derived from: WorkoutStreak (StatisticsService)
  ├─ Derived from: List<PersonalRecord> (StatisticsService)
  ├─ Derived from: MuscleGroupStats (StatisticsService)
  └─ Controlled by: MetricTimeRange (UI selection)

MetricTimeRange (enum)
  └─ Used by: WorkoutMetricsProvider

MetricDisplayConfig (static)
  └─ Used by: WorkoutMetricTile (UI rendering)
```

---

## 8. Validation & Constraints

**Business Rules**:
1. `totalWorkouts >= 0` (always)
2. `currentStreak <= longestStreak` (invariant)
3. `totalVolume >= 0` (physical constraint)
4. `totalDuration.inSeconds >= 0` (time constraint)
5. `caloriesBurned >= 0` (physical constraint)
6. `workoutFrequency >= 0.0` (calculated value)
7. If `totalWorkouts == 0`, all metrics should be 0 except `longestStreak` (historical)

**Edge Cases**:
- **No workouts in range**: Show empty state UI
- **Mixed workout with only cardio**: `totalVolume = 0`, duration and calories populate
- **Mixed workout with only strength**: Calories estimated, duration from rest periods
- **Incomplete workouts**: Excluded from all calculations (status != completed)
- **Deleted workouts**: Excluded (soft delete via isActive flag or hard delete)

---

## 9. Type Safety & Immutability

**Using Freezed for Immutability**:
- All data classes are immutable (`@freezed`)
- Copy-with methods generated automatically
- Equality and hashCode generated
- toString() generated for debugging

**Null Safety**:
- Non-nullable by default
- `lastWorkoutDate` is nullable (new user case)
- `mostTrainedMuscleGroup` defaults to empty string if no data

**Type Conversions**:
- Database returns `int` seconds → Dart `Duration`
- Database returns `real` → Dart `double`
- Database returns `text` (enum) → Dart `enum`
- JSON `muscleGroups` → Dart `List<String>`

---

## 10. Future Extensibility: Multi-Range Comparison & Graphs

### Graph Support (Future Feature)
**Current Implementation**: Single time range display (Week OR Month)
**Future Extension**: Compare multiple time ranges on same graph

**Design Enables This**:
```dart
// Provider can be called multiple times with different ranges
final weekMetrics = await ref.read(
  workoutMetricsProvider(timeRange: MetricTimeRange.week).future
);
final monthMetrics = await ref.read(
  workoutMetricsProvider(timeRange: MetricTimeRange.month).future
);

// Plot both on same chart
LineChart(
  data: [
    LineChartData(label: 'This Week', points: weekMetrics.toChartPoints()),
    LineChartData(label: 'This Month', points: monthMetrics.toChartPoints()),
  ],
);
```

**Already Available**:
- `StatisticsService.getWorkoutTrends()` returns time-series data (daily/weekly/monthly/yearly)
- `WorkoutTrend` class has `period`, `workoutCount`, `totalVolume`, `totalDuration`
- Perfect for line charts, bar charts, progress graphs

**Flexible Time Ranges**:
- Any date range can be queried: `getWorkoutStatistics(startDate, endDate)`
- No limitation on range size
- Can compare Week vs Month, Month vs Last Month, etc.

### Widget Flexibility for Different Display Modes

**Current**: 2×3 Grid (6 metrics)
**Easy to Extend**:
```dart
// Show different metrics based on workout type detected
if (hasOnlyCardio) {
  return CardioMetricsGrid(metrics); // Duration, Distance, Calories, Pace
} else if (hasOnlyStrength) {
  return StrengthMetricsGrid(metrics); // Volume, Sets, Reps, PRs
} else {
  return MixedMetricsGrid(metrics); // All metrics
}

// Or show/hide individual tiles
WorkoutMetricsGrid(
  metrics: metrics,
  visibleMetrics: [
    if (metrics.totalVolume > 0) MetricType.volume,
    if (metrics.caloriesBurned > 0) MetricType.calories,
    // ... conditional display based on data
  ],
);
```

**Provider Supports This**:
- Returns all metrics regardless of workout composition
- UI decides what to display
- No database changes needed for display variations

---

## Summary Table

| Entity | Purpose | Location | Dependencies | Persistence |
|--------|---------|----------|--------------|-------------|
| WorkoutMetricsData | In-memory metrics container | NEW: lib/features/main/models/ | StatisticsService results | NONE (transient) |
| MetricTimeRange | Time range selector | NEW: lib/features/main/models/ | None | NONE (enum) |
| MetricDisplayConfig | Visual config for tiles | NEW: lib/features/main/models/ | Flutter Material | NONE (static config) |
| WorkoutMetricsProvider | Async data provider | NEW: lib/features/main/providers/ | Riverpod, StatisticsService | NONE (provider state) |
| WorkoutStatistics | Existing stats model | EXISTING: lib/services/ | Database tables | NONE (calculated) |
| WorkoutStreak | Existing streak model | EXISTING: lib/services/ | Database tables | NONE (calculated) |
| PersonalRecord | Existing PR model | EXISTING: lib/services/ | Database tables | NONE (calculated) |

**Key Insight**: ALL metrics are calculated on-the-fly. NO data is persisted beyond the source workout tables.

---

**Next Phase**: Contract Definitions & Test Generation

---

**Document Version**: 1.0
**Created**: 2025-10-20
**Status**: Design Complete
