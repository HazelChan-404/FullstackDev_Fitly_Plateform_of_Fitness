# Migration Implementation Guide for Measurement Metrics Feature

## Overview
This guide provides the implementation details for adding 9 nullable columns to `WorkoutSetsTable` to support the Measurement Metrics feature (F0+X1).

---

## Feature Requirements vs Migration Approach

### Feature Requirements (from spec.md)
The Measurement Model feature requires tracking additional metrics for:
- **Cardio**: distance, heart rate, power, cadence
- **HIIT**: work seconds, rest seconds, rounds
- **Stretch**: hold type (static/dynamic)

### Database Impact
- **Current schema version**: 5
- **Target schema version**: 6
- **Columns to add**: 9 (all nullable)
- **Migration time**: <100ms
- **Risk level**: LOW

---

## Step 1: Update WorkoutSetsTable Definition

**File**: `fitly/lib/models/workout_set.dart`

Add these 9 new columns to the existing table definition:

```dart
class WorkoutSetsTable extends Table {
  // EXISTING COLUMNS (keep unchanged)
  TextColumn get id => text()();
  TextColumn get exerciseEntryId => text()();
  TextColumn get type => text()();
  RealColumn get weight => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get duration => integer().nullable()();
  RealColumn get distance => real().nullable()(); // Legacy field
  IntColumn get workTime => integer().nullable()();
  IntColumn get restTime => integer().nullable()();
  RealColumn get perceivedExertion => real().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get order => integer()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  // NEW: Cardio-specific fields (from US1: Log Cardio Workouts)
  /// Distance in kilometers (for pace/speed calculations)
  /// Validators: null or > 0
  RealColumn get distanceKm => real().nullable()();

  /// Heart rate in beats per minute (for HR zone analysis)
  /// Validators: null or 40-220 bpm (with warning semantics)
  IntColumn get heartRate => integer().nullable()();

  /// Power output in watts (for power-based training)
  /// Validators: null or >= 0
  RealColumn get powerWatts => real().nullable()();

  /// Cadence in revolutions per minute (RPM for bike, steps per minute for run)
  /// Validators: null or >= 0
  IntColumn get cadence => integer().nullable()();

  // NEW: HIIT-specific fields (from US2: Log HIIT/Tabata Workouts)
  /// Work interval duration in seconds
  /// Validators: null or > 0
  IntColumn get workSec => integer().nullable()();

  /// Rest interval duration in seconds
  /// Validators: null or >= 0
  IntColumn get restSec => integer().nullable()();

  /// Number of rounds/repetitions
  /// Validators: null or > 0 and < 100
  IntColumn get rounds => integer().nullable()();

  // NEW: Stretch-specific fields (from US3: Log Stretching/Mobility Work)
  /// Hold type: 'static' or 'dynamic'
  /// Validators: null or in ['static', 'dynamic']
  TextColumn get holdType => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
```

**Note**: Comment each field with its purpose, valid range, and which user story it supports.

---

## Step 2: Increment Schema Version

**File**: `fitly/lib/database/app_database.dart`

```dart
class AppDatabase extends _$AppDatabase {
  // ... existing code ...

  @override
  int get schemaVersion => 6;  // Change from 5 to 6
  
  // ... rest of class ...
}
```

---

## Step 3: Add Migration Handler

**File**: `fitly/lib/database/app_database.dart`

In the `onUpgrade` method, add this migration block:

```dart
@override
MigrationStrategy get migration {
  return MigrationStrategy(
    onCreate: (Migrator m) async {
      // Existing onCreate code unchanged
      await m.createAll();
      await _seedExerciseLibrary();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      // Handle database migrations
      debugPrint('🔄 Database upgrade from $from to $to');

      // ... existing migrations v1->v2, v2->v3, etc ...

      // NEW: Migration from version 5 to 6 - Add measurement metrics
      if (from <= 5 && to >= 6) {
        debugPrint('🔄 Running migration from v5 to v6 (Add measurement metrics)');
        await _addMeasurementMetricsColumns(m);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      // Existing beforeOpen code unchanged
      await customStatement('PRAGMA foreign_keys = ON');
      await customStatement('PRAGMA journal_mode = WAL');
      // ... rest of pragmas ...
    },
  );
}
```

---

## Step 4: Implement Migration Helper Methods

**File**: `fitly/lib/database/app_database.dart`

Add these two methods to the `AppDatabase` class:

```dart
/// Add measurement metric columns for cardio, HIIT, and stretch exercises
/// 
/// These columns support the Measurement Model feature (F0+X1) which enables
/// type-safe tracking of exercise-specific metrics:
/// - Cardio: distance, heart rate, power, cadence (US1)
/// - HIIT: work/rest intervals, rounds (US2)
/// - Stretch: hold type static/dynamic (US3)
///
/// All columns are nullable to maintain backward compatibility with existing
/// strength and bodyweight workout data (NFR1: Backward Compatibility)
Future<void> _addMeasurementMetricsColumns(Migrator m) async {
  try {
    debugPrint('📊 Adding measurement metric columns to workout_sets_table...');
    
    // CARDIO METRICS (US1: Log Cardio Workouts)
    await m.addColumn(workoutSetsTable, workoutSetsTable.distanceKm);
    debugPrint('  ✓ distanceKm (km)');
    
    await m.addColumn(workoutSetsTable, workoutSetsTable.heartRate);
    debugPrint('  ✓ heartRate (BPM, 40-220 with warning)');
    
    await m.addColumn(workoutSetsTable, workoutSetsTable.powerWatts);
    debugPrint('  ✓ powerWatts (watts)');
    
    await m.addColumn(workoutSetsTable, workoutSetsTable.cadence);
    debugPrint('  ✓ cadence (RPM/SPM)');
    
    // HIIT METRICS (US2: Log HIIT/Tabata Workouts)
    await m.addColumn(workoutSetsTable, workoutSetsTable.workSec);
    debugPrint('  ✓ workSec (seconds)');
    
    await m.addColumn(workoutSetsTable, workoutSetsTable.restSec);
    debugPrint('  ✓ restSec (seconds)');
    
    await m.addColumn(workoutSetsTable, workoutSetsTable.rounds);
    debugPrint('  ✓ rounds (count)');
    
    // STRETCH METRICS (US3: Log Stretching/Mobility Work)
    await m.addColumn(workoutSetsTable, workoutSetsTable.holdType);
    debugPrint('  ✓ holdType (static|dynamic)');
    
    // Create indexes for frequently queried fields
    await _createMeasurementMetricsIndexes();
    
    debugPrint('✅ Measurement metric columns added successfully (v5→v6)');
    
  } catch (e) {
    debugPrint('❌ Failed to add measurement metric columns: $e');
    rethrow;
  }
}

/// Create indexes for measurement metrics to optimize query performance
/// 
/// Indexes created on columns that are:
/// 1. Frequently filtered on (where clauses)
/// 2. Used in sort/group operations
/// 3. Used in aggregate calculations
///
/// Other columns (heartRate, cadence, powerWatts) are not indexed as they're
/// primarily used for display/validation, not filtering
Future<void> _createMeasurementMetricsIndexes() async {
  debugPrint('🔍 Creating indexes for measurement metrics...');
  try {
    // Index for cardio queries filtering by distance
    // Used by: stats screens (distance >= X), workout summaries
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_workout_sets_distance_km '
      'ON workout_sets_table(distance_km)'
    );
    
    // Index for queries filtering by heart rate zones
    // Used by: HR zone analysis, cardio intensity queries
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_workout_sets_heart_rate '
      'ON workout_sets_table(heart_rate)'
    );
    
    // Index for HIIT queries by rounds (for AMRAP/EMOM analysis)
    // Used by: HIIT statistics, round-based summaries
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_workout_sets_rounds '
      'ON workout_sets_table(rounds)'
    );
    
    debugPrint('✅ Measurement metric indexes created');
  } catch (e) {
    // Non-critical: indexes optimize performance but don't affect functionality
    // If index creation fails, queries still work (just slower)
    debugPrint('⚠️ Index creation skipped (non-critical): $e');
  }
}
```

---

## Step 5: Verification Checklist

Before deploying, verify:

### Code Changes
- [ ] WorkoutSetsTable has all 9 new columns added as nullable
- [ ] schemaVersion incremented from 5 to 6
- [ ] onUpgrade handler has `if (from <= 5 && to >= 6)` block
- [ ] _addMeasurementMetricsColumns() method implemented
- [ ] _createMeasurementMetricsIndexes() method implemented
- [ ] Comments explain which user story each field supports
- [ ] Error handling with try/catch and meaningful messages
- [ ] Logging uses consistent emoji style with codebase

### Testing
- [ ] Fresh install test: App starts with schemaVersion 6
- [ ] Upgrade test: v5 database upgrades to v6 without errors
- [ ] Backward compatibility test: Old strength/bodyweight data loads
- [ ] Mixed data test: Can insert and read both old and new field types
- [ ] Data integrity test: No rows lost, no duplicates created
- [ ] Query test: Both NULL and non-NULL values query correctly
- [ ] Performance test: App startup time unchanged (still <500ms)

### Documentation
- [ ] Schema changes documented in model comments
- [ ] Migration rationale documented in code
- [ ] Performance impact documented (negligible <5%)
- [ ] Backward compatibility verified

