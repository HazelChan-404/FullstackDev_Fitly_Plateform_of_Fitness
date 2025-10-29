import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitly/features/workout/widgets/set_form_widget.dart';
import 'package:fitly/models/exercise.dart' as exercise_model;

/// Widget tests for SetFormWidget with Cardio exercise type
void main() {
  group('SetFormWidget - Cardio', () {
    testWidgets('renders all cardio required fields', (WidgetTester tester) async {
      // GIVEN: A cardio exercise type
      final formData = <String, dynamic>{};
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.cardio,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );
      
      // THEN: Duration field should be present (required)
      expect(find.text('Duration'), findsOneWidget);
    });

    testWidgets('renders all cardio optional fields', (WidgetTester tester) async {
      // GIVEN: A cardio exercise type
      final formData = {'duration': 1800};
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.cardio,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );
      
      // THEN: Optional fields section should be present
      expect(find.text('Optional Fields'), findsOneWidget);
      
      // AND: Optional fields should be present
      expect(find.text('Distance'), findsOneWidget);
      expect(find.text('Heart Rate'), findsOneWidget);
      expect(find.text('Power'), findsOneWidget);
      expect(find.text('Cadence'), findsOneWidget);
    });

    testWidgets('shows derived metrics when enabled', (WidgetTester tester) async {
      // GIVEN: Cardio data with distance and duration
      final formData = {
        'duration': 1800, // 30 minutes
        'distanceKm': 5.0, // 5 km
      };
      
      // WHEN: SetFormWidget is rendered with showDerivedMetrics: true
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.cardio,
                initialData: formData,
                onChanged: (field, value) {},
                showDerivedMetrics: true,
              ),
            ),
          ),
        ),
      );
      
      // THEN: Derived metrics section should be present
      expect(find.text('Derived Metrics'), findsOneWidget);
      
      // AND: Speed and pace should be calculated and displayed
      expect(find.text('Speed'), findsOneWidget);
      expect(find.text('10.0 km/h'), findsOneWidget); // 5km in 30min = 10 km/h
      
      expect(find.text('Pace'), findsOneWidget);
      expect(find.text('6:00 /km'), findsOneWidget); // 30min / 5km = 6 min/km
    });

    testWidgets('hides derived metrics when disabled', (WidgetTester tester) async {
      // GIVEN: Cardio data
      final formData = {
        'duration': 1800,
        'distanceKm': 5.0,
      };
      
      // WHEN: SetFormWidget is rendered with showDerivedMetrics: false
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.cardio,
                initialData: formData,
                onChanged: (field, value) {},
                showDerivedMetrics: false,
              ),
            ),
          ),
        ),
      );
      
      // THEN: Derived metrics section should NOT be present
      expect(find.text('Derived Metrics'), findsNothing);
      expect(find.text('10.0 km/h'), findsNothing);
    });

    testWidgets('shows validation errors', (WidgetTester tester) async {
      // GIVEN: Cardio data with invalid heart rate
      final formData = {
        'duration': 1800,
        'heartRate': 250, // > 220 limit
      };
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.cardio,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // THEN: Error message should be displayed
      expect(find.text('Heart rate must be between 40-220 bpm'), findsOneWidget);
    });

    testWidgets('has TextFields for input', (WidgetTester tester) async {
      // GIVEN: A cardio form
      final formData = {'duration': 1800};

      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.cardio,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );

      // THEN: TextFields should be present for input
      expect(find.byType(TextField), findsWidgets);
    });

    testWidgets('disables all inputs when isEnabled is false', (WidgetTester tester) async {
      // GIVEN: A cardio form with isEnabled: false
      final formData = {'duration': 1800};
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.cardio,
                initialData: formData,
                onChanged: (field, value) {},
                isEnabled: false,
              ),
            ),
          ),
        ),
      );
      
      // THEN: All TextFields should be disabled
      final textFields = tester.widgetList<TextField>(find.byType(TextField));
      for (final textField in textFields) {
        expect(textField.enabled, isFalse);
      }
    });

    testWidgets('renders widget hierarchy correctly', (WidgetTester tester) async {
      // GIVEN: Cardio data
      final formData = {
        'duration': 1800,
        'distanceKm': 5.0,
      };

      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.cardio,
                initialData: formData,
                onChanged: (field, value) {},
                showDerivedMetrics: true,
              ),
            ),
          ),
        ),
      );

      // THEN: Widget should render without errors
      expect(find.byType(SetFormWidget), findsOneWidget);
      expect(find.byType(Column), findsWidgets);
    });
  });
}
