import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';
import 'package:fitly/main.dart' as app;

void main() {
  patrolTest('simple iOS test with video recording', (PatrolIntegrationTester $) async {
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
  expect(find.byType(MaterialApp), findsOneWidget);
  
  // Wait a bit to show the app is running
  await Future.delayed(const Duration(seconds: 2));
  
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
  
  // Final wait to complete the test
  await Future.delayed(const Duration(seconds: 2));
  
  print('✅ Simple integration test completed successfully!');
}
