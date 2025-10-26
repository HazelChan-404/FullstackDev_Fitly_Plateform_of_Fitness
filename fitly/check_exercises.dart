import 'dart:io';
import 'package:drift/native.dart';
import 'lib/database/app_database.dart';
import 'lib/database/daos.dart';

Future<void> main() async {
  print('🔍 Checking exercise database content...\n');
  
  // Use the actual database file
  final dbFile = File('/Users/yuan/Library/Containers/com.workouttracker.workoutTracker/Data/Documents/workout_tracker.sqlite');
  
  if (!await dbFile.exists()) {
    print('❌ Database file not found!');
    return;
  }
  
  // Connect to the existing database
  final database = AppDatabase(NativeDatabase(dbFile));
  final exerciseDao = database.exerciseDao;
  
  try {
    // Get all exercises
    final exercises = await exerciseDao.getAllActiveExercises();
    
    print('📊 Exercise Database Summary:');
    print('   Total exercises: ${exercises.length}');
    
    // Count by category
    final categories = <String, int>{};
    for (final exercise in exercises) {
      categories[exercise.category] = (categories[exercise.category] ?? 0) + 1;
    }
    
    print('\n📋 Exercises by Category:');
    categories.forEach((category, count) {
      print('   $category: $count exercises');
    });
    
    print('\n🏋️ Strength Exercises:');
    final strengthExercises = exercises.where((e) => e.category == 'strength').take(10).toList();
    for (final exercise in strengthExercises) {
      print('   • ${exercise.name}');
    }
    if (exercises.where((e) => e.category == 'strength').length > 10) {
      print('   ... and ${exercises.where((e) => e.category == 'strength').length - 10} more');
    }
    
    print('\n🏃 Cardio Exercises:');
    final cardioExercises = exercises.where((e) => e.category == 'cardio').toList();
    for (final exercise in cardioExercises) {
      print('   • ${exercise.name}');
    }
    
    print('\n💪 Bodyweight Exercises:');
    final bodyweightExercises = exercises.where((e) => e.category == 'bodyweight').take(8).toList();
    for (final exercise in bodyweightExercises) {
      print('   • ${exercise.name}');
    }
    if (exercises.where((e) => e.category == 'bodyweight').length > 8) {
      print('   ... and ${exercises.where((e) => e.category == 'bodyweight').length - 8} more');
    }
    
    print('\n🧘 Flexibility Exercises:');
    final flexibilityExercises = exercises.where((e) => e.category == 'flexibility').toList();
    for (final exercise in flexibilityExercises) {
      print('   • ${exercise.name}');
    }
    
    print('\n⚡ HIIT Exercises:');
    final hiitExercises = exercises.where((e) => e.category == 'hiit').toList();
    for (final exercise in hiitExercises) {
      print('   • ${exercise.name}');
    }
    
    print('\n🔄 Circuit Training Exercises:');
    final circuitExercises = exercises.where((e) => e.category == 'circuit').toList();
    for (final exercise in circuitExercises) {
      print('   • ${exercise.name}');
    }
    
    print('\n🏆 CrossFit Exercises:');
    final crossfitExercises = exercises.where((e) => e.category == 'crossfit').toList();
    for (final exercise in crossfitExercises) {
      print('   • ${exercise.name}');
    }
    
    print('\n✅ Exercise database check completed successfully!');
    print('   Users now have ${exercises.length} exercises to choose from instead of just 4!');
    
  } catch (e) {
    print('❌ Error checking exercises: $e');
  } finally {
    await database.close();
  }
}
