import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:workout_tracker/features/workout/widgets/exercise_search_dialog.dart';
import 'package:workout_tracker/models/exercise.dart';
import 'package:workout_tracker/features/workout/providers/exercise_provider.dart';

// Mock classes
class MockExerciseProvider extends Mock implements ExerciseProvider {}

class MockExercise extends Mock implements Exercise {}

void main() {
  group('ExerciseSearchDialog Widget Tests', () {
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
        Exercise(
          id: 'running',
          name: 'Running',
          category: 'cardio',
          description: 'Cardiovascular exercise',
          equipment: '["none"]',
          muscleGroups: '["legs", "cardio"]',
          instructions: '["Start running", "Maintain pace", "Cool down"]',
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
    });

    Widget createWidgetUnderTest() {
      return ProviderScope(
        overrides: [
          exerciseProvider.overrideWithValue(mockExerciseProvider),
        ],
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => const ExerciseSearchDialog(),
                    );
                  },
                  child: const Text('Open Dialog'),
                );
              },
            ),
          ),
        ),
      );
    }

    testWidgets('should display exercise search dialog', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(ExerciseSearchDialog), findsOneWidget);
      expect(find.text('Search Exercises'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should display exercise list', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
      expect(find.text('strength'), findsWidgets); // Category badges
      expect(find.text('cardio'), findsOneWidget);
    });

    testWidgets('should filter exercises when searching', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Enter search query
      await tester.enterText(find.byType(TextField), 'bench');
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsNothing);
      expect(find.text('Running'), findsNothing);

      // Verify search was called
      verify(() => mockExerciseProvider.searchExercises('bench')).called(1);
    });

    testWidgets('should show loading indicator', (WidgetTester tester) async {
      // Arrange
      when(() => mockExerciseProvider.isLoading).thenReturn(true);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pump();

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should show error message', (WidgetTester tester) async {
      // Arrange
      when(() => mockExerciseProvider.error).thenReturn('Failed to load exercises');

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Failed to load exercises'), findsOneWidget);
    });

    testWidgets('should select exercise when tapped', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Tap on an exercise
      await tester.tap(find.text('Bench Press'));
      await tester.pumpAndSettle();

      // Assert - Dialog should close and exercise should be selected
      expect(find.byType(ExerciseSearchDialog), findsNothing);
    });

    testWidgets('should close dialog when cancel is tapped', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Tap cancel button
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(ExerciseSearchDialog), findsNothing);
    });

    testWidgets('should display exercise details', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Compound chest exercise'), findsOneWidget);
      expect(find.text('Compound leg exercise'), findsOneWidget);
      expect(find.text('Cardiovascular exercise'), findsOneWidget);
      expect(find.text('barbell, bench'), findsOneWidget);
      expect(find.text('barbell, squat-rack'), findsOneWidget);
      expect(find.text('none'), findsOneWidget);
    });

    testWidgets('should handle empty search results', (WidgetTester tester) async {
      // Arrange
      when(() => mockExerciseProvider.exercises).thenReturn([]);

      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Enter search query that returns no results
      await tester.enterText(find.byType(TextField), 'nonexistent');
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('No exercises found'), findsOneWidget);
    });

    testWidgets('should clear search when clear button is tapped', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Enter search query
      await tester.enterText(find.byType(TextField), 'bench');
      await tester.pumpAndSettle();

      // Tap clear button
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      // Assert - Search should be cleared and all exercises should show
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
      expect(find.text('Running'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('', findInDescendants: true), findsNothing); // TextField should be empty
    });

    testWidgets('should handle keyboard search', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Enter search query and press enter
      await tester.enterText(find.byType(TextField), 'squat');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Squat'), findsOneWidget);
      expect(find.text('Bench Press'), findsNothing);
      expect(find.text('Running'), findsNothing);
    });

    testWidgets('should display category filters', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Assert - Category filter chips should be visible
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Strength'), findsOneWidget);
      expect(find.text('Cardio'), findsOneWidget);
      expect(find.text('Bodyweight'), findsOneWidget);
    });

    testWidgets('should filter by category when category chip is tapped', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(createWidgetUnderTest());
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Tap on Strength category
      await tester.tap(find.text('Strength'));
      await tester.pumpAndSettle();

      // Assert - Only strength exercises should show
      expect(find.text('Bench Press'), findsOneWidget);
      expect(find.text('Squat'), findsOneWidget);
      expect(find.text('Running'), findsNothing);
    });
  });
}
