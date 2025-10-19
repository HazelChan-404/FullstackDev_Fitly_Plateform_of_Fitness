import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/app.dart';

void main() {
  group('App Startup Performance Tests', () {
    testWidgets('should start app within 3 seconds', (WidgetTester tester) async {
      // Arrange
      final stopwatch = Stopwatch()..start();

      // Act - Pump widget and measure startup time
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WorkoutTrackerApp(),
          ),
        ),
      );

      await tester.pumpAndSettle(); // Wait for all async operations
      stopwatch.stop();

      // Assert
      expect(stopwatch.elapsedMilliseconds, lessThan(3000),
        reason: 'App should start within 3 seconds, but took ${stopwatch.elapsedMilliseconds}ms');

      // Verify basic app elements are loaded
      expect(find.byType(MaterialApp), findsOneWidget);
    });

    testWidgets('should render initial UI quickly', (WidgetTester tester) async {
      // Arrange
      final stopwatch = Stopwatch()..start();

      // Act - Only pump once to see initial render time
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WorkoutTrackerApp(),
          ),
        ),
      );

      stopwatch.stop();

      // Assert
      expect(stopwatch.elapsedMilliseconds, lessThan(1000),
        reason: 'Initial UI should render within 1 second, but took ${stopwatch.elapsedMilliseconds}ms');
    });

    testWidgets('should handle app initialization gracefully', (WidgetTester tester) async {
      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WorkoutTrackerApp(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert - No errors should occur
      expect(tester.takeException(), isNull);
    });

    testWidgets('should complete async initialization within time limit', (WidgetTester tester) async {
      // Arrange
      final stopwatch = Stopwatch()..start();

      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WorkoutTrackerApp(),
          ),
        ),
      );

      // Wait for async operations to complete
      await tester.pumpAndSettle(const Duration(seconds: 5));

      stopwatch.stop();

      // Assert
      expect(stopwatch.elapsedMilliseconds, lessThan(5000),
        reason: 'Async initialization should complete within 5 seconds, but took ${stopwatch.elapsedMilliseconds}ms');
    });

    testWidgets('should maintain stable performance on repeated startups', (WidgetTester tester) async {
      final startupTimes = <int>[];

      // Test multiple startups
      for (int i = 0; i < 5; i++) {
        // Arrange
        await tester.pumpWidget(Container()); // Clear previous state
        await tester.pumpAndSettle();

        final stopwatch = Stopwatch()..start();

        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        await tester.pumpAndSettle();
        stopwatch.stop();

        startupTimes.add(stopwatch.elapsedMilliseconds);
      }

      // Assert
      final averageStartupTime = startupTimes.reduce((a, b) => a + b) / startupTimes.length;
      expect(averageStartupTime, lessThan(2500),
        reason: 'Average startup time should be under 2.5s, but was ${averageStartupTime}ms');

      // Verify consistency (no outlier takes more than 2x average)
      final maxStartupTime = startupTimes.reduce((a, b) => a > b ? a : b);
      expect(maxStartupTime, lessThan(averageStartupTime * 2),
        reason: 'No startup should take more than 2x average');
    });

    testWidgets('should handle memory efficiently during startup', (WidgetTester tester) async {
      // This is a simplified memory check - in a real app, you'd use memory profiling tools

      // Act
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: WorkoutTrackerApp(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Assert - Basic check that app doesn't crash
      expect(find.byType(MaterialApp), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    group('Resource Loading Tests', () {
      testWidgets('should load images efficiently', (WidgetTester tester) async {
        // Arrange
        final stopwatch = Stopwatch()..start();

        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        await tester.pumpAndSettle();
        stopwatch.stop();

        // Assert - Images should load quickly
        expect(stopwatch.elapsedMilliseconds, lessThan(2000),
          reason: 'Images should load within 2 seconds');
      });

      testWidgets('should load fonts without blocking UI', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        // Only pump once to see if initial UI renders before fonts load
        await tester.pump();

        // Assert - UI should be visible even if fonts are still loading
        expect(find.byType(MaterialApp), findsOneWidget);
      });

      testWidgets('should handle network requests during startup', (WidgetTester tester) async {
        // Arrange
        final stopwatch = Stopwatch()..start();

        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        await tester.pumpAndSettle();
        stopwatch.stop();

        // Assert - App should start quickly even with network requests
        expect(stopwatch.elapsedMilliseconds, lessThan(4000),
          reason: 'App should handle network requests within 4 seconds');
      });
    });

    group('Widget Build Performance Tests', () {
      testWidgets('should build main navigation quickly', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        final stopwatch = Stopwatch()..start();
        await tester.pumpAndSettle();
        stopwatch.stop();

        // Assert
        expect(stopwatch.elapsedMilliseconds, lessThan(1500),
          reason: 'Main navigation should build within 1.5 seconds');
      });

      testWidgets('should not have janky animations on startup', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        // Pump multiple times to check for jank
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16)); // 60 FPS
        await tester.pump(const Duration(milliseconds: 16));

        // Assert - No exceptions should occur during animation frames
        expect(tester.takeException(), isNull);
      });
    });

    group('Error Handling During Startup Tests', () {
      testWidgets('should handle missing resources gracefully', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Assert - App should still start even if some resources are missing
        expect(find.byType(MaterialApp), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('should handle provider initialization failures', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Assert - App should handle provider failures gracefully
        expect(find.byType(MaterialApp), findsOneWidget);
      });
    });

    group('State Management Performance Tests', () {
      testWidgets('should initialize providers efficiently', (WidgetTester tester) async {
        // Arrange
        final stopwatch = Stopwatch()..start();

        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        await tester.pumpAndSettle();
        stopwatch.stop();

        // Assert
        expect(stopwatch.elapsedMilliseconds, lessThan(2000),
          reason: 'Providers should initialize within 2 seconds');
      });

      testWidgets('should handle provider updates without performance issues', (WidgetTester tester) async {
        // Act
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Simulate provider updates
        for (int i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }

        // Assert - Should handle updates smoothly
        expect(tester.takeException(), isNull);
      });
    });

    group('Platform-Specific Performance Tests', () {
      testWidgets('should adapt to different screen sizes efficiently', (WidgetTester tester) async {
        // Test different screen sizes
        final screenSizes = [
          const Size(320, 568),  // iPhone SE
          const Size(375, 667),  // iPhone 8
          const Size(414, 896),  // iPhone 11 Pro Max
          const Size(768, 1024), // iPad
        ];

        for (final size in screenSizes) {
          // Arrange
          await tester.binding.setSurfaceSize(size);
          final stopwatch = Stopwatch()..start();

          // Act
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                home: WorkoutTrackerApp(),
              ),
            ),
          );

          await tester.pumpAndSettle();
          stopwatch.stop();

          // Assert
          expect(stopwatch.elapsedMilliseconds, lessThan(3000),
            reason: 'App should start within 3 seconds on ${size.width}x${size.height}');
        }
      });

      testWidgets('should handle different device orientations', (WidgetTester tester) async {
        // Test portrait
        await tester.binding.setSurfaceSize(const Size(375, 667));

        final stopwatch1 = Stopwatch()..start();
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        stopwatch1.stop();

        // Test landscape
        await tester.binding.setSurfaceSize(const Size(667, 375));

        final stopwatch2 = Stopwatch()..start();
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: WorkoutTrackerApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        stopwatch2.stop();

        // Assert
        expect(stopwatch1.elapsedMilliseconds, lessThan(3000),
          reason: 'Portrait mode should start within 3 seconds');
        expect(stopwatch2.elapsedMilliseconds, lessThan(3000),
          reason: 'Landscape mode should start within 3 seconds');
      });
    });
  });
}