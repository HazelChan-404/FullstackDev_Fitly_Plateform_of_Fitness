# Quickstart Guide: Measurement Model & Metric Registry

**Date**: 2025-10-27 | **Version**: 1.0.0

## Overview

This guide helps developers quickly implement the Measurement Model & Metric Registry feature. It provides step-by-step instructions for adding type-safe, validated workout tracking for Cardio, HIIT, and Stretch exercises.

## Prerequisites

- **Flutter**: 3.x with Dart 3.x
- **Drift**: SQLite ORM for database operations
- **Existing Codebase**: Fitly app with ExerciseType enum and WorkoutSetsTable

## Implementation Steps

### Step 1: Database Schema Migration

**File**: `fitly/lib/database/app_database.dart`

1. **Update schema version** from 5 to 6:
```dart
@override
int get schemaVersion => 6;
```

2. **Add migration logic** for v5 → v6:
```dart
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
```

### Step 2: Update WorkoutSet Model

**File**: `fitly/lib/models/workout_set.dart`

Add new fields to `WorkoutSetsTable` class:
```dart
class WorkoutSetsTable extends Table {
  // ... existing fields ...
  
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
  
  // ... existing fields continue ...
}
```

### Step 3: Create Metric Registry

**File**: `fitly/lib/models/metric_registry.dart`

```dart
import 'package:fitly/models/exercise.dart';

class MetricRegistry implements IMetricRegistry {
  static final Map<ExerciseType, TypeConfig> _registry = {
    ExerciseType.strength: TypeConfig(
      requiredFields: ['weight', 'reps'],
      optionalFields: [],
      units: {'weight': 'kg', 'reps': 'count'},
      validators: {
        'weight': (value) => value != null && value > 0,
        'reps': (value) => value != null && value > 0 && value < 1000,
      },
      derivedMetrics: {
        'volume': (data) => (data['weight'] as double?) * (data['reps'] as int? ?? 0),
      },
      description: 'Track sets, reps, and weight for resistance exercises',
    ),
    
    // ... add other exercise types (see data-model.md for complete definitions)
  };
  
  @override
  TypeConfig getConfig(ExerciseType type) => _registry[type]!;
  
  @override
  List<String> getRequiredFields(ExerciseType type) => _registry[type]!.requiredFields;
  
  @override
  List<String> getOptionalFields(ExerciseType type) => _registry[type]!.optionalFields;
  
  @override
  bool validateField(ExerciseType type, String fieldName, dynamic value) =>
      _registry[type]!.validators[fieldName]?.call(value) ?? true;
  
  // ... implement other methods from IMetricRegistry interface
}
```

### Step 4: Create Validation Service

**File**: `fitly/lib/services/validation_service.dart`

```dart
import 'package:fitly/models/exercise.dart';
import 'package:fitly/models/metric_registry.dart';

class ValidationService implements IValidationService {
  @override
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data) {
    final errors = <ValidationError>[];
    final warnings = <ValidationWarning>[];
    
    // Validate required fields
    final requiredResult = validateRequired(type, data);
    errors.addAll(requiredResult.errors);
    warnings.addAll(requiredResult.warnings);
    
    // Validate ranges
    final rangeResult = validateRanges(type, data);
    errors.addAll(rangeResult.errors);
    warnings.addAll(rangeResult.warnings);
    
    // Validate consistency
    final consistencyResult = validateConsistency(type, data);
    errors.addAll(consistencyResult.errors);
    warnings.addAll(consistencyResult.warnings);
    
    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }
  
  // ... implement other validation methods
}
```

### Step 5: Create Unit Converter

**File**: `fitly/lib/services/unit_converter.dart`

```dart
class UnitConverter {
  // Weight conversions
  static double kgToLb(double kg) => kg * 2.20462;
  static double lbToKg(double lb) => lb / 2.20462;
  
  // Distance conversions  
  static double kmToMi(double km) => km * 0.621371;
  static double miToKm(double mi) => mi / 0.621371;
  
  // Display formatting
  static String formatWeight(double kg, {bool useImperial = false}) {
    if (useImperial) {
      final lb = kgToLb(kg);
      return '${lb.toStringAsFixed(1)} lb';
    }
    return '${kg.toStringAsFixed(1)} kg';
  }
  
  // ... implement other conversion methods
}
```

### Step 6: Create Derived Metrics Calculator

**File**: `fitly/lib/utils/derived_metrics.dart`

```dart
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
  
  // Strength metrics (existing)
  static double? calculateVolume(double? weight, int? reps) {
    if (weight == null || reps == null) return null;
    return weight * reps;
  }
  
  // ... implement other metric calculations
}
```

### Step 7: Update UI Components

**File**: `fitly/lib/features/workout/widgets/set_form_widget.dart`

