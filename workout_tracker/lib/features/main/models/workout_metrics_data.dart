import 'package:freezed_annotation/freezed_annotation.dart';
import 'metric_time_range.dart';

part 'workout_metrics_data.freezed.dart';

/// In-memory aggregate container for workout metrics displayed on Main tab
///
/// **IMPORTANT**: This is NOT a database table. All data is calculated on-the-fly
/// from existing workout tables (workouts, exercise_entries, workout_sets).
@freezed
class WorkoutMetricsData with _$WorkoutMetricsData {
  const factory WorkoutMetricsData({
    /// Count of completed workouts in time range
    required int totalWorkouts,

    /// Sum of (weight × reps) from strength/bodyweight sets only (kg or lbs)
    required double totalVolume,

    /// Sum of all exercise durations across all categories
    required Duration totalDuration,

    /// Tracked calories (cardio) + estimated calories (strength)
    required int caloriesBurned,

    /// Number of consecutive days with at least 1 workout
    required int currentStreak,

    /// Historical maximum streak (all-time)
    required int longestStreak,

    /// Number of PRs achieved in time range
    required int personalRecordsCount,

    /// Average workouts per week
    required double workoutFrequency,

    /// Muscle group with highest set count
    required String mostTrainedMuscleGroup,

    /// Count of unique exercises performed
    required int totalExercises,

    /// Timestamp of most recent completed workout
    required DateTime? lastWorkoutDate,

    /// Selected time range for metrics
    required MetricTimeRange timeRange,
  }) = _WorkoutMetricsData;

  // Computed properties
  const WorkoutMetricsData._();

  /// Check if user has any workout data
  bool get hasData => totalWorkouts > 0;

  /// Get average workout duration
  Duration get averageDuration =>
      totalWorkouts > 0
          ? Duration(seconds: totalDuration.inSeconds ~/ totalWorkouts)
          : Duration.zero;

  /// Get volume per workout
  double get volumePerWorkout =>
      totalWorkouts > 0 ? totalVolume / totalWorkouts : 0.0;

  /// Check if streak is active (last workout within 48 hours)
  bool get isStreakActive {
    if (lastWorkoutDate == null) return false;
    final now = DateTime.now();
    final diff = now.difference(lastWorkoutDate!);
    return diff.inHours <= 48;
  }
}
