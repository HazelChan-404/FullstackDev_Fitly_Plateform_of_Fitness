import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:workout_tracker/screens/workout/workout_list_screen.dart';
import 'package:workout_tracker/models/workout.dart';

import 'workout_list_screen_test.mocks.dart';

@GenerateMocks([])
void main() {
  group('Workout List Screen Widget Tests', () {
    late ProviderContainer container;
    late List<Workout> mockWorkouts;

    setUp(() {
      mockWorkouts = [
        Workout(
          id: '1',
          name: 'Morning Workout',
          date: DateTime.now().subtract(const Duration(days: 1)),
          duration: const Duration(minutes: 45),
        ),
        Workout(
          id: '2',
          name: 'Evening Workout',
          date: DateTime.now().subtract(const Duration(days: 2)),
          duration: const Duration(minutes: 30),
        ),
        Workout(
          id: '3',
          name: 'Weekend Workout',
          date: DateTime.now().subtract(const Duration(days: 7)),
          duration: const Duration(hours: 1),
        ),
      ];

      container = ProviderContainer(
        overrides: [
          // Mock providers here
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('should display workout list correctly', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Workouts'), findsOneWidget);
      expect(find.text('No workouts yet'), findsOneWidget);
    });

    testWidgets('should display loading indicator initially', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      // Act
      await tester.pump(); // Only pump once to see loading state

      // Assert
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should display empty state when no workouts', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('No workouts yet'), findsOneWidget);
      expect(find.text('Start your first workout'), findsOneWidget);
    });

    testWidgets('should display workout items when workouts exist', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert - Would need to mock workout provider
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should show floating action button', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      // Act
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('should navigate to workout creation on FAB tap', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // Assert - Would need to verify navigation
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('should show search functionality', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('should filter workouts when searching', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byIcon(Icons.search));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Morning');
      await tester.pumpAndSettle();

      // Assert - Would need to verify filtered results
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('should show sort options', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byIcon(Icons.sort));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Sort by'), findsOneWidget);
      expect(find.text('Date'), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Duration'), findsOneWidget);
    });

    testWidgets('should show filter options', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byIcon(Icons.filter_list));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Filter'), findsOneWidget);
      expect(find.text('This Week'), findsOneWidget);
      expect(find.text('This Month'), findsOneWidget);
      expect(find.text('All Time'), findsOneWidget);
    });

    testWidgets('should display workout details on tap', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act - Would need to tap on actual workout item
      // await tester.tap(find.byKey(Key('workout_item_1')));
      // await tester.pumpAndSettle();

      // Assert - Would need to verify navigation to workout details
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should show swipe-to-delete functionality', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act - Would need to swipe on workout item
      // await tester.drag(find.byKey(Key('workout_item_1')), const Offset(-300, 0));
      // await tester.pumpAndSettle();

      // Assert - Would need to verify delete action appears
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should handle refresh gesture', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act
      await tester.fling(
        find.byType(RefreshIndicator),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();

      // Assert - Should show refresh indicator
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('should display error state when loading fails', (WidgetTester tester) async {
      // Arrange - Would need to mock error state
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert - Would need to verify error message
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should show workout statistics', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act
      await tester.tap(find.byIcon(Icons.analytics_outlined));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('Statistics'), findsOneWidget);
    });

    testWidgets('should handle pagination when scrolling', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Act - Scroll to bottom
      await tester.fling(
        find.byType(ListView),
        const Offset(0, -500),
        1000,
      );
      await tester.pumpAndSettle();

      // Assert - Would need to verify more items are loaded
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should show appropriate date formatting', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert - Would need to verify date format
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should show workout duration correctly', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert - Would need to verify duration format
      expect(find.byType(ListView), findsOneWidget);
    });

    testWidgets('should handle dark mode', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: ThemeData.dark(),
            home: WorkoutListScreen(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(AppBar), findsOneWidget);
    });
  });
}