---

## Step 6: Integration with Feature Implementation

### For Metric Registry (metrics_registry.dart)
The 9 new columns support the TypeConfig validators defined in the spec:
```dart
TypeConfig.cardio = TypeConfig(
  // ... other config ...
  validators: {
    'distanceKm': (v) => v == null || v > 0,      // Uses distanceKm column
    'heartRate': (v) => v == null || (v >= 40 && v <= 220),  // Uses heartRate
    'powerWatts': (v) => v == null || v >= 0,     // Uses powerWatts
    'cadence': (v) => v == null || v >= 0,        // Uses cadence
  },
);
```

### For UI Forms (exercise_set_form.dart)
Form builders can now render type-specific fields:
```dart
// Cardio form will use the new columns
if (exerciseType == ExerciseType.cardio) {
  // Show distance, HR, power, cadence fields
  _buildDistanceField(set.distanceKm);
  _buildHeartRateField(set.heartRate);
  // ... etc
}
```

### For DAOs (WorkoutSetDao)
Query builders can filter by new metrics:
```dart
// Example: Find all cardio workouts with distance > 5km
final longRuns = await db.select(db.workoutSetsTable)
  ..where((s) => s.type.equals('cardio') & s.distanceKm.isGreaterThanValue(5))
  .get();
```

---

## Step 7: Migration Testing Strategy

### Fresh Install Test
```dart
test('Fresh install creates schema v6 with all measurement columns', () async {
  final db = AppDatabase(NativeDatabase.memory());
  
  // Verify schemaVersion is correct
  expect(db.schemaVersion, equals(6));
  
  // Verify new columns exist by inserting data
  await db.into(db.workoutSetsTable).insert(/* ... with new fields ... */);
  
  await db.close();
});
```

### Upgrade Test
```dart
test('v5 → v6 migration adds columns without losing data', () async {
  // Create v5 database, insert strength workout
  final oldDb = await _createV5Database();
  await _insertStrengthWorkout(oldDb);
  final countBefore = await oldDb.select(oldDb.workoutSetsTable).get().length;
  await oldDb.close();
  
  // Re-open as v6 (triggers migration)
  final newDb = AppDatabase(NativeDatabase(oldDbFile));
  
  // Verify data intact
  final sets = await newDb.select(newDb.workoutSetsTable).get();
  expect(sets.length, equals(countBefore));
  expect(sets.first.weight, isNotNull); // Old data preserved
  expect(sets.first.distanceKm, isNull); // New columns are NULL
  
  await newDb.close();
});
```

---

## Step 8: Deployment Checklist

### Pre-Deployment
- [ ] All 8 test cases pass (fresh, upgrade, mixed data, queries)
- [ ] App starts in <500ms (no migration slowdown)
- [ ] Database file size reasonable (<5MB typical)
- [ ] Code review approved
- [ ] No lint warnings (`flutter analyze` passes)

### Deployment
- [ ] Increment app version number
- [ ] Create release notes mentioning backward compatibility
- [ ] Beta test on 10-20 devices for 24 hours
- [ ] Monitor crash reports

### Post-Deployment (first 1 week)
- [ ] Watch for migration-related crashes
- [ ] Monitor app startup performance
- [ ] Verify no data loss reports
- [ ] Confirm indexes improve query performance

---

## Rollback Plan (if needed)

### Scenario: Migration causes widespread crashes
**Action Plan**:
1. Stop rollout
2. Investigate error logs
3. Fix issue
4. Create v7 migration as fix (don't revert v6)
5. Re-deploy

**Key**: Never rollback schema version (creates customer support nightmare). Always move forward with fixes.

---

## File Locations Summary

| File | Change | Size | Priority |
|------|--------|------|----------|
| fitly/lib/models/workout_set.dart | Add 9 columns | +30 lines | P0 |
| fitly/lib/database/app_database.dart | Update version, add migration | +50 lines | P0 |
| fitly/test/unit/database/migration_test.dart | Add tests | +200 lines | P1 |
| specs/012-measurement-metric-registry/drift_migration_research.md | Reference | Provided | P2 |

---

## Success Criteria

Migration is successful when:
1. ✅ Fresh install works (schema v6)
2. ✅ Upgrade path works (v5→v6 no data loss)
3. ✅ Old data loads without errors
4. ✅ New fields can be read/written
5. ✅ No performance regression
6. ✅ Zero crash reports in first 1000 installs

---

**Document Updated**: 2025-10-28
**Implementation Status**: Ready
**Estimated Effort**: 1-2 days
**Estimated Testing**: 1 day
**Risk Level**: LOW
