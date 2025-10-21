import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/features/main/widgets/workout_metric_tile.dart';

void main() {
  group('WorkoutMetricTile', () {
    testWidgets('renders icon, value, label correctly', (tester) async {
      // Arrange
      const icon = Icons.fitness_center;
      const value = '12';
      const label = 'Workouts';
      const color = Colors.blue;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricTile(
              icon: icon,
              value: value,
              label: label,
              color: color,
            ),
          ),
        ),
      );

      // Assert
      expect(find.byIcon(icon), findsOneWidget);
      expect(find.text(value), findsOneWidget);
      expect(find.text(label), findsOneWidget);
    });

    testWidgets('applies correct color to icon', (tester) async {
      // Arrange
      const icon = Icons.fitness_center;
      const value = '12';
      const label = 'Workouts';
      const color = Colors.blue;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricTile(
              icon: icon,
              value: value,
              label: label,
              color: color,
            ),
          ),
        ),
      );

      // Assert
      final iconWidget = tester.widget<Icon>(find.byIcon(icon));
      expect(iconWidget.color, equals(color));
    });

    testWidgets('shows loading state with shimmer when isLoading: true', (tester) async {
      // Arrange
      const icon = Icons.fitness_center;
      const value = '12';
      const label = 'Workouts';
      const color = Colors.blue;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricTile(
              icon: icon,
              value: value,
              label: label,
              color: color,
              isLoading: true,
            ),
          ),
        ),
      );

      // Assert
      // Note: Since shimmer effect isn't implemented yet, we'll expect to see loading state
      // This test should fail initially and pass when shimmer is implemented
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('truncates long values with ellipsis', (tester) async {
      // Arrange
      const icon = Icons.fitness_center;
      const longValue = '12345678901234567890';
      const label = 'Workouts';
      const color = Colors.blue;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricTile(
              icon: icon,
              value: longValue,
              label: label,
              color: color,
            ),
          ),
        ),
      );

      // Assert
      final textWidget = tester.widget<Text>(find.text(longValue));
      expect(textWidget.overflow, equals(TextOverflow.ellipsis));
    });

    testWidgets('meets minimum touch target size (48×48dp)', (tester) async {
      // Arrange
      const icon = Icons.fitness_center;
      const value = '12';
      const label = 'Workouts';
      const color = Colors.blue;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricTile(
              icon: icon,
              value: value,
              label: label,
              color: color,
            ),
          ),
        ),
      );

      // Assert
      final gestureDetector = tester.widget<GestureDetector>(
        find.byType(GestureDetector).first,
      );
      expect(gestureDetector.behavior, equals(HitTestBehavior.opaque));
      
      // Check that the widget has minimum touch target size
      final size = tester.getSize(find.byType(Card));
      expect(size.width, greaterThanOrEqualTo(48.0));
      expect(size.height, greaterThanOrEqualTo(48.0));
    });

    testWidgets('displays unit when provided', (tester) async {
      // Arrange
      const icon = Icons.fitness_center;
      const value = '1.5k';
      const label = 'Total Volume';
      const color = Colors.purple;
      const unit = 'kg';

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricTile(
              icon: icon,
              value: value,
              label: label,
              color: color,
              unit: unit,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text('$value $unit'), findsOneWidget);
    });

    testWidgets('does not display unit when not provided', (tester) async {
      // Arrange
      const icon = Icons.fitness_center;
      const value = '12';
      const label = 'Workouts';
      const color = Colors.blue;

      // Act
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: WorkoutMetricTile(
              icon: icon,
              value: value,
              label: label,
              color: color,
            ),
          ),
        ),
      );

      // Assert
      expect(find.text(value), findsOneWidget);
      expect(find.text('$value '), findsNothing);
    });
  });
}
