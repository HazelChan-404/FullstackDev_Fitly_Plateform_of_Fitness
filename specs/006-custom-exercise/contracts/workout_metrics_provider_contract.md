# WorkoutMetricsProvider Contract

## Overview
Provider contract for fetching and managing workout history metrics state.

---

## Provider Definition

### Type
**AsyncNotifierProvider** (Riverpod code-gen style)

### Signature
```dart
@riverpod
class WorkoutMetrics extends _$WorkoutMetrics {
  @override
  Future<WorkoutMetricsData> build();

  Future<void> refresh();
}
```

---

## Contract Specification

### 1. `build()` Method

**Purpose**: Initialize and fetch workout metrics data

**Signature**:
```dart
@override
Future<WorkoutMetricsData> build() async
```

**Preconditions**:
- User is authenticated (userId available)
- Database is initialized
- StatisticsService provider is available

**Postconditions**:
- Returns `WorkoutMetricsData` with all fields populated
- Caches result according to StatisticsService TTL
- Handles empty data gracefully (returns zeros, not null)

**Behavior**:
1. Watch `metricsTimeRangeProvider` for selected time range
2. Calculate date range from selected time range
3. Fetch data from StatisticsService in parallel:
   - `getWorkoutStatistics(startDate, endDate)`
   - `getWorkoutStreak()`
   - `getPersonalRecords(limit: 10)`
   - `getMuscleGroupStats(startDate, endDate)`
4. Aggregate results into `WorkoutMetricsData`
5. Return data

**Error Handling**:
- If database error: Throw `DatabaseException`
- If statistics service error: Throw `StatisticsException`
- If null data: Return default `WorkoutMetricsData` with zeros
- Provider automatically wraps exceptions in `AsyncValue.error()`

**Performance**:
- Must complete within 100ms (leveraging StatisticsService cache)
- Use `Future.wait()` for parallel fetching
- No blocking operations on UI thread

**Example**:
```dart
@override
Future<WorkoutMetricsData> build() async {
  final statsService = ref.watch(statisticsServiceProvider);
  final timeRange = ref.watch(metricsTimeRangeProvider);
  final userId = ref.watch(currentUserIdProvider);

  final dateRange = timeRange.getDateRange();

  final results = await Future.wait([
    statsService.getWorkoutStatistics(
      userId: userId,
      startDate: dateRange.start,
      endDate: dateRange.end,
    ),
    statsService.getWorkoutStreak(userId: userId),
    statsService.getPersonalRecords(userId: userId, limit: 10),
    statsService.getMuscleGroupStats(
      userId: userId,
      startDate: dateRange.start,
      endDate: dateRange.end,
    ),
  ]);

  final workoutStats = results[0] as WorkoutStatistics;
  final streak = results[1] as WorkoutStreak;
  final prs = results[2] as List<PersonalRecord>;
  final muscleStats = results[3] as List<MuscleGroupStats>;

  // Filter PRs to time range
  final prCount = prs.where((pr) =>
      pr.date.isAfter(dateRange.start) &&
      pr.date.isBefore(dateRange.end)).length;

  // Find most trained muscle group
  final mostTrained = muscleStats.isNotEmpty
      ? muscleStats.reduce((a, b) => a.setCount > b.setCount ? a : b).muscleGroup
      : '';

  return WorkoutMetricsData(
    totalWorkouts: workoutStats.totalWorkouts,
    totalVolume: workoutStats.totalVolume,
    totalDuration: Duration(seconds: workoutStats.totalDuration),
    caloriesBurned: _calculateCaloriesBurned(workoutStats),
    currentStreak: streak.currentStreak,
    longestStreak: streak.longestStreak,
    personalRecordsCount: prCount,
    workoutFrequency: workoutStats.workoutFrequency,
    mostTrainedMuscleGroup: mostTrained,
    totalExercises: workoutStats.totalExercises,
    lastWorkoutDate: streak.lastWorkoutDate,
    timeRange: timeRange,
  );
}
```

---

### 2. `refresh()` Method

**Purpose**: Force refresh metrics data (invalidate cache)

**Signature**:
```dart
Future<void> refresh() async
```

**Preconditions**:
- Provider is initialized (build() has been called)

**Postconditions**:
- Provider state transitions to loading
- Fresh data fetched from database (cache bypassed)
- Provider state transitions to data or error

**Behavior**:
1. Invalidate self (`ref.invalidateSelf()`)
2. Automatically triggers `build()` again
3. StatisticsService cache is bypassed if needed

**Error Handling**:
- Errors handled same as `build()` method
- UI shows loading state during refresh

**Example**:
```dart
Future<void> refresh() async {
  ref.invalidateSelf();
}
```

---

## State Management

### State Type
```dart
AsyncValue<WorkoutMetricsData>
```

### State Transitions

**Initial State**:
```dart
AsyncValue.loading()
```

**Success State**:
```dart
AsyncValue.data(WorkoutMetricsData(...))
```

**Error State**:
```dart
AsyncValue.error(exception, stackTrace)
```

**State Diagram**:
```
[Initial] → Loading
           ↓
         ┌─────┐
         │     ↓
Loading → Data → Refresh → Loading
    ↓      ↑
    ↓      ↑
  Error ───┘
```

