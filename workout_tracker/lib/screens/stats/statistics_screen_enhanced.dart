import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:workout_tracker/providers/statistics_providers_mock.dart';
import 'package:workout_tracker/widgets/app_bar.dart';
import 'package:workout_tracker/widgets/bottom_navigation.dart';
import 'package:workout_tracker/widgets/loading_widget.dart';
import 'package:workout_tracker/widgets/error_widget.dart';

/// Enhanced statistics screen with charts and progress tracking
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(workoutStatsProvider);
    final achievementsAsync = ref.watch(achievementsProvider);
    final personalRecordsAsync = ref.watch(personalRecordsProvider);
    final recentActivityAsync = ref.watch(recentActivityProvider);

    return Scaffold(
      appBar: const AppAppBar(
        title: 'Statistics',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overview Stats Cards
            statsAsync.when(
              data: (stats) => _buildOverviewStats(context, stats),
              loading: () => const SizedBox(
                height: 120,
                child: LoadingWidget(message: ''),
              ),
              error: (error, stackTrace) => Container(
                height: 120,
                alignment: Alignment.center,
                child: Text('Error loading stats: $error'),
              ),
            ),

            const SizedBox(height: 24),

            // Streak Section
            statsAsync.when(
              data: (stats) => _buildStreakSection(context, stats),
              loading: () => const SizedBox(
                height: 100,
                child: LoadingWidget(message: ''),
              ),
              error: (error, stackTrace) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 24),

            // Monthly Progress Chart
            statsAsync.when(
              data: (stats) => _buildMonthlyProgress(context, stats),
              loading: () => const SizedBox(
                height: 200,
                child: LoadingWidget(message: ''),
              ),
              error: (error, stackTrace) => const SizedBox.shrink(),
            ),

            const SizedBox(height: 24),

            // Personal Records
            Text(
              'Personal Records',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            personalRecordsAsync.when(
              data: (records) => _buildPersonalRecords(context, records),
              loading: () => const SizedBox(
                height: 120,
                child: LoadingWidget(message: 'Loading records...'),
              ),
              error: (error, stackTrace) => AppErrorWidget(
                message: error.toString(),
              ),
            ),

            const SizedBox(height: 24),

            // Achievements
            Text(
              'Achievements',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            achievementsAsync.when(
              data: (achievements) => _buildAchievements(context, achievements),
              loading: () => const SizedBox(
                height: 120,
                child: LoadingWidget(message: 'Loading achievements...'),
              ),
              error: (error, stackTrace) => AppErrorWidget(
                message: error.toString(),
              ),
            ),

            const SizedBox(height: 24),

            // Recent Activity
            Text(
              'Recent Activity',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            recentActivityAsync.when(
              data: (activities) => _buildRecentActivity(context, activities),
              loading: () => const SizedBox(
                height: 120,
                child: LoadingWidget(message: 'Loading activity...'),
              ),
              error: (error, stackTrace) => AppErrorWidget(
                message: error.toString(),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 2),
    );
  }

  Widget _buildOverviewStats(BuildContext context, WorkoutStats stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Progress',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.5,
          children: [
            _buildStatCard(
              context,
              'Total Workouts',
              '${stats.totalWorkouts}',
              Icons.fitness_center,
              Colors.blue,
            ),
            _buildStatCard(
              context,
              'Total Duration',
              '${(stats.totalDuration / 60).toStringAsFixed(1)}h',
              Icons.access_time,
              Colors.green,
            ),
            _buildStatCard(
              context,
              'Total Volume',
              '${(stats.totalVolume / 1000).toStringAsFixed(1)}t',
              Icons.trending_up,
              Colors.orange,
            ),
            _buildStatCard(
              context,
              'Personal Records',
              '${stats.personalRecords}',
              Icons.emoji_events,
              Colors.purple,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: color,
              size: 24,
            ),
            const Spacer(),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakSection(BuildContext context, WorkoutStats stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.local_fire_department,
                  color: Colors.orange,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Workout Streaks',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStreakCard(
                    context,
                    'Current Streak',
                    '${stats.currentStreak}',
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStreakCard(
                    context,
                    'Longest Streak',
                    '${stats.longestStreak}',
                    Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard(BuildContext context, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyProgress(BuildContext context, WorkoutStats stats) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monthly Progress',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: _buildSimpleBarChart(context, stats.workoutsByMonth),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimpleBarChart(BuildContext context, Map<String, int> data) {
    if (data.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    final maxValue = data.values.reduce((a, b) => a > b ? a : b).toDouble();
    final entries = data.entries.toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: entries.map((entry) {
        final height = (entry.value / maxValue) * 120;
        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: 20,
              height: height,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              entry.key.split(' ')[0],
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              '${entry.value}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildPersonalRecords(BuildContext context, List<PersonalRecord> records) {
    if (records.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Column(
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 8),
                Text(
                  'No personal records yet',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Card(
      child: Column(
        children: records.take(3).map((record) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              child: Icon(
                Icons.emoji_events,
                color: Theme.of(context).primaryColor,
              ),
            ),
            title: Text(record.exerciseName),
            subtitle: Text(
              DateFormat('MMM d, yyyy').format(record.achievedAt),
            ),
            trailing: Text(
              '${record.value} ${record.unit}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAchievements(BuildContext context, List<Achievement> achievements) {
    final unlockedAchievements = achievements.where((a) => a.isUnlocked).toList();
    final lockedAchievements = achievements.where((a) => !a.isUnlocked).toList();

    return Column(
      children: [
        // Unlocked achievements
        if (unlockedAchievements.isNotEmpty) ...[
          ...unlockedAchievements.take(3).map((achievement) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.amber.withValues(alpha: 0.2),
                  child: Text(
                    achievement.icon,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
                title: Text(achievement.title),
                subtitle: Text(achievement.description),
                trailing: const Icon(Icons.check_circle, color: Colors.amber),
              ),
            );
          }).toList(),
        ],

        // Locked achievements (progress)
        if (lockedAchievements.isNotEmpty) ...[
          ...lockedAchievements.take(2).map((achievement) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.grey.withValues(alpha: 0.1),
                  child: Text(
                    achievement.icon,
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
                title: Text(
                  achievement.title,
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(achievement.description),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: achievement.progress / achievement.maxProgress,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${achievement.progress}/${achievement.maxProgress}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ],
    );
  }

  Widget _buildRecentActivity(BuildContext context, List<Map<String, dynamic>> activities) {
    if (activities.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: Text(
              'No recent activity',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ),
      );
    }

    return Card(
      child: Column(
        children: activities.map((activity) {
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: (activity['color'] as Color).withValues(alpha: 0.1),
              child: Icon(
                activity['icon'] as IconData,
                color: activity['color'] as Color,
                size: 20,
              ),
            ),
            title: Text(activity['title'] as String),
            subtitle: Text(activity['description'] as String),
            trailing: Text(
              _formatTimestamp(activity['timestamp'] as DateTime),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          );
        }).toList(),
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('MMM d').format(timestamp);
    }
  }
}