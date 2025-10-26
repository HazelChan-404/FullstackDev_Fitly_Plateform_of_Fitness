import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';
import 'package:fitly/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('iOS Platform Specific Tests', () {
    patrolTest('iOS-specific features and interactions', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      // Test iOS-specific gestures
      await _testSwipeGestures($);
      await _testNativeiOSFeatures($);
      await _testInterfaceOrientation($);
    });
    
    patrolTest('iOS performance and memory', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      // Test performance on iOS
      await _testAppStartupPerformance($);
      await _testMemoryUsage($);
      await _testScrollingPerformance($);
    });
  });
}

Future<void> _testSwipeGestures(PatrolIntegrationTester $) async {
  // Test swipe navigation between tabs
  await $.drag(find.byType(TabBarView), const Offset(-300, 0));
  await $.pumpAndSettle();
  
  // Verify tab switched
  expect($('Workouts'), findsOneWidget);
  
  // Swipe back
  await $.drag(find.byType(TabBarView), const Offset(300, 0));
  await $.pumpAndSettle();
  
  expect($('Home'), findsOneWidget);
}

Future<void> _testNativeiOSFeatures(PatrolIntegrationTester $) async {
  // Test iOS share functionality
  await $.waitAndTap(find.byIcon(Icons.share));
  await $.pumpAndSettle();
  
  // Test iOS navigation
  await $.waitAndTap(find.byIcon(Icons.arrow_back));
  await $.pumpAndSettle();
}

Future<void> _testInterfaceOrientation(PatrolIntegrationTester $) async {
  // Test rotation (if supported)
  // This would require additional configuration
  await $.pumpAndSettle();
}

Future<void> _testAppStartupPerformance(PatrolIntegrationTester $) async {
  final stopwatch = Stopwatch()..start();
  
  await $.pumpWidget(const app.MyApp());
  await $.pumpAndSettle();
  
  stopwatch.stop();
  print('App startup time: ${stopwatch.elapsedMilliseconds}ms');
  expect(stopwatch.elapsedMilliseconds, lessThan(3000));
}

Future<void> _testMemoryUsage(PatrolIntegrationTester $) async {
  // Navigate through all tabs to test memory
  for (int i = 0; i < 5; i++) {
    await $.waitAndTap(find.text('Home'));
    await $.pumpAndSettle();
    
    await $.waitAndTap(find.text('Workouts'));
    await $.pumpAndSettle();
    
    await $.waitAndTap(find.text('Statistics'));
    await $.pumpAndSettle();
    
    await $.waitAndTap(find.text('Settings'));
    await $.pumpAndSettle();
  }
}

Future<void> _testScrollingPerformance(PatrolIntegrationTester $) async {
  // Test scrolling performance on long lists
  await $.waitAndTap(find.text('Workouts'));
  await $.pumpAndSettle();
  
  final stopwatch = Stopwatch()..start();
  
  await $.drag(find.byType(ListView), const Offset(0, -1000));
  await $.pumpAndSettle();
  
  stopwatch.stop();
  print('Scroll time: ${stopwatch.elapsedMilliseconds}ms');
  expect(stopwatch.elapsedMilliseconds, lessThan(500));
}
