import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:workout_tracker/main.dart';

/// Integration test for workout session creation and management
///
/// This test validates the complete workout session lifecycle
/// from creation to completion with exercise tracking
///
/// Note: This test is expected to FAIL until workout components are implemented
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Workout Session Creation Integration Test', () {
    testWidgets('should create new workout session with auto-generated name', (WidgetTester tester) async {
      // Arrange - User is authenticated
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Act - Start new workout
      await tester.tap(find.text('Start New Workout'));
      await tester.pumpAndSettle();

      // Assert - Should show active workout screen
      expect(find.text('Workout in Progress'), findsOneWidget);

      // Should have auto-generated workout name (e.g., "Morning Workout", "Evening Session")
      expect(find.byType(TextField), findsOneWidget); // Workout name field
      expect(find.textContaining('Workout'), findsOneWidget);

      // Should show current date and time
      expect(find.textContaining(DateTime.now().toString().substring(0, 10)), findsOneWidget);
    });

    testWidgets('should add exercises to workout session', (WidgetTester tester) async {
      // Arrange - Active workout session
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Start New Workout'));
      await tester.pumpAndSettle();

      // Act - Add exercises
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Search and select exercise
      await tester.enterText(find.byType(TextField).first, 'Bench Press');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Add another exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Squat');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Squat'));
      await tester.pumpAndSettle();

      // Assert - Should show added exercises in workout
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
      expect(find.textContaining('2 exercises'), findsOneWidget);
    });

    testWidgets('should track sets for each exercise', (WidgetTester tester) async {
      // Arrange - Workout with exercises
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Start New Workout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Act - Add sets for Bench Press
      await tester.tap(find.text('Add Set'));
      await tester.pumpAndSettle();

      // Enter set details
      await tester.enterText(find.byKey(const Key('weight_field')), '135');
      await tester.enterText(find.byKey(const Key('reps_field')), '10');
      await tester.pumpAndSettle();

      // Mark set as completed
      await tester.tap(find.byIcon(Icons.check_circle_outline));
      await tester.pumpAndSettle();

      // Add another set
      await tester.tap(find.text('Add Set'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('weight_field')), '135');
      await tester.enterText(find.byKey(const Key('reps_field')), '8');
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.check_circle_outline));
      await tester.pumpAndSettle();

      // Assert - Should show completed sets
      expect(find.text('Set 1: 135 lbs x 10 reps'), findsOneWidget);
      expect(find.text('Set 2: 135 lbs x 8 reps'), findsOneWidget);
      expect(find.text('2 sets completed'), findsOneWidget);
    });

    testWidgets('should handle different exercise types', (WidgetTester tester) async {
      // Arrange - Active workout
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Start New Workout'));
      await tester.pumpAndSettle();

      // Act - Add strength exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Set'));
      await tester.pumpAndSettle();

      // Should show weight and reps fields for strength
      expect(find.byKey(const Key('weight_field')), findsOneWidget);
      expect(find.byKey(const Key('reps_field')), findsOneWidget);

      // Add cardio exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Running'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Set'));
      await tester.pumpAndSettle();

      // Should show duration and distance fields for cardio
      expect(find.byKey(const Key('duration_field')), findsOneWidget);
      expect(find.byKey(const Key('distance_field')), findsOneWidget);
    });

    testWidgets('should implement rest timer functionality', (WidgetTester tester) async {
      // Arrange - Workout with completed set
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Start New Workout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Set'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.check_circle_outline));
      await tester.pumpAndSettle();

      // Act - Start rest timer
      await tester.tap(find.text('Start Rest Timer'));
      await tester.pumpAndSettle();

      // Assert - Should show countdown timer
      expect(find.textContaining('Rest Time'), findsOneWidget);
      expect(find.textContaining(':'), findsOneWidget); // Time format MM:SS

      // Should show skip and pause options
      expect(find.text('Skip Rest'), findsOneWidget);
      expect(find.byIcon(Icons.pause), findsOneWidget);
    });

    testWidgets('should auto-save workout progress', (WidgetTester tester) async {
      // Arrange - Active workout with data
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Start New Workout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Act - Simulate app crash by rebuilding widget
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Assert - Should recover workout progress
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Workout in Progress'), findsOneWidget);
    });

    testWidgets('should complete workout and save to history', (WidgetTester tester) async {
      // Arrange - Workout with exercises and sets
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Start New Workout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Set'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.check_circle_outline));
      await tester.pumpAndSettle();

      // Act - Complete workout
      await tester.tap(find.text('Complete Workout'));
      await tester.pumpAndSettle();

      // Add workout notes
      await tester.enterText(find.byType(TextField), 'Great chest day!');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Workout'));
      await tester.pumpAndSettle();

      // Assert - Should return to workout list
      expect(find.text('Workouts'), findsOneWidget);
      expect(find.text('Workout in Progress'), findsNothing);

      // Should show completed workout in history
      expect(find.textContaining('Great chest day!'), findsOneWidget);
      expect(find.textContaining('Completed'), findsOneWidget);
    });

    testWidgets('should pause and resume workout sessions', (WidgetTester tester) async {
      // Arrange - Active workout
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Start New Workout'));
      await tester.pumpAndSettle();

      // Act - Pause workout
      await tester.tap(find.text('Pause Workout'));
      await tester.pumpAndSettle();

      // Assert - Should show paused state
      expect(find.text('Workout Paused'), findsOneWidget);
      expect(find.text('Resume Workout'), findsOneWidget);

      // Act - Resume workout
      await tester.tap(find.text('Resume Workout'));
      await tester.pumpAndSettle();

      // Assert - Should return to active workout state
      expect(find.text('Workout in Progress'), findsOneWidget);
      expect(find.text('Pause Workout'), findsOneWidget);
    });
  });
}