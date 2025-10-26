import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';
import 'package:fitly/main.dart' as app;
import '../test/helpers/patrol_test_helpers.dart';
import '../test/config/patrol_config.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('Home Tab iOS Tests', () {
    patrolTest('home tab loads correctly', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      // Navigate to Home tab
      await PatrolTestHelpers.navigateToTab($, 'Home');
      
      // Verify key components are visible
      await PatrolTestHelpers.waitForAndVerifyWidget(
        $, 
        find.text('Home'),
        timeout: PatrolConfig.defaultTimeout,
      );
      
      // Take screenshot for visual verification
      await PatrolTestHelpers.takeScreenshot($, 'home_tab_loaded');
    });

    patrolTest('dashboard components are visible', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Home');
      
      // Check for Today's Progress section
      expect($('Today\'s Progress'), findsOneWidget);
      
      // Check for Active Streak
      expect($('Active Streak'), findsOneWidget);
      
      // Check for Performance Trends
      expect($('Performance Trends'), findsOneWidget);
      
      await PatrolTestHelpers.takeScreenshot($, 'home_dashboard_components');
    });

    patrolTest('pull-to-refresh functionality', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Home');
      
      // Test pull-to-refresh
      await PatrolTestHelpers.testPullToRefresh(
        $, 
        find.byType(RefreshIndicator),
      );
      
      // Wait for refresh to complete
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      await PatrolTestHelpers.takeScreenshot($, 'home_pull_to_refresh');
    });

    patrolTest('navigation to other tabs from home', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Home');
      
      // Test navigation to each tab
      final tabs = ['Workouts', 'Statistics', 'Settings'];
      
      for (final tab in tabs) {
        await PatrolTestHelpers.safeTap($, find.text(tab));
        await $.pumpAndSettle(PatrolConfig.uiUpdateWait);
        
        // Verify we're on the correct tab
        expect(find.text(tab), findsOneWidget);
        
        // Go back to home
        await PatrolTestHelpers.navigateToTab($, 'Home');
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'home_navigation_complete');
    });

    patrolTest('home tab performance', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      final stopwatch = Stopwatch()..start();
      
      await PatrolTestHelpers.navigateToTab($, 'Home');
      
      stopwatch.stop();
      final navigationTime = stopwatch.elapsedMilliseconds;
      
      print('Home tab navigation time: ${navigationTime}ms');
      expect(navigationTime, lessThan(PatrolConfig.maxNavigationTimeMs));
      
      await PatrolTestHelpers.takeScreenshot($, 'home_performance_test');
    });

    patrolTest('home tab scroll behavior', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Home');
      
      // Test scrolling if there's scrollable content
      final scrollableFinder = find.byType(Scrollable);
      
      if ($(scrollableFinder).exists) {
        final scrollStopwatch = Stopwatch()..start();
        
        // Scroll down
        await $.drag(scrollableFinder, const Offset(0, -300));
        await $.pumpAndSettle();
        
        // Scroll back up
        await $.drag(scrollableFinder, const Offset(0, 300));
        await $.pumpAndSettle();
        
        scrollStopwatch.stop();
        final scrollTime = scrollStopwatch.elapsedMilliseconds;
        
        print('Home tab scroll time: ${scrollTime}ms');
        expect(scrollTime, lessThan(PatrolConfig.maxScrollTimeMs));
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'home_scroll_test');
    });

    patrolTest('home tab error handling', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Home');
      
      // Test that the tab handles missing data gracefully
      // This would need to be implemented based on how your app handles errors
      
      // Look for error indicators
      final errorFinder = find.byType(ErrorWidget);
      if ($(errorFinder).exists) {
        // Take screenshot of error state
        await PatrolTestHelpers.takeScreenshot($, 'home_error_state');
        
        // Try to recover (maybe refresh)
        await PatrolTestHelpers.testPullToRefresh(
          $, 
          find.byType(RefreshIndicator),
        );
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'home_error_handling');
    });
  });
}
