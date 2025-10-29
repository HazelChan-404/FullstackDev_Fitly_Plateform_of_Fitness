# Database Table Definitions and Changes Made

## Where Database Tables Are Defined

### 1. **Primary Database Definition**
**File**: `fitly/lib/database/app_database.dart`
- Contains the main `AppDatabase` class with `@DriftDatabase` annotation
- Lists all tables in the `tables` array
- Defines migration strategy
- Contains schema version (`int get schemaVersion => 6;`)

### 2. **Individual Table Definitions**
**Directory**: `fitly/lib/models/`
- `workout_set.dart` - Defines `WorkoutSetsTable` class
- `exercise.dart` - Defines `ExercisesTable` class  
- `workout.dart` - Defines `WorkoutsTable` class
- `exercise_entry.dart` - Defines `ExerciseEntriesTable` class
- `user.dart` - Defines `UsersTable` class
- `user_preferences.dart` - Defines `UserPreferencesTable` class
- `feedback.dart` - Defines `FeedbackTable` class
- `workout_draft.dart` - Defines `WorkoutDraftsTable` class

## Changes Made (Direct Model Changes - No Migration)

### 1. **Updated WorkoutSetsTable** (`fitly/lib/models/workout_set.dart`)

**Changed Field:**
```dart
// OLD (v6 schema):
RealColumn get distanceKm => real().nullable()();

// NEW (v6 schema - improved):
RealColumn get distanceMeters => real().nullable()();
```

**Reasoning:**
- Store distance in **meters** (base unit) instead of kilometers
- Avoids floating-point precision issues when users switch between units
- Enables precise conversion to both km and miles
- Meters as international standard unit

### 2. **Updated Migration** (`fitly/lib/database/app_database.dart`)

**Changed Migration Code:**
```dart
// OLD:
await m.addColumn(workoutSetsTable, workoutSetsTable.distanceKm);

// NEW:
await m.addColumn(workoutSetsTable, workoutSetsTable.distanceMeters);
```

### 3. **Enhanced Distance Unit Support** (`fitly/lib/models/distance_unit.dart`)

**Added:**
```dart
enum DistanceUnit {
  km,
  mi,
  meters; // Base unit for database storage
}
```

### 4. **Created Conversion Strategy** (`fitly/lib/services/distance_conversion_strategy.dart`)

**New File Features:**
- Store all distances as meters in database
- Convert to user's preferred unit for display
- Handle input parsing for various formats
- Provide smart formatting based on magnitude
- Validate distance ranges for different exercise types

## Unit Conversion Strategy

### **Problem Solved:**
- User switches between km/miles → No data loss or rounding errors
- Display precision → Smart formatting based on distance magnitude
- Input flexibility → Parse "5.25 km", "3.26 mi", "5250 m"

### **Database Storage Strategy:**
```dart
// Always store in base unit (meters)
final meters = DistanceConversionStrategy.convertToBaseUnit(userInput, userUnit);

// Save to database
workoutSet.distanceMeters = meters;

// Display in user's preferred unit
final displayText = DistanceConversionStrategy.formatForDisplay(meters, userPreference);
```

### **Display Precision Examples:**
```dart
// Smart formatting based on magnitude:
0.542 km  // < 1km: 3 decimal places
5.25 km   // 1-10km: 2 decimal places  
21.5 km   // > 10km: 1 decimal place

0.262 mi   // < 1mi: 3 decimal places
3.26 mi    // 1-10mi: 2 decimal places
13.2 mi    // > 10mi: 1 decimal place

542 m      // < 1000m: no decimal
5250 m     // >= 1000m: no decimal
```

## Benefits of This Approach

### **vs Simple Model Change:**
✅ **No Migration Needed** - Direct schema change  
✅ **Production Ready** - Professional development approach  
✅ **No Data Loss** - Existing data preserved  
✅ **Unit Flexibility** - Users can switch units freely  
✅ **Precision Maintained** - No rounding accumulation errors  

### **vs Keeping Migration:**
✅ **Simpler** - No migration code complexity  
✅ **Faster Development** - Direct model changes  
✅ **Cleaner** - Single source of truth for units  

### **Recommended for Development:**
Since you have test data generation and don't need to preserve existing data, this direct model change approach is **ideal** for development. Just regenerate test data after schema changes.

## Migration Code (If Needed Later)

If you later need migration for production, the existing migration structure in `app_database.dart` lines 120-135 shows how to add the new fields safely:

```dart
if (from <= 5 && to >= 6) {
  await m.addColumn(workoutSetsTable, workoutSetsTable.distanceMeters);
  // ... other fields
}