Update form to use dynamic field rendering:
```dart
class SetFormWidget extends StatelessWidget {
  final ExerciseType exerciseType;
  final WorkoutSet? workoutSet;
  
  @override
  Widget build(BuildContext context) {
    final config = MetricRegistry.getConfig(exerciseType);
    
    return Column(
      children: [
        // Always show set number and completion
        SetNumberWidget(set: workoutSet),
        CompletedCheckbox(set: workoutSet),
        
        // Dynamically render required fields
        ...config.requiredFields.map((field) => buildFieldInput(field, required: true)),
        
        // Dynamically render optional fields
        ...config.optionalFields.map((field) => buildFieldInput(field, required: false)),
        
        // Show derived metrics (read-only)
        ...buildDerivedMetrics(exerciseType, workoutSet),
      ],
    );
  }
  
  Widget buildFieldInput(String fieldName, {required bool required}) {
    switch (fieldName) {
      case 'weight':
        return WeightInput(required: required, initialValue: workoutSet?.weight);
      case 'reps':
        return RepsInput(required: required, initialValue: workoutSet?.reps);
      case 'duration':
        return DurationInput(required: required, initialValue: workoutSet?.duration);
      case 'distanceKm':
        return DistanceInput(required: required, initialValue: workoutSet?.distanceKm);
      // ... implement other field inputs
    }
  }
}
```

## Testing Implementation

### Unit Tests

**File**: `fitly/test/unit/models/metric_registry_test.dart`

```dart
void main() {
  group('MetricRegistry', () {
    test('getConfig returns correct config for strength exercises', () {
      final config = MetricRegistry.getConfig(ExerciseType.strength);
      expect(config.requiredFields, equals(['weight', 'reps']));
      expect(config.optionalFields, isEmpty);
    });
    
    test('validateField rejects invalid heart rate', () {
      final result = MetricRegistry.validateField(ExerciseType.cardio, 'heartRate', 300);
      expect(result, isFalse);
    });
    
    // ... add more test cases
  });
}
```

### Widget Tests

**File**: `fitly/test/widget/set_form_widget_test.dart`

```dart
void main() {
  testWidgets('Form shows correct fields for cardio exercises', (tester) async {
    await tester.pumpWidget(SetFormWidget(exerciseType: ExerciseType.cardio));
    
    // Check that cardio fields are visible
    expect(find.byType(DurationInput), findsOneWidget);
    expect(find.byType(DistanceInput), findsOneWidget);
    expect(find.byType(HeartRateInput), findsOneWidget);
    
    // Check that strength fields are not visible
    expect(find.byType(WeightInput), findsNothing);
    expect(find.byType(RepsInput), findsNothing);
  });
}
```

### Integration Tests

**File**: `fitly/test/integration/cardio_workout_test.dart`

```dart
void main() {
  testWidgets('End-to-end cardio workout creation', (tester) async {
    // 1. Navigate to workout session
    await tester.pumpWidget(WorkoutSessionScreen());
    
    // 2. Add cardio exercise
    await tester.tap(find.byKey(Key('add_exercise_button')));
    await tester.tap(find.text('Running')));
    
    // 3. Fill form with valid data
    await tester.enterText(find.byKey(Key('duration_input')), '30:00');
    await tester.enterText(find.byKey(Key('distance_input')), '5.0');
    await tester.enterText(find.byKey(Key('heart_rate_input')), '165');
    
    // 4. Save workout
    await tester.tap(find.byKey(Key('save_workout_button')));
    
    // 5. Verify data was saved
    expect(find.text('Workout saved successfully'), findsOneWidget);
  });
}
```

## Performance Optimization

### Field Validation Performance
Target: <5ms per field validation
```dart
// Use simple boolean checks for validation
bool validateHeartRate(int? value) {
  return value == null || (value >= 40 && value <= 220);
}
```

### Derived Metrics Performance  
Target: <10ms per calculation
```dart
// Use pure functions without loops
static double? calculatePace(double? distanceKm, int? durationSec) {
  if (distanceKm == null || durationSec == null || durationSec == 0) return null;
  return distanceKm / (durationSec / 3600); // Single calculation
}
```

## Common Issues & Solutions

### Issue: Migration Fails
**Problem**: Schema migration throws exception
**Solution**: 
1. Check current schema version in existing database
2. Ensure new columns are nullable
3. Test migration on copy of production data

### Issue: Form Performance
**Problem**: Dynamic form rendering is slow
**Solution**:
1. Pre-build field widgets once per exercise type
2. Use const constructors where possible
3. Avoid unnecessary rebuilds with `const` widgets

### Issue: Validation Conflicts
**Problem**: MetricRegistry and ValidationService have conflicting rules
**Solution**:
1. Use MetricRegistry for field-level validation
2. Use ValidationService for cross-field validation
3. Keep single source of truth in MetricRegistry

## Migration Checklist

- [ ] Database schema updated to v6
- [ ] Migration tested with existing data
- [ ] MetricRegistry implements all exercise types
- [ ] ValidationService handles all validation rules
- [ ] UnitConverter supports all required conversions
- [ ] UI forms render correctly for all types
- [ ] Unit tests achieve 70% coverage
- [ ] Integration tests pass for all exercise types
- [ ] Performance targets met:
  - [ ] Field validation <5ms
  - [ ] Derived metrics <10ms
  - [ ] Form rendering <16ms

## Next Steps

1. **Run tests**: `flutter test`
2. **Check performance**: Use Flutter DevTools
3. **Test migration**: On device with real data
4. **Code review**: Ensure all patterns followed

## Support

For implementation questions:
- Check `data-model.md` for detailed entity definitions
- Review `research.md` for technical decisions
- Refer to contract files for API specifications

---

**Quickstart completed**: 2025-10-27  
**Ready for implementation**: ✅
