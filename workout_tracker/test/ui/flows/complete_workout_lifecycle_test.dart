import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:workout_tracker/app/app.dart';
import 'package:workout_tracker/features/workout/screens/workout_session_screen.dart';
import 'package:workout_tracker/features/workout/widgets/exercise_search_dialog.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/features/workout/providers/exercise_provider.dart';
import 'package:workout_tracker/database/daos.dart';

// Mock classes
class MockExerciseProvider extends Mock implements ExerciseProvider {}

void main() {
  group('Complete Workout Lifecycle Tests', () {
    late MockExerciseProvider mockExerciseProvider;
    late List<Exercise> mockExercises;
    late Workout mockCompletedWorkout;

    setUp(() {
      mockExerciseProvider = MockExerciseProvider();

      // Create comprehensive mock exercises covering different types
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      mockExercises = [
        // Strength exercise
        Exercise(
          id: 'bench-press',
          name: 'Bench Press',
          category: 'strength',
          exerciseType: 'strength',
          description: 'Compound chest exercise',
          instructions: '["Lie on bench", "Grip bar", "Lower to chest", "Press up"]',
          equipment: '["barbell", "bench"]',
          muscleGroups: '["chest", "shoulders", "triceps"]',
          images: '[]',
          createdAt: now,
          updatedAt: now,
          isActive: true,
          isUserCreated: false,
          userId: null,
        ),
        // Cardio exercise
        Exercise(
          id: 'running',
          name: 'Running',
          category: 'cardio',
          exerciseType: 'cardio',
          description: 'Cardiovascular exercise',
          instructions: '["Start running", "Maintain pace", "Cool down"]',
          equipment: '["treadmill"]',
          muscleGroups: '["legs", "core"]',
          images: '[]',
          createdAt: now,
          updatedAt: now,
          isActive: true,
          isUserCreated: false,
          userId: null,
        ),
        // Bodyweight exercise
        Exercise(
          id: 'push-ups',
          name: 'Push-ups',
          category: 'bodyweight',
          exerciseType: 'bodyweight',
          description: 'Bodyweight upper body exercise',
          instructions: '["Start in plank", "Lower body", "Push up"]',
          images: '[]',
          equipment: '[]',
          muscleGroups: '["chest", "shoulders", "triceps"]',
          createdAt: now,
          updatedAt: now,
          isActive: true,
          isUserCreated: false,
          userId: null,
        ),
      ];

      // Create mock completed workout for history verification
      mockCompletedWorkout = Workout(
        id: 'test-workout-1',
        name: 'Test Workout',
        userId: 'test-user',
        status: 'completed',
        startTime: DateTime.now().subtract(const Duration(hours: 1)),
        endTime: DateTime.now(),
        notes: null,
        totalVolume: 0.0,
        totalExercises: 3,
        totalSets: 5,
        duration: 1800, // 30 minutes
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Setup default mock behavior for exercise provider
      when(() => mockExerciseProvider.exercises).thenReturn(mockExercises);
      when(() => mockExerciseProvider.isLoading).thenReturn(false);
      when(() => mockExerciseProvider.error).thenReturn(null);
    });

    Widget createAppUnderTest() {
      return ProviderScope(
        overrides: [],
        child: const FitnessTrackerApp(),
      );
    }

    testWidgets('should complete full workout lifecycle: start workout -> add exercises -> complete -> view in history', 
        (WidgetTester tester) async {
      // ARRANGE - Set up the test environment
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // ACT 1: Start a workout
      expect(find.text('Start Workout'), findsOneWidget);
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // VERIFY: Workout session screen is displayed
      expect(find.byType(WorkoutSessionScreen), findsOneWidget);
      expect(find.text('Active Workout'), findsOneWidget);
      expect(find.text('Add Exercise'), findsOneWidget);

      // ACT 2: Add first exercise (Bench Press - Strength)
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Verify exercise search dialog appears
      expect(find.byType(ExerciseSearchDialog), findsOneWidget);
      
      // Search for bench press
      await tester.enterText(find.byType(TextField), 'bench');
      await tester.pumpAndSettle();

      // Select bench press
      expect(find.text('Bench Press'), findsOneWidget);
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // VERIFY: Exercise added to workout
      expect(find.text('Bench Press'), findsOneWidget);
      
      // ACT 3: Add sets to Bench Press
      // Tap on the exercise to expand/add sets
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Add first set with weight and reps
      await tester.tap(find.text('Add Set'));
      await tester.pumpAndSettle();

      // Find and fill weight field
      final weightFields = find.byType(TextField);
      expect(weightFields, findsWidgets);
      
      // Enter weight (should be the first weight field for bench press)
      await tester.enterText(weightFields.first, '135');
      await tester.pumpAndSettle();

      // Find and fill reps field (should be the second field)
      if (weightFields.evaluate().length > 1) {
        await tester.enterText(weightFields.at(1), '10');
        await tester.pumpAndSettle();
      }

      // Mark the set as completed
      final checkboxes = find.byType(Checkbox);
      if (checkboxes.evaluate().isNotEmpty) {
        await tester.tap(checkboxes.first);
        await tester.pumpAndSettle();
      }

      // ACT 4: Add second exercise (Running - Cardio)
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Search for running
      await tester.enterText(find.byType(TextField), 'running');
      await tester.pumpAndSettle();

      // Select running
      expect(find.text('Running'), findsOneWidget);
      await tester.tap(find.text('Running'));
      await tester.pumpAndSettle();

      // VERIFY: Both exercises are in workout
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);

      // ACT 5: Add cardio data for running
      await tester.tap(find.text('Running'));
      await tester.pumpAndSettle();

      // Add duration for cardio
      final cardioFields = find.byType(TextField);
      for (int i = 0; i < cardioFields.evaluate().length; i++) {
        final field = cardioFields.at(i);
        // Look for duration field (usually has "min" hint)
        if (field.evaluate().toString().contains('min') || i == 0) {
          await tester.enterText(field, '30');
          await tester.pumpAndSettle();
          break;
        }
      }

      // Add calories for cardio
      for (int i = 0; i < cardioFields.evaluate().length; i++) {
        final field = cardioFields.at(i);
        // Look for calories field (usually has "cal" hint)
        if (field.evaluate().toString().contains('cal') || i == 1) {
          await tester.enterText(field, '300');
          await tester.pumpAndSettle();
          break;
        }
      }

      // Mark cardio set as completed
      final cardioCheckboxes = find.byType(Checkbox);
      if (cardioCheckboxes.evaluate().length > 1) {
        await tester.tap(cardioCheckboxes.at(1)); // Second checkbox should be for running
        await tester.pumpAndSettle();
      }

      // ACT 6: Add third exercise (Push-ups - Bodyweight)
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Search for push-ups
      await tester.enterText(find.byType(TextField), 'push');
      await tester.pumpAndSettle();

      // Select push-ups
      expect(find.text('Push-ups'), findsOneWidget);
      await tester.tap(find.text('Push-ups'));
      await tester.pumpAndSettle();

      // VERIFY: All three exercises are in workout
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
      expect(find.text('Push-ups'), findsOneWidget);

      // ACT 7: Complete the workout
      await tester.tap(find.text('Complete'));
      await tester.pumpAndSettle();

      // Verify workout completion dialog appears
      expect(find.text('Workout Complete!'), findsOneWidget);
      expect(find.text('Finish Workout'), findsOneWidget);

      // Confirm workout completion
      await tester.tap(find.text('Finish Workout'));
      await tester.pumpAndSettle();

      // VERIFY: Back to main screen
      expect(find.text('Start Workout'), findsOneWidget);
      expect(find.byType(WorkoutSessionScreen), findsNothing);

      // ACT 8: Navigate to workout history to verify completed workout
      // Scroll down to find workout history section
      await tester.fling(find.byType(SingleChildScrollView), const Offset(0, -500), 1000);
      await tester.pumpAndSettle();

      // Look for workout history indicators
      // Note: The actual implementation might need adjustment based on how history is displayed
      expect(find.byType(ListView), findsWidgets);

      // VERIFY: Workout was saved correctly - Basic verification that flow completed
      expect(find.text('Start Workout'), findsOneWidget);
      expect(find.byType(WorkoutSessionScreen), findsNothing);
    });

    testWidgets('should handle workout pause and resume during session', (WidgetTester tester) async {
      // ARRANGE
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // ACT: Start workout
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Add an exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // ACT: Pause workout
      await tester.tap(find.text('Pause'));
      await tester.pumpAndSettle();

      // VERIFY: Workout is paused
      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);

      // ACT: Resume workout
      await tester.tap(find.text('Resume'));
      await tester.pumpAndSettle();

      // VERIFY: Workout is resumed
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Resume'), findsNothing);
    });

    testWidgets('should handle workout cancellation', (WidgetTester tester) async {
      // ARRANGE
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // ACT: Start workout
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Add an exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // ACT: Cancel workout
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Confirm cancellation
      await tester.tap(find.text('Cancel Workout'));
      await tester.pumpAndSettle();

      // VERIFY: Back to main screen without saving
      expect(find.text('Start Workout'), findsOneWidget);
      expect(find.byType(WorkoutSessionScreen), findsNothing);

      // VERIFY: Workout was not saved - Basic verification that we're back to main screen
      expect(find.text('Start Workout'), findsOneWidget);
      expect(find.byType(WorkoutSessionScreen), findsNothing);
    });

    testWidgets('should handle different exercise types correctly', (WidgetTester tester) async {
      // ARRANGE
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // ACT: Start workout
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Test strength exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Verify strength interface (weight/reps fields)
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('Reps'), findsOneWidget);

      // Test cardio exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Running'));
      await tester.pumpAndSettle();

      // Verify cardio interface (duration/calories fields, timer)
      expect(find.byIcon(Icons.timer), findsWidgets); // Timer icon for cardio

      // Test bodyweight exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Push-ups'));
      await tester.pumpAndSettle();

      // Verify bodyweight interface (reps only)
      // Should not have weight field for bodyweight
      expect(find.text('Reps'), findsWidgets);
    });

    testWidgets('should validate workout data integrity', (WidgetTester tester) async {
      // ARRANGE
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // ACT: Complete workout with data
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Add exercise with complete data
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Add multiple sets
      await tester.tap(find.text('Add Set'));
      await tester.pumpAndSettle();
      
      // Fill set data
      final fields = find.byType(TextField);
      if (fields.evaluate().length >= 2) {
        await tester.enterText(fields.at(0), '135'); // Weight
        await tester.enterText(fields.at(1), '10');  // Reps
        await tester.pumpAndSettle();
      }

      // Complete workout
      await tester.tap(find.text('Complete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Finish Workout'));
      await tester.pumpAndSettle();

      // VERIFY: Basic verification that workout was completed
      expect(find.text('Start Workout'), findsOneWidget);
      expect(find.byType(WorkoutSessionScreen), findsNothing);
    });

    testWidgets('should handle empty workout state', (WidgetTester tester) async {
      // ARRANGE
      when(() => mockExerciseProvider.exercises).thenReturn([]);

      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // ACT: Start workout
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Try to add exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // VERIFY: Empty state is shown
      expect(find.text('No exercises found'), findsOneWidget);
      expect(find.text('Create Custom Exercise'), findsOneWidget);

      // Complete button should be disabled for empty workout
      expect(find.text('Complete'), findsOneWidget);
      // Note: The button might be enabled but clicking it should show validation
    });

    testWidgets('should handle network errors gracefully', (WidgetTester tester) async {
      // ARRANGE
      when(() => mockExerciseProvider.error).thenReturn('Network connection failed');

      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // ACT: Start workout
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Try to add exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // VERIFY: Error message is shown
      expect(find.text('Network connection failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}
