# Data Model: Measurement Model & Metric Registry

**Date**: 2025-10-27 | **Status**: Complete

## Entity Overview

This feature introduces three core entities that work together to provide type-safe, validated workout tracking across all exercise types.

## 1. WorkoutSet Entity (Enhanced)

### Purpose
Represents individual exercise sets with type-specific measurement fields. Extends existing model to support Cardio, HIIT, and Stretch exercises.

### Current State
```dart
class WorkoutSetsTable extends Table {
  TextColumn get id => text()();
  TextColumn get exerciseEntryId => text()();
  TextColumn get type => text()(); // SetType enum
  RealColumn get weight => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get duration => integer().nullable()();
  RealColumn get distance => real().nullable()();
  IntColumn get workTime => integer().nullable()();
  IntColumn get restTime => integer().nullable()();
  RealColumn get perceivedExertion => real().nullable()();
  BoolColumn get completed => boolean()();
  IntColumn get order => integer()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}
```

### Enhanced Schema (New Fields)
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

### Field Validation Rules
```dart
// Cardio fields validation
distanceKm: > 0.0 when present
heartRate: >= 40 && <= 220 when present  
powerWatts: > 0 when present
cadence: > 0 when present

// HIIT fields validation
workSec: > 0
restSec: >= 0
rounds: > 0 && < 100

// Stretch fields validation
holdType: 'static' || 'dynamic' when present
```

### Relationships
- **Many-to-One**: `WorkoutSet` → `ExerciseEntry` (via `exerciseEntryId`)
- **Many-to-One**: `WorkoutSet` → `Exercise` (via `ExerciseEntry.exerciseId`)

### State Transitions
No state transitions - `WorkoutSet` is an immutable data record representing a completed set.

## 2. MetricRegistry Entity (New)

### Purpose
Central configuration system that defines which fields, validations, and derived metrics apply to each exercise type. Serves as single source of truth for type-specific behavior.

### Structure Definition
```dart
class MetricRegistry {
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
    ),
    
    ExerciseType.bodyweight: TypeConfig(
      requiredFields: ['reps'],
      optionalFields: [],
      units: {'reps': 'count'},
      validators: {
        'reps': (value) => value != null && value > 0 && value < 1000,
      },
      derivedMetrics: {
        'totalReps': (data) => data['reps'],
      },
    ),
    
    ExerciseType.cardio: TypeConfig(
      requiredFields: ['duration'],
      optionalFields: ['distanceKm', 'heartRate', 'powerWatts', 'cadence'],
      units: {
        'duration': 'sec',
        'distanceKm': 'km',
        'heartRate': 'bpm',
        'powerWatts': 'watts',
        'cadence': 'rpm',
      },
      validators: {
        'duration': (value) => value != null && value > 0,
        'distanceKm': (value) => value == null || value > 0,
        'heartRate': (value) => value == null || (value >= 40 && value <= 220),
        'powerWatts': (value) => value == null || value > 0,
        'cadence': (value) => value == null || value > 0,
      },
      derivedMetrics: {
        'paceKmh': (data) => _calculatePace(data['distanceKm'], data['duration']),
        'avgHeartRate': (data) => data['heartRate'],
      },
    ),
    
    ExerciseType.hiit: TypeConfig(
      requiredFields: ['workSec', 'restSec', 'rounds'],
      optionalFields: ['reps'],
      units: {
        'workSec': 'sec',
        'restSec': 'sec', 
        'rounds': 'count',
        'reps': 'count',
      },
      validators: {
        'workSec': (value) => value != null && value > 0,
        'restSec': (value) => value != null && value >= 0,
        'rounds': (value) => value != null && value > 0 && value < 100,
        'reps': (value) => value == null || value > 0,
      },
      derivedMetrics: {
        'totalWorkSec': (data) => (data['rounds'] as int? ?? 0) * (data['workSec'] as int? ?? 0),
        'totalDurationSec': (data) {
          final rounds = data['rounds'] as int? ?? 0;
          final workSec = data['workSec'] as int? ?? 0;
          final restSec = data['restSec'] as int? ?? 0;
          return rounds * (workSec + restSec) - restSec; // Don't count final rest
        },
      },
    ),
    
    ExerciseType.stretch: TypeConfig(
      requiredFields: ['duration'],
      optionalFields: ['holdType'],
      units: {
        'duration': 'sec',
        'holdType': 'enum',
      },
      validators: {
        'duration': (value) => value != null && value > 0,
        'holdType': (value) => value == null || ['static', 'dynamic'].contains(value),
      },
      derivedMetrics: {
        'totalStretchTime': (data) => data['duration'],
      },
    ),
  };
  
  static TypeConfig getConfig(ExerciseType type) => _registry[type]!;
  static List<String> getRequiredFields(ExerciseType type) => _registry[type]!.requiredFields;
  static List<String> getOptionalFields(ExerciseType type) => _registry[type]!.optionalFields;
  static bool validateField(ExerciseType type, String field, dynamic value) => 
    _registry[type]!.validators[field]?.call(value) ?? true;
  static dynamic computeDerivedMetric(ExerciseType type, String metric, Map<String, dynamic> data) =>
    _registry[type]!.derivedMetrics[metric]?.call(data);
}
```

