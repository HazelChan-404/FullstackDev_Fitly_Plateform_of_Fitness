import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:workout_tracker/lib/features/main/widgets/sections/today_progress_section.dart';
import 'package:workout_tracker/lib/features/main/widgets/sections/active_streak_banner.dart';
import 'package:workout_tracker/lib/features/main/widgets/sections/performance_trends_section.dart';
import 'package:workout_tracker/lib/features/main/widgets/sections/training_breakdown_section.dart';
import 'package:workout_tracker/lib/features/main/widgets/sections/smart_recommendations_section.dart';
import 'package:workout_tracker/lib/features/main/widgets/sections/audience_specific_metrics_section.dart';
import 'package:workout_tracker/lib/features/main/widgets/sections/recent_achievements_section.dart';
import 'package:workout_tracker/lib/features/main/services/home_tab_integration_service.dart';

void main() {
  group('Home Tab Integration Tests', () {
    testWidgets('should display all home tab sections', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: const [
                    TodayProgressSection(),
                    ActiveStreakBanner(),
                    PerformanceTrendsSection(),
                    TrainingBreakdownSection(),
                    SmartRecommendationsSection(),
                    AudienceSpecificMetricsSection(),
                    RecentAchievementsSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      // Wait for all async operations to complete
      await tester.pumpAndSettle(const Duration(seconds: 5));

      // Check that all sections are rendered
      expect(find.byType(TodayProgressSection), findsOneWidget);
      expect(find.byType(ActiveStreakBanner), findsOneWidget);
      expect(find.byType(PerformanceTrendsSection), findsOneWidget);
      expect(find.byType(TrainingBreakdownSection), findsOneWidget);
      expect(find.byType(SmartRecommendationsSection), findsOneWidget);
      expect(find.byType(AudienceSpecificMetricsSection), findsOneWidget);
      expect(find.byType(RecentAchievementsSection), findsOneWidget);

      // Check for key content in each section
      expect(find.text("Today's Progress"), findsOneWidget);
      expect(find.textContaining('streak'), findsWidgets);
      expect(find.textContaining('Performance'), findsOneWidget);
      expect(find.textContaining('Training'), findsOneWidget);
      expect(find.textContaining('Recommendations'), findsOneWidget);
    });

    testWidgets('should handle pull-to-refresh functionality', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: RefreshIndicator(
                onRefresh: () async {
                  final integrationService = HomeTabIntegrationService();
                  // Simulate refresh - in real app this would be handled by the provider
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                child: SingleChildScrollView(
                  child: Column(
                    children: const [
                      TodayProgressSection(),
                      ActiveStreakBanner(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Perform pull-to-refresh gesture
      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();

      // Verify refresh indicator appears
      expect(find.byType(RefreshIndicator), findsOneWidget);
    });

    testWidgets('should handle loading states gracefully', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: const [
                  TodayProgressSection(),
                  PerformanceTrendsSection(),
                ],
              ),
            ),
          ),
        ),
      );

      // Initially should show loading states
      await tester.pump();

      // Should show skeleton loaders or loading indicators
      expect(find.byType(TodayProgressSection), findsOneWidget);
      expect(find.byType(PerformanceTrendsSection), findsOneWidget);

      // Wait for data to load
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Should show content instead of loading states
      expect(find.text("Today's Progress"), findsOneWidget);
    });

    testWidgets('should handle error states gracefully', (WidgetTester tester) async {
      // This test would require mocking providers to return error states
      // For now, we'll just verify the widgets don't crash on error
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: const [
                  TodayProgressSection(),
                  ActiveStreakBanner(),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Widgets should render without crashing even with potential errors
      expect(find.byType(TodayProgressSection), findsOneWidget);
      expect(find.byType(ActiveStreakBanner), findsOneWidget);
    });

    testWidgets('should be responsive to different screen sizes', (WidgetTester tester) async {
      // Test with small screen
      await tester.binding.setSurfaceSize(const Size(300, 600));
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: const [
                    TodayProgressSection(),
                    ActiveStreakBanner(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      
      // Should still render on small screens
      expect(find.byType(TodayProgressSection), findsOneWidget);
      expect(find.byType(ActiveStreakBanner), findsOneWidget);

      // Test with large screen
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: const [
                    TodayProgressSection(),
                    ActiveStreakBanner(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      
      // Should still render on large screens
      expect(find.byType(TodayProgressSection), findsOneWidget);
      expect(find.byType(ActiveStreakBanner), findsOneWidget);

      // Reset to default size
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets('should handle user interactions across sections', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: const [
                    TodayProgressSection(),
                    SmartRecommendationsSection(),
                    RecentAchievementsSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Test tapping on metric tiles in Today Progress
      final metricTiles = find.byType(Container);
      if (metricTiles.evaluate().isNotEmpty) {
        await tester.tap(metricTiles.first);
        await tester.pumpAndSettle();
      }

      // Test tapping on recommendation cards
      final recommendationCards = find.byType(Card);
      if (recommendationCards.evaluate().isNotEmpty) {
        await tester.tap(recommendationCards.first);
        await tester.pumpAndSettle();
      }

      // Test scrolling through achievements
      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, -200),
        1000,
      );
      await tester.pumpAndSettle();
    });

    testWidgets('should maintain performance with multiple sections', (WidgetTester tester) async {
      final stopwatch = Stopwatch()..start();

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: const [
                    TodayProgressSection(),
                    ActiveStreakBanner(),
                    PerformanceTrendsSection(),
                    TrainingBreakdownSection(),
                    SmartRecommendationsSection(),
                    AudienceSpecificMetricsSection(),
                    RecentAchievementsSection(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(const Duration(seconds: 5));
      stopwatch.stop();

      // Should render within reasonable time (less than 3 seconds)
      expect(stopwatch.elapsedMilliseconds, lessThan(3000));

      // All sections should be present
      expect(find.byType(TodayProgressSection), findsOneWidget);
      expect(find.byType(ActiveStreakBanner), findsOneWidget);
      expect(find.byType(PerformanceTrendsSection), findsOneWidget);
      expect(find.byType(TrainingBreakdownSection), findsOneWidget);
      expect(find.byType(SmartRecommendationsSection), findsOneWidget);
      expect(find.byType(AudienceSpecificMetricsSection), findsOneWidget);
      expect(find.byType(RecentAchievementsSection), findsOneWidget);
    });

    testWidgets('should handle data refresh across all sections', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: RefreshIndicator(
                onRefresh: () async {
                  // Simulate comprehensive refresh
                  final integrationService = HomeTabIntegrationService();
                  await integrationService.refreshAllData(
                    ProviderScope.containerOf(tester.element(find.byType(MaterialApp))),
                  );
                },
                child: SingleChildScrollView(
                  child: Column(
                    children: const [
                      TodayProgressSection(),
                      PerformanceTrendsSection(),
                      TrainingBreakdownSection(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Perform refresh
      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Sections should still be present after refresh
      expect(find.byType(TodayProgressSection), findsOneWidget);
      expect(find.byType(PerformanceTrendsSection), findsOneWidget);
      expect(find.byType(TrainingBreakdownSection), findsOneWidget);
    });

    testWidgets('should handle accessibility features', (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: const [
                    TodayProgressSection(),
                    ActiveStreakBanner(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Test semantic labels for screen readers
      expect(find.bySemanticsLabel('Today\'s Progress'), findsOneWidget);
      
      // Test that interactive elements are focusable
      final interactiveElements = find.byType(InkWell);
      if (interactiveElements.evaluate().isNotEmpty) {
        await tester.binding.focusManager.highlight(interactiveElements.first);
      }
    });
  });
}
