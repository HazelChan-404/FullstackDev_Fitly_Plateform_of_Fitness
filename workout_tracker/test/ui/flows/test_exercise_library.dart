import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:workout_tracker/main.dart';

/// Integration test for exercise library browsing and management
///
/// This test validates the complete exercise library experience
/// from browsing to viewing details and user notes
///
/// Note: This test is expected to FAIL until exercise library is implemented
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Exercise Library Integration Test', () {
    testWidgets('should browse exercises by categories', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Act - Navigate to exercise library
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();

      // Assert - Should show category tabs
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Strength'), findsOneWidget);
      expect(find.text('Cardio'), findsOneWidget);
      expect(find.text('Bodyweight'), findsOneWidget);
      expect(find.text('Flexibility'), findsOneWidget);
      expect(find.text('Time Based'), findsOneWidget);

      // Should show exercises from default category
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);

      // Test category filtering
      await tester.tap(find.text('Strength'));
      await tester.pumpAndSettle();

      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
      expect(find.text('Running'), findsNothing); // Not in Strength category

      // Test Cardio category
      await tester.tap(find.text('Cardio'));
      await tester.pumpAndSettle();

      expect(find.text('Running'), findsOneWidget);
      expect(find.text('Bench Press'), findsNothing); // Not in Cardio category
    });

    testWidgets('should search for specific exercises', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();

      // Act - Search for exercises
      await tester.enterText(find.byType(TextField), 'Bench');
      await tester.pumpAndSettle();

      // Assert - Should show filtered results
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsNothing);
      expect(find.text('Running'), findsNothing);

      // Test different search terms
      await tester.enterText(find.byType(TextField), 'Run');
      await tester.pumpAndSettle();

      expect(find.text('Running'), findsOneWidget);
      expect(find.text('Bench Press'), findsNothing);

      // Test case-insensitive search
      await tester.enterText(find.byType(TextField), 'squat');
      await tester.pumpAndSettle();

      expect(find.text('Squat'), findsOneWidget);

      // Clear search
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
    });

    testWidgets('should filter exercises by muscle groups', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();

      // Act - Open muscle group filter
      await tester.tap(find.text('Filter'));
      await tester.pumpAndSettle();

      // Select specific muscle groups
      await tester.tap(find.text('Chest'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply Filter'));
      await tester.pumpAndSettle();

      // Assert - Should show chest exercises
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget); // Should still show legs

      // Clear filter
      await tester.tap(find.text('Clear Filters'));
      await tester.pumpAndSettle();

      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
    });

    testWidgets('should display exercise details with instructions', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();

      // Act - View exercise details
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Assert - Should show comprehensive exercise information
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Strength'), findsOneWidget); // Category

      // Exercise description
      expect(find.textContaining('Compound exercise for chest'), findsOneWidget);

      // Instructions section
      expect(find.text('Instructions'), findsOneWidget);
      expect(find.text('1. Lie on your back on a flat bench'), findsOneWidget);
      expect(find.text('2. Grip the barbell'), findsOneWidget);
      expect(find.text('3. Lower the bar to your chest'), findsOneWidget);
      expect(find.text('4. Press the bar back up'), findsOneWidget);

      // Equipment and muscle groups
      expect(find.text('Equipment'), findsOneWidget);
      expect(find.text('Barbell, Bench'), findsOneWidget);
      expect(find.text('Muscle Groups'), findsOneWidget);
      expect(find.text('Chest, Shoulders, Triceps'), findsOneWidget);
    });

    testWidgets('should add and edit personal exercise notes', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Act - Add personal notes
      await tester.tap(find.text('Add Notes'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Focus on controlled movement');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Notes'));
      await tester.pumpAndSettle();

      // Assert - Should show saved notes
      expect(find.text('Your Notes'), findsOneWidget);
      expect(find.text('Focus on controlled movement'), findsOneWidget);

      // Edit existing notes
      await tester.tap(find.byIcon(Icons.edit));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Focus on controlled movement and breathing');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Notes'));
      await tester.pumpAndSettle();

      expect(find.text('Focus on controlled movement and breathing'), findsOneWidget);
    });

    testWidgets('should add exercises to workouts from library', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Start workout first
      await tester.tap(find.text('Start New Workout'));
      await tester.pumpAndSettle();

      // Act - Add exercise from library
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Navigate to exercise library
      await tester.tap(find.text('Browse Library'));
      await tester.pumpAndSettle();

      // Select exercise from library
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Assert - Exercise should be added to workout
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Add Exercise'), findsOneWidget); // Can still add more

      // Add another exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Browse Library'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Squat'));
      await tester.pumpAndSettle();

      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
    });

    testWidgets('should handle large exercise library performance', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();

      // Act - Test performance with large exercise list
      final startTime = DateTime.now();

      // Scroll through exercises
      await tester.fling(find.byType(ListView), const Offset(0, -500), 1000);
      await tester.pumpAndSettle();

      await tester.fling(find.byType(ListView), const Offset(0, -500), 1000);
      await tester.pumpAndSettle();

      final endTime = DateTime.now();
      final duration = endTime.difference(startTime);

      // Assert - Scrolling should be smooth (< 500ms)
      expect(duration.inMilliseconds, lessThan(500));

      // Test search performance
      final searchStartTime = DateTime.now();
      await tester.enterText(find.byType(TextField), 'a'); // Common letter
      await tester.pumpAndSettle();
      final searchEndTime = DateTime.now();
      final searchDuration = searchEndTime.difference(searchStartTime);

      // Search should be fast (< 200ms)
      expect(searchDuration.inMilliseconds, lessThan(200));
    });

    testWidgets('should save user exercise preferences', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();

      // Act - Mark exercise as favorite
      await tester.tap(find.byIcon(Icons.favorite_border));
      await tester.pumpAndSettle();

      // Navigate to favorites
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();

      // Assert - Should show favorited exercise
      expect(find.text('Bench Press'), findsOneWidget);

      // Remove from favorites
      await tester.tap(find.byIcon(Icons.favorite));
      await tester.pumpAndSettle();

      // Should be removed from favorites
      expect(find.text('Bench Press'), findsNothing);

      // Go back to all exercises - should still have favorite icon state
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    });

    testWidgets('should display exercise images and media', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.text('Exercises'));
      await tester.pumpAndSettle();

      // Act - View exercise with images
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Assert - Should show exercise images
      expect(find.byType(Image), findsWidgets);

      // Test image gallery navigation
      await tester.tap(find.byIcon(Icons.arrow_forward));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      // Should show image loading placeholders
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });
  });
}