# Implementation Plan: Measurement Model & Metric Registry

**Date**: 2025-10-27 | **Status**: Complete

## Overview

Implement a comprehensive measurement model and metric registry system that enables type-safe, validated workout tracking for Cardio, HIIT, and Stretch exercises. This system provides a single source of truth for exercise-specific fields, validation rules, and derived metrics while maintaining backward compatibility with existing strength and bodyweight workouts.

## Types

### ExerciseType Enhancement
Extend existing ExerciseType enum to include stretch type:
```dart
enum ExerciseType {
  strength,      // Uses reps + weight
  bodyweight,    // Uses reps only  
  cardio,        // Uses duration + distance + HR + power + cadence
  hiit,          // Uses rounds + work/rest intervals + reps
  stretch;        // Uses duration + hold type
  
  // Existing getters maintained for backward compatibility
  bool get usesWeight => this == ExerciseType.strength;
  bool get usesReps => this == ExerciseType.strength || this == ExerciseType.bodyweight || this == ExerciseType.hiit;
  bool get usesDuration => this == ExerciseType.cardio || this == ExerciseType.hiit || this == ExerciseType.stretch;
  bool get usesRounds => this == ExerciseType.hiit;
  
  // New getters for additional exercise types
  bool get usesDistance => this == ExerciseType.cardio;
  bool get usesHeartRate => this == ExerciseType.cardio;
  bool get usesPower => this == ExerciseType.cardio;
  bool get usesCadence => this == ExerciseType.cardio;
  bool get usesWorkRest => this == ExerciseType.hiit;
  bool get usesHoldType => this == ExerciseType.stretch;
}
```

### WorkoutSetTable Enhancement
Add 9 new nullable fields to support all exercise types:
```dart
class WorkoutSetsTable extends Table {
  // Existing fields remain unchanged
  TextColumn get id => text()();
  TextColumn get exerciseEntryId => text()();
  TextColumn get type => text()();
  RealColumn get weight => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get duration => integer().nullable()();
  RealColumn get distance => real().nullable()();
  IntColumn get workTime => integer().nullable()();
  IntColumn get restTime => integer().nullable()();
  RealColumn get perceivedExertion => real().nullable()();
  BoolColumn get completed => boolean().withDefault(const Constant(false))();
  IntColumn get order => integer()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  // NEW: Cardio-specific fields
  RealColumn get distanceKm => real().nullable()();        // Distance in kilometers
  IntColumn get heartRate => integer().nullable()();       // Heart rate in BPM (40-220)
  RealColumn get powerWatts => real().nullable()();        // Power output in watts
  IntColumn get cadence => integer().nullable()();         // Cadence in RPM/SPM
  
  // NEW: HIIT-specific fields  
  IntColumn get workSec => integer().nullable()();         // Work interval duration in seconds
  IntColumn get restSec => integer().nullable()();         // Rest interval duration in seconds
  IntColumn get rounds => integer().nullable()();          // Number of rounds/repetitions
  
  // NEW: Stretch-specific fields
  TextColumn get holdType => text().nullable()();         // 'static' or 'dynamic'
  
  @override
  Set<Column> get primaryKey => {id};
}
```

### TypeConfig Entity
Configuration class containing all type-specific settings:
```dart
class TypeConfig {
  final List<String> requiredFields;
  final List<String> optionalFields;
  final Map<String, String> units;
  final Map<String, bool Function(dynamic)> validators;
  final Map<String, dynamic Function(Map<String, dynamic>)> derivedMetrics;
  final String description;

  const TypeConfig({
    required this.requiredFields,
    required this.optionalFields,
    required this.units,
    required this.validators,
    required this.derivedMetrics,
    required this.description,
  });
}
```

### ValidationResult Entity
Comprehensive validation result with errors and warnings:
```dart
class ValidationResult {
  final bool isValid;
  final List<ValidationError> errors;
  final List<ValidationWarning> warnings;

  const ValidationResult({
    required this.isValid,
    required this.errors,
    required this.warnings,
  });

  bool get hasErrors => errors.isNotEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
  bool get isClean => !hasErrors && !hasWarnings;
}
```

### ValidationError Entity
Critical validation error that prevents saving:
```dart
class ValidationError {
  final String fieldName;
  final String message;
  final dynamic invalidValue;
  final ValidationSeverity severity;

  const ValidationError({
    required this.fieldName,
    required this.message,
    this.invalidValue,
    this.severity = ValidationSeverity.error,
  });
}
```

