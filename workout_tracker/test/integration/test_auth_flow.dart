import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';
import 'package:workout_tracker/main.dart';

/// Integration test for user authentication flow
///
/// This test validates the complete user authentication journey
/// from splash screen to authenticated main app
///
/// Note: This test is expected to FAIL until auth components are implemented
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('User Authentication Flow Integration Test', () {
    testWidgets('should complete Google OAuth authentication flow', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      // Act & Assert - Splash screen displays
      expect(find.byIcon(Icons.fitness_center), findsOneWidget);
      expect(find.text('Workout Tracker'), findsOneWidget);
      expect(find.text('Track your fitness journey'), findsOneWidget);

      // Navigate to auth screen (simulating app flow)
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Look for Google Sign-In button
      // Note: This will fail until auth screen is implemented
      expect(find.text('Sign in with Google'), findsOneWidget);

      // Test Google Sign-In flow
      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle();

      // Should show loading indicator during auth
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Simulate successful authentication
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Should navigate to main app after successful auth
      expect(find.text('Sign in with Google'), findsNothing);
      expect(find.byIcon(Icons.fitness_center), findsNothing); // Splash screen gone

      // Should show main app interface
      // Note: These elements will fail until main app screens are implemented
      expect(find.text('Workouts'), findsOneWidget);
      expect(find.text('Exercises'), findsOneWidget);
      expect(find.text('Statistics'), findsOneWidget);
    });

    testWidgets('should handle authentication failure gracefully', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Act - Simulate failed authentication
      await tester.tap(find.text('Sign in with Google'));
      await tester.pump();

      // Simulate auth failure (network error, user cancellation, etc.)
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Assert - Should show error message and retry option
      expect(find.text('Authentication failed'), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);

      // Should still be on auth screen
      expect(find.text('Sign in with Google'), findsOneWidget);
    });

    testWidgets('should persist authentication state across app restarts', (WidgetTester tester) async {
      // Arrange - First login
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));
      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify authenticated state
      expect(find.text('Workouts'), findsOneWidget);

      // Act - Restart app (simulate)
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Assert - Should skip auth screen and go directly to main app
      expect(find.text('Sign in with Google'), findsNothing);
      expect(find.text('Workouts'), findsOneWidget);
    });

    testWidgets('should display user profile information after authentication', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Act - Authenticate
      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Assert - Should show user profile elements
      // Note: These will fail until profile UI is implemented
      expect(find.byIcon(Icons.account_circle), findsOneWidget);
      expect(find.text('test.user@example.com'), findsOneWidget); // Mock user email
    });

    testWidgets('should handle network connectivity during authentication', (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Act - Attempt auth with no network (simulated)
      await tester.tap(find.text('Sign in with Google'));
      await tester.pump();

      // Simulate network error during OAuth flow
      await tester.pumpAndSettle(const Duration(seconds: 2));

      // Assert - Should show appropriate network error message
      expect(find.text('No internet connection'), findsOneWidget);
      expect(find.text('Please check your network and try again'), findsOneWidget);
    });

    testWidgets('should support sign out functionality', (WidgetTester tester) async {
      // Arrange - User is authenticated
      await tester.pumpWidget(
        const ProviderScope(
          child: WorkoutTrackerApp(),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 2));
      await tester.tap(find.text('Sign in with Google'));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify authenticated state
      expect(find.text('Workouts'), findsOneWidget);

      // Act - Sign out (simulated via profile menu)
      await tester.tap(find.byIcon(Icons.account_circle));
      await tester.pump();
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();

      // Assert - Should return to auth screen
      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(find.text('Workouts'), findsNothing);
    });
  });
}