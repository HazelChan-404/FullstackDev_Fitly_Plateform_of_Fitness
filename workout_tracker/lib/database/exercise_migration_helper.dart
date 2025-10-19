import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/models/exercise.dart';

/// Helper class for migrating exercise data from version 1 to version 2
/// 
/// Handles the database schema upgrade to support user-created exercises
/// with enhanced fields and proper data migration
class ExerciseMigrationHelper {
  static Future<void> migrateFromV1ToV2(Migrator m, AppDatabase database) async {
    try {
      debugPrint('🔄 Starting exercise migration from v1 to v2...');
      
      // Step 1: Add new columns using Drift's migration API
      await m.addColumn(database.exercisesTable, database.exercisesTable.exerciseType);
      await m.addColumn(database.exercisesTable, database.exercisesTable.isUserCreated);
      await m.addColumn(database.exercisesTable, database.exercisesTable.userId);
      await m.addColumn(database.exercisesTable, database.exercisesTable.updatedAt);
      await m.addColumn(database.exercisesTable, database.exercisesTable.isActive);
      
      debugPrint('✅ Added new columns');
      
      // Step 2: Update existing data
      await _updateExistingExerciseData(database);
      
      debugPrint('✅ Updated existing exercise data');
      
      // Step 3: Create indexes
      await _createIndexes(database);
      
      debugPrint('✅ Created indexes');
      
      // Step 4: Validate migration
      await _validateMigration(database);
      
      debugPrint('✅ Exercise migration completed successfully');
      
    } catch (e) {
      debugPrint('❌ Exercise migration failed: $e');
      rethrow;
    }
  }
  
  static Future<void> _updateExistingExerciseData(AppDatabase database) async {
    // Get all existing exercises
    final existingExercises = await database.select(database.exercisesTable).get();
    
    debugPrint('📊 Migrating ${existingExercises.length} existing exercises...');
    
    for (final exercise in existingExercises) {
      try {
        // Determine exercise type based on category
        final exerciseType = _mapCategoryToExerciseType(exercise.category);
        
        // createdAt is already a Unix timestamp, updatedAt needs to be converted
        final createdAt = exercise.createdAt;
        final updatedAt = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        
        // Update the exercise with new fields
        await (database.update(database.exercisesTable)..where((tbl) => tbl.id.equals(exercise.id)))
            .write(ExercisesTableCompanion(
          exerciseType: Value(exerciseType),
          isUserCreated: const Value(false),
          userId: const Value(null),
          updatedAt: Value(updatedAt),
          isActive: const Value(true),
        ));
        
        debugPrint('✅ Migrated exercise: ${exercise.name} -> type: $exerciseType');
        
      } catch (e) {
        debugPrint('❌ Failed to migrate exercise ${exercise.name}: $e');
        // Continue with other exercises even if one fails
      }
    }
  }
  
  static String _mapCategoryToExerciseType(String category) {
    switch (category.toLowerCase()) {
      case 'cardio':
        return 'cardio';
      case 'bodyweight':
        return 'bodyweight';
      case 'timebased':
        return 'hiit';
      case 'flexibility':
        return 'bodyweight'; // Default to bodyweight for flexibility
      case 'strength':
        return 'strength';
      default:
        return 'strength'; // Default to strength for unknown categories
    }
  }
  
  static Future<void> _createIndexes(AppDatabase database) async {
    debugPrint('🔍 Creating performance indexes...');
    
    try {
      await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_category ON exercises_table(category)');
      await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_type ON exercises_table(exercise_type)');
      await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_user_id ON exercises_table(user_id)');
      await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_active ON exercises_table(is_active)');
      await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_name ON exercises_table(name)');
      await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_created_at ON exercises_table(created_at)');
      
      debugPrint('✅ All indexes created successfully');
      
    } catch (e) {
      debugPrint('❌ Failed to create indexes: $e');
      // Don't rethrow - indexes are not critical for basic functionality
    }
  }
  
  static Future<void> _validateMigration(AppDatabase database) async {
    debugPrint('🔍 Validating migration results...');
    
    try {
      final result = await database.customSelect('''
        SELECT 
          COUNT(*) as total_exercises,
          COUNT(CASE WHEN exercise_type IS NOT NULL THEN 1 END) as with_exercise_type,
          COUNT(CASE WHEN is_user_created = 0 THEN 1 END) as default_exercises,
          COUNT(CASE WHEN is_active = 1 THEN 1 END) as active_exercises,
          COUNT(CASE WHEN created_at IS NOT NULL THEN 1 END) as with_created_at,
          COUNT(CASE WHEN updated_at IS NOT NULL THEN 1 END) as with_updated_at
        FROM exercises_table
      ''').getSingle();
      
      final totalExercises = result.read<int>('total_exercises');
      final withExerciseType = result.read<int>('with_exercise_type');
      final defaultExercises = result.read<int>('default_exercises');
      final activeExercises = result.read<int>('active_exercises');
      final withCreatedAt = result.read<int>('with_created_at');
      final withUpdatedAt = result.read<int>('with_updated_at');
      
      debugPrint('📊 Migration validation results:');
      debugPrint('   Total exercises: $totalExercises');
      debugPrint('   With exercise_type: $withExerciseType');
      debugPrint('   Default exercises: $defaultExercises');
      debugPrint('   Active exercises: $activeExercises');
      debugPrint('   With created_at: $withCreatedAt');
      debugPrint('   With updated_at: $withUpdatedAt');
      
      // Validate all exercises have required fields
      if (withExerciseType != totalExercises) {
        throw Exception('Migration validation failed: Not all exercises have exercise_type');
      }
      
      if (defaultExercises != totalExercises) {
        throw Exception('Migration validation failed: Not all exercises marked as default');
      }
      
      if (activeExercises != totalExercises) {
        throw Exception('Migration validation failed: Not all exercises marked as active');
      }
      
      if (withCreatedAt != totalExercises) {
        throw Exception('Migration validation failed: Not all exercises have created_at');
      }
      
      if (withUpdatedAt != totalExercises) {
        throw Exception('Migration validation failed: Not all exercises have updated_at');
      }
      
      debugPrint('✅ Migration validation passed');
      
    } catch (e) {
      debugPrint('❌ Migration validation failed: $e');
      rethrow;
    }
  }
  