### TypeConfig Entity
```dart
class TypeConfig {
  final List<String> requiredFields;
  final List<String> optionalFields;
  final Map<String, String> units;
  final Map<String, bool Function(dynamic)> validators;
  final Map<String, dynamic Function(Map<String, dynamic>)> derivedMetrics;
  
  const TypeConfig({
    required this.requiredFields,
    required this.optionalFields,
    required this.units,
    required this.validators,
    required this.derivedMetrics,
  });
  
  List<String> get allFields => [...requiredFields, ...optionalFields];
  bool isRequiredField(String field) => requiredFields.contains(field);
  bool isOptionalField(String field) => optionalFields.contains(field);
  String? getUnit(String field) => units[field];
}
```

### State Management
- **Immutable**: Registry is loaded once at app startup and never changes
- **Singleton**: Single instance accessed via static methods
- **Thread-Safe**: Read-only after initialization

## 3. ValidationService Entity (New)

### Purpose
Provides cross-field validation and comprehensive validation results for workout sets. Complements field-level validation in MetricRegistry.

### Interface Definition
```dart
abstract class IValidationService {
  /// Validates all required fields are present for given exercise type
  ValidationResult validateRequired(ExerciseType type, Map<String, dynamic> data);
  
  /// Validates field values are within acceptable ranges
  ValidationResult validateRanges(ExerciseType type, Map<String, dynamic> data);
  
  /// Validates data consistency across related fields
  ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data);
  
  /// Comprehensive validation combining all checks
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data);
}
```

### ValidationResult Entity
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
  
  factory ValidationResult.success() => 
    const ValidationResult(isValid: true, errors: [], warnings: []);
  
  factory ValidationResult.error(List<ValidationError> errors, [List<ValidationWarning>? warnings]) =>
    ValidationResult(isValid: false, errors: errors, warnings: warnings ?? []);
}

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

class ValidationWarning {
  final String fieldName;
  final String message;
  final dynamic suspiciousValue;
  
  const ValidationWarning({
    required this.fieldName,
    required this.message,
    this.suspiciousValue,
  });
}

enum ValidationSeverity { error, warning, info }
```

### Cross-Field Validation Rules
```dart
// Cardio consistency checks
validateCardioConsistency(data) {
  final distance = data['distanceKm'];
  final duration = data['duration'];
  final heartRate = data['heartRate'];
  
  final warnings = <ValidationWarning>[];
  
  // Warn about missing distance for duration-based cardio
  if (duration != null && distance == null) {
    warnings.add(ValidationWarning(
      fieldName: 'distanceKm',
      message: 'Distance missing - pace cannot be calculated',
    ));
  }
  
  // Warn about unusually high heart rate
  if (heartRate != null && heartRate > 190) {
    warnings.add(ValidationWarning(
      fieldName: 'heartRate',
      message: 'Heart rate seems unusually high',
      suspiciousValue: heartRate,
    ));
  }
  
  return warnings;
}

// HIIT consistency checks  
validateHiitConsistency(data) {
  final workSec = data['workSec'];
  final restSec = data['restSec'];
  final rounds = data['rounds'];
  
  final errors = <ValidationError>[];
  
  // Validate work:rest ratio is reasonable
  if (workSec != null && restSec != null && restSec > workSec * 5) {
    errors.add(ValidationError(
      fieldName: 'restSec',
      message: 'Rest period much longer than work period',
      invalidValue: restSec,
    ));
  }
  
  return errors;
}
```

## 4. UnitConverter Entity (New)

### Purpose
Handles conversion between canonical storage units and user-facing display units. Future-proofs the system for user preferences.

### Canonical Storage Units
- **Weight**: kilograms (kg)
- **Distance**: kilometers (km)
- **Duration**: seconds (sec)
- **Power**: watts (W)
- **Cadence**: revolutions per minute (rpm)

### Interface Definition
```dart
class UnitConverter {
  // Weight conversions
  static double kgToLb(double kg) => kg * 2.20462;
  static double lbToKg(double lb) => lb / 2.20462;
  
  // Distance conversions  
  static double kmToMi(double km) => km * 0.621371;
  static double miToKm(double mi) => mi / 0.621371;
  
