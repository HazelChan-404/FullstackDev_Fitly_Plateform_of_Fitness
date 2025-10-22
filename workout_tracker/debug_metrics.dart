import 'dart:io';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/services/statistics_service.dart';
import 'package:workout_tracker/features/workout/services/debug_data_generator.dart';
import 'package:workout_tracker/features/main/models/metric_time_range.dart';

/// Debug script to verify metrics data generation and calculation
void main() async {
  print('🔍 Debug Metrics Data Generation');
  print('==================================');

  // Initialize database
  final database = AppDatabase();
  final statisticsService = StatisticsService(database: database);
  final debugGenerator = DebugDataGenerator(database: database);

  const testUserId = 'user123';

  try {
    // Clear existing data
    print('\n🗑️  Clearing existing data...');
    await debugGenerator.clearWorkoutHistory(userId: testUserId);
    print('✓ Data cleared');

    // Generate test data
    print('\n📊 Generating test data...');
    await debugGenerator.generateWorkoutHistory(
      userId: testUserId,
      numberOfWorkouts: 20,
      daysBack: 30,
    );
    print('✓ 20 workouts generated');

    // Test statistics service
    print('\n📈 Testing statistics service...');
    
    final weekRange = MetricTimeRange.lastWeek.getDateRange();
    final monthRange = MetricTimeRange.lastMonth.getDateRange();

    print('Week range: ${weekRange.start} to ${weekRange.end}');
    print('Month range: ${monthRange.start} to ${monthRange.end}');

    // Get workout statistics for this week
    final weekStats = await statisticsService.getWorkoutStatistics(
      testUserId,
      startDate: weekRange.start,
      endDate: weekRange.end,
    );
    print('\nWeek Statistics:');
    print('  Total workouts: ${weekStats.totalWorkouts}');
    print('  Total volume: ${weekStats.totalVolume}');
    print('  Total duration: ${weekStats.totalDuration}s');
    print('  Total exercises: ${weekStats.totalExercises}');

    // Get workout streak
    final streak = await statisticsService.getWorkoutStreak(testUserId);
    print('\nStreak Information:');
    print('  Current streak: ${streak.currentStreak}');
    print('  Longest streak: ${streak.longestStreak}');
    print('  Last workout date: ${streak.lastWorkoutDate}');

    // Get personal records
    final prs = await statisticsService.getPersonalRecords(testUserId);
    print('\nPersonal Records: ${prs.length} found');

    // Get muscle group stats
    final muscleStats = await statisticsService.getMuscleGroupStats(
      testUserId,
      startDate: weekRange.start,
      endDate: weekRange.end,
    );
    print('\nMuscle Group Stats:');
    muscleStats.forEach((muscle, stats) {
      print('  $muscle: ${stats.setCount} sets, ${stats.totalVolume}kg volume');
    });

    // Test metrics calculation
    print('\n🧮 Testing metrics calculation...');
    
    final results = await Future.wait([
      statisticsService.getWorkoutStatistics(testUserId, startDate: weekRange.start, endDate: weekRange.end),
      statisticsService.getWorkoutStreak(testUserId),
      statisticsService.getPersonalRecords(testUserId),
      statisticsService.getMuscleGroupStats(testUserId, startDate: weekRange.start, endDate: weekRange.end),
    ]);

    final workoutStats = results[0] as WorkoutStatistics;
    final workoutStreak = results[1] as WorkoutStreak;
    final personalRecords = results[2] as List<PersonalRecord>;
    final muscleGroupStats = results[3] as Map<String, MuscleGroupStats>;

    // Filter PRs to time range
    final prCount = personalRecords.where((pr) {
      return pr.date.isAfter(weekRange.start) && pr.date.isBefore(weekRange.end);
    }).length;

    // Find most trained muscle group
    String mostTrained = '';
    int maxSets = 0;
    muscleGroupStats.forEach((muscleGroup, stats) {
      if (stats.setCount > maxSets) {
        maxSets = stats.setCount;
        mostTrained = muscleGroup;
      }
    });

    // Calculate calories burned
    int caloriesBurned = 0;
    if (workoutStats.totalDuration > 0) {
      caloriesBurned = (workoutStats.totalDuration / 60 * 5).round();
    }

    print('\n📊 Final Metrics Calculation:');
    print('  Total workouts: ${workoutStats.totalWorkouts}');
    print('  Total volume: ${workoutStats.totalVolume}');
    print('  Total duration: ${Duration(seconds: workoutStats.totalDuration)}');
    print('  Calories burned: $caloriesBurned');
    print('  Current streak: ${workoutStreak.currentStreak}');
    print('  Longest streak: ${workoutStreak.longestStreak}');
    print('  PRs in time range: $prCount');
    print('  Most trained muscle group: $mostTrained');
    print('  Total exercises: ${workoutStats.totalExercises}');
    print('  Last workout date: ${workoutStreak.lastWorkoutDate}');

    if (workoutStats.totalWorkouts > 0) {
      print('\n✅ SUCCESS: Metrics data is available and calculated correctly!');
    } else {
      print('\n❌ ISSUE: No workouts found in the calculated time range');
      print('   This might be due to date range issues or workout dates');
    }

  } catch (e, stackTrace) {
    print('\n❌ ERROR: $e');
    print('Stack trace: $stackTrace');
  } finally {
    await database.close();
    print('\n🔚 Database connection closed');
  }
}
