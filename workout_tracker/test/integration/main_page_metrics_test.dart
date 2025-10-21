import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:workout_tracker/features/main/ui/main_page.dart';
import 'package:workout_tracker/features/main/models/workout_metrics_data.dart';
import 'package:workout_tracker/features/main/models/metric_time_range.dart';
import 'package:workout_tracker/features/main/providers/workout_metrics_provider.dart';
import 'package:workout_tracker/features/main/providers/metrics_time_range_provider.dart';
import 'package:workout_tracker/features/main/widgets/workout_metrics_card.dart';
import 'package:workout_tracker/features/main/widgets/workout_metrics_grid.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/services/statistics_service.dart';

// Mock classes
class MockStatisticsService extends Mock implements StatisticsService {}

void main() {
  group('Main Page Metrics Integration', () {
    late MockStatisticsService mockStatisticsService;

    setUp(() {
      mockStatisticsService = MockStatisticsService();
    });

    testWidgets('Main page includes WorkoutMetricsCard below Recent Activity', (tester) async {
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
            home: SingleChildScrollView(
              child: MainPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert - Check that WorkoutMetricsCard is present
      expect(find.byType(WorkoutMetricsCard), findsOneWidget);

      // Verify it appears after Recent Activity section
      final recentActivityCard = find.byWidgetPredicate(
        (widget) => widget is Container && 
                   widget.child is Column &&
                   widget.margin == const EdgeInsets.symmetric(horizontal: 16),
      );
      expect(recentActivityCard, findsWidgets);

      // Verify the card has the correct content
      expect(find.text('Workout History'), findsOneWidget);
      expect(find.text('This Week'), findsOneWidget);
      expect(find.text('This Month'), findsOneWidget);

      container.dispose();
    });

    testWidgets('Metrics load automatically when page opens', (tester) async {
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
            home: SingleChildScrollView(
              child: MainPage(),
            ),
          ),
        ),
      );

      // Assert - Initially shows loading state
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Workout History'), findsOneWidget);

      // Wait for data to load
      await tester.pumpAndSettle();

      // Verify metrics are displayed
      expect(find.text('10'), findsOneWidget); // workouts
      expect(find.text('1.0k'), findsOneWidget); // volume
      expect(find.text('2h 30m'), findsOneWidget); // duration
      expect(find.text('500 kcal'), findsOneWidget); // calories with unit
      expect(find.text('5 days'), findsOneWidget); // streak with unit
      expect(find.text('3'), findsOneWidget); // PRs

      container.dispose();
    });

    testWidgets('Metrics display within 100ms (with warm cache)', (tester) async {
      // Arrange
      final testMetrics = _createTestMetrics();
      final container = ProviderContainer(
        overrides: [
          workoutMetricsProvider.overrideWith((ref) async {
            // Simulate fast response with warm cache
            await Future.delayed(const Duration(milliseconds: 50));
            return testMetrics;
          }),
        ],
      );

      final stopwatch = Stopwatch()..start();

      // Act
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: SingleChildScrollView(
              child: MainPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      stopwatch.stop();

      // Assert
      expect(stopwatch.elapsedMilliseconds, lessThan(100));
      expect(find.byType(WorkoutMetricsCard), findsOneWidget);
      expect(find.text('10'), findsOneWidget);

      container.dispose();
    });

    testWidgets('Scrolling to metrics card works smoothly (no jank)', (tester) async {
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
            home: MainPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll to the metrics card
      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, -500),
        1000,
      );
      await tester.pumpAndSettle();

      // Assert - Metrics card should be visible
      expect(find.byType(WorkoutMetricsCard), findsOneWidget);
      expect(find.text('Workout History'), findsOneWidget);

      // Verify no overflow or rendering issues
      expect(tester.takeException(), isNull);

      container.dispose();
    });

    testWidgets('Time range change updates metrics', (tester) async {
      // Arrange
      final testMetrics = _createTestMetrics();
      final container = ProviderContainer(
        overrides: [
          workoutMetricsProvider.overrideWith((ref) async => testMetrics),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: SingleChildScrollView(
              child: MainPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify initial time range is week
      expect(container.read(metricsTimeRangeProvider), equals(MetricTimeRange.week));
      expect(find.text('This Week'), findsOneWidget);

      // Act - Scroll to make the button visible and tap on "This Month"
      final scrollView = find.byType(SingleChildScrollView).first;
      await tester.fling(
        scrollView,
        const Offset(0, -300),
        1000,
      );
      await tester.pumpAndSettle();
      
      final monthButton = find.text('This Month');
      expect(monthButton, findsOneWidget);
      await tester.tap(monthButton);
      await tester.pump();

      // Assert - Time range provider should be updated
      expect(container.read(metricsTimeRangeProvider), equals(MetricTimeRange.month));

      container.dispose();
    });

    testWidgets('Empty state displays correctly for new user', (tester) async {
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
            home: SingleChildScrollView(
              child: MainPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert - Empty state should be displayed
      expect(find.byIcon(Icons.fitness_center), findsAtLeastNWidgets(1));
      expect(find.text('No workouts this week'), findsOneWidget);
      expect(find.text('Start your first workout to see your metrics here'), findsOneWidget);
      expect(find.text('Start Workout'), findsOneWidget);

      container.dispose();
    });

    testWidgets('Error state displays retry button', (tester) async {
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
            home: SingleChildScrollView(
              child: MainPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert - Error state should be displayed
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Unable to load metrics'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      container.dispose();
    });

    testWidgets('Metrics card maintains proper layout and styling', (tester) async {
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
            home: SingleChildScrollView(
              child: MainPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Assert - Check that metrics grid is rendered properly
      expect(find.byType(WorkoutMetricsGrid), findsOneWidget);

      // Verify all 6 metric tiles are present
      expect(find.text('10'), findsOneWidget); // workouts
      expect(find.text('1.0k'), findsOneWidget); // volume
      expect(find.text('2h 30m'), findsOneWidget); // duration
      expect(find.text('500 kcal'), findsOneWidget); // calories with unit
      expect(find.text('5 days'), findsOneWidget); // streak with unit
      expect(find.text('3'), findsOneWidget); // PRs

      // Verify proper spacing and layout
      final metricsCard = tester.widget<Card>(find.byType(Card).first);
      expect(metricsCard.margin, equals(const EdgeInsets.all(16.0)));
      expect(metricsCard.elevation, equals(0.0));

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
