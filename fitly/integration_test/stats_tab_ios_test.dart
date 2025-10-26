import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';
import 'package:fitly/main.dart' as app;
import '../test/helpers/patrol_test_helpers.dart';
import '../test/config/patrol_config.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('Statistics Tab iOS Tests', () {
    patrolTest('statistics tab loads correctly', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      // Navigate to Statistics tab
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Verify key components are visible
      await PatrolTestHelpers.waitForAndVerifyWidget(
        $, 
        find.text('Statistics'),
        timeout: PatrolConfig.defaultTimeout,
      );
      
      // Take screenshot for visual verification
      await PatrolTestHelpers.takeScreenshot($, 'stats_tab_loaded');
    });

    patrolTest('statistics dashboard components', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Wait for statistics to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Check for Workout History section
      expect($('Workout History'), findsOneWidget);
      
      // Check for Personal Records
      expect($('Personal Records'), findsOneWidget);
      
      await PatrolTestHelpers.takeScreenshot($, 'stats_dashboard_components');
    });

    patrolTest('chart interactions and time periods', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Wait for charts to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Test time period selection
      final timePeriods = ['Week', 'Month', 'Year'];
      
      for (final period in timePeriods) {
        final periodFinder = find.text(period);
        if ($(periodFinder).exists) {
          await PatrolTestHelpers.safeTap($, periodFinder);
          await $.pumpAndSettle(PatrolConfig.uiUpdateWait);
          
          // Verify the period is selected (might have visual indicator)
          await PatrolTestHelpers.takeScreenshot($, 'stats_period_${period.toLowerCase()}');
          
          // Brief pause between selections
          await $.pump(const Duration(milliseconds: 500));
        }
      }
    });

    patrolTest('statistics chart interactions', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Wait for charts to render
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Look for chart widgets
      final chartFinder = find.byType(FlChart); // Assuming fl_chart is used
      final customChartFinder = find.byKey(const Key('stats_chart'));
      
      if ($(chartFinder).exists || $(customChartFinder).exists) {
        // Test chart interaction
        final targetFinder = $(chartFinder).exists ? chartFinder : customChartFinder;
        
        // Tap on chart area
        await $.tapAt(Offset(200, 200));
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'stats_chart_interaction');
      }
      
      // Test chart legend interactions
      final legendFinder = find.byKey(const Key('chart_legend'));
      if ($(legendFinder).exists) {
        await PatrolTestHelpers.safeTap($, legendFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'stats_legend_interaction');
      }
    });

    patrolTest('personal records section', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Scroll to Personal Records section
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      final personalRecordsFinder = find.text('Personal Records');
      if ($(personalRecordsFinder).exists) {
        // Scroll to make sure it's visible
        await $.dragUntilVisible(
          find.byType(Scrollable),
          personalRecordsFinder,
          const Offset(0, -200),
        );
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'stats_personal_records');
        
        // Test expanding personal records if possible
        final expandIconFinder = find.byIcon(Icons.expand_more);
        if ($(expandIconFinder).exists) {
          await PatrolTestHelpers.safeTap($, expandIconFinder);
          await $.pumpAndSettle();
          
          await PatrolTestHelpers.takeScreenshot($, 'stats_personal_records_expanded');
        }
      }
    });

    patrolTest('workout history list', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Wait for workout history to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      final workoutHistoryFinder = find.text('Workout History');
      if ($(workoutHistoryFinder).exists) {
        // Look for workout history list items
        final historyListFinder = find.byType(ListView);
        
        if ($(historyListFinder).exists) {
          // Test scrolling through history
          await PatrolTestHelpers.scrollAndFind(
            $, 
            historyListFinder, 
            find.byType(ListTile), // Assuming history items are ListTiles
          );
          
          await PatrolTestHelpers.takeScreenshot($, 'stats_workout_history');
          
          // Test tapping on a history item
          final firstHistoryItem = find.byType(ListTile).first;
          if ($(firstHistoryItem).exists) {
            await PatrolTestHelpers.safeTap($, firstHistoryItem);
            await $.pumpAndSettle();
            
            await PatrolTestHelpers.takeScreenshot($, 'stats_history_detail');
            
            // Go back
            await PatrolTestHelpers.testBackNavigation($);
          }
        }
      }
    });

    patrolTest('statistics tab performance', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      final stopwatch = Stopwatch()..start();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Wait for charts and data to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      stopwatch.stop();
      final navigationTime = stopwatch.elapsedMilliseconds;
      
      print('Statistics tab navigation time: ${navigationTime}ms');
      expect(navigationTime, lessThan(PatrolConfig.maxNavigationTimeMs));
      
      await PatrolTestHelpers.takeScreenshot($, 'stats_performance_test');
    });

    patrolTest('statistics tab scroll performance', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Wait for content to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      final scrollableFinder = find.byType(Scrollable);
      
      if ($(scrollableFinder).exists) {
        final scrollStopwatch = Stopwatch()..start();
        
        // Scroll down
        await $.drag(scrollableFinder, const Offset(0, -400));
        await $.pumpAndSettle();
        
        // Scroll up
        await $.drag(scrollableFinder, const Offset(0, 400));
        await $.pumpAndSettle();
        
        scrollStopwatch.stop();
        final scrollTime = scrollStopwatch.elapsedMilliseconds;
        
        print('Statistics tab scroll time: ${scrollTime}ms');
        expect(scrollTime, lessThan(PatrolConfig.maxScrollTimeMs));
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'stats_scroll_performance');
    });

    patrolTest('statistics empty state', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Wait for content to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Check for empty state indicators
      final emptyStateFinder = find.text('No workout data');
      final startWorkoutFinder = find.text('Start your first workout');
      
      if ($(emptyStateFinder).exists || $(startWorkoutFinder).exists) {
        await PatrolTestHelpers.takeScreenshot($, 'stats_empty_state');
        
        // Verify that navigation to workout tab is suggested
        final goToWorkoutsFinder = find.text('Go to Workouts');
        if ($(goToWorkoutsFinder).exists) {
          expect(goToWorkoutsFinder, findsOneWidget);
        }
      }
    });

    patrolTest('statistics export functionality', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Wait for content to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Look for export functionality
      final exportFinder = find.byIcon(Icons.share);
      final exportButtonFinder = find.text('Export');
      
      if ($(exportFinder).exists) {
        await PatrolTestHelpers.safeTap($, exportFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'stats_export_dialog');
        
        // Test back/cancel
        await PatrolTestHelpers.testBackNavigation($);
      } else if ($(exportButtonFinder).exists) {
        await PatrolTestHelpers.safeTap($, exportButtonFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'stats_export_options');
      }
    });

    patrolTest('statistics tab error handling', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Look for error indicators
      final errorFinder = find.byType(ErrorWidget);
      if ($(errorFinder).exists) {
        await PatrolTestHelpers.takeScreenshot($, 'stats_error_state');
        
        // Try recovery with refresh
        final refreshFinder = find.byType(RefreshIndicator);
        if ($(refreshFinder).exists) {
          await PatrolTestHelpers.testPullToRefresh($, refreshFinder);
        }
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'stats_error_handling');
    });

    patrolTest('statistics data refresh', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Statistics');
      
      // Wait for initial load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Test pull-to-refresh
      final refreshFinder = find.byType(RefreshIndicator);
      if ($(refreshFinder).exists) {
        await PatrolTestHelpers.testPullToRefresh($, refreshFinder);
        
        // Wait for refresh to complete
        await $.pumpAndSettle(PatrolConfig.pageLoadWait);
        
        await PatrolTestHelpers.takeScreenshot($, 'stats_refreshed_data');
      }
    });
  });
}