### ValidationWarning Entity
Non-critical warning that allows saving:
```dart
class ValidationWarning {
  final String fieldName;
  final String message;
  final dynamic suspiciousValue;
  final String? suggestion;

  const ValidationWarning({
    required this.fieldName,
    required this.message,
    this.suspiciousValue,
    this.suggestion,
  });
}
```

## Files

### New Files to be Created
1. **fitly/lib/models/metric_registry.dart**
   - Purpose: Central configuration system for exercise types
   - Content: MetricRegistry implementation with TypeConfig for all exercise types
   - Dependencies: exercise.dart

2. **fitly/lib/services/validation_service.dart**
   - Purpose: Comprehensive validation service with cross-field checks
   - Content: ValidationService implementation with detailed error/warning handling
   - Dependencies: exercise.dart, metric_registry.dart

3. **fitly/lib/services/unit_converter.dart**
   - Purpose: Unit conversion between canonical and display units
   - Content: Static methods for weight/distance/time conversions
   - Dependencies: None (pure utility class)

4. **fitly/lib/utils/derived_metrics.dart**
   - Purpose: Pure functions for calculating derived metrics
   - Content: Static methods for pace, volume, total work calculations
   - Dependencies: None (pure utility class)

5. **fitly/test/unit/models/metric_registry_test.dart**
   - Purpose: Unit tests for MetricRegistry functionality
   - Content: 30+ test cases covering all exercise types and field validations

6. **fitly/test/unit/services/validation_service_test.dart**
   - Purpose: Unit tests for ValidationService
   - Content: 20+ test cases covering range and consistency validation

7. **fitly/test/unit/services/unit_converter_test.dart**
   - Purpose: Unit tests for UnitConverter
   - Content: 10+ test cases for all conversion functions

8. **fitly/test/unit/utils/derived_metrics_test.dart**
   - Purpose: Unit tests for DerivedMetrics
   - Content: 15+ test cases for all calculation functions

9. **fitly/test/widget/set_form_widget_test.dart**
   - Purpose: Widget tests for dynamic form rendering
   - Content: Tests for all exercise types showing correct fields

10. **fitly/test/integration/cardio_workout_test.dart**
    - Purpose: End-to-end test for cardio workout creation
    - Content: Complete flow from exercise selection to save

11. **fitly/test/integration/hiit_workout_test.dart**
    - Purpose: End-to-end test for HIIT workout creation
    - Content: Complete flow with interval configuration

### Existing Files to be Modified
1. **fitly/lib/database/app_database.dart**
   - Changes: Update schema version to 6, add v5→v6 migration
   - Purpose: Support new nullable columns for enhanced tracking

2. **fitly/lib/models/workout_set.dart**
   - Changes: Add 9 new nullable fields to WorkoutSetsTable
   - Purpose: Database model support for all exercise types

3. **fitly/lib/models/exercise.dart**
   - Changes: Add stretch type to ExerciseType enum
   - Purpose: Support for stretching exercises

4. **fitly/lib/features/workout/widgets/set_form_widget.dart**
   - Changes: Implement dynamic field rendering based on exercise type
   - Purpose: Type-specific data entry forms

## Functions

### New Functions to be Created

#### MetricRegistry Implementation
```dart
// fitly/lib/models/metric_registry.dart
class MetricRegistry implements IMetricRegistry {
  static TypeConfig getConfig(ExerciseType type) => _registry[type]!;
  static List<String> getRequiredFields(ExerciseType type) => _registry[type]!.requiredFields;
  static List<String> getOptionalFields(ExerciseType type) => _registry[type]!.optionalFields;
  static bool validateField(ExerciseType type, String fieldName, dynamic value) => 
    _registry[type]!.validators[fieldName]?.call(value) ?? true;
  static String? getUnit(ExerciseType type, String fieldName) => _registry[type]!.units[fieldName];
  static dynamic computeDerivedMetric(ExerciseType type, String metricName, Map<String, dynamic> data) =>
    _registry[type]!.derivedMetrics[metricName]?.call(data);
  static bool isRequiredField(ExerciseType type, String fieldName) => 
    _registry[type]!.requiredFields.contains(fieldName);
  static bool isOptionalField(ExerciseType type, String fieldName) => 
    _registry[type]!.optionalFields.contains(fieldName);
  static List<String> getAllFields(ExerciseType type) => _registry[type]!.allFields;
  static List<String> getDerivedMetrics(ExerciseType type) => _registry[type]!.derivedMetrics.keys.toList();
  static bool hasRequiredFields(ExerciseType type, Map<String, dynamic> data) =>
    _registry[type]!.requiredFields.every((field) => data.containsKey(field) && data[field] != null);
  static String getTypeDescription(ExerciseType type) => _registry[type]!.description;
}
```

