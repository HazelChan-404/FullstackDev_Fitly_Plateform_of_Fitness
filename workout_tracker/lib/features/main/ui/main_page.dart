import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/sections/today_progress_section.dart';
import '../widgets/sections/active_streak_banner.dart';
import '../widgets/sections/performance_trends_section.dart';
import '../widgets/sections/training_breakdown_section.dart';
import '../widgets/sections/smart_recommendations_section.dart';
import '../widgets/workout_metrics_card.dart';
import '../widgets/workout_duration_graph.dart';
import '../providers/today_workouts_provider.dart';
import '../providers/workout_duration_graph_provider.dart';

/// Main Page - Home tab of the fitness app
///
/// Displays:
/// - Today's Progress section
/// - Active Streak Banner
/// - Performance Trends section
/// - Training Breakdown section
/// - Smart Recommendations section
/// - Workout Duration Graph
/// - Workout Metrics Card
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
        ref.invalidate(workoutDurationGraphProvider);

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

            // Section 4: Training Breakdown
            const TrainingBreakdownSection(),

            const SizedBox(height: 8),

            // Section 5: Smart Recommendations
            const SmartRecommendationsSection(),

            const SizedBox(height: 16),

            // Workout Duration Graph
            _buildWorkoutDurationGraph(context, ref),

            const SizedBox(height: 16),

            // Workout Metrics Card
            const WorkoutMetricsCard(),

            // Extra space for bottom navigation
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  /// Build workout duration graph with loading/error states
  Widget _buildWorkoutDurationGraph(BuildContext context, WidgetRef ref) {
    final graphDataAsync = ref.watch(workoutDurationGraphProvider);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: graphDataAsync.when(
        loading: () => Container(
          height: 280,
          alignment: Alignment.center,
          child: const CircularProgressIndicator(),
        ),
        error: (_, __) => Container(
          height: 280,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                'Error loading graph data',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        data: (dataPoints) => WorkoutDurationGraph(dataPoints: dataPoints),
      ),
    );
  }
}
