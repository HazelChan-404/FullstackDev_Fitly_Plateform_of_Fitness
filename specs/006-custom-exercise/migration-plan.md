# Database Migration Plan

## Migration Overview

This migration plan covers the transition from the current exercise system (version 1) to the enhanced user-created exercise system (version 2). The migration maintains backward compatibility while adding new functionality.

## Version Changes

### From Version 1 to Version 2

**Current Schema (v1):**
```sql
CREATE TABLE exercises (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL, -- ExerciseCategory enum as string
  description TEXT NOT NULL,
  instructions TEXT NOT NULL, -- JSON array
  equipment TEXT, -- JSON array
  muscleGroups TEXT NOT NULL, -- JSON array
  images TEXT NOT NULL, -- JSON array
  userNotes TEXT, -- User's personal notes
  createdAt TEXT NOT NULL -- DateTime as string
);
```

**Enhanced Schema (v2):**
```sql
CREATE TABLE exercises (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL, -- ExerciseCategory enum as string
  exercise_type TEXT NOT NULL, -- NEW: ExerciseType enum as string
  description TEXT NOT NULL,
  instructions TEXT NOT NULL, -- JSON array
  equipment TEXT, -- JSON array
  muscle_groups TEXT NOT NULL, -- JSON array
  images TEXT NOT NULL, -- JSON array
  user_notes TEXT, -- Renamed from userNotes
  is_user_created INTEGER DEFAULT 0, -- NEW: 0 = default, 1 = user created
  user_id TEXT, -- NEW: NULL for default exercises, user ID for custom
  created_at INTEGER NOT NULL, -- CHANGED: Unix timestamp instead of DateTime string
  updated_at INTEGER NOT NULL, -- NEW: Unix timestamp
  is_active INTEGER DEFAULT 1 -- NEW: For soft deletion
);
```

## Migration Steps

### Step 1: Add New Columns

```sql
-- Add new columns with default values
ALTER TABLE exercises ADD COLUMN exercise_type TEXT DEFAULT 'strength';
ALTER TABLE exercises ADD COLUMN is_user_created INTEGER DEFAULT 0;
ALTER TABLE exercises ADD COLUMN user_id TEXT;
ALTER TABLE exercises ADD COLUMN updated_at INTEGER DEFAULT (strftime('%s', 'now'));
ALTER TABLE exercises ADD COLUMN is_active INTEGER DEFAULT 1;
```

### Step 2: Rename Column

```sql
-- Rename userNotes to user_notes for consistency
ALTER TABLE exercises RENAME COLUMN userNotes TO user_notes;
```

### Step 3: Migrate Data Types

```sql
-- Convert createdAt from DateTime string to Unix timestamp
UPDATE exercises SET 
  created_at = strftime('%s', createdAt),
  updated_at = strftime('%s', 'now');
```

### Step 4: Update Existing Data

```sql
-- Set exercise_type based on existing category
UPDATE exercises SET exercise_type = CASE 
  WHEN LOWER(category) = 'cardio' THEN 'cardio'
  WHEN LOWER(category) = 'bodyweight' THEN 'bodyweight'
  WHEN LOWER(category) = 'timebased' THEN 'hiit'
  ELSE 'strength'
END;

-- Mark all existing exercises as default (not user created)
UPDATE exercises SET is_user_created = 0;

-- Set user_id to NULL for all existing exercises (they're default)
UPDATE exercises SET user_id = NULL;

-- Ensure all exercises are active
UPDATE exercises SET is_active = 1;
```

### Step 5: Create Indexes

```sql
-- Create performance indexes
CREATE INDEX IF NOT EXISTS idx_exercises_category ON exercises(category);
CREATE INDEX IF NOT EXISTS idx_exercises_type ON exercises(exercise_type);
CREATE INDEX IF NOT EXISTS idx_exercises_user_id ON exercises(user_id);
CREATE INDEX IF NOT EXISTS idx_exercises_active ON exercises(is_active);
CREATE INDEX IF NOT EXISTS idx_exercises_name ON exercises(name);
CREATE INDEX IF NOT EXISTS idx_exercises_created_at ON exercises(created_at);
```

