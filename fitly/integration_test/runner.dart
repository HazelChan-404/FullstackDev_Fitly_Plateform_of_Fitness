import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';
import 'package:fitly/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  patrolTest('complete app flow on iOS with video recording', (PatrolIntegrationTester $) async {
    // Start the app
    app.main();
    await $.pumpAndSettle();
    
    // Wait for app to fully load
    await Future.delayed(const Duration(seconds: 3));
    
    // Test basic app functionality
    await _testBasicAppFlow($);
  });
}

Future<void> _testBasicAppFlow(PatrolIntegrationTester $) async {
  // Test app is loaded and responsive
  expect(find.text('Fitness Tracker'), findsOneWidget);
  
  // Test navigation through main tabs (if they exist)
  await _testTabNavigation($);
  
  // Test basic interactions
  await _testBasicInteractions($);
}

Future<void> _testTabNavigation(PatrolIntegrationTester $) async {
  // Look for common navigation elements
  final bottomNavFinder = find.byType(BottomNavigationBar);
  
  if (bottomNavFinder.evaluate().isNotEmpty) {
    final bottomNav = $.tester.widget<BottomNavigationBar>(bottomNavFinder);
    
    // Test tapping on different tabs
    for (int i = 0; i < bottomNav.items.length; i++) {
      await $.tap(bottomNavFinder);
      await $.pumpAndSettle();
      await Future.delayed(const Duration(seconds: 1));
    }
  }
}

Future<void> _testBasicInteractions(PatrolIntegrationTester $) async {
  // Look for buttons and interactable elements
  final buttons = find.byType(ElevatedButton);
  if (buttons.evaluate().isNotEmpty) {
    await $.tap(buttons.first);
    await $.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 1));
  }
  
  // Look for floating action buttons
  final fabs = find.byType(FloatingActionButton);
  if (fabs.evaluate().isNotEmpty) {
    await $.tap(fabs.first);
    await $.pumpAndSettle();
    await Future.delayed(const Duration(seconds: 1));
  }
}
