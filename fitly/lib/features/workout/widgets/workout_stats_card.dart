import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/theme/text_styles.dart';
import '../../../shared/theme/colors.dart';
import '../providers/mock_providers.dart';

class WorkoutStatsCard extends ConsumerWidget {
  const WorkoutStatsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutStats = ref.watch(workoutStatsProvider);
    final workoutSessions = ref.watch(workoutSessionsProvider);
    final personalRecords = ref.watch(personalRecordsProvider);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Workout Statistics',
                      style: AppTextStyles.h3(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Track your fitness progress',
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.fitness_center,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Streak Section
            _buildStreakSection(context, workoutStats),
            const SizedBox(height: 24),

            // Monthly Stats Grid
            _buildMonthlyStatsGrid(context, workoutStats),
            const SizedBox(height: 24),

            // Personal Records
            _buildPersonalRecords(context, personalRecords),
            const SizedBox(height: 24),

            // Recent Workouts Preview
            _buildRecentWorkoutsPreview(context, workoutSessions),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakSection(BuildContext context, WorkoutStats workoutStats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.orange.withValues(alpha: 0.1),
            Colors.red.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StreakItem(
                label: 'Current Streak',
                value: '${workoutStats.currentStreak}',
                subtitle: 'days',
                icon: Icons.local_fire_department,
                color: Colors.orange,
              ),
              _StreakItem(
                label: 'Longest Streak',
                value: '${workoutStats.longestStreak}',
                subtitle: 'days',
                icon: Icons.emoji_events,
                color: Colors.red,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyStatsGrid(BuildContext context, WorkoutStats workoutStats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'This Month',
          style: AppTextStyles.bodyLarge(context).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.4,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _StatCard(
              icon: Icons.fitness_center,
              label: 'Workouts',
              value: '${workoutStats.workoutsThisMonth}',
              subtitle: 'sessions',
              color: Colors.blue,
              progress: 0.75, // Assuming goal of 16 workouts per month
            ),
            _StatCard(
              icon: Icons.schedule,
              label: 'Total Time',
              value: '${workoutStats.totalWorkoutTimeThisMonth.inHours}h ${workoutStats.totalWorkoutTimeThisMonth.inMinutes % 60}m',
              subtitle: 'duration',
              color: Colors.green,
              progress: 0.6, // Assuming goal of 20 hours per month
            ),
            _StatCard(
              icon: Icons.local_fire_department,
              label: 'Calories',
              value: '${workoutStats.totalCaloriesBurnedThisMonth}',
              subtitle: 'burned',
              color: Colors.orange,
              progress: 0.8, // Assuming goal of 5000 calories per month
            ),
            _StatCard(
              icon: Icons.monitor_weight,
              label: 'Total Volume',
              value: '${(workoutStats.totalVolumeThisMonth / 1000).toStringAsFixed(1)}k',
              subtitle: 'kg lifted',
              color: Colors.purple,
              progress: 0.7, // Assuming goal of 65000kg per month
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPersonalRecords(BuildContext context, Map<String, double> personalRecords) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Personal Records',
              style: AppTextStyles.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: Navigate to all personal records
              },
              child: Text(
                'View All',
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
            ),
          ),
          child: Column(
            children: personalRecords.entries.take(3).map((entry) {
              final exercise = entry.key;
              final weight = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          exercise,
                          style: AppTextStyles.bodyMedium(context),
                        ),
                      ],
                    ),
                    Text(
                      '${weight.toStringAsFixed(1)} kg',
                      style: AppTextStyles.bodyMedium(context).copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentWorkoutsPreview(BuildContext context, List<WorkoutSession> workoutSessions) {
    final recentWorkouts = workoutSessions.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Workouts',
              style: AppTextStyles.bodyLarge(context).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: Navigate to workout history
              },
              child: Text(
                'View History',
                style: AppTextStyles.bodySmall(context).copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...recentWorkouts.map((workout) => _RecentWorkoutItem(workout: workout)),
      ],
    );
  }
}

class _StreakItem extends StatelessWidget {
  const _StreakItem({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 32,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.metricValue(context).copyWith(
            color: color,
            fontSize: 28,
          ),
        ),
        Text(
          subtitle,
          style: AppTextStyles.bodySmall(context).copyWith(
            color: color.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption(context).copyWith(
            color: color.withValues(alpha: 0.9),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.progress,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.bodySmall(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.metricValue(context).copyWith(
              color: color,
              fontSize: 20,
            ),
          ),
          Text(
            subtitle,
            style: AppTextStyles.caption(context).copyWith(
              color: color.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            backgroundColor: color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 3,
            borderRadius: BorderRadius.circular(2),
          ),
        ],
      ),
    );
  }
}

class _RecentWorkoutItem extends StatelessWidget {
  const _RecentWorkoutItem({
    required this.workout,
  });

  final WorkoutSession workout;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.fitness_center,
              color: Colors.blue,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout.name,
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 14,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${workout.duration.inMinutes} min',
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Icon(
                      Icons.local_fire_department,
                      size: 14,
                      color: Colors.orange,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${workout.estimatedCaloriesBurned} cal',
                      style: AppTextStyles.bodySmall(context).copyWith(
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            _formatDate(workout.date),
            style: AppTextStyles.caption(context).copyWith(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}';
    }
  }
}