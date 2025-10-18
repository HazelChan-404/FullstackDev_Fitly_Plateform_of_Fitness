import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/database/daos.dart';

/// Utility to fix workout data with incorrect start/end times
class WorkoutDataFixer {
  static Future<void> fixWorkoutDurations() async {
    try {
      final database = AppDatabase();
      
      debugPrint('🔧 Starting workout data fix...');
      
      // Get all workouts
      final workouts = await database.workoutDao.getUserWorkouts('temp_user_id');
      
      for (final workout in workouts) {
        await _fixWorkoutDuration(database, workout);
      }
      
      debugPrint('✅ Workout data fix completed');
    } catch (e) {
      debugPrint('❌ Error fixing workout data: $e');
    }
  }
  
  static Future<void> _fixWorkoutDuration(AppDatabase database, Workout workout) async {
    debugPrint('🔍 Checking workout: ${workout.name} (${workout.id})');
    debugPrint('   Current start: ${workout.startTime}');
    debugPrint('   Current end: ${workout.endTime}');
    
    if (workout.startTime != null && workout.endTime != null) {
      final currentDuration = workout.endTime!.difference(workout.startTime!);
      debugPrint('   Current duration: $currentDuration');
      
      // If duration is unrealistic (more than 6 hours), fix it
      if (currentDuration.inHours > 6) {
        // Generate realistic duration based on workout name and content
        final realisticDuration = _generateRealisticDuration(workout);
        final newEndTime = workout.startTime!.add(realisticDuration);
        
        debugPrint('   🛠️  Fixing unrealistic duration...');
        debugPrint('   New duration: $realisticDuration');
        debugPrint('   New end time: $newEndTime');
        
        // Update the workout with corrected end time
        await database.workoutDao.updateWorkout(
          workout.id,
          WorkoutsTableCompanion(
            endTime: Value(newEndTime),
            duration: Value(realisticDuration.inSeconds),
            updatedAt: Value(DateTime.now()),
          ),
        );
        
        debugPrint('   ✅ Fixed workout ${workout.name}');
      } else {
        debugPrint('   ✅ Duration looks reasonable, no fix needed');
      }
    } else {
      debugPrint('   ⚠️  Missing start or end time, skipping');
    }
  }
  
  static Duration _generateRealisticDuration(Workout workout) {
    // Generate realistic duration based on workout characteristics
    final baseDuration = _getBaseDurationForWorkoutType(workout.name);
    
    // Add some variation based on total sets and exercises
    final variationFactor = 1.0 + (workout.totalSets * 0.5) + (workout.totalExercises * 2.0);
    
    final totalSeconds = (baseDuration.inSeconds * variationFactor).round();
    
    return Duration(seconds: totalSeconds);
  }
  
  static Duration _getBaseDurationForWorkoutType(String workoutName) {
    final name = workoutName.toLowerCase();
    
    if (name.contains('test') || name.contains('working')) {
      // Test workouts - shorter duration
      return const Duration(minutes: 25);
    } else if (name.contains('morning')) {
      return const Duration(minutes: 45);
    } else if (name.contains('evening')) {
      return const Duration(minutes: 50);
    } else if (name.contains('cardio')) {
      return const Duration(minutes: 30);
    } else if (name.contains('strength') || name.contains('upper') || name.contains('lower')) {
      return const Duration(minutes: 55);
    } else if (name.contains('leg') || name.contains('pull') || name.contains('push')) {
      return const Duration(minutes: 60);
    } else {
      // Default workout duration
      return const Duration(minutes: 45);
    }
  }
  
  /// Fix specific workout by ID
  static Future<void> fixSpecificWorkout(String workoutId) async {
    try {
      final database = AppDatabase();
      
      final workout = await database.workoutDao.getWorkoutById(workoutId);
      if (workout != null) {
        await _fixWorkoutDuration(database, workout);
      } else {
        debugPrint('❌ Workout $workoutId not found');
      }
    } catch (e) {
      debugPrint('❌ Error fixing workout $workoutId: $e');
    }
  }
  
  /// Create a properly formatted test workout
  static Future<void> createTestWorkout() async {
    try {
      final database = AppDatabase();
      final now = DateTime.now();
      
      final workoutId = 'test_workout_${now.millisecondsSinceEpoch}';
      final workoutName = 'Test Workout - ${now.toString().substring(5, 16)}'; // MM-DD HH:MM format
      final startTime = now.subtract(const Duration(hours: 2)); // 2 hours ago
      final endTime = startTime.add(const Duration(minutes: 45)); // 45 minute workout
      
      debugPrint('🏗️  Creating test workout:');
      debugPrint('   Name: $workoutName');
      debugPrint('   Start: $startTime');
      debugPrint('   End: $endTime');
      debugPrint('   Duration: ${endTime.difference(startTime)}');
      
      await database.workoutDao.createWorkout(
        WorkoutsTableCompanion.insert(
          id: workoutId,
          userId: 'temp_user_id',
          name: workoutName,
          startTime: startTime,
          endTime: Value(endTime),
          status: 'completed',
          totalVolume: const Value(1000.0),
          totalExercises: const Value(3),
          totalSets: const Value(9),
          duration: Value(endTime.difference(startTime).inSeconds),
          createdAt: now,
          updatedAt: now,
        ),
      );
      
      debugPrint('✅ Test workout created successfully');
    } catch (e) {
      debugPrint('❌ Error creating test workout: $e');
    }
  }
  
  /// Clear all workout data from database (workouts, exercise entries, and sets)
  static Future<void> clearAllWorkoutData() async {
    try {
      final database = AppDatabase();
      
      debugPrint('🗑️  Clearing all workout data from database...');
      
      // Delete all workout sets (cascade from exercise entries)
      await database.delete(database.workoutSetsTable).go();
      debugPrint('   ✅ Deleted all workout sets');
      
      // Delete all exercise entries (cascade from workouts)
      await database.delete(database.exerciseEntriesTable).go();
      debugPrint('   ✅ Deleted all exercise entries');
      
      // Delete all workouts
      await database.delete(database.workoutsTable).go();
      debugPrint('   ✅ Deleted all workouts');
      
      debugPrint('✅ All workout data cleared successfully');
    } catch (e) {
      debugPrint('❌ Error clearing workout data: $e');
    }
  }
}