#### ValidationService Implementation
```dart
// fitly/lib/services/validation_service.dart
class ValidationService implements IValidationService {
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data) {
    final errors = <ValidationError>[];
    final warnings = <ValidationWarning>[];
    
    // Required fields validation
    final requiredResult = validateRequired(type, data);
    errors.addAll(requiredResult.errors);
    
    // Range validation
    final rangeResult = validateRanges(type, data);
    errors.addAll(rangeResult.errors);
    warnings.addAll(rangeResult.warnings);
    
    // Consistency validation
    final consistencyResult = validateConsistency(type, data);
    errors.addAll(consistencyResult.errors);
    warnings.addAll(consistencyResult.warnings);
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }
  
  ValidationResult validateRequired(ExerciseType type, Map<String, dynamic> data);
  ValidationResult validateRanges(ExerciseType type, Map<String, dynamic> data);
  ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data);
  ValidationResult validateField(ExerciseType type, String fieldName, dynamic value);
  ValidationResult validateDataTypes(Map<String, dynamic> data);
  Map<String, String> getSuggestions(ExerciseType type, ValidationResult validationResult);
  bool canSave(ValidationResult validationResult);
}
```

#### UnitConverter Implementation
```dart
// fitly/lib/services/unit_converter.dart
class UnitConverter {
  // Weight conversions
  static double kgToLb(double kg) => kg * 2.20462;
  static double lbToKg(double lb) => lb / 2.20462;
  
  // Distance conversions
  static double kmToMi(double km) => km * 0.621371;
  static double miToKm(double mi) => mi / 0.621371;
  
  // Time formatting
  static String formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
  
  // Display formatting
  static String formatWeight(double kg, {bool useImperial = false});
  static String formatDistance(double km, {bool useImperial = false});
  
  // Input parsing
  static double parseWeight(String input, {bool useImperial = false});
  static double parseDistance(String input, {bool useImperial = false});
}
```

#### DerivedMetrics Implementation
```dart
// fitly/lib/utils/derived_metrics.dart
class DerivedMetrics {
  // Cardio metrics
  static double? calculatePace(double? distanceKm, int? durationSec) {
    if (distanceKm == null || durationSec == null || durationSec == 0) return null;
    return distanceKm / (durationSec / 3600); // km/h
  }
  
  // HIIT metrics
  static int? calculateTotalWorkSec(int? rounds, int? workSec) {
    if (rounds == null || workSec == null) return null;
    return rounds * workSec;
  }
  
  static int? calculateTotalDurationSec(int? rounds, int? workSec, int? restSec) {
    if (rounds == null || workSec == null || restSec == null) return null;
    return rounds * (workSec + restSec) - restSec; // Don't count final rest
  }
  
  // Strength metrics (existing, moved here)
  static double? calculateVolume(double? weight, int? reps) {
    if (weight == null || reps == null) return null;
    return weight * reps;
  }
  
  // Stretch metrics
  static int? calculateTotalStretchTime(int? duration) => duration;
}
```

#### Database Migration Implementation
```dart
// fitly/lib/database/app_database.dart
@override
MigrationStrategy get migration {
  return MigrationStrategy(
    onUpgrade: (Migrator m, int from, int to) async {
      if (from <= 5 && to >= 6) {
        debugPrint('🔄 Running migration from v5 to v6 - Adding metric registry fields');
        
        // Add cardio-specific fields
        await m.addColumn(workoutSetsTable, workoutSetsTable.distanceKm);
        await m.addColumn(workoutSetsTable, workoutSetsTable.heartRate);
        await m.addColumn(workoutSetsTable, workoutSetsTable.powerWatts);
        await m.addColumn(workoutSetsTable, workoutSetsTable.cadence);
        
        // Add HIIT-specific fields
        await m.addColumn(workoutSetsTable, workoutSetsTable.workSec);
        await m.addColumn(workoutSetsTable, workoutSetsTable.restSec);
        await m.addColumn(workoutSetsTable, workoutSetsTable.rounds);
        
        // Add stretch-specific fields
        await m.addColumn(workoutSetsTable, workoutSetsTable.holdType);
      }
    },
  );
}
```

### Modified Functions

