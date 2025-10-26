import 'package:flutter/material.dart';
import 'package:patrol/patrol.dart';

class PatrolTestHelpers {
  static Future<void> waitForAppLoad(PatrolIntegrationTester $) async {
    await $.pumpAndSettle(const Duration(seconds: 3));
  }

  static Future<void> navigateToTab(PatrolIntegrationTester $, String tabName) async {
    await $.waitAndTap(find.text(tabName));
    await $.pumpAndSettle();
  }

  static Future<void> testTabNavigation(PatrolIntegrationTester $) async {
    final tabs = ['Home', 'Workouts', 'Statistics', 'Settings'];
    
    for (final tab in tabs) {
      await navigateToTab($, tab);
      expect(find.text(tab), findsOneWidget);
    }
  }

  static Future<void> takeScreenshot(PatrolIntegrationTester $, String name) async {
    final screenshot = await $.takeScreenshot();
    await screenshot.save('test_screenshots/ios_${name}_${DateTime.now().millisecondsSinceEpoch}.png');
  }

  static Future<void> waitForAndVerifyWidget(
    PatrolIntegrationTester $, 
    Finder finder, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    await $.waitUntilVisible(finder, timeout: timeout);
    expect(finder, findsOneWidget);
  }

  static Future<void> safeTap(
    PatrolIntegrationTester $, 
    Finder finder, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    await $.waitUntilVisible(finder, timeout: timeout);
    await $.waitAndTap(finder);
    await $.pumpAndSettle();
  }

  static Future<void> testPullToRefresh(
    PatrolIntegrationTester $, 
    Finder refreshIndicator,
  ) async {
    await $.drag(refreshIndicator, const Offset(0, 300));
    await $.pumpAndSettle();
  }

  static Future<void> scrollAndFind(
    PatrolIntegrationTester $,
    Finder scrollableWidget,
    Finder targetWidget,
  ) async {
    // Keep scrolling until the target widget is found or max attempts reached
    int attempts = 0;
    const maxAttempts = 10;
    
    while (attempts < maxAttempts) {
      if ($(targetWidget).exists) {
        break;
      }
      
      await $.drag(scrollableWidget, const Offset(0, -200));
      await $.pumpAndSettle();
      attempts++;
    }
    
    expect(targetWidget, findsOneWidget);
  }

  static Future<void> testBackNavigation(
    PatrolIntegrationTester $,
  ) async {
    // Look for back button or arrow
    final backFinder = find.byIcon(Icons.arrow_back);
    if ($(backFinder).exists) {
      await $.waitAndTap(backFinder);
      await $.pumpAndSettle();
    }
  }

  static Future<void> verifyToastMessage(
    PatrolIntegrationTester $,
    String expectedMessage,
  ) async {
    // Wait for a brief moment for toast to appear
    await $.pump(const Duration(milliseconds: 500));
    
    // Note: Toast messages can be tricky to test with Patrol
    // This is a placeholder for toast verification logic
    // You might need to use custom implementations based on your toast library
  }
}
