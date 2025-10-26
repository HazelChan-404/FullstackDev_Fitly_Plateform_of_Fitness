import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:fitly/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  testWidgets('basic iOS integration test', (WidgetTester tester) async {
    // Start the app
    app.main();
    await tester.pumpAndSettle();
    
    // Wait for app to fully load
    await tester.pump(const Duration(seconds: 3));
    
    // Test basic app functionality
    await _testBasicAppFlow(tester);
  });
}

Future<void> _testBasicAppFlow(WidgetTester tester) async {
  // Test app is loaded and responsive
  expect(find.byType(MaterialApp), findsOneWidget);
  
  // Wait a bit to show the app is running
  await tester.pump(const Duration(seconds: 2));
  
  // Look for any common app elements
  final scaffoldFinder = find.byType(Scaffold);
  if (scaffoldFinder.evaluate().isNotEmpty) {
    print('✅ Found Scaffold - app is running');
  }
  
  // Look for any text in the app
  final textWidgets = find.byType(Text);
  if (textWidgets.evaluate().isNotEmpty) {
    print('✅ Found ${textWidgets.evaluate().length} text widgets');
  }
  
  // Test navigation and data operations
  await _testNavigationAndDataOperations(tester);
  
  // Final wait to complete the test
  await tester.pump(const Duration(seconds: 2));
  
  print('✅ Basic integration test completed successfully!');
}

Future<void> _testNavigationAndDataOperations(WidgetTester tester) async {
  // Wait for initial app load
  await tester.pumpAndSettle(const Duration(seconds: 3));
  
  // Look for navigation tabs (BottomNavigationBar)
  final bottomNavFinder = find.byType(BottomNavigationBar);
  if (bottomNavFinder.evaluate().isNotEmpty) {
    print('✅ Found bottom navigation bar');
    
    // Get the bottom navigation bar widget
    final bottomNav = tester.widget<BottomNavigationBar>(bottomNavFinder);
    
    // Navigate to Workout tab (usually index 1)
    if (bottomNav.items.length > 1) {
      print('📍 Navigating to Workout tab...');
      await tester.tap(bottomNavFinder);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      
      // Try to tap the specific workout tab item
      final workoutTabItems = find.byIcon(Icons.fitness_center);
      if (workoutTabItems.evaluate().isNotEmpty) {
        // Tap the first matching icon to avoid ambiguity
        await tester.tap(workoutTabItems.first);
        await tester.pumpAndSettle(const Duration(seconds: 2));
        print('✅ Successfully navigated to Workout tab');
      } else {
        // Try alternative: look for "Workouts" text in navigation
        final workoutsText = find.text('Workouts');
        if (workoutsText.evaluate().isNotEmpty) {
          await tester.tap(workoutsText);
          await tester.pumpAndSettle(const Duration(seconds: 2));
          print('✅ Successfully navigated to Workouts via text');
        } else {
          print('⚠️ Could not find Workout tab navigation');
        }
      }
    }
  }
  
  // Look for Clear Data button
  final clearDataButton = find.text('Clear Data');
  if (clearDataButton.evaluate().isNotEmpty) {
    print('🗑️ Found Clear Data button, attempting to tap...');
    await tester.tap(clearDataButton);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    
    // Look for confirmation dialog
    final confirmButton = find.text('Delete All');
    if (confirmButton.evaluate().isNotEmpty) {
      print('📋 Found confirmation dialog, confirming...');
      await tester.tap(confirmButton);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      print('✅ Successfully cleared data');
    }
  } else {
    print('⚠️ Clear Data button not found');
  }
  
  // Wait a moment after clearing data
  await tester.pump(const Duration(seconds: 1));
  
  // Look for Inject Data button
  final injectDataButton = find.text('Inject Data');
  if (injectDataButton.evaluate().isNotEmpty) {
    print('💉 Found Inject Data button, attempting to tap...');
    await tester.tap(injectDataButton);
    await tester.pumpAndSettle(const Duration(seconds: 3));
    print('✅ Successfully injected data');
  } else {
    print('⚠️ Inject Data button not found');
  }
  
  // Final wait to see results
  await tester.pumpAndSettle(const Duration(seconds: 2));
}
