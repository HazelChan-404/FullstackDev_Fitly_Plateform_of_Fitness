import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:workout_tracker/features/main/models/workout_metrics_data.dart';
import 'package:workout_tracker/features/main/models/metric_time_range.dart';
import 'package:workout_tracker/features/main/providers/workout_metrics_provider.dart';
import 'package:workout_tracker/features/main/providers/metrics_time_range_provider.dart';
import 'package:workout_tracker/features/main/widgets/workout_metrics_card.dart';
import 'package:workout_tracker/features/main/widgets/workout_metrics_grid.dart';

void main() {
  group('WorkoutMetricsCard', () {
    testWidgets('shows loading state with CircularProgressIndicator', (tester) async {
      // Arrange
      final container = ProviderContainer(
        overrides: [
          workoutMetricsProvider.overrideWith((ref) async {
            await Future.delayed(const Duration(milliseconds: 100));
            return _createTestMetrics();
          }),
        ],
      );

      // Act
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  height: 1000, // Provide enough height for the card
                  child: WorkoutMetricsCard(),
                ),
              ),
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Workout History'), findsOneWidget);
      expect(find.byType(SegmentedButton<MetricTimeRange>), findsOneWidget);

      // Complete the future to avoid timer issues
      await tester.pumpAndSettle();
      container.dispose();
    });

    testWidgets('shows grid when provider has data', (tester) async {
      // Arrange
      final testMetrics = _createTestMetrics();
      final container = ProviderContainer(
        overrides: [
          workoutMetricsProvider.overrideWith((ref) async => testMetrics),
        ],
      );

      // Act
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  height: 1000, // Provide enough height for the card
                  child: WorkoutMetricsCard(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(WorkoutMetricsGrid), findsOneWidget);
      expect(find.text('Workout History'), findsOneWidget);
      expect(find.byType(SegmentedButton<MetricTimeRange>), findsOneWidget);

      container.dispose();
    });

    testWidgets('shows empty state for new user (metrics.hasData == false)', (tester) async {
      // Arrange
      final emptyMetrics = _createTestMetrics(totalWorkouts: 0);
      final container = ProviderContainer(
        overrides: [
          workoutMetricsProvider.overrideWith((ref) async => emptyMetrics),
        ],
      );

      // Act
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  height: 1000, // Provide enough height for the card
                  child: WorkoutMetricsCard(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.fitness_center), findsOneWidget);
      expect(find.text('No workouts this week'), findsOneWidget);
      expect(find.text('Start your first workout to see your metrics here'), findsOneWidget);
      expect(find.text('Start Workout'), findsOneWidget);
      expect(find.byType(WorkoutMetricsGrid), findsNothing);

      container.dispose();
    });

    testWidgets('shows error state with retry button on provider error', (tester) async {
      // Arrange
      final container = ProviderContainer(
        overrides: [
          workoutMetricsProvider.overrideWith((ref) async {
            throw Exception('Test error');
          }),
        ],
      );

      // Act
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  height: 1000, // Provide enough height for the card
                  child: WorkoutMetricsCard(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Unable to load metrics'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byType(WorkoutMetricsGrid), findsNothing);

      container.dispose();
    });

    testWidgets('time range selector updates metricsTimeRangeProvider', (tester) async {
      // Arrange
      final testMetrics = _createTestMetrics();
      final container = ProviderContainer(
        overrides: [
          workoutMetricsProvider.overrideWith((ref) async => testMetrics),
        ],
      );

      // Act
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  height: 1000, // Provide enough height for the card
                  child: WorkoutMetricsCard(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find and tap the Month button
      final monthButton = find.text('This Month');
      expect(monthButton, findsOneWidget);
      await tester.tap(monthButton);
      await tester.pump();

      // Assert
      // Verify that the time range provider was updated
      expect(container.read(metricsTimeRangeProvider), equals(MetricTimeRange.month));

      container.dispose();
    });

    testWidgets('empty state message changes based on time range', (tester) async {
      // Arrange
      final emptyMetrics = _createTestMetrics(totalWorkouts: 0);
      final container = ProviderContainer(
        overrides: [
          workoutMetricsProvider.overrideWith((ref) async => emptyMetrics),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  height: 1000, // Provide enough height for the card
                  child: WorkoutMetricsCard(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initial state - week
      expect(find.text('No workouts this week'), findsOneWidget);

      // Act - switch to month
      await tester.tap(find.text('This Month'));
      await tester.pump();

      // Assert
      expect(find.text('No workouts this month'), findsOneWidget);

      container.dispose();
    });

    testWidgets('card has correct layout and styling', (tester) async {
      // Arrange
      final testMetrics = _createTestMetrics();
      final container = ProviderContainer(
        overrides: [
          workoutMetricsProvider.overrideWith((ref) async => testMetrics),
        ],
      );

      // Act
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  height: 1000, // Provide enough height for the card
                  child: WorkoutMetricsCard(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert
      final card = tester.widget<Card>(find.byType(Card).first);
      expect(card.margin, equals(const EdgeInsets.all(16.0)));
      expect(card.elevation, equals(0.0));
      expect(card.shape, isA<RoundedRectangleBorder>());
      
      final roundedRectBorder = card.shape as RoundedRectangleBorder;
      expect(roundedRectBorder.borderRadius, equals(const BorderRadius.all(Radius.circular(12.0))));

      container.dispose();
    });
  });
}

// Helper function to create test WorkoutMetricsData
WorkoutMetricsData _createTestMetrics({
  int totalWorkouts = 10,
  double totalVolume = 1000.0,
  Duration totalDuration = const Duration(hours: 2, minutes: 30),
  int caloriesBurned = 500,
  int currentStreak = 5,
  int longestStreak = 10,
  int personalRecordsCount = 3,
  double workoutFrequency = 2.5,
  String mostTrainedMuscleGroup = 'chest',
  int totalExercises = 15,
  DateTime? lastWorkoutDate,
}) {
  return WorkoutMetricsData(
    totalWorkouts: totalWorkouts,
    totalVolume: totalVolume,
    totalDuration: totalDuration,
    caloriesBurned: caloriesBurned,
    currentStreak: currentStreak,
    longestStreak: longestStreak,
    personalRecordsCount: personalRecordsCount,
    workoutFrequency: workoutFrequency,
    mostTrainedMuscleGroup: mostTrainedMuscleGroup,
    totalExercises: totalExercises,
    lastWorkoutDate: lastWorkoutDate ?? DateTime.now().subtract(const Duration(days: 1)),
    timeRange: MetricTimeRange.week,
  );
}
