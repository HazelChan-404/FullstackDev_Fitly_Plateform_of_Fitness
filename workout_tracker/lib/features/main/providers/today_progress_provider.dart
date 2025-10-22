import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/today_progress_data.dart';
import './today_workouts_provider.dart';

/// Provider for today's workout progress data
/// Aggregates data from today's completed workouts from the database
final todayProgressProvider = FutureProvider<TodayProgressData>((ref) async {
  final stats = await ref.watch(todayWorkoutStatsProvider.future);
  final calories = await ref.watch(todayCaloriesProvider.future);

  return TodayProgressData(
    sessionCount: stats.sessionCount,
    totalDuration: Duration(minutes: stats.totalDurationMinutes),
    totalCalories: calories,
    exerciseCount: stats.exerciseCount,
  );
});
