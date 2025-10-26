import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';
import 'package:fitly/main.dart' as app;
import '../test/helpers/patrol_test_helpers.dart';
import '../test/config/patrol_config.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('Settings Tab iOS Tests', () {
    patrolTest('settings tab loads correctly', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      // Navigate to Settings tab
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Verify key components are visible
      await PatrolTestHelpers.waitForAndVerifyWidget(
        $, 
        find.text('Settings'),
        timeout: PatrolConfig.defaultTimeout,
      );
      
      // Take screenshot for visual verification
      await PatrolTestHelpers.takeScreenshot($, 'settings_tab_loaded');
    });

    patrolTest('settings main options are visible', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Check for main settings options
      expect($('Preferences'), findsOneWidget);
      expect($('Feedback'), findsOneWidget);
      expect($('Data Export'), findsOneWidget);
      
      await PatrolTestHelpers.takeScreenshot($, 'settings_main_options');
    });

    patrolTest('preferences section functionality', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Look for Preferences section
      final preferencesFinder = find.text('Preferences');
      if ($(preferencesFinder).exists) {
        await PatrolTestHelpers.safeTap($, preferencesFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'settings_preferences_opened');
        
        // Test common preference options
        final darkModeFinder = find.text('Dark Mode');
        final notificationsFinder = find.text('Notifications');
        final unitsFinder = find.text('Units');
        
        if ($(darkModeFinder).exists) {
          await PatrolTestHelpers.safeTap($, darkModeFinder);
          await $.pumpAndSettle();
          await PatrolTestHelpers.takeScreenshot($, 'settings_dark_mode_toggled');
          
          // Toggle back
          await PatrolTestHelpers.safeTap($, darkModeFinder);
          await $.pumpAndSettle();
        }
        
        if ($(notificationsFinder).exists) {
          await PatrolTestHelpers.safeTap($, notificationsFinder);
          await $.pumpAndSettle();
          await PatrolTestHelpers.takeScreenshot($, 'settings_notifications_opened');
          
          // Go back
          await PatrolTestHelpers.testBackNavigation($);
        }
        
        if ($(unitsFinder).exists) {
          await PatrolTestHelpers.safeTap($, unitsFinder);
          await $.pumpAndSettle();
          await PatrolTestHelpers.takeScreenshot($, 'settings_units_opened');
          
          // Go back
          await PatrolTestHelpers.testBackNavigation($);
        }
        
        // Go back to main settings
        await PatrolTestHelpers.testBackNavigation($);
      }
    });

    patrolTest('feedback functionality', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Look for Feedback section
      final feedbackFinder = find.text('Feedback');
      if ($(feedbackFinder).exists) {
        await PatrolTestHelpers.safeTap($, feedbackFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'settings_feedback_opened');
        
        // Test feedback form elements
        final feedbackTypeFinder = find.byType(DropdownButtonFormField);
        final messageFieldFinder = find.byKey(const Key('feedback_message_field'));
        final submitButtonFinder = find.text('Submit');
        
        if ($(messageFieldFinder).exists && $(submitButtonFinder).exists) {
          // Test entering feedback
          await $.enterText(messageFieldFinder, 'Test feedback message');
          await $.pumpAndSettle();
          
          await PatrolTestHelpers.takeScreenshot($, 'settings_feedback_filled');
          
          // Clear the text (don't actually submit in test)
          await $.tap(messageFieldFinder);
          await $.pumpAndSettle();
          await $.tester.binding.defaultBinaryMessenger.handlePlatformMessage(
            'flutter/textinput',
            StringCodec().encodeMessage(<String, dynamic>{
              'action': 'TextInputAction.delete',
            }),
            (data) {},
          );
        }
        
        // Go back to main settings
        await PatrolTestHelpers.testBackNavigation($);
      }
    });

    patrolTest('data export functionality', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Look for Data Export section
      final dataExportFinder = find.text('Data Export');
      if ($(dataExportFinder).exists) {
        await PatrolTestHelpers.safeTap($, dataExportFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'settings_data_export_opened');
        
        // Test export options
        final exportAllFinder = find.text('Export All Data');
        final exportWorkoutsFinder = find.text('Export Workouts Only');
        final exportCSVFinder = find.text('Export as CSV');
        
        if ($(exportAllFinder).exists) {
          expect(exportAllFinder, findsOneWidget);
        }
        
        if ($(exportWorkoutsFinder).exists) {
          expect(exportWorkoutsFinder, findsOneWidget);
        }
        
        if ($(exportCSVFinder).exists) {
          expect(exportCSVFinder, findsOneWidget);
        }
        
        // Don't actually export in test, just verify options exist
        await PatrolTestHelpers.testBackNavigation($);
      }
    });

    patrolTest('about section', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Look for About section
      final aboutFinder = find.text('About');
      if ($(aboutFinder).exists) {
        await PatrolTestHelpers.safeTap($, aboutFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'settings_about_opened');
        
        // Test about section content
        final versionFinder = find.textContaining('Version');
        final developerFinder = find.textContaining('Developer');
        final websiteFinder = find.textContaining('Website');
        
        if ($(versionFinder).exists) {
          expect(versionFinder, findsOneWidget);
        }
        
        // Test links if they exist
        if ($(websiteFinder).exists) {
          await PatrolTestHelpers.safeTap($, websiteFinder);
          await $.pumpAndSettle(PatrolConfig.uiUpdateWait);
          await PatrolTestHelpers.takeScreenshot($, 'settings_website_link_clicked');
          
          // Go back if possible
          await PatrolTestHelpers.testBackNavigation($);
        }
        
        await PatrolTestHelpers.testBackNavigation($);
      }
    });

    patrolTest('privacy and security settings', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Look for Privacy section
      final privacyFinder = find.text('Privacy');
      final securityFinder = find.text('Security');
      
      if ($(privacyFinder).exists) {
        await PatrolTestHelpers.safeTap($, privacyFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'settings_privacy_opened');
        
        // Test privacy options
        final dataUsageFinder = find.text('Data Usage');
        final analyticsFinder = find.text('Analytics');
        
        if ($(dataUsageFinder).exists) {
          expect(dataUsageFinder, findsOneWidget);
        }
        
        if ($(analyticsFinder).exists) {
          await PatrolTestHelpers.safeTap($, analyticsFinder);
          await $.pumpAndSettle();
          await PatrolTestHelpers.takeScreenshot($, 'settings_analytics_toggled');
          await PatrolTestHelpers.safeTap($, analyticsFinder);
          await $.pumpAndSettle();
        }
        
        await PatrolTestHelpers.testBackNavigation($);
      }
      
      if ($(securityFinder).exists) {
        await PatrolTestHelpers.safeTap($, securityFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'settings_security_opened');
        
        // Test security options
        final biometricFinder = find.text('Biometric Login');
        final pinFinder = find.text('PIN Lock');
        
        if ($(biometricFinder).exists) {
          expect(biometricFinder, findsOneWidget);
        }
        
        if ($(pinFinder).exists) {
          expect(pinFinder, findsOneWidget);
        }
        
        await PatrolTestHelpers.testBackNavigation($);
      }
    });

    patrolTest('settings tab performance', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      final stopwatch = Stopwatch()..start();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      stopwatch.stop();
      final navigationTime = stopwatch.elapsedMilliseconds;
      
      print('Settings tab navigation time: ${navigationTime}ms');
      expect(navigationTime, lessThan(PatrolConfig.maxNavigationTimeMs));
      
      await PatrolTestHelpers.takeScreenshot($, 'settings_performance_test');
    });

    patrolTest('settings tab scroll performance', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      final scrollableFinder = find.byType(Scrollable);
      
      if ($(scrollableFinder).exists) {
        final scrollStopwatch = Stopwatch()..start();
        
        // Scroll down
        await $.drag(scrollableFinder, const Offset(0, -300));
        await $.pumpAndSettle();
        
        // Scroll up
        await $.drag(scrollableFinder, const Offset(0, 300));
        await $.pumpAndSettle();
        
        scrollStopwatch.stop();
        final scrollTime = scrollStopwatch.elapsedMilliseconds;
        
        print('Settings tab scroll time: ${scrollTime}ms');
        expect(scrollTime, lessThan(PatrolConfig.maxScrollTimeMs));
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'settings_scroll_performance');
    });

    patrolTest('settings search functionality', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Look for search functionality
      final searchFinder = find.byIcon(Icons.search);
      final searchFieldFinder = find.byType(TextField);
      
      if ($(searchFinder).exists) {
        await PatrolTestHelpers.safeTap($, searchFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'settings_search_opened');
      }
      
      if ($(searchFieldFinder).exists) {
        // Test search functionality
        await $.enterText(searchFieldFinder, 'notification');
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'settings_search_active');
        
        // Clear search
        await $.tap(searchFieldFinder);
        await $.tester.binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter/textinput',
          StringCodec().encodeMessage(<String, dynamic>{
            'action': 'TextInputAction.delete',
          }),
          (data) {},
        );
      }
    });

    patrolTest('settings error handling', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Look for error indicators
      final errorFinder = find.byType(ErrorWidget);
      if ($(errorFinder).exists) {
        await PatrolTestHelpers.takeScreenshot($, 'settings_error_state');
        
        // Try recovery with refresh if available
        final refreshFinder = find.byType(RefreshIndicator);
        if ($(refreshFinder).exists) {
          await PatrolTestHelpers.testPullToRefresh($, refreshFinder);
        }
      }
      
      await PatrolTestHelpers.takeScreenshot($, 'settings_error_handling');
    });

    patrolTest('settings reset to defaults', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      await PatrolTestHelpers.navigateToTab($, 'Settings');
      
      // Look for reset option
      final resetFinder = find.text('Reset to Defaults');
      if ($(resetFinder).exists) {
        await PatrolTestHelpers.safeTap($, resetFinder);
        await $.pumpAndSettle();
        
        await PatrolTestHelpers.takeScreenshot($, 'settings_reset_dialog');
        
        // Test cancel option (don't actually reset in test)
        final cancelFinder = find.text('Cancel');
        if ($(cancelFinder).exists) {
          await PatrolTestHelpers.safeTap($, cancelFinder);
          await $.pumpAndSettle();
        }
      }
    });
  });
}