#### Enhanced WorkoutSet Model
```dart
// fitly/lib/models/workout_set.dart
class WorkoutSetsTable extends Table {
  // All existing fields remain unchanged for backward compatibility
  // Add 9 new nullable fields for enhanced tracking:
  RealColumn get distanceKm => real().nullable()();
  IntColumn get heartRate => integer().nullable()();
  RealColumn get powerWatts => real().nullable()();
  IntColumn get cadence => integer().nullable()();
  IntColumn get workSec => integer().nullable()();
  IntColumn get restSec => integer().nullable()();
  IntColumn get rounds => integer().nullable()();
  TextColumn get holdType => text().nullable()();
}
```

#### Dynamic Form Widget
```dart
// fitly/lib/features/workout/widgets/set_form_widget.dart
class SetFormWidget extends StatelessWidget {
  Widget build(BuildContext context) {
    final config = MetricRegistry.getConfig(exerciseType);
    
    return Column(
      children: [
        // Common fields (set number, completion)
        SetNumberWidget(),
        CompletedCheckbox(),
        
        // Dynamic required fields
        ...config.requiredFields.map((field) => buildFieldInput(field, required: true)),
        
        // Dynamic optional fields
        ...config.optionalFields.map((field) => buildFieldInput(field, required: false)),
        
        // Derived metrics display
        ...buildDerivedMetricDisplays(exerciseType, workoutSet),
      ],
    );
  }
  
  List<Widget> buildDerivedMetricDisplays(ExerciseType type, WorkoutSet? set) {
    final metrics = MetricRegistry.getDerivedMetrics(type);
    return metrics.map((metric) => DerivedMetricDisplay(
      name: metric,
      value: MetricRegistry.computeDerivedMetric(type, metric, set.toDataMap()),
    )).toList();
  }
}
```

## Classes

### New Classes to be Created

#### MetricRegistry Class
- **File**: `fitly/lib/models/metric_registry.dart`
- **Purpose**: Central configuration system implementing IMetricRegistry interface
- **Key Methods**: 
  - `getConfig(ExerciseType)` - Returns TypeConfig for exercise type
  - `validateField(ExerciseType, String, dynamic)` - Validates single field
  - `computeDerivedMetric(ExerciseType, String, Map<String, dynamic>)` - Calculates metrics
- **Inheritance**: Implements IMetricRegistry interface
- **State**: Immutable singleton with static registry data

#### ValidationService Class
- **File**: `fitly/lib/services/validation_service.dart`
- **Purpose**: Comprehensive validation implementing IValidationService interface
- **Key Methods**:
  - `validateAll(ExerciseType, Map<String, dynamic>)` - Complete validation
  - `validateRequired(ExerciseType, Map<String, dynamic>)` - Required fields check
  - `validateRanges(ExerciseType, Map<String, dynamic>)` - Range validation
  - `validateConsistency(ExerciseType, Map<String, dynamic>)` - Cross-field checks
- **Inheritance**: Implements IValidationService interface

#### UnitConverter Class
- **File**: `fitly/lib/services/unit_converter.dart`
- **Purpose**: Static utility class for unit conversions
- **Key Methods**:
  - `kgToLb(double)` / `lbToKg(double)` - Weight conversion
  - `kmToMi(double)` / `miToKm(double)` - Distance conversion
  - `formatWeight(double, {bool})` / `formatDistance(double, {bool})` - Display formatting
- **Inheritance**: None (static utility class)

#### DerivedMetrics Class
- **File**: `fitly/lib/utils/derived_metrics.dart`
- **Purpose**: Pure functions for metric calculations
- **Key Methods**:
  - `calculatePace(double?, int?)` - Cardio pace calculation
  - `calculateTotalWorkSec(int?, int?)` - HIIT work time calculation
  - `calculateVolume(double?, int?)` - Strength volume calculation
- **Inheritance**: None (static utility class)

### Modified Classes

#### WorkoutSetsTable Enhancement
- **File**: `fitly/lib/models/workout_set.dart`
- **Changes**: Add 9 new nullable columns while preserving existing fields
- **Backward Compatibility**: All new fields are nullable, existing records unaffected
- **New Fields**:
  - `distanceKm` (RealColumn, nullable) - Cardio distance tracking
  - `heartRate` (IntColumn, nullable) - Heart rate monitoring
  - `powerWatts` (RealColumn, nullable) - Power output tracking
  - `cadence` (IntColumn, nullable) - Cadence tracking
  - `workSec` (IntColumn, nullable) - HIIT work intervals
  - `restSec` (IntColumn, nullable) - HIIT rest intervals
  - `rounds` (IntColumn, nullable) - HIIT round counting
  - `holdType` (TextColumn, nullable) - Stretch type specification

