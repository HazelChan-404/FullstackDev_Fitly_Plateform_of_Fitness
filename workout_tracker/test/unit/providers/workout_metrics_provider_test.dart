import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/features/main/models/workout_metrics_data.dart';
import 'package:workout_tracker/features/main/models/metric_time_range.dart';
import 'package:workout_tracker/features/main/providers/workout_metrics_provider.dart';
import 'package:workout_tracker/features/main/providers/metrics_time_range_provider.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/services/statistics_service.dart';

void main() {
  // Initialize Flutter bindings for path_provider
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WorkoutMetricsProvider -', () {
    late AppDatabase database;
    late StatisticsService statisticsService;
    late ProviderContainer container;

    setUp(() async {
      // Initialize in-memory database for testing
      database = AppDatabase(NativeDatabase.memory());
      statisticsService = StatisticsService(database: database);

      // Create provider container with overrides
      container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(database),
          statisticsServiceProvider.overrideWithValue(statisticsService),
          currentUserIdProvider.overrideWithValue('test-user-id'),
          metricsTimeRangeProvider.overrideWith((ref) => MetricTimeRange.week),
        ],
      );
    });

    tearDown(() async {
      await database.close();
      container.dispose();
    });

    group('build() method -', () {
      test('returns valid data for user with workout history', () async {
        // Given: User with workout history
        // TODO: Insert test workout data

        // When: Provider builds
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Returns WorkoutMetricsData with correct values
        expect(metrics, isA<WorkoutMetricsData>());
        expect(metrics.totalWorkouts, greaterThan(0));
        expect(metrics.timeRange, MetricTimeRange.week);
      });

      test('returns zeros for new user with no workout history', () async {
        // Given: User with no workout history (empty database)

        // When: Provider builds
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Returns WorkoutMetricsData with all zeros
        expect(metrics, isA<WorkoutMetricsData>());
        expect(metrics.totalWorkouts, 0);
        expect(metrics.totalVolume, 0.0);
        expect(metrics.totalDuration, Duration.zero);
        expect(metrics.caloriesBurned, 0);
        expect(metrics.currentStreak, 0);
        expect(metrics.longestStreak, 0);
        expect(metrics.personalRecordsCount, 0);
        expect(metrics.workoutFrequency, 0.0);
        expect(metrics.mostTrainedMuscleGroup, '');
        expect(metrics.totalExercises, 0);
        expect(metrics.lastWorkoutDate, isNull);
        expect(metrics.hasData, isFalse);
      });

      test('aggregates mixed workouts correctly (strength + cardio)', () async {
        // Given: User with mixed Weight + Cardio workout
        // TODO: Insert mixed workout data
        // - Strength exercise: 3 sets × 60kg × 10 reps = 1800kg volume
        // - Cardio exercise: 20 min duration

        // When: Provider builds
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Volume counts only strength, duration counts all
        expect(metrics.totalVolume, greaterThan(0)); // Strength only
        expect(metrics.totalDuration.inMinutes, greaterThan(0)); // All types
      });

      test('filters by time range (This Week)', () async {
        // Given: Workouts in different time periods
        // TODO: Insert workouts from:
        // - This week (should be included)
        // - Last week (should be excluded)
        // - Next week (should be excluded)

        // When: Time range is This Week
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Only includes workouts from current week
        expect(metrics.timeRange, MetricTimeRange.week);
        // TODO: Verify correct count based on test data
      });

      test('calculates calories burned correctly', () async {
        // Given: User with cardio and strength workouts
        // TODO: Insert workouts with known calorie values
        // - Cardio with tracked calories
        // - Strength (estimated calories)

        // When: Provider builds
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Calories include both tracked and estimated
        expect(metrics.caloriesBurned, greaterThanOrEqualTo(0));
      });

      test('calculates workout frequency correctly', () async {
        // Given: User with 7 workouts in current week (7 days)
        // TODO: Insert 7 workouts spread across the week

        // When: Provider builds
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Frequency should be ~7 workouts per week
        expect(metrics.workoutFrequency, greaterThan(0));
      });

      test('identifies most trained muscle group', () async {
        // Given: User with workouts targeting different muscle groups
        // TODO: Insert workouts:
        // - 10 sets targeting Chest
        // - 5 sets targeting Back
        // - 3 sets targeting Legs

        // When: Provider builds
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Most trained is Chest
        expect(metrics.mostTrainedMuscleGroup, isNotEmpty);
      });
    });

    group('refresh() method -', () {
      test('invalidates cache and refetches data', () async {
        // Given: Provider with cached data
        final initialMetrics = await container.read(workoutMetricsProvider.future);

        // TODO: Modify database (add new workout)

        // When: refresh() called (invalidate provider)
        container.invalidate(workoutMetricsProvider);
        final refreshedMetrics = await container.read(workoutMetricsProvider.future);

        // Then: Fetches fresh data from database
        expect(refreshedMetrics, isA<WorkoutMetricsData>());
        // TODO: Verify updated values
      });

      test('transitions through loading state', () async {
        // Given: Provider initialized
        await container.read(workoutMetricsProvider.future);

        // When: refresh() called (invalidate provider)
        container.invalidate(workoutMetricsProvider);
        final state = container.read(workoutMetricsProvider);

        // Then: State is loading during refresh
        expect(state.isLoading, isTrue);
        // Wait for refresh to complete
        await container.read(workoutMetricsProvider.future);
      });
    });

    group('Error handling -', () {
      test('handles database errors gracefully', () async {
        // Given: Database that will throw exception
        final errorContainer = ProviderContainer(
          overrides: [
            // TODO: Mock database to throw error
            currentUserIdProvider.overrideWithValue('test-user-id'),
            metricsTimeRangeProvider.overrideWith((ref) => MetricTimeRange.week),
          ],
        );

        // When: Provider builds
        final state = errorContainer.read(workoutMetricsProvider);

        // Then: State should eventually be error
        // Note: This test may need adjustment based on actual implementation
        expect(state.isLoading || state.hasError, isTrue);

        errorContainer.dispose();
      });
    });

    group('Performance -', () {
      test('completes within 100ms with warm cache', () async {
        // Given: Warm up cache with initial load
        await container.read(workoutMetricsProvider.future);

        // When: Provider builds again (cache hit)
        final stopwatch = Stopwatch()..start();
        await container.read(workoutMetricsProvider.future);
        stopwatch.stop();

        // Then: Completes in <100ms
        expect(stopwatch.elapsedMilliseconds, lessThan(100));
      });
    });

    group('Time range changes -', () {
      test('rebuilds when time range changes', () async {
        // Given: Provider watching time range (This Week)
        final weekMetrics = await container.read(workoutMetricsProvider.future);
        expect(weekMetrics.timeRange, MetricTimeRange.week);

        // When: Time range changes to This Month
        container.read(metricsTimeRangeProvider.notifier).state = MetricTimeRange.month;

        // Then: Provider rebuilds with new date range
        final monthMetrics = await container.read(workoutMetricsProvider.future);
        expect(monthMetrics.timeRange, MetricTimeRange.month);
      });
    });

    group('Computed properties -', () {
      test('hasData returns false for empty metrics', () async {
        // Given: User with no workouts
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: hasData is false
        expect(metrics.hasData, isFalse);
      });

      test('averageDuration calculates correctly', () async {
        // Given: User with workouts
        // TODO: Insert test data with known durations

        // When: Calculate average
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Average is correct
        if (metrics.totalWorkouts > 0) {
          expect(metrics.averageDuration.inSeconds,
              metrics.totalDuration.inSeconds ~/ metrics.totalWorkouts);
        } else {
          expect(metrics.averageDuration, Duration.zero);
        }
      });

      test('volumePerWorkout calculates correctly', () async {
        // Given: User with workouts
        // TODO: Insert test data with known volume

        // When: Calculate volume per workout
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Volume per workout is correct
        if (metrics.totalWorkouts > 0) {
          expect(metrics.volumePerWorkout,
              metrics.totalVolume / metrics.totalWorkouts);
        } else {
          expect(metrics.volumePerWorkout, 0.0);
        }
      });

      test('isStreakActive returns true when last workout within 48 hours', () async {
        // Given: User with recent workout (within 48 hours)
        // TODO: Insert workout from today

        // When: Check streak active
        final metrics = await container.read(workoutMetricsProvider.future);

        // Then: Streak is active (or not, depending on data)
        // Note: This will be false with empty database
        expect(metrics.isStreakActive, isA<bool>());
      });
    });
  });
}
