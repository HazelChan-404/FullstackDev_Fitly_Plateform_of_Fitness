import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/database/app_database.dart';

enum StatsPeriod { week, month }

// Provider to track the selected period
final statsPeriodProvider = StateProvider<StatsPeriod>((ref) => StatsPeriod.week);

// Provider for period-specific stats
final periodStatsProvider = FutureProvider.family<WorkoutPeriodStats, StatsPeriod>((ref, period) async {
  // Get the current period parameters
  final params = _getHistoryParams(period);

  // Get history data for the period
  final history = await ref.watch(workoutHistoryProvider(params).future);

  debugPrint('💪 Period stats for ${period.name}:');
  debugPrint('   Total workouts from DB: ${history.length}');
  if (history.isNotEmpty) {
    debugPrint('   First workout: ${history.first.startTime}');
    debugPrint('   Last workout: ${history.last.startTime}');
  }

  // Calculate duration
  int totalSeconds = 0;
  for (final workout in history) {
    if (workout.startTime != null && workout.endTime != null) {
      final duration = workout.endTime!.difference(workout.startTime!);
      totalSeconds += duration.inSeconds.toInt();
    }
  }

  // Calculate streak for this period
  final streak = _calculateStreak(
    history,
    params.startDate ?? DateTime.now(),
    params.endDate ?? DateTime.now(),
  );

  debugPrint('   Calculated streak: $streak days');
  debugPrint('   Total duration: ${(totalSeconds / 3600).toStringAsFixed(1)} hours');

  return WorkoutPeriodStats(
    totalWorkouts: history.length,
    currentStreak: streak,
    longestStreak: 0, // Skip for now as requested
    totalDurationSeconds: totalSeconds,
  );
});

WorkoutHistoryParams _getHistoryParams(StatsPeriod period) {
  final now = DateTime.now();

  debugPrint('📅 Getting history params for ${period.name}');
  debugPrint('   Today: ${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} (${_getDayName(now.weekday)})');

  if (period == StatsPeriod.week) {
    // Find the start of current week (Sunday)
    final currentWeekday = now.weekday; // Monday = 1, Sunday = 7
    final daysFromSunday = currentWeekday == 7 ? 0 : currentWeekday;
    final startOfWeek = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: daysFromSunday));
    final endOfWeek = DateTime(
      startOfWeek.year,
      startOfWeek.month,
      startOfWeek.day + 6,
      23, 59, 59,
    );

    debugPrint('   Week range: ${startOfWeek.year}-${startOfWeek.month.toString().padLeft(2, '0')}-${startOfWeek.day.toString().padLeft(2, '0')} (Sun) to ${endOfWeek.year}-${endOfWeek.month.toString().padLeft(2, '0')}-${endOfWeek.day.toString().padLeft(2, '0')} (Sat)');

    return WorkoutHistoryParams(
      startDate: startOfWeek,
      endDate: endOfWeek,
    );
  } else {
    // Current month from 1st to last day
    final startOfMonth = DateTime(now.year, now.month, 1);
    // Day 0 of next month = last day of current month
    final endOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    debugPrint('   Month range: ${startOfMonth.year}-${startOfMonth.month.toString().padLeft(2, '0')}-${startOfMonth.day.toString().padLeft(2, '0')} to ${endOfMonth.year}-${endOfMonth.month.toString().padLeft(2, '0')}-${endOfMonth.day.toString().padLeft(2, '0')}');

    return WorkoutHistoryParams(
      startDate: startOfMonth,
      endDate: endOfMonth,
    );
  }
}

String _getDayName(int weekday) {
  const days = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  return days[weekday];
}

/// Calculate the longest consecutive streak within the given period
int _calculateStreak(List<Workout> workouts, DateTime startDate, DateTime endDate) {
  if (workouts.isEmpty) return 0;

  // Get unique workout dates (normalized to day only)
  final workoutDates = workouts
      .where((w) => w.startTime != null)
      .map((w) {
        final date = w.startTime!;
        return DateTime(date.year, date.month, date.day);
      })
      .toSet()
      .toList()
    ..sort();

  if (workoutDates.isEmpty) return 0;

  // Calculate longest consecutive streak
  int maxStreak = 1;
  int currentStreak = 1;

  for (int i = 1; i < workoutDates.length; i++) {
    final diff = workoutDates[i].difference(workoutDates[i - 1]).inDays;

    if (diff == 1) {
      // Consecutive day
      currentStreak++;
      if (currentStreak > maxStreak) {
        maxStreak = currentStreak;
      }
    } else {
      // Streak broken
      currentStreak = 1;
    }
  }

  return maxStreak;
}

class WorkoutPeriodStats {
  final int totalWorkouts;
  final int currentStreak;
  final int longestStreak;
  final int totalDurationSeconds;

  const WorkoutPeriodStats({
    required this.totalWorkouts,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalDurationSeconds,
  });
}

class WorkoutStatsPanel extends ConsumerWidget {
  const WorkoutStatsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPeriod = ref.watch(statsPeriodProvider);
    final statsAsync = ref.watch(periodStatsProvider(selectedPeriod));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Progress title and toggle buttons
          Row(
            children: [
              Text(
                'Progress',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              _buildPeriodToggle(context, ref, selectedPeriod),
            ],
          ),
          const SizedBox(height: 16),
          // Stats row
          statsAsync.when(
            data: (stats) => _buildStatsRow(context, stats),
            loading: () => _buildLoadingStatsRow(context),
            error: (error, stack) {
              debugPrint('⚠️ Error loading stats: $error');
              return _buildStatsRow(context, const WorkoutPeriodStats(
                totalWorkouts: 0,
                currentStreak: 0,
                longestStreak: 0,
                totalDurationSeconds: 0,
              ));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodToggle(BuildContext context, WidgetRef ref, StatsPeriod selectedPeriod) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(
            context,
            'Week',
            selectedPeriod == StatsPeriod.week,
            () => ref.read(statsPeriodProvider.notifier).state = StatsPeriod.week,
          ),
          _buildToggleButton(
            context,
            'Month',
            selectedPeriod == StatsPeriod.month,
            () => ref.read(statsPeriodProvider.notifier).state = StatsPeriod.month,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(BuildContext context, String text, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isSelected ? Colors.white : Colors.grey.shade700,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context, WorkoutPeriodStats stats) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Total',
            value: '${stats.totalWorkouts}',
            icon: Icons.fitness_center,
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            label: 'Streak',
            value: '${stats.currentStreak}',
            icon: Icons.local_fire_department,
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            label: 'Best',
            value: '${stats.longestStreak}',
            icon: Icons.emoji_events,
            color: Colors.green,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            label: 'Duration',
            value: _formatDuration(stats.totalDurationSeconds),
            icon: Icons.access_time,
            color: Colors.purple,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingStatsRow(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildLoadingStatCard()),
        const SizedBox(width: 8),
        Expanded(child: _buildLoadingStatCard()),
        const SizedBox(width: 8),
        Expanded(child: _buildLoadingStatCard()),
        const SizedBox(width: 8),
        Expanded(child: _buildLoadingStatCard()),
      ],
    );
  }

  Widget _buildLoadingStatCard() {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h';
    } else if (minutes > 0) {
      return '${minutes}m';
    } else {
      return '0m';
    }
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.shade600,
                  fontSize: 10,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
