import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:workout_tracker/main.dart';

/// Integration test for feedback submission with screenshots
///
/// This test validates the complete feedback submission flow
/// including screenshot capture and rate limiting
///
/// Note: This test is expected to FAIL until feedback system is implemented
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Feedback Submission Integration Test', () {
    testWidgets('should navigate to feedback screen and submit basic feedback', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Act - Navigate to feedback screen
      await tester.tap(find.byIcon(Icons.feedback));
      await tester.pumpAndSettle();

      // Assert - Should show feedback form
      expect(find.text('Send Feedback'), findsOneWidget);
      expect(find.text('Help us improve the app'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget); // Feedback content field
      expect(find.text('Bug Report'), findsOneWidget); // Feedback type
      expect(find.text('Feature Request'), findsOneWidget);
      expect(find.text('General'), findsOneWidget);
      expect(find.text('UI/UX'), findsOneWidget);

      // Act - Fill out feedback form
      await tester.enterText(find.byType(TextField), 'The app works great! Love the interface.');
      await tester.pumpAndSettle();

      await tester.tap(find.text('General'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Submit Feedback'));
      await tester.pumpAndSettle();

      // Assert - Should show success message
      expect(find.text('Feedback Submitted!'), findsOneWidget);
      expect(find.text('Thank you for helping us improve'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);

      // Act - Close success dialog
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Assert - Should return to previous screen
      expect(find.text('Send Feedback'), findsNothing);
    });

    testWidgets('should capture and attach screenshots to feedback', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.byIcon(Icons.feedback));
      await tester.pumpAndSettle();

      // Act - Add screenshot to feedback
      await tester.tap(find.text('Add Screenshot'));
      await tester.pumpAndSettle();

      // Should show screenshot options
      expect(find.text('Take Screenshot'), findsOneWidget);
      expect(find.text('Choose from Gallery'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      // Simulate taking screenshot
      await tester.tap(find.text('Take Screenshot'));
      await tester.pumpAndSettle();

      // Mock screenshot capture (in real test, this would capture screen)
      await tester.pumpAndSettle(const Duration(seconds: 1));

      // Assert - Should show screenshot preview
      expect(find.text('Screenshot Added'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Remove Screenshot'), findsOneWidget);

      // Fill out rest of form
      await tester.enterText(find.byType(TextField), 'Found a bug in the timer');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bug Report'));
      await tester.pumpAndSettle();

      // Submit feedback with screenshot
      await tester.tap(find.text('Submit Feedback'));
      await tester.pumpAndSettle();

      // Assert - Should show upload progress
      expect(find.text('Uploading feedback...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // After upload completes
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.text('Feedback Submitted!'), findsOneWidget);
    });

    testWidgets('should validate feedback form inputs', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.byIcon(Icons.feedback));
      await tester.pumpAndSettle();

      // Act - Try to submit empty feedback
      await tester.tap(find.text('Submit Feedback'));
      await tester.pumpAndSettle();

      // Assert - Should show validation error
      expect(find.text('Please enter your feedback'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);

      // Act - Dismiss error and add minimal content
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Test');
      await tester.pumpAndSettle();

      // Act - Submit without selecting type
      await tester.tap(find.text('Submit Feedback'));
      await tester.pumpAndSettle();

      // Assert - Should auto-select default type
      expect(find.text('Feedback Submitted!'), findsOneWidget);
    });

    testWidgets('should implement rate limiting for feedback submissions', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.byIcon(Icons.feedback));
      await tester.pumpAndSettle();

      // Act - Submit multiple feedback entries quickly
      for (int i = 0; i < 5; i++) {
        await tester.enterText(find.byType(TextField), 'Feedback $i');
        await tester.pumpAndSettle();
        await tester.tap(find.text('General'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Submit Feedback'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();

        // Navigate back to feedback screen
        await tester.tap(find.byIcon(Icons.feedback));
        await tester.pumpAndSettle();
      }

      // Act - Try to exceed rate limit (11th submission)
      await tester.enterText(find.byType(TextField), 'This should be rate limited');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Feedback'));
      await tester.pumpAndSettle();

      // Assert - Should show rate limit message
      expect(find.text('Rate Limit Exceeded'), findsOneWidget);
      expect(find.text('You can only submit 10 feedback messages per day'), findsOneWidget);
      expect(find.text('OK'), findsOneWidget);

      // Check remaining submissions count
      expect(find.text('0 submissions remaining today'), findsOneWidget);
    });

    testWidgets('should handle feedback submission failures gracefully', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.byIcon(Icons.feedback));
      await tester.pumpAndSettle();

      // Act - Submit feedback with network error (simulated)
      await tester.enterText(find.byType(TextField), 'This will fail due to network error');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bug Report'));
      await tester.pumpAndSettle();

      // Simulate network failure during submission
      await tester.tap(find.text('Submit Feedback'));
      await tester.pumpAndSettle();

      // Assert - Should show error message
      expect(find.text('Submission Failed'), findsOneWidget);
      expect(find.text('Unable to submit feedback. Please try again later.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Save for Later'), findsOneWidget);

      // Act - Save for offline submission
      await tester.tap(find.text('Save for Later'));
      await tester.pumpAndSettle();

      // Assert - Should confirm save for later
      expect(find.text('Feedback Saved'), findsOneWidget);
      expect(find.text('Will be submitted automatically when connection is restored'), findsOneWidget);
    });

    testWidgets('should show feedback history and status', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.byIcon(Icons.feedback));
      await tester.pumpAndSettle();

      // Act - Navigate to feedback history
      await tester.tap(find.text('View Feedback History'));
      await tester.pumpAndSettle();

      // Assert - Should show list of submitted feedback
      expect(find.text('Feedback History'), findsOneWidget);
      expect(find.text('Bug Report - Timer issue'), findsOneWidget);
      expect(find.text('Submitted 2 hours ago'), findsOneWidget);
      expect(find.text('Status: Reviewed'), findsOneWidget);

      expect(find.text('Feature Request - Dark mode'), findsOneWidget);
      expect(find.text('Submitted 1 day ago'), findsOneWidget);
      expect(find.text('Status: Pending'), findsOneWidget);

      // Act - View specific feedback details
      await tester.tap(find.text('Bug Report - Timer issue'));
      await tester.pumpAndSettle();

      // Assert - Should show feedback details
      expect(find.text('Feedback Details'), findsOneWidget);
      expect(find.text('Type: Bug Report'), findsOneWidget);
      expect(find.text('Status: Reviewed'), findsOneWidget);
      expect(find.text('The timer stops when app goes to background'), findsOneWidget);
      expect(find.text('Admin Response: Fixed in version 1.1'), findsOneWidget);
    });

    testWidgets('should handle different feedback types with appropriate forms', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.byIcon(Icons.feedback));
      await tester.pumpAndSettle();

      // Act - Test different feedback types

      // Bug Report type
      await tester.tap(find.text('Bug Report'));
      await tester.pumpAndSettle();
      expect(find.text('Describe the bug you encountered'), findsOneWidget);
      expect(find.text('Steps to reproduce'), findsOneWidget);

      // Feature Request type
      await tester.tap(find.text('Feature Request'));
      await tester.pumpAndSettle();
      expect(find.text('What feature would you like to see?'), findsOneWidget);
      expect(find.text('Why would this feature be helpful?'), findsOneWidget);

      // UI/UX type
      await tester.tap(find.text('UI/UX'));
      await tester.pumpAndSettle();
      expect(find.text('What aspect of the design could be improved?'), findsOneWidget);
      expect(find.text('Any suggestions for improvement?'), findsOneWidget);

      // General type
      await tester.tap(find.text('General'));
      await tester.pumpAndSettle();
      expect(find.text('Share your thoughts, suggestions, or questions'), findsOneWidget);
    });

    testWidgets('should collect device information automatically', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));
      await tester.tap(find.byIcon(Icons.feedback));
      await tester.pumpAndSettle();

      // Act - Fill feedback form
      await tester.enterText(find.byType(TextField), 'Test feedback');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit Feedback'));
      await tester.pumpAndSettle();

      // Assert - Should include device info in submission
      // (This would be verified by checking the API request payload)
      expect(find.text('Submitting feedback with device information'), findsOneWidget);

      // Device info should include:
      // - Device model
      // - OS version
      // - App version
      // - Timestamp
      expect(find.textContaining('Device'), findsOneWidget);
      expect(find.textContaining('Version'), findsOneWidget);
    });
  });
}