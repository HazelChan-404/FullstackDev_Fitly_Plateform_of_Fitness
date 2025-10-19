import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:workout_tracker/main.dart';
import 'package:workout_tracker/features/workout/screens/workout_session_screen.dart';
import 'package:workout_tracker/features/workout/widgets/exercise_search_dialog.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/features/workout/providers/exercise_provider.dart';
import 'package:workout_tracker/database/app_database.dart';

// Mock classes
class MockExerciseProvider extends Mock implements ExerciseProvider {}

class MockAppDatabase extends Mock implements AppDatabase {}

void main() {
  group('Workout Creation Flow Tests', () {
    late MockExerciseProvider mockExerciseProvider;
    late List<Exercise> mockExercises;

    setUp(() {
      mockExerciseProvider = MockExerciseProvider();
      
      // Create mock exercises
      mockExercises = [
        Exercise(
          id: 'bench-press',
          name: 'Bench Press',
          category: 'strength',
          description: 'Compound chest exercise',
          equipment: '["barbell", "bench"]',
          muscleGroups: '["chest", "shoulders", "triceps"]',
          instructions: '["Lie on bench", "Grip bar", "Lower to chest", "Press up"]',
          images: '[]',
          createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          updatedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          isActive: true,
        ),
        Exercise(
          id: 'squat',
          name: 'Squat',
          category: 'strength',
          description: 'Compound leg exercise',
          equipment: '["barbell", "squat-rack"]',
          muscleGroups: '["quadriceps", "glutes", "hamstrings"]',
          instructions: '["Stand with bar", "Lower down", "Stand back up"]',
          images: '[]',
          createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          updatedAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
          isActive: true,
        ),
      ];

      // Setup default mock behavior
      when(() => mockExerciseProvider.exercises).thenReturn(mockExercises);
      when(() => mockExerciseProvider.isLoading).thenReturn(false);
      when(() => mockExerciseProvider.error).thenReturn(null);
      when(() => mockExerciseProvider.searchExercises(any())).thenAnswer((_) async {});
      when(() => mockExerciseProvider.createCustomExercise(any())).thenAnswer((_) async => true);
    });

    Widget createAppUnderTest() {
      return ProviderScope(
        overrides: [
          exerciseProvider.overrideWithValue(mockExerciseProvider),
        ],
        child: const WorkoutTrackerApp(),
      );
    }

    testWidgets('should complete full workout creation flow', (WidgetTester tester) async {
      // Act - Start the app
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // Navigate to workout session
      expect(find.text('Start Workout'), findsOneWidget);
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Verify workout session screen is displayed
      expect(find.byType(WorkoutSessionScreen), findsOneWidget);
      expect(find.text('Active Workout'), findsOneWidget);

      // Add first exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Search and select exercise
      expect(find.byType(ExerciseSearchDialog), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'bench');
      await tester.pumpAndSettle();

      expect(find.text('Bench Press'), findsOneWidget);
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Verify exercise added to workout
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Add Exercise'), findsOneWidget);

      // Add second exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'squat');
      await tester.pumpAndSettle();

      expect(find.text('Squat'), findsOneWidget);
      await tester.tap(find.text('Squat'));
      await tester.pumpAndSettle();

      // Verify both exercises are in workout
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);

      // Add sets to first exercise
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Add weight and reps
      await tester.enterText(find.ancestor(of: find.text('Weight'), matching: find.byType(TextField)), '135');
      await tester.enterText(find.ancestor(of: find.text('Reps'), matching: find.byType(TextField)), '10');
      await tester.pumpAndSettle();

      // Save the set
      await tester.tap(find.text('Save Set'));
      await tester.pumpAndSettle();

      // Verify set is added
      expect(find.text('135 lbs'), findsOneWidget);
      expect(find.text('10 reps'), findsOneWidget);

      // Complete the workout
      await tester.tap(find.text('Finish Workout'));
      await tester.pumpAndSettle();

      // Confirm workout completion
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();

      // Verify workout is completed and we're back to main screen
      expect(find.text('Start Workout'), findsOneWidget);
      expect(find.byType(WorkoutSessionScreen), findsNothing);
    });

    testWidgets('should handle exercise creation flow', (WidgetTester tester) async {
      // Act - Start the app
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // Navigate to workout session
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Add custom exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Tap on "Create Custom Exercise" button
      await tester.tap(find.text('Create Custom Exercise'));
      await tester.pumpAndSettle();

      // Fill in exercise details
      await tester.enterText(find.byKey(const Key('exercise_name_field')), 'Custom Exercise');
      await tester.enterText(find.byKey(const Key('exercise_description_field')), 'My custom exercise description');
      await tester.pumpAndSettle();

      // Select category
      await tester.tap(find.text('Select Category'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Strength'));
      await tester.pumpAndSettle();

      // Select exercise type
      await tester.tap(find.text('Select Type'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Strength / Resistance'));
      await tester.pumpAndSettle();

      // Add muscle groups
      await tester.tap(find.text('Add Muscle Group'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chest'));
      await tester.pumpAndSettle();

      // Add equipment
      await tester.tap(find.text('Add Equipment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dumbbells'));
      await tester.pumpAndSettle();

      // Create the exercise
      await tester.tap(find.text('Create Exercise'));
      await tester.pumpAndSettle();

      // Verify custom exercise is created and available
      verify(() => mockExerciseProvider.createCustomExercise(any())).called(1);

      // Verify we're back to exercise search dialog
      expect(find.byType(ExerciseSearchDialog), findsOneWidget);
    });

    testWidgets('should handle workout pause and resume', (WidgetTester tester) async {
      // Act - Start the app
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // Navigate to workout session
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Add exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Pause workout
      await tester.tap(find.text('Pause'));
      await tester.pumpAndSettle();

      // Verify workout is paused
      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);

      // Resume workout
      await tester.tap(find.text('Resume'));
      await tester.pumpAndSettle();

      // Verify workout is resumed
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Resume'), findsNothing);
    });

    testWidgets('should handle workout cancellation', (WidgetTester tester) async {
      // Act - Start the app
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // Navigate to workout session
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Add exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Cancel workout
      await tester.tap(find.text('Cancel Workout'));
      await tester.pumpAndSettle();

      // Confirm cancellation
      await tester.tap(find.text('Discard Workout'));
      await tester.pumpAndSettle();

      // Verify we're back to main screen
      expect(find.text('Start Workout'), findsOneWidget);
      expect(find.byType(WorkoutSessionScreen), findsNothing);
    });

    testWidgets('should handle empty state when no exercises available', (WidgetTester tester) async {
      // Arrange
      when(() => mockExerciseProvider.exercises).thenReturn([]);

      // Act - Start the app
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // Navigate to workout session
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Try to add exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Verify empty state is shown
      expect(find.text('No exercises found'), findsOneWidget);
      expect(find.text('Create Custom Exercise'), findsOneWidget);
    });

    testWidgets('should handle network errors gracefully', (WidgetTester tester) async {
      // Arrange
      when(() => mockExerciseProvider.error).thenReturn('Network connection failed');

      // Act - Start the app
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // Navigate to workout session
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Try to add exercise
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();

      // Verify error message is shown
      expect(find.text('Network connection failed'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('should handle workout statistics display', (WidgetTester tester) async {
      // Act - Start the app
      await tester.pumpWidget(createAppUnderTest());
      await tester.pumpAndSettle();

      // Navigate to workout session
      await tester.tap(find.text('Start Workout'));
      await tester.pumpAndSettle();

      // Add exercise and sets
      await tester.tap(find.text('Add Exercise'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Add multiple sets to generate statistics
      for (int i = 0; i < 3; i++) {
        await tester.tap(find.text('Add Set'));
        await tester.pumpAndSettle();
        await tester.enterText(find.ancestor(of: find.text('Weight'), matching: find.byType(TextField)), '${135 + i * 10}');
        await tester.enterText(find.ancestor(of: find.text('Reps'), matching: find.byType(TextField)), '${10 - i}');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save Set'));
        await tester.pumpAndSettle();
      }

      // Verify statistics are displayed
      expect(find.text('Total Volume'), findsOneWidget);
      expect(find.text('Total Sets'), findsOneWidget);
      expect(find.text('Duration'), findsOneWidget);
    });
  });
}
