import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/today_progress_data.dart';

/// Temporary mock data for development
/// TODO: Replace with actual workout data from database
final todayProgressProvider = Provider<TodayProgressData>((ref) {
  // Mock data for today's progress
  return const TodayProgressData(
    sessionCount: 2,
    totalDuration: Duration(minutes: 75),
    totalCalories: 420,
    exerciseCount: 12,
  );
});

/// Future provider for fetching today's progress asynchronously
/// Use this when you need to fetch data from async sources (database, API)
final todayProgressFutureProvider = FutureProvider<TodayProgressData>((ref) async {
  // Simulate async data fetch
  await Future.delayed(const Duration(milliseconds: 500));

  return const TodayProgressData(
    sessionCount: 2,
    totalDuration: Duration(minutes: 75),
    totalCalories: 420,
    exerciseCount: 12,
  );
});

/// TODO: Implement real data fetching logic
/// This will need to:
/// 1. Get today's date range (start of day to end of day)
/// 2. Query workouts from database for today
/// 3. Aggregate session count, total duration, calories, and exercise count
/// 4. Return TodayProgressData with the calculated values
