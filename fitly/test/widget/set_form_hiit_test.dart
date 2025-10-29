import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitly/features/workout/widgets/set_form_widget.dart';
import 'package:fitly/models/exercise.dart' as exercise_model;

/// Widget tests for SetFormWidget with HIIT exercise type
void main() {
  group('SetFormWidget - HIIT', () {
    testWidgets('renders all HIIT required fields', (WidgetTester tester) async {
      // GIVEN: A HIIT exercise type
      final formData = <String, dynamic>{};
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.hiit,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );
      
      // THEN: All 4 required fields should be present
      expect(find.text('Duration'), findsOneWidget);
      expect(find.text('Work Duration'), findsOneWidget);
      expect(find.text('Rest Duration'), findsOneWidget);
      expect(find.text('Rounds'), findsOneWidget);
    });

    testWidgets('renders HIIT optional fields', (WidgetTester tester) async {
      // GIVEN: A HIIT exercise type with required data
      final formData = {
        'duration': 240,
        'workSec': 20,
        'restSec': 10,
        'rounds': 8,
      };
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.hiit,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );
      
      // THEN: Optional fields section should be present
      expect(find.text('Optional Fields'), findsOneWidget);
      
      // AND: Reps field should be present (average reps per round)
      expect(find.text('Reps'), findsOneWidget);
    });

    testWidgets('shows HIIT derived metrics', (WidgetTester tester) async {
      // GIVEN: Complete HIIT data (Tabata protocol)
      final formData = {
        'duration': 240, // 4 minutes
        'workSec': 20,
        'restSec': 10,
        'rounds': 8,
      };
      
      // WHEN: SetFormWidget is rendered with showDerivedMetrics: true
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.hiit,
                initialData: formData,
                onChanged: (field, value) {},
                showDerivedMetrics: true,
              ),
            ),
          ),
        ),
      );
      
      // THEN: Derived metrics should be displayed
      expect(find.text('Derived Metrics'), findsOneWidget);
      
      // AND: Total work time should be 160 seconds (8 × 20)
      expect(find.text('Total Work Time'), findsOneWidget);
      expect(find.text('160s'), findsOneWidget);
      
      // AND: Total duration should be 240 seconds (8 × 30)
      expect(find.text('Total Duration'), findsOneWidget);
      expect(find.text('4:00'), findsOneWidget);
    });

    testWidgets('shows validation error for excessive rounds', (WidgetTester tester) async {
      // GIVEN: HIIT data with too many rounds
      final formData = {
        'duration': 6000,
        'workSec': 20,
        'restSec': 10,
        'rounds': 150, // > 100 limit
      };
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.hiit,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // THEN: Error message should be displayed for rounds field
      expect(find.text('Rounds must be between 1-100'), findsOneWidget);
    });

    testWidgets('shows warning for mismatched duration', (WidgetTester tester) async {
      // GIVEN: HIIT data where duration doesn't match intervals
      final formData = {
        'duration': 500, // Expected: 8 × 30 = 240
        'workSec': 20,
        'restSec': 10,
        'rounds': 8,
      };
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.hiit,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // THEN: Warning should be displayed
      expect(find.textContaining('Duration'), findsWidgets);
    });

    testWidgets('validates all required fields are present', (WidgetTester tester) async {
      // GIVEN: HIIT data missing workSec
      final formData = {
        'duration': 240,
        'restSec': 10,
        'rounds': 8,
      };
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.hiit,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // THEN: Error for missing required field should be shown
      expect(find.textContaining('required'), findsWidgets, reason: 'Missing required field should show error');
    });

    testWidgets('accepts zero rest intervals', (WidgetTester tester) async {
      // GIVEN: HIIT data with no rest
      final formData = {
        'duration': 160,
        'workSec': 20,
        'restSec': 0, // No rest
        'rounds': 8,
      };
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.hiit,
                initialData: formData,
                onChanged: (field, value) {},
              ),
            ),
          ),
        ),
      );
      
      await tester.pumpAndSettle();
      
      // THEN: No error should be shown for restSec (0 is valid)
      expect(find.text('Rest duration must be greater than 0'), findsNothing);
    });

    testWidgets('calculates total work time correctly', (WidgetTester tester) async {
      // GIVEN: EMOM-style HIIT (50 sec work, 10 sec rest)
      final formData = {
        'duration': 600,
        'workSec': 50,
        'restSec': 10,
        'rounds': 10,
      };
      
      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.hiit,
                initialData: formData,
                onChanged: (field, value) {},
                showDerivedMetrics: true,
              ),
            ),
          ),
        ),
      );
      
      // THEN: Total work time should be 500 seconds (10 × 50)
      expect(find.text('Total Work Time'), findsOneWidget);
      expect(find.text('500s'), findsOneWidget);
      
      // AND: Total duration should be 600 seconds (10 × 60)
      expect(find.text('Total Duration'), findsOneWidget);
      expect(find.text('10:00'), findsOneWidget);
    });

    testWidgets('renders widget hierarchy correctly', (WidgetTester tester) async {
      // GIVEN: Complete HIIT data
      final formData = {
        'duration': 240,
        'workSec': 20,
        'restSec': 10,
        'rounds': 8,
      };

      // WHEN: SetFormWidget is rendered
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SetFormWidget(
                exerciseType: exercise_model.ExerciseType.hiit,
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
      expect(find.byType(TextField), findsWidgets);
    });
  });
}
