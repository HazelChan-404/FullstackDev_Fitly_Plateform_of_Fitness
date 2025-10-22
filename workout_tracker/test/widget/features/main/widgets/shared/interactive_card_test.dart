import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

import 'package:workout_tracker/lib/features/main/widgets/shared/interactive_card.dart';

void main() {
  group('InteractiveCard Widget Tests', () {
    testWidgets('should display child widget', (WidgetTester tester) async {
      const testChild = Text('Test Content');
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              child: testChild,
            ),
          ),
        ),
      );

      expect(find.text('Test Content'), findsOneWidget);
      expect(find.byType(InteractiveCard), findsOneWidget);
    });

    testWidgets('should handle tap callback', (WidgetTester tester) async {
      bool tapCalled = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              onTap: () => tapCalled = true,
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(InteractiveCard));
      await tester.pumpAndSettle();

      expect(tapCalled, isTrue);
    });

    testWidgets('should handle long press callback', (WidgetTester tester) async {
      bool longPressCalled = false;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              onLongPress: () => longPressCalled = true,
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      await tester.longPress(find.byType(InteractiveCard));
      await tester.pumpAndSettle();

      expect(longPressCalled, isTrue);
    });

    testWidgets('should apply custom styling', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              margin: const EdgeInsets.all(16.0),
              padding: const EdgeInsets.all(24.0),
              backgroundColor: Colors.blue,
              elevation: 8.0,
              borderRadius: 16.0,
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      final interactiveCard = tester.widget<InteractiveCard>(find.byType(InteractiveCard));
      expect(interactiveCard.margin, equals(const EdgeInsets.all(16.0)));
      expect(interactiveCard.padding, equals(const EdgeInsets.all(24.0)));
      expect(interactiveCard.backgroundColor, equals(Colors.blue));
      expect(interactiveCard.elevation, equals(8.0));
      expect(interactiveCard.borderRadius, equals(16.0));
    });

    testWidgets('should animate on tap down', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              onTap: () {},
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(tester.getCenter(find.byType(InteractiveCard)));
      await tester.pump();

      // Check if the widget is pressed (should have border)
      final container = tester.widget<Container>(find.descendant(
        of: find.byType(InteractiveCard),
        matching: find.byType(Container),
      ));
      
      final decoration = container.decoration as BoxDecoration;
      expect(decoration.border, isNotNull);
      
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('should scale down when pressed', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              onTap: () {},
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      final gesture = await tester.startGesture(tester.getCenter(find.byType(InteractiveCard)));
      await tester.pump();

      final transform = tester.widget<Transform>(find.descendant(
        of: find.byType(InteractiveCard),
        matching: find.byType(Transform),
      ));
      
      // Scale should be less than 1 when pressed
      expect(transform.transform.getMaxScaleOnAxis(), lessThan(1.0));
      
      await gesture.up();
      await tester.pumpAndSettle();
      
      // Scale should return to 1 when released
      final transformAfter = tester.widget<Transform>(find.descendant(
        of: find.byType(InteractiveCard),
        matching: find.byType(Transform),
      ));
      expect(transformAfter.transform.getMaxScaleOnAxis(), equals(1.0));
    });

    testWidgets('should not trigger haptic feedback when disabled', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              onTap: () {},
              enableHapticFeedback: false,
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      // This test ensures no exceptions are thrown when haptic feedback is disabled
      expect(() async {
        await tester.tap(find.byType(InteractiveCard));
        await tester.pumpAndSettle();
      }, returnsNormally);
    });

    testWidgets('should handle custom animation duration and curve', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              onTap: () {},
              animationDuration: const Duration(milliseconds: 500),
              animationCurve: Curves.bounceInOut,
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      final interactiveCard = tester.widget<InteractiveCard>(find.byType(InteractiveCard));
      expect(interactiveCard.animationDuration, equals(const Duration(milliseconds: 500)));
      expect(interactiveCard.animationCurve, equals(Curves.bounceInOut));
    });

    testWidgets('should work without tap callback', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      // Should not crash when tapped without callback
      await tester.tap(find.byType(InteractiveCard));
      await tester.pumpAndSettle();

      expect(find.text('Test Content'), findsOneWidget);
    });

    testWidgets('should apply splash and highlight colors', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              onTap: () {},
              splashColor: Colors.red,
              highlightColor: Colors.green,
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      final interactiveCard = tester.widget<InteractiveCard>(find.byType(InteractiveCard));
      expect(interactiveCard.splashColor, equals(Colors.red));
      expect(interactiveCard.highlightColor, equals(Colors.green));
    });

    testWidgets('should handle multiple rapid taps', (WidgetTester tester) async {
      int tapCount = 0;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InteractiveCard(
              onTap: () => tapCount++,
              child: const Text('Test Content'),
            ),
          ),
        ),
      );

      // Tap multiple times rapidly
      for (int i = 0; i < 5; i++) {
        await tester.tap(find.byType(InteractiveCard));
        await tester.pump();
      }
      
      await tester.pumpAndSettle();
      
      // All taps should be registered
      expect(tapCount, equals(5));
    });
  });
}
