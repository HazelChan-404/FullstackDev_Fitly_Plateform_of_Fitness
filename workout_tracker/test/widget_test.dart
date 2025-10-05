// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:workout_tracker/main.dart';

void main() {
  testWidgets('Splash screen displays correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: WorkoutTrackerApp(),
      ),
    );

    // Verify that splash screen elements are displayed
    expect(find.byIcon(Icons.fitness_center), findsOneWidget);
    expect(find.text('Workout Tracker'), findsOneWidget);
    expect(find.text('Track your fitness journey'), findsOneWidget);
  });
}
