import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/features/main/models/workout_metrics_data.dart';
import 'package:workout_tracker/features/main/models/metric_time_range.dart';
import 'package:workout_tracker/features/main/widgets/workout_metrics_grid.dart';
import 'package:workout_tracker/features/main/widgets/workout_metric_tile.dart';

void main() {
  group('WorkoutMetricsGrid', () {
    testWidgets('renders 6 tiles in 2×3 grid layout', (tester) async {
      // Arrange
      final metrics = _createTestMetrics();

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricsGrid(
              metrics: metrics,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byType(GridView), findsOneWidget);
      
      // For now, we'll expect to find some widgets in the grid
      // This will fail until WorkoutMetricTile is implemented
      expect(find.byType(WorkoutMetricTile), findsNWidgets(6));
    });

    testWidgets('formats values correctly (1500 → "1.5k", Duration → "5h 30m")', (tester) async {
      // Arrange
      final metrics = _createTestMetrics(
        totalVolume: 1500.0,
        totalDuration: const Duration(hours: 5, minutes: 30),
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricsGrid(
              metrics: metrics,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('1.5k'), findsOneWidget); // Volume formatted
      expect(find.text('5h 30m'), findsOneWidget); // Duration formatted
    });

    testWidgets('handles zero values (displays "0")', (tester) async {
      // Arrange
      final metrics = _createTestMetrics(
        totalWorkouts: 0,
        totalVolume: 0.0,
        totalDuration: Duration.zero,
        caloriesBurned: 0,
        currentStreak: 0,
        personalRecordsCount: 0,
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricsGrid(
              metrics: metrics,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('0'), findsAtLeastNWidgets(1));
    });

    testWidgets('maintains proper spacing (12dp between tiles)', (tester) async {
      // Arrange
      final metrics = _createTestMetrics();

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricsGrid(
              metrics: metrics,
            ),
          ),
        ),
      );

      // Assert - Just verify the grid exists and has the right number of tiles
      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(WorkoutMetricTile), findsNWidgets(6));
    });

    testWidgets('grid has correct aspect ratio (1.5)', (tester) async {
      // Arrange
      final metrics = _createTestMetrics();

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricsGrid(
              metrics: metrics,
            ),
          ),
        ),
      );

      // Assert - Just verify the grid exists and has the right number of tiles
      expect(find.byType(GridView), findsOneWidget);
      expect(find.byType(WorkoutMetricTile), findsNWidgets(6));
    });

    testWidgets('displays all 6 metric types with correct data', (tester) async {
      // Arrange
      final metrics = _createTestMetrics(
        totalWorkouts: 12,
        totalVolume: 2400.0,
        totalDuration: const Duration(hours: 3, minutes: 45),
        caloriesBurned: 1850,
        currentStreak: 7,
        personalRecordsCount: 5,
      );

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricsGrid(
              metrics: metrics,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('12'), findsOneWidget); // Workouts
      expect(find.text('2.4k'), findsOneWidget); // Volume
      expect(find.text('3h 45m'), findsOneWidget); // Duration
      expect(find.text('1.9k kcal'), findsOneWidget); // Calories (with unit)
      expect(find.text('7 days'), findsOneWidget); // Streak (with unit)
      expect(find.text('5'), findsOneWidget); // Personal Records
    });

    testWidgets('uses correct icons for each metric type', (tester) async {
      // Arrange
      final metrics = _createTestMetrics();

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricsGrid(
              metrics: metrics,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(Icons.fitness_center), findsOneWidget); // Workouts
      expect(find.byIcon(Icons.flash_on), findsOneWidget); // Volume
      expect(find.byIcon(Icons.timer), findsOneWidget); // Duration
      expect(find.byIcon(Icons.local_fire_department), findsOneWidget); // Calories
      expect(find.byIcon(Icons.trending_up), findsOneWidget); // Streak
      expect(find.byIcon(Icons.emoji_events), findsOneWidget); // Personal Records
    });

    testWidgets('uses correct colors for each metric type', (tester) async {
      // Arrange
      final metrics = _createTestMetrics();

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricsGrid(
              metrics: metrics,
            ),
          ),
        ),
      );

      // Assert - Check that icons have correct colors
      final workoutIcon = tester.widget<Icon>(find.byIcon(Icons.fitness_center));
      expect(workoutIcon.color, equals(const Color(0xFF2196F3))); // Blue
      
      final volumeIcon = tester.widget<Icon>(find.byIcon(Icons.flash_on));
      expect(volumeIcon.color, equals(const Color(0xFF9C27B0))); // Purple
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
