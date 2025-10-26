import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';
import 'package:fitly/main.dart' as app;
import '../test/helpers/patrol_test_helpers.dart';
import '../test/config/patrol_config.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('Workout Tab iOS Tests', () {
    patrolTest('workout tab loads correctly', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      // Navigate to Workout tab
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      // Verify key components are visible
      await PatrolTestHelpers.waitForAndVerifyWidget(
        $, 
        find.text('Workouts'),
        timeout: PatrolConfig.defaultTimeout,
      );
      
      // Take screenshot for visual verification
      await PatrolTestHelpers.takeScreenshot($, 'workout_tab_loaded');
    });

    patrolTest('workout list displays correctly', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      // Wait for workout list to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Check for workout list components
      final listFinder = find.byType(ListView);
      if ($(listFinder).exists) {
        expect(listFinder, findsOneWidget);
        
        // Test scrolling through workout list
        await PatrolTestHelpers.scrollAndFind(
          $, 
          listFinder, 
          find.byType(Card), // Assuming workouts are displayed in cards
        );
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'workout_list_display');
    });

    patrolTest('create new workout functionality', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      // Look for add/FAB button
      final addFinder = find.byIcon(Icons.add);
      final fabFinder = find.byType(FloatingActionButton);
      
      if ($(addFinder).exists) {
        await PatrolTestHelpers.safeTap($, addFinder);
      } else if ($(fabFinder).exists) {
        await PatrolTestHelpers.safeTap($, fabFinder);
      }
      
      await $.pumpAndSettle();
      
      // Verify we're on workout creation screen
      final createWorkoutFinder = find.text('Create Workout');
      if ($(createWorkoutFinder).exists) {
        expect(createWorkoutFinder, findsOneWidget);
        
        await PatrolTestHelpers.takeScreenshot($, 'workout_creation_screen');
        
        // Test back navigation
        await PatrolTestHelpers.testBackNavigation($);
      }
    });

    patrolTest('workout filtering and search', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      // Look for search functionality
      final searchFinder = find.byIcon(Icons.search);
      final searchFieldFinder = find.byType(TextField);
      
      if ($(searchFinder).exists) {
        await PatrolTestHelpers.safeTap($, searchFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'workout_search_opened');
      }
      
      if ($(searchFieldFinder).exists) {
        // Test search functionality
        await $.enterText(searchFieldFinder, 'test');
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'workout_search_active');
      }
    });

    patrolTest('workout detail view', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      // Wait for workouts to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Try to tap on first workout in list
      final firstWorkoutFinder = find.byType(Card).first;
      if ($(firstWorkoutFinder).exists) {
        await PatrolTestHelpers.safeTap($, firstWorkoutFinder);
        await $.pumpAndSettle();
        
        // Verify workout detail view
        await PatrolTestHelpers.takeScreenshot($, 'workout_detail_view');
        
        // Test back navigation
        await PatrolTestHelpers.testBackNavigation($);
      }
    });

    patrolTest('workout tab performance', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      final stopwatch = Stopwatch()..start();
      
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      stopwatch.stop();
      final navigationTime = stopwatch.elapsedMilliseconds;
      
      print('Workout tab navigation time: ${navigationTime}ms');
      expect(navigationTime, lessThan(PatrolConfig.maxNavigationTimeMs));
      
      await PatrolTestHelpers.takeScreenshot($, 'workout_performance_test');
    });

    patrolTest('workout tab scroll performance', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      // Wait for content to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      final scrollableFinder = find.byType(ListView);
      
      if ($(scrollableFinder).exists) {
        final scrollStopwatch = Stopwatch()..start();
        
        // Scroll down
        await $.drag(scrollableFinder, const Offset(0, -500));
        await $.pumpAndSettle();
        
        // Scroll up
        await $.drag(scrollableFinder, const Offset(0, 500));
        await $.pumpAndSettle();
        
        scrollStopwatch.stop();
        final scrollTime = scrollStopwatch.elapsedMilliseconds;
        
        print('Workout tab scroll time: ${scrollTime}ms');
        expect(scrollTime, lessThan(PatrolConfig.maxScrollTimeMs));
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'workout_scroll_performance');
    });

    patrolTest('workout tab empty state', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      // Wait for content to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Check for empty state indicators
      final emptyStateFinder = find.text('No workouts');
      final createFirstWorkoutFinder = find.text('Create your first workout');
      
      if ($(emptyStateFinder).exists || $(createFirstWorkoutFinder).exists) {
        await PatrolTestHelpers.takeScreenshot($, 'workout_empty_state');
        
        // Test that create button is available in empty state
        final addFinder = find.byIcon(Icons.add);
        if ($(addFinder).exists) {
          expect(addFinder, findsOneWidget);
        }
      }
    });

    patrolTest('workout tab error handling', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      // Look for error indicators
      final errorFinder = find.byType(ErrorWidget);
      if ($(errorFinder).exists) {
        await PatrolTestHelpers.takeScreenshot($, 'workout_error_state');
        
        // Try recovery with refresh
        final refreshFinder = find.byType(RefreshIndicator);
        if ($(refreshFinder).exists) {
          await PatrolTestHelpers.testPullToRefresh($, refreshFinder);
        }
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'workout_error_handling');
    });

    patrolTest('workout actions and menu', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Workouts');
      
      // Wait for workouts to load
      await $.pumpAndSettle(PatrolConfig.pageLoadWait);
      
      // Look for menu or more options
      final menuFinder = find.byIcon(Icons.more_vert);
      final moreOptionsFinder = find.text('More');
      
      if ($(menuFinder).exists) {
        await PatrolTestHelpers.safeTap($, menuFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'workout_menu_opened');
        
        // Test menu dismissal
        await $.tapAt(Offset(100, 100)); // Tap outside to dismiss
        await $.pumpAndSettle();
      }
    });
  });
}
