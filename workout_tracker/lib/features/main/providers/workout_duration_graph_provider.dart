import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/providers/database_providers.dart';
import 'package:workout_tracker/providers/workout_providers.dart';
import 'package:workout_tracker/features/main/models/metric_time_range.dart';
import 'package:workout_tracker/features/main/providers/metrics_time_range_provider.dart';

/// Provider for workout duration graph data
/// Returns data points for each completed workout in the selected time range
final workoutDurationGraphProvider = FutureProvider<List<WorkoutDurationPoint>>((ref) async {
  final database = ref.watch(databaseProvider);
  final userId = ref.watch(currentUserIdProvider);
  final timeRange = ref.watch(metricsTimeRangeProvider);

  if (userId == null) {
    return [];
  }

  final dateRange = timeRange.getDateRange();

  // Get all completed workouts in the date range
  final workouts = await database.workoutDao.getWorkoutsByDateRange(
    userId,
    dateRange.start,
    dateRange.end,
  );

  final completedWorkouts = workouts
      .where((w) => w.status == WorkoutStatus.completed.name && w.duration != null)
      .toList();

  // Sort by start time
  completedWorkouts.sort((a, b) => a.startTime.compareTo(b.startTime));

  // Create data points for each workout
  final dataPoints = completedWorkouts.map((workout) {
    return WorkoutDurationPoint(
      date: workout.startTime,
      durationMinutes: (workout.duration! / 60).round(),
      workoutName: workout.name,
    );
  }).toList();

  return dataPoints;
});

/// Data point for workout duration graph
class WorkoutDurationPoint {
  final DateTime date;
  final int durationMinutes;
  final String workoutName;

  WorkoutDurationPoint({
    required this.date,
    required this.durationMinutes,
    required this.workoutName,
  });

  /// Format date for display - first row (e.g., "20")
  String get dateLabel {
    return '${date.day}';
  }

  /// Format month for display - second row (e.g., "Oct")
  String get monthLabel {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[date.month - 1];
  }

  /// Format full date (e.g., "Oct 20")
  String get fullDateLabel {
    return '${monthLabel} ${date.day}';
  }
}
