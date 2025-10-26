import 'package:freezed_annotation/freezed_annotation.dart';

part 'today_progress_data.freezed.dart';

/// Data model representing today's workout progress
/// Contains information about sessions, duration, calories, and exercises completed today
@freezed
class TodayProgressData with _$TodayProgressData {
  const factory TodayProgressData({
    /// Number of workout sessions completed today
    required int sessionCount,

    /// Total duration of all workouts today
    required Duration totalDuration,

    /// Total calories burned across all workouts today
    required int totalCalories,

    /// Total number of exercises completed across all workouts today
    required int exerciseCount,
  }) = _TodayProgressData;
}
