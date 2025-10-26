import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as path;

// Import all table definitions
import 'lib/models/user.dart';
import 'lib/models/user_preferences.dart';
import 'lib/models/exercise.dart';
import 'lib/models/workout.dart';
import 'lib/models/exercise_entry.dart';
import 'lib/models/workout_set.dart';
import 'lib/models/feedback.dart';

// Import DAOs
import 'lib/database/daos.dart';

part 'clear_workout_data.g.dart';

@DriftDatabase(
  tables: [
    UsersTable,
    UserPreferencesTable,
    ExercisesTable,
    WorkoutsTable,
    ExerciseEntriesTable,
    WorkoutSetsTable,
    FeedbackTable,
  ],
  daos: [
    UserDao,
    UserPreferencesDao,
    ExerciseDao,
    WorkoutDao,
    ExerciseEntryDao,
    WorkoutSetDao,
    FeedbackDao,
  ],
)
class ClearDatabase extends _$ClearDatabase {
  ClearDatabase(DatabaseConnection connection) : super(connection);

  @override
  int get schemaVersion => 1;
}

void main() async {
  print('🗑️  Clearing all workout data from database...');
  
  try {
    // Find the database file
    final result = await Process.run('find', [
      '/Users/yuan/Library/Developer/CoreSimulator/Devices',
      '-name', 'workout_tracker.sqlite',
      '-type', 'f'
    ]);
    
    if (result.exitCode != 0 || result.stdout.toString().trim().isEmpty) {
      print('❌ Could not find database file');
      print('Stderr: ${result.stderr}');
      return;
    }
    
    final dbFiles = result.stdout.toString().trim().split('\n');
    if (dbFiles.isEmpty) {
      print('❌ No database files found');
      return;
    }
    
    final dbFile = dbFiles.first;
    print('📁 Found database at: $dbFile');
    
    // Open the database
    final database = ClearDatabase(DatabaseConnection(NativeDatabase(File(dbFile))));
    
    // Delete all workout sets
    await database.delete(database.workoutSetsTable).go();
    print('   ✅ Deleted all workout sets');
    
    // Delete all exercise entries
    await database.delete(database.exerciseEntriesTable).go();
    print('   ✅ Deleted all exercise entries');
    
    // Delete all workouts
    await database.delete(database.workoutsTable).go();
    print('   ✅ Deleted all workouts');
    
    // Close the database
    await database.close();
    
    print('✅ All workout data cleared successfully');
  } catch (e) {
    print('❌ Error clearing workout data: $e');
  }
}
