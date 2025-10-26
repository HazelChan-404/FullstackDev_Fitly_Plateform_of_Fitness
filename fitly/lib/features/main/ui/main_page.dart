import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/sections/today_progress_section.dart';
import '../widgets/sections/active_streak_banner.dart';
import '../widgets/sections/performance_trends_section.dart';
import '../widgets/sections/workout_calendar_section.dart';
import '../widgets/sections/training_breakdown_section.dart';
import '../widgets/sections/smart_recommendations_section.dart';
import '../providers/today_workouts_provider.dart';
import '../../../../screens/stats/statistics_screen.dart';

/// Main Page - Home tab of the fitness app
///
/// Displays:
/// - Today's Progress section
/// - Active Streak Banner
/// - Performance Trends section
/// - Training Breakdown section
/// - Smart Recommendations section
///
/// Features pull-to-refresh for updating all data
class MainPage extends ConsumerWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async {
        // Refresh all providers
        ref.invalidate(todayWorkoutsProvider);
        ref.invalidate(todayCaloriesProvider);
        ref.invalidate(todayWorkoutStatsProvider);

        // Wait a bit for providers to rebuild
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 16),

            // Section 1: Today's Progress
            const TodayProgressSection(),

            const SizedBox(height: 8),

            // Section 2: Active Streak Banner
            const ActiveStreakBanner(),

            const SizedBox(height: 8),

            // Section 3: Performance Trends
            const PerformanceTrendsSection(),

            const SizedBox(height: 8),

            // Section 4: Workout Calendar
            const WorkoutCalendarSection(),

            const SizedBox(height: 8),

            // Section 5: Training Breakdown
            const TrainingBreakdownSection(),

            const SizedBox(height: 8),

            // Section 6: Smart Recommendations
            const SmartRecommendationsSection(),

            const SizedBox(height: 16),

            // View Detailed History Button
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const StatisticsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.history),
                  label: const Text('View Detailed History'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                ),
              ),
            ),

            // Extra space for bottom navigation
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

}