  /// Rollback migration from v2 to v1 (for development/testing only)
  /// 
  /// WARNING: This will cause data loss for user-created exercises
  static Future<void> rollbackFromV2ToV1(AppDatabase database) async {
    debugPrint('⚠️ Starting rollback from v2 to v1 (WARNING: Data loss will occur)...');
    
    try {
      // Delete all user-created exercises first
      await database.customStatement('DELETE FROM exercises_table WHERE is_user_created = 1');
      
      // Drop new indexes
      await database.customStatement('DROP INDEX IF EXISTS idx_exercises_type');
      await database.customStatement('DROP INDEX IF EXISTS idx_exercises_user_id');
      await database.customStatement('DROP INDEX IF EXISTS idx_exercises_active');
      await database.customStatement('DROP INDEX IF EXISTS idx_exercises_created_at');
      
      // Note: We can't drop columns in SQLite, so we leave them but they'll be ignored
      debugPrint('⚠️ Rollback completed. Some columns remain but will be ignored.');
      
    } catch (e) {
      debugPrint('❌ Rollback failed: $e');
      rethrow;
    }
  }
  
  /// Generate migration report for debugging
  static Future<String> generateMigrationReport(AppDatabase database) async {
    final buffer = StringBuffer();
    
    try {
      // Get current schema info
      final schemaInfo = await database.customSelect('''
        PRAGMA table_info(exercises_table)
      ''').get();
      
      buffer.writeln('📋 Exercise Table Schema:');
      for (final row in schemaInfo) {
        final name = row.read<String>('name');
        final type = row.read<String>('type');
        final notNull = row.read<int>('notnull') == 1 ? 'NOT NULL' : 'NULL';
        final defaultValue = row.read<String>('dflt_value');
        
        buffer.writeln('  $name: $type $notNull ${defaultValue != null ? "DEFAULT $defaultValue" : ""}');
      }
      
      // Get index info
      final indexInfo = await database.customSelect('''
        PRAGMA index_list(exercises_table)
      ''').get();
      
      buffer.writeln('\n📋 Exercise Table Indexes:');
      for (final row in indexInfo) {
        final name = row.read<String>('name');
        final unique = row.read<int>('unique') == 1 ? 'UNIQUE' : '';
        buffer.writeln('  $name $unique');
      }
      
      // Get data statistics
      final stats = await database.customSelect('''
        SELECT 
          COUNT(*) as total_count,
          COUNT(CASE WHEN is_user_created = 1 THEN 1 END) as user_created_count,
          COUNT(CASE WHEN is_user_created = 0 THEN 1 END) as default_count,
          COUNT(CASE WHEN is_active = 1 THEN 1 END) as active_count,
          COUNT(DISTINCT category) as category_count,
          COUNT(DISTINCT exercise_type) as type_count
        FROM exercises_table
      ''').getSingle();
      
      buffer.writeln('\n📊 Exercise Data Statistics:');
      buffer.writeln('  Total exercises: ${stats.read<int>('total_count')}');
      buffer.writeln('  User-created: ${stats.read<int>('user_created_count')}');
      buffer.writeln('  Default: ${stats.read<int>('default_count')}');
      buffer.writeln('  Active: ${stats.read<int>('active_count')}');
      buffer.writeln('  Categories: ${stats.read<int>('category_count')}');
      buffer.writeln('  Types: ${stats.read<int>('type_count')}');
      
      // Sample some exercises
      final samples = await database.customSelect('''
        SELECT id, name, category, exercise_type, is_user_created, is_active
        FROM exercises_table 
        ORDER BY created_at DESC 
        LIMIT 5
      ''').get();
      
      buffer.writeln('\n📝 Recent Exercise Samples:');
      for (final row in samples) {
        buffer.writeln('  ${row.read<String>('name')} (${row.read<String>('category')} -> ${row.read<String>('exercise_type')})');
      }
      
    } catch (e) {
      buffer.writeln('❌ Failed to generate report: $e');
    }
    
    return buffer.toString();
  }
}