---

## Dependencies

### Required Providers

1. **statisticsServiceProvider**
   - Type: `Provider<StatisticsService>`
   - Purpose: Fetch workout statistics from database
   - Location: `lib/services/statistics_service.dart`

2. **metricsTimeRangeProvider**
   - Type: `StateProvider<MetricTimeRange>`
   - Purpose: Track selected time range (This Week / This Month)
   - Location: `lib/features/main/providers/metrics_time_range_provider.dart`

3. **currentUserIdProvider**
   - Type: `Provider<String>`
   - Purpose: Get authenticated user ID
   - Location: `lib/providers/auth_provider.dart` (or similar)

### Provider Registration

```dart
// lib/features/main/providers/workout_metrics_provider.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:workout_tracker/services/statistics_service.dart';
import 'package:workout_tracker/features/main/models/workout_metrics_data.dart';
import 'package:workout_tracker/features/main/providers/metrics_time_range_provider.dart';

part 'workout_metrics_provider.g.dart';

@riverpod
class WorkoutMetrics extends _$WorkoutMetrics {
  @override
  Future<WorkoutMetricsData> build() async {
    // Implementation as shown above
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}
```

---

## Consumer Usage

### UI Widget Example

```dart
class WorkoutMetricsCard extends ConsumerWidget {
  const WorkoutMetricsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(workoutMetricsProvider);

    return metricsAsync.when(
      loading: () => const _LoadingState(),
      error: (error, stack) => _ErrorState(
        error: error,
        onRetry: () => ref.refresh(workoutMetricsProvider),
      ),
      data: (metrics) => _MetricsDisplay(metrics: metrics),
    );
  }
}
```

### Refresh Example

```dart
// Pull-to-refresh
RefreshIndicator(
  onRefresh: () async {
    await ref.read(workoutMetricsProvider.notifier).refresh();
  },
  child: WorkoutMetricsCard(),
)

// Manual refresh button
IconButton(
  icon: Icon(Icons.refresh),
  onPressed: () {
    ref.read(workoutMetricsProvider.notifier).refresh();
  },
)
```

### Time Range Selection Example

```dart
SegmentedButton<MetricTimeRange>(
  segments: MetricTimeRange.values.map((range) =>
    ButtonSegment(
      value: range,
      label: Text(range.displayName),
    ),
  ).toList(),
  selected: {ref.watch(metricsTimeRangeProvider)},
  onSelectionChanged: (Set<MetricTimeRange> selected) {
    // Updating time range will automatically trigger provider rebuild
    ref.read(metricsTimeRangeProvider.notifier).state = selected.first;
  },
)
```

---

## Test Contract

### Unit Tests Required

1. **Test: build() returns valid data**
   - Given: User with workout history
   - When: Provider builds
   - Then: Returns WorkoutMetricsData with correct values

2. **Test: build() returns zeros for new user**
   - Given: User with no workout history
   - When: Provider builds
   - Then: Returns WorkoutMetricsData with all zeros

3. **Test: build() aggregates mixed workouts correctly**
   - Given: User with Weight + Cardio workout
   - When: Provider builds
   - Then: Volume counts only strength, duration counts all

4. **Test: build() filters by time range**
   - Given: Workouts in different time periods
   - When: Time range is This Week
   - Then: Only includes workouts from current week

5. **Test: refresh() invalidates cache**
   - Given: Provider with cached data
   - When: refresh() called
   - Then: Fetches fresh data from database

6. **Test: Provider handles database errors**
   - Given: Database throws exception
   - When: Provider builds
   - Then: State is AsyncValue.error()

7. **Test: Provider completes within 100ms**
   - Given: StatisticsService cache is warm
   - When: Provider builds
   - Then: Completes in <100ms

### Integration Tests Required

1. **Test: Time range change triggers rebuild**
   - Given: Provider watching metricsTimeRangeProvider
   - When: Time range changes from Week to Month
   - Then: Provider rebuilds with new date range

2. **Test: New workout invalidates metrics**
   - Given: Provider with cached metrics
   - When: User completes new workout
   - Then: Metrics refresh automatically (if listening to workout changes)

---

## Performance Requirements

- **Initial Load**: <100ms (with warm cache)
- **Refresh**: <200ms (cold cache, database query)
- **Memory**: <1MB additional allocation
- **Cache Hit Rate**: >80% during normal usage

---

## Error Codes

| Error Type | When Thrown | User Message |
|------------|-------------|--------------|
| DatabaseException | Database query fails | "Unable to load metrics. Please try again." |
| StatisticsException | Statistics calculation fails | "Error calculating metrics." |
| NetworkException | (Future) If syncing from cloud | "No internet connection." |

---

## Versioning

**Version**: 1.0.0
**Status**: Contract Defined (Implementation Pending)
**Last Updated**: 2025-10-20

---

## Contract Validation

- [x] All methods have clear signatures
- [x] All preconditions documented
- [x] All postconditions documented
- [x] Error handling specified
- [x] Performance requirements defined
- [x] Test contracts written
- [x] Consumer usage examples provided

---

**Next Step**: Write failing tests for this contract
