import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/models/workout.dart';

/// Provider for workout streak statistics
/// Calculates current streak, longest streak, and monthly workout count
final workoutStreakProvider = FutureProvider<WorkoutStreakData>((ref) async {
  final database = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);

  if (userId == null) {
    return const WorkoutStreakData(
      currentStreak: 0,
      longestStreak: 0,
      workoutsThisMonth: 0,
    );
  }

  // Get all completed workouts for this user
  final allWorkouts = await database.workoutDao.getUserWorkouts(userId);
  final completedWorkouts = allWorkouts
      .where((w) => w.status == WorkoutStatus.completed.name)
      .toList()
    ..sort((a, b) => a.startTime.compareTo(b.startTime));

  if (completedWorkouts.isEmpty) {
    return const WorkoutStreakData(
      currentStreak: 0,
      longestStreak: 0,
      workoutsThisMonth: 0,
    );
  }

  // Calculate current streak (consecutive days with workouts, ending today or yesterday)
  final currentStreak = _calculateCurrentStreak(completedWorkouts);

  // Calculate longest streak
  final longestStreak = _calculateLongestStreak(completedWorkouts);

  // Calculate workouts this month
  final now = DateTime.now();
  final startOfMonth = DateTime(now.year, now.month, 1);
  final workoutsThisMonth = completedWorkouts
      .where((w) => w.startTime.isAfter(startOfMonth))
      .length;

  return WorkoutStreakData(
    currentStreak: currentStreak,
    longestStreak: longestStreak,
    workoutsThisMonth: workoutsThisMonth,
  );
});

/// Calculate current streak of consecutive days with workouts
int _calculateCurrentStreak(List<WorkoutsTableData> workouts) {
  if (workouts.isEmpty) return 0;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));

  // Group workouts by date
  final workoutDates = <DateTime>{};
  for (final workout in workouts) {
    final workoutDate = DateTime(
      workout.startTime.year,
      workout.startTime.month,
      workout.startTime.day,
    );
    workoutDates.add(workoutDate);
  }

  // Streak must end on today or yesterday to be active
  if (!workoutDates.contains(today) && !workoutDates.contains(yesterday)) {
    return 0;
  }

  // Count backwards from today/yesterday
  var streak = 0;
  var checkDate = workoutDates.contains(today) ? today : yesterday;

  while (workoutDates.contains(checkDate)) {
    streak++;
    checkDate = checkDate.subtract(const Duration(days: 1));
  }

  return streak;
}

/// Calculate longest streak of consecutive days with workouts
int _calculateLongestStreak(List<WorkoutsTableData> workouts) {
  if (workouts.isEmpty) return 0;

  // Group workouts by date
  final workoutDates = <DateTime>{};
  for (final workout in workouts) {
    final workoutDate = DateTime(
      workout.startTime.year,
      workout.startTime.month,
      workout.startTime.day,
    );
    workoutDates.add(workoutDate);
  }

  final sortedDates = workoutDates.toList()..sort();

  var maxStreak = 1;
  var currentStreak = 1;

  for (var i = 1; i < sortedDates.length; i++) {
    final diff = sortedDates[i].difference(sortedDates[i - 1]).inDays;

    if (diff == 1) {
      // Consecutive day
      currentStreak++;
      if (currentStreak > maxStreak) {
        maxStreak = currentStreak;
      }
    } else {
      // Gap in streak
      currentStreak = 1;
    }
  }

  return maxStreak;
}

/// Data class for workout streak statistics
class WorkoutStreakData {
  final int currentStreak;
  final int longestStreak;
  final int workoutsThisMonth;

  const WorkoutStreakData({
    required this.currentStreak,
    required this.longestStreak,
    required this.workoutsThisMonth,
  });
}