### Step 6: Data Validation

```sql
-- Validate migration was successful
SELECT 
  COUNT(*) as total_exercises,
  COUNT(CASE WHEN exercise_type IS NOT NULL THEN 1 END) as with_exercise_type,
  COUNT(CASE WHEN is_user_created = 0 THEN 1 END) as default_exercises,
  COUNT(CASE WHEN is_active = 1 THEN 1 END) as active_exercises,
  COUNT(CASE WHEN created_at IS NOT NULL THEN 1 END) as with_created_at,
  COUNT(CASE WHEN updated_at IS NOT NULL THEN 1 END) as with_updated_at
FROM exercises;
```

## Migration Implementation

### Dart Migration Code

```dart
class ExerciseMigrationHelper {
  static Future<void> migrateFromV1ToV2(Migrator m, AppDatabase database) async {
    try {
      debugPrint('🔄 Starting exercise migration from v1 to v2...');
      
      // Step 1: Add new columns
      await m.addColumn(exercisesTable, exercisesTable.exerciseType);
      await m.addColumn(exercisesTable, exercisesTable.isUserCreated);
      await m.addColumn(exercisesTable, exercisesTable.userId);
      await m.addColumn(exercisesTable, exercisesTable.updatedAt);
      await m.addColumn(exercisesTable, exercisesTable.isActive);
      
      debugPrint('✅ Added new columns');
      
      // Step 2: Rename column (Drift doesn't support RENAME directly)
      // We'll handle this in the custom update step
      
      // Step 3: Update existing data
      await _updateExistingExerciseData(database);
      
      debugPrint('✅ Updated existing exercise data');
      
      // Step 4: Create indexes
      await _createIndexes(database);
      
      debugPrint('✅ Created indexes');
      
      // Step 5: Validate migration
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
    
    for (final exercise in existingExercises) {
      // Determine exercise type based on category
      final exerciseType = _mapCategoryToExerciseType(exercise.category);
      
      // Convert createdAt to Unix timestamp
      final createdAt = exercise.createdAt.millisecondsSinceEpoch ~/ 1000;
      final updatedAt = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      
      // Update the exercise
      await (database.update(database.exercisesTable)..where((tbl) => tbl.id.equals(exercise.id)))
          .write(ExercisesTableCompanion(
        exerciseType: Value(exerciseType),
        isUserCreated: const Value(false),
        userId: const Value(null),
        updatedAt: Value(updatedAt),
        isActive: const Value(true),
      ));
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
      default:
        return 'strength';
    }
  }
  
  static Future<void> _createIndexes(AppDatabase database) async {
    await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_category ON exercises(category)');
    await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_type ON exercises(exercise_type)');
    await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_user_id ON exercises(user_id)');
    await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_active ON exercises(is_active)');
    await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_name ON exercises(name)');
    await database.customStatement('CREATE INDEX IF NOT EXISTS idx_exercises_created_at ON exercises(created_at)');
  }
  
  static Future<void> _validateMigration(AppDatabase database) async {
    final result = await database.customSelect('''
      SELECT 
        COUNT(*) as total_exercises,
        COUNT(CASE WHEN exercise_type IS NOT NULL THEN 1 END) as with_exercise_type,
        COUNT(CASE WHEN is_user_created = 0 THEN 1 END) as default_exercises,
        COUNT(CASE WHEN is_active = 1 THEN 1 END) as active_exercises,
        COUNT(CASE WHEN created_at IS NOT NULL THEN 1 END) as with_created_at,
        COUNT(CASE WHEN updated_at IS NOT NULL THEN 1 END) as with_updated_at
      FROM exercises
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
    if (withExerciseType != totalExercises ||
        defaultExercises != totalExercises ||
        activeExercises != totalExercises ||
        withCreatedAt != totalExercises ||
        withUpdatedAt != totalExercises) {
      throw Exception('Migration validation failed: Not all exercises have required fields');
    }
  }
}
```