#### ExerciseType Enhancement
- **File**: `fitly/lib/models/exercise.dart`
- **Changes**: Add `stretch` to existing enum
- **Backward Compatibility**: Existing switch statements updated with new case
- **New Getters**:
  - `usesDistance` - Cardio exercises show distance field
  - `usesHeartRate` - Cardio exercises show heart rate field
  - `usesPower` - Cardio exercises show power field
  - `usesCadence` - Cardio exercises show cadence field
  - `usesWorkRest` - HIIT exercises show interval fields
  - `usesHoldType` - Stretch exercises show hold type field

#### AppDatabase Migration
- **File**: `fitly/lib/database/app_database.dart`
- **Changes**: Add v5→v6 migration logic with 9 new columns
- **Migration Strategy**: Simple ALTER TABLE ADD COLUMN operations
- **Backward Compatibility**: Existing records get NULL values for new fields

## Dependencies

### No New Dependencies Required
- Uses existing Dart 3.x and Flutter 3.x framework
- Leverages existing Drift ORM for database operations
- Integrates with current ExerciseType enum and WorkoutSetsTable

### Updated Dependencies
- **fitly/pubspec.yaml**: No additional packages required
- **Import Changes**: New models import existing exercise types
- **Testing**: Uses existing flutter_test and drift_test frameworks

## Testing

### Unit Tests Coverage Requirements
- **MetricRegistry**: 100% coverage of all exercise types and validation rules
- **ValidationService**: 95% coverage of validation methods and edge cases
- **UnitConverter**: 100% coverage of all conversion functions
- **DerivedMetrics**: 100% coverage of all calculation functions

### Widget Tests Requirements
- Dynamic form rendering for all exercise types
- Conditional field visibility based on exercise type
- Derived metric display calculations

### Integration Tests Requirements
- End-to-end workout creation for cardio exercises
- End-to-end workout creation for HIIT exercises  
- End-to-end workout creation for stretch exercises
- Database migration verification with existing data
- Backward compatibility verification for existing workouts

### Performance Test Requirements
- Field validation <5ms per field (target: <10ms)
- Derived metric calculation <10ms (target: <20ms)
- Form rendering <16ms (60fps target)
- Save operation <500ms for 20 exercises (target: <500ms)

## Implementation Order

1. **Database Schema Updates** (Foundation)
   - Update WorkoutSetsTable with 9 new nullable fields
   - Add v5→v6 migration logic in AppDatabase
   - Test migration with existing workout data

2. **Core Model Creation** (Type System)
   - Implement MetricRegistry with TypeConfig for all exercise types
   - Implement ValidationService with comprehensive validation logic
   - Create UnitConverter with all conversion functions
   - Create DerivedMetrics with calculation functions

3. **Exercise Type Enhancement**
   - Add stretch type to ExerciseType enum
   - Add new getters for cardio/HIIT/stretch specific fields
   - Ensure backward compatibility with existing code

4. **UI Integration** (User Interface)
   - Update SetFormWidget with dynamic field rendering
   - Add derived metric display components
   - Implement real-time validation feedback
   - Add unit-aware display formatting

5. **Testing Implementation** (Quality Assurance)
   - Write comprehensive unit tests for all new classes
   - Write widget tests for dynamic form behavior
   - Write integration tests for end-to-end workflows
   - Verify performance targets are met

6. **Documentation and Cleanup** (Finalization)
   - Update API documentation
   - Add code comments for complex validation rules
   - Verify all constitution principles are followed
   - Update CLAUDE.md with new feature information

## Complexity Tracking

### Technical Complexity
- **Database Migration**: Low - Simple column additions
- **Metric Registry**: Medium - Complex configuration system
- **Validation Service**: Medium - Sophisticated rule engine
- **UI Integration**: Medium - Dynamic form rendering
- **Testing**: High - Comprehensive test coverage required

### Risk Mitigation
- **Backward Compatibility**: All new fields are nullable, existing code unaffected
- **Data Loss**: Migration uses ALTER TABLE, no data transformation required
- **Performance**: Calculations are simple arithmetic, form rendering uses efficient Flutter patterns
- **Testing**: TDD approach ensures all functionality is tested before implementation

---

**Implementation plan completed**: 2025-10-27  
**Ready for task generation**: ✅  
**Estimated effort**: 5-7 days as specified in feature requirements