  // Time conversions
  static int secToMin(int sec) => sec ~/ 60;
  static int minToSec(int min) => min * 60;
  static String formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes}:${remainingSeconds.toString().padLeft(2, '0')}';
  }
  
  // Display formatting (future-proof for user preferences)
  static String formatWeight(double kg, {bool useImperial = false}) {
    if (useImperial) {
      final lb = kgToLb(kg);
      return '${lb.toStringAsFixed(1)} lb';
    }
    return '${kg.toStringAsFixed(1)} kg';
  }
  
  static String formatDistance(double km, {bool useImperial = false}) {
    if (useImperial) {
      final mi = kmToMi(km);
      return '${mi.toStringAsFixed(2)} mi';
    }
    return '${km.toStringAsFixed(2)} km';
  }
  
  // Input parsing (user input → canonical units)
  static double parseWeight(String input, {bool useImperial = false}) {
    final value = double.tryParse(input) ?? 0.0;
    return useImperial ? lbToKg(value) : value;
  }
  
  static double parseDistance(String input, {bool useImperial = false}) {
    final value = double.tryParse(input) ?? 0.0;
    return useImperial ? miToKm(value) : value;
  }
}
```

## 5. DerivedMetrics Entity (New)

### Purpose
Pure functions for calculating derived metrics from raw workout data. Keeps calculations separate from data models.

### Function Definitions
```dart
class DerivedMetrics {
  // Cardio metrics
  static double? calculatePace(double? distanceKm, int? durationSec) {
    if (distanceKm == null || durationSec == null || durationSec == 0) return null;
    return distanceKm / (durationSec / 3600); // km/h
  }
  
  static double? calculateSpeed(double? distanceKm, int? durationSec) {
    return calculatePace(distanceKm, durationSec); // Same calculation, different context
  }
  
  // HIIT metrics
  static int? calculateTotalWorkSec(int? rounds, int? workSec) {
    if (rounds == null || workSec == null) return null;
    return rounds * workSec;
  }
  
  static int? calculateTotalDurationSec(int? rounds, int? workSec, int? restSec) {
    if (rounds == null || workSec == null || restSec == null) return null;
    // Total time = (work + rest) * rounds - final rest period
    return rounds * (workSec + restSec) - restSec;
  }
  
  // Strength metrics (existing, moved here)
  static double? calculateVolume(double? weight, int? reps) {
    if (weight == null || reps == null) return null;
    return weight * reps;
  }
  
  // Stretch metrics
  static int? calculateTotalStretchTime(int? duration) => duration;
  
  // Utility metrics
  static double? calculateCaloriesBurned(
    ExerciseType type,
    int? durationSec,
    double? weight, // User weight, not lift weight
    {double? distanceKm, int? heartRate}
  ) {
    // Simplified calculation - can be enhanced later
    if (durationSec == null) return null;
    
    final durationMin = durationSec / 60.0;
    final baseCaloriesPerMin = switch (type) {
      ExerciseType.cardio => 10.0,
      ExerciseType.hiit => 12.0,
      ExerciseType.strength => 6.0,
      ExerciseType.bodyweight => 8.0,
      ExerciseType.stretch => 3.0,
    };
    
    double calories = baseCaloriesPerMin * durationMin;
    
    // Adjust for heart rate if available
    if (heartRate != null && heartRate > 100) {
      calories *= 1.2; // 20% increase for elevated HR
    }
    
    // Adjust for distance if available (running)
    if (distanceKm != null && type == ExerciseType.cardio) {
      calories += distanceKm * 50; // ~50 calories per km running
    }
    
    return calories;
  }
}
```

## Data Flow Architecture

### Input Flow
```
User Input → Widget → UnitConverter.parse → MetricRegistry.validate → ValidationService → WorkoutSet
```

### Display Flow  
```
WorkoutSet → UnitConverter.format → DerivedMetrics.calculate → UI Display
```

### Storage Flow
```
WorkoutSet → Database (canonical units only)
```

## Entity Relationships

```
Exercise (1) → (N) ExerciseEntry (1) → (N) WorkoutSet
    ↑                                                   ↑
    └─── MetricRegistry (config per ExerciseType) ────────┘
                               ↑
                    ValidationService (validates WorkoutSet data)
                               ↑
                    UnitConverter (formats for display)
                               ↑
                   DerivedMetrics (calculates from WorkoutSet)
```

## Migration Strategy

### Database Schema Migration (v5 → v6)
```sql
ALTER TABLE workout_sets_table 
ADD COLUMN distance_km REAL NULLABLE,
ADD COLUMN heart_rate INTEGER NULLABLE,
ADD COLUMN power_watts REAL NULLABLE, 
ADD COLUMN cadence INTEGER NULLABLE,
ADD COLUMN work_sec INTEGER NULLABLE,
ADD COLUMN rest_sec INTEGER NULLABLE,
ADD COLUMN rounds INTEGER NULLABLE,
ADD COLUMN hold_type TEXT NULLABLE;
```

### Data Migration
- Existing records automatically get NULL values for new fields
- No data transformation required
- Backward compatibility maintained through nullable types

## Testing Strategy

### Unit Tests Coverage
- **MetricRegistry**: 100% coverage (all types, fields, validators)
- **ValidationService**: 95% coverage (all validation rules)
- **UnitConverter**: 100% coverage (all conversion functions)
- **DerivedMetrics**: 100% coverage (all calculation functions)

### Integration Tests
- End-to-end workout creation for each exercise type
- Database migration testing with real data
- Form validation flows with invalid data

### Performance Tests
- Field validation <5ms per field
- Derived metric calculation <10ms
- Form rendering <16ms (60fps)

---

**Data model completed**: 2025-10-28 (reviewed and validated)
**All entities defined**: ✅
**Aligned with research findings**: ✅
**Ready for contract generation**: ✅