### Updated Database Class

```dart
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        await _seedExerciseLibrary();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        switch (from) {
          case 1:
            if (to >= 2) {
              await ExerciseMigrationHelper.migrateFromV1ToV2(m, this);
            }
            break;
          // Handle future migrations here
        }
      },
      beforeOpen: (OpeningDetails details) async {
        await customStatement('PRAGMA foreign_keys = ON');
        await customStatement('PRAGMA journal_mode = WAL');
        await customStatement('PRAGMA synchronous = NORMAL');
        await customStatement('PRAGMA cache_size = 10000');
        await customStatement('PRAGMA temp_store = MEMORY');
      },
    );
  }
  
  // ... rest of the class
}
```

## Rollback Plan

### Rollback to Version 1

If migration fails, rollback steps:

```sql
-- Drop new columns
ALTER TABLE exercises DROP COLUMN exercise_type;
ALTER TABLE exercises DROP COLUMN is_user_created;
ALTER TABLE exercises DROP COLUMN user_id;
ALTER TABLE exercises DROP COLUMN updated_at;
ALTER TABLE exercises DROP COLUMN is_active;

-- Drop new indexes
DROP INDEX IF EXISTS idx_exercises_type;
DROP INDEX IF EXISTS idx_exercises_user_id;
DROP INDEX IF EXISTS idx_exercises_active;
DROP INDEX IF EXISTS idx_exercises_created_at;

-- Restore column name
ALTER TABLE exercises RENAME COLUMN user_notes TO userNotes;

-- Restore data type (would need custom script)
```

## Testing Strategy

### Unit Tests

1. **Column Addition Tests**
   - Verify all new columns are added with correct defaults
   - Test column data types and constraints

2. **Data Migration Tests**
   - Test category to exercise_type mapping
   - Verify timestamp conversion
   - Test default value assignment

3. **Index Creation Tests**
   - Verify all indexes are created
   - Test index performance

### Integration Tests

1. **End-to-End Migration**
   - Test complete migration process
   - Verify data integrity after migration
   - Test rollback functionality

2. **Application Compatibility**
   - Test app functionality with migrated data
   - Verify exercise search still works
   - Test workout creation with migrated exercises

### Performance Tests

1. **Migration Performance**
   - Test migration time with large datasets
   - Monitor memory usage during migration
   - Test rollback performance

2. **Post-Migration Performance**
   - Test query performance with new indexes
   - Verify no performance regression

## Migration Checklist

### Pre-Migration
- [ ] Backup existing database
- [ ] Test migration on development data
- [ ] Verify backup and restore procedures
- [ ] Prepare rollback scripts

### During Migration
- [ ] Monitor migration progress
- [ ] Log migration steps
- [ ] Validate data at each step
- [ ] Test rollback capability

### Post-Migration
- [ ] Validate all data migrated correctly
- [ ] Test all exercise-related functionality
- [ ] Verify performance is acceptable
- [ ] Update documentation
- [ ] Clean up temporary files

### Monitoring
- [ ] Set up monitoring for migration failures
- [ ] Log migration metrics
- [ ] Monitor app performance post-migration
- [ ] Track user-reported issues

## Data Loss Prevention

### Backup Strategy
1. **Automatic Backup**: Create backup before migration starts
2. **Verification**: Verify backup integrity
3. **Multiple Copies**: Keep multiple backup versions
4. **Cloud Storage**: Store backup in secure cloud location

### Validation Checks
1. **Row Count Validation**: Ensure no data loss during migration
2. **Data Integrity**: Verify data accuracy after migration
3. **Functionality Testing**: Test all features work correctly
4. **Performance Validation**: Ensure no performance degradation

### Recovery Procedures
1. **Automatic Rollback**: Auto-rollback on validation failure
2. **Manual Recovery**: Step-by-step recovery procedures
3. **Data Restoration**: Restore from backup if needed
4. **Incident Response**: Plan for migration incidents
