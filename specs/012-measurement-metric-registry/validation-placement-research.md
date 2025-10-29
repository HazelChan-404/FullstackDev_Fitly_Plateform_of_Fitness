# Research: Validation Placement in Drift-Based Flutter Apps

**Date**: 2025-10-28  
**Context**: fitly app - Implementing MetricRegistry pattern with type-safe measurement validation  
**Scope**: Deciding where validators should live (model, DAO, service, or registry) in a Drift+Flutter architecture

---

## Executive Summary

After analyzing the fitly codebase and Flutter/Drift best practices, a **three-layer validation architecture** is recommended:

1. **Field-level validation** in MetricRegistry (type-safe, field-specific rules)
2. **Form-level validation** in dedicated ValidationService (cross-field consistency, business rules)
3. **UI validation** in widgets (real-time user feedback, UX concerns)

This approach ensures:
- Single source of truth (MetricRegistry)
- Clear separation of concerns
- Reusability across UI and service layers
- Type safety with Drift integration
- Comprehensive error handling

---

## Research Questions Answered

### Question 1: Can Drift Custom Types Enforce Validation on Write?

**Finding**: Limited but possible. Drift offers multiple approaches, each with tradeoffs.

#### Option A: Custom Type Validators (Recommended)
```dart
// In metric_registry.dart
class MetricRegistry {
  static const Map<String, bool Function(dynamic)> validators = {
    'heartRate': (value) => value is int && value >= 40 && value <= 220,
    'distanceKm': (value) => value is double && value > 0,
    'workSec': (value) => value is int && value > 0 && value <= 600,
  };
}

// Drift integration point - NO enforcement in schema
// Validation happens BEFORE insert/update
```

**Pros**:
- Centralized validation rules
- Easy to test independently
- Reusable in services and UI
- No database-level complexity

**Cons**:
- Validation not enforced at database level
- Requires service layer implementation
- Relies on application logic

#### Option B: Drift Custom Types (Complex, Not Recommended)
```dart
// Custom type - adds complexity with minimal benefit
class PositiveInt extends TypeConverter<int, int> {
  const PositiveInt();
  
  @override
  int mapToDart(dynamic fromDb) {
    if (fromDb is int && fromDb > 0) return fromDb;
    throw FormatException('Invalid positive int: $fromDb');
  }
  
  @override
  int mapToSql(int value) => value;
}

// Usage in table - inflates schema definition
class WorkoutSetsTable extends Table {
  IntColumn get workSec => intType.map(const PositiveInt()).nullable()();
}
```

**Pros**:
- Type safety at Dart level
- Enforces on deserialization

**Cons**:
- Verbose, repetitive for many fields
- Difficult to compose multiple rules
- Can't access other field values
- Throws exceptions on load (not ideal UX)

#### Option C: DAO-Level Validation (Current fitly approach)
```dart
// In workout_set_dao.dart
class WorkoutSetDao {
  Future<void> createWorkoutSet(WorkoutSetsTableCompanion set) async {
    final validation = validateWorkoutSet(set);
    if (!validation.isValid) {
      throw ValidationException(validation.errors);
    }
    await into(workoutSetsTable).insert(set);
  }
  
  ValidationResult validateWorkoutSet(WorkoutSetsTableCompanion set) {
    // Validation logic
  }
}
```

**Pros**:
- Gateway enforcement
- Access to full entity context
- Prevents invalid data entry

**Cons**:
- DAO becomes "god object"
- Can't reuse validation in UI forms
- Harder to unit test

#### Option D: Database Constraints (Low Impact)
```dart
// Drift doesn't support CHECK constraints easily
// Alternative: Triggers (SQLite feature, not exposed via Drift)
// Not recommended for this use case
```

---

### Question 2: Should Validation Happen in UI, Service Layer, or Both?

**Finding**: BOTH - but with clear separation of concerns.

#### Recommended Validation Flow

```
User Input (UI Widget)
    ↓
    ├─→ Real-time UI Validation
    │   ├─ Empty field check
    │   ├─ Format validation (regex for text)
    │   ├─ Type check (TextEditingController)
    │   └─ Quick feedback (error text in TextFormField)
    │
    ├─→ Submit Button
    │   └─ Enabled only if form passes field-level validation
    │
    ├─→ Service Layer Validation
    │   ├─ MetricRegistry.validateField() (field-level rules)
    │   ├─ ValidationService.validateConsistency() (cross-field)
    │   ├─ Business rules (e.g., pace checks for cardio)
    │   └─ Return ValidationResult with detailed errors
    │
    └─→ Database Persistence
        ├─ DAO.validateBeforeInsert() (safety net)
        └─ Store valid data only
```

#### Layer Responsibilities

**UI Layer** (Real-time Feedback):
- Empty/null checks
- Format validation (length, regex)
- Numeric range warnings (for UX feedback)
- Live error messages under fields
- Enable/disable submit button
- Show validation status indicator

**Service Layer** (Business Logic):
- Type-specific field validation (MetricRegistry)
- Cross-field consistency (ValidationService)
- Range validation with tolerance (warnings vs errors)
- Derived metric feasibility
- Complex business rules
- Return structured ValidationResult

**DAO Layer** (Safety Net):
- Final validation before insert
- Catch any bypassed validation
- Throw exception if invalid (should rarely happen)

#### Example: Cardio Heart Rate Validation

```dart
// ============== UI LAYER ==============
class HeartRateInput extends StatefulWidget {
  @override
  State<HeartRateInput> createState() => _HeartRateInputState();
}

class _HeartRateInputState extends State<HeartRateInput> {
  late TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  void _onChanged(String value) {
    setState(() {
      // Real-time UI validation
      if (value.isEmpty) {
        _errorText = null; // Optional field
      } else {
        final parsed = int.tryParse(value);
        if (parsed == null) {
          _errorText = 'Enter a number';
        } else if (parsed < 0) {
          _errorText = 'Heart rate must be positive';
        } else {
          _errorText = null; // Passes basic checks
        }
      }
    });
    
    // Notify parent
    widget.onChanged(value);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Heart Rate (BPM)',
        errorText: _errorText,
        hintText: '120-160',
      ),
      onChanged: _onChanged,
    );
  }
}

// ============== SERVICE LAYER ==============
class ValidationService {
  // Called when user submits form
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data) {
    final errors = <ValidationError>[];
    final warnings = <ValidationWarning>[];

    // Use MetricRegistry for field-level validation
    final registry = MetricRegistry.getConfig(type);
    
    for (final field in data.keys) {
      if (!registry.validateField(field, data[field])) {
        errors.add(ValidationError(
          fieldName: field,
          message: 'Invalid value for $field',
          code: ValidationCodes.invalidRange,
        ));
      }
    }

    // Cross-field consistency checks
    if (type == ExerciseType.cardio && data.containsKey('heartRate')) {
      final hr = data['heartRate'] as int?;
      if (hr != null && (hr < 100 || hr > 180)) {
        warnings.add(ValidationWarning(
          fieldName: 'heartRate',
          message: 'Unusual heart rate for typical cardio',
          suggestion: 'Heart rate is typically 100-180 BPM',
        ));
      }
    }

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }
}

// ============== DAO LAYER ==============
class WorkoutSetDao {
  Future<void> createWorkoutSet(WorkoutSetsTableCompanion set) async {
    // Final safety check - should rarely fail
    if (set.heartRate.present && set.heartRate.value != null) {
      if (set.heartRate.value! < 40 || set.heartRate.value! > 220) {
        throw const FormatException(
          'Heart rate must be between 40-220 BPM',
        );
      }
    }
    
    await into(workoutSetsTable).insert(set);
  }
}
```

---

### Question 3: How to Structure Validation for MetricRegistry Pattern?

**Finding**: Two-tier validation architecture integrates cleanly with MetricRegistry.

#### Architecture: MetricRegistry + ValidationService

```dart
// ============== TIER 1: MetricRegistry (Field-level) ==============

abstract class IMetricRegistry {
  /// Field-specific validation (type context required)
  bool validateField(ExerciseType type, String fieldName, dynamic value);
  
  /// Get validator function for a field
  bool Function(dynamic)? getFieldValidator(ExerciseType type, String fieldName);
}

class MetricRegistry implements IMetricRegistry {
  static final Map<ExerciseType, TypeConfig> _configs = {
    ExerciseType.cardio: TypeConfig(
      requiredFields: ['duration'],
      optionalFields: ['distanceKm', 'heartRate', 'powerWatts', 'cadence'],
      units: {
        'duration': 'sec',
        'distanceKm': 'km',
        'heartRate': 'bpm',
        'powerWatts': 'W',
        'cadence': 'rpm',
      },
      validators: {
        'duration': (v) => v is int && v > 0 && v <= 86400, // 24 hours max
        'distanceKm': (v) => v is double && v > 0 && v <= 500,
        'heartRate': (v) => v is int && v >= 40 && v <= 220,
        'powerWatts': (v) => v is double && v > 0 && v <= 5000,
        'cadence': (v) => v is int && v > 0 && v <= 200,
      },
      derivedMetrics: {
        'paceKmh': (data) {
          final distance = data['distanceKm'] as double?;
          final duration = data['duration'] as int?;
          if (distance == null || duration == null || duration == 0) return null;
          return distance / (duration / 3600);
        },
      },
      description: 'Track duration, distance, and optional metrics',
    ),
    // ... other types
  };

  @override
  bool validateField(ExerciseType type, String fieldName, dynamic value) {
    final config = _configs[type];
    if (config == null) return false;
    
    final validator = config.validators[fieldName];
    if (validator == null) return true; // Unknown field is allowed
    
    return validator(value);
  }
}

// ============== TIER 2: ValidationService (Form-level) ==============

abstract class IValidationService {
  /// Comprehensive validation combining all checks
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data);
  
  /// Cross-field consistency checks
  ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data);
  
  /// Get suggestions for fixing validation errors
  Map<String, String> getSuggestions(ExerciseType type, ValidationResult result);
}

class ValidationService implements IValidationService {
  final MetricRegistry _registry;
  
  ValidationService(this._registry);

  @override
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data) {
    final errors = <ValidationError>[];
    final warnings = <ValidationWarning>[];

    // 1. Required fields present
    final requiredResult = validateRequired(type, data);
    errors.addAll(requiredResult.errors);

    // 2. Field-level validation (via registry)
    final rangeResult = validateRanges(type, data);
    errors.addAll(rangeResult.errors);

    // 3. Cross-field consistency
    final consistencyResult = validateConsistency(type, data);
    warnings.addAll(consistencyResult.warnings);

    return ValidationResult(
      isValid: errors.isEmpty,
      errors: errors,
      warnings: warnings,
    );
  }

  ValidationResult validateRequired(ExerciseType type, Map<String, dynamic> data) {
    final errors = <ValidationError>[];
    final config = _registry.getConfig(type);

    for (final field in config.requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        errors.add(ValidationError(
          fieldName: field,
          message: 'This field is required for ${type.displayName}',
          code: ValidationCodes.requiredFieldMissing,
        ));
      }
    }

    return ValidationResult(isValid: errors.isEmpty, errors: errors, warnings: []);
  }

  ValidationResult validateRanges(ExerciseType type, Map<String, dynamic> data) {
    final errors = <ValidationError>[];

    for (final entry in data.entries) {
      if (entry.value == null) continue;

      if (!_registry.validateField(type, entry.key, entry.value)) {
        errors.add(ValidationError(
          fieldName: entry.key,
          message: 'Invalid value: ${entry.value}',
          invalidValue: entry.value,
          code: ValidationCodes.invalidRange,
        ));
      }
    }

    return ValidationResult(isValid: errors.isEmpty, errors: errors, warnings: []);
  }

  @override
  ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data) {
    final warnings = <ValidationWarning>[];

    switch (type) {
      case ExerciseType.cardio:
        // Check pace consistency
        final distance = data['distanceKm'] as double?;
        final duration = data['duration'] as int?;
        
        if (distance != null && duration != null && duration > 0) {
          final paceKmh = distance / (duration / 3600);
          
          // Walking: ~4-5 km/h, jogging: 8-10, sprinting: 20-30
          if (paceKmh < 2) {
            warnings.add(ValidationWarning(
              fieldName: 'distanceKm',
              message: 'Very slow pace for cardio',
              suggestion: 'Did you mean to enter more distance?',
            ));
          }
          if (paceKmh > 40) {
            warnings.add(ValidationWarning(
              fieldName: 'distanceKm',
              message: 'Very fast pace - verify distance is correct',
              suggestion: 'World record pace is ~45 km/h',
            ));
          }
        }
        
        // Check HR consistency
        final hr = data['heartRate'] as int?;
        if (hr != null && (hr < 100 || hr > 180)) {
          warnings.add(ValidationWarning(
            fieldName: 'heartRate',
            message: 'Unusual resting/peak heart rate',
            suggestion: 'Typical cardio HR range: 100-180 BPM',
          ));
        }
        break;

      case ExerciseType.hiit:
        // Check work:rest ratio
        final workSec = data['workSec'] as int?;
        final restSec = data['restSec'] as int?;
        
        if (workSec != null && restSec != null && workSec > 0) {
          final ratio = restSec / workSec;
          
          if (ratio > 3) {
            warnings.add(ValidationWarning(
              fieldName: 'restSec',
              message: 'Long rest period relative to work',
              suggestion: 'Typical work:rest is 1:1 to 1:2',
            ));
          }
        }
        break;

      default:
        break;
    }

    return ValidationResult(
      isValid: true,
      errors: [],
      warnings: warnings,
    );
  }

  @override
  Map<String, String> getSuggestions(ExerciseType type, ValidationResult result) {
    final suggestions = <String, String>{};

    for (final error in result.errors) {
      if (error.code == ValidationCodes.invalidRange) {
        suggestions[error.fieldName] = _getSuggestionForField(type, error.fieldName);
      }
    }

    for (final warning in result.warnings) {
      if (warning.suggestion != null) {
        suggestions[warning.fieldName] = warning.suggestion!;
      }
    }

    return suggestions;
  }

  String _getSuggestionForField(ExerciseType type, String fieldName) {
    // Return helpful suggestion based on type and field
    final suggestions = {
      ('cardio', 'heartRate'): 'Heart rate should be 40-220 BPM',
      ('cardio', 'distanceKm'): 'Distance should be positive (0.1 km minimum)',
      ('hiit', 'workSec'): 'Work duration should be 10-600 seconds',
      ('hiit', 'rounds'): 'Rounds should be 1-100',
    };
    
    return suggestions[(type, fieldName)] ?? 'Check this field value';
  }
}
```

#### Integration with DAO

```dart
class WorkoutSetDao extends DatabaseAccessor<AppDatabase> {
  final ValidationService validationService;

  WorkoutSetDao(AppDatabase db, this.validationService) : super(db);

  /// Create workout set with validation
  Future<void> createWorkoutSet(
    WorkoutSetsTableCompanion set,
    ExerciseType type,
  ) async {
    // Convert to validation map
    final data = {
      if (set.duration.present) 'duration': set.duration.value,
      if (set.weight.present) 'weight': set.weight.value,
      if (set.reps.present) 'reps': set.reps.value,
      if (set.distanceKm.present) 'distanceKm': set.distanceKm.value,
      if (set.heartRate.present) 'heartRate': set.heartRate.value,
      // ... etc
    };

    // Validate before insert
    final validation = validationService.validateAll(type, data);
    
    if (!validation.isValid) {
      throw ValidationException(
        message: 'Invalid workout set data',
        errors: validation.errors,
      );
    }

    // Safe to insert
    await into(workoutSetsTable).insert(set);
  }
}
```

---

### Question 4: What are Best Practices for Form-Level vs Field-Level Validation?

**Finding**: Clear division with MetricRegistry + ValidationService pattern.

#### Form-Level vs Field-Level: Detailed Comparison

| Aspect | Field-Level | Form-Level |
|--------|------------|-----------|
| **Location** | MetricRegistry | ValidationService |
| **Scope** | Single field validation | Multiple fields, business rules |
| **Examples** | Range checks, type checks | Required field presence, consistency |
| **Called from** | UI (onChange), Service, DAO | Service (on submit), DAO (before save) |
| **User Impact** | Real-time feedback | Submit-time feedback |
| **Reusable** | Yes (across all layers) | Yes (service + tests) |
| **Performance** | Fast (<1ms) | Moderate (~5ms) |
| **Testability** | Unit test easily | Unit + integration tests |

#### Implementation Pattern: Field-Level (MetricRegistry)

```dart
// Reusable in UI
class HeartRateInput extends StatefulWidget {
  final ExerciseType type;
  final Function(String?) onError;

  @override
  State<HeartRateInput> createState() => _HeartRateInputState();
}

class _HeartRateInputState extends State<HeartRateInput> {
  final _registry = MetricRegistry.instance;

  void _onChanged(String value) {
    if (value.isEmpty) {
      widget.onError(null);
      return;
    }

    final parsed = int.tryParse(value);
    if (parsed == null) {
      widget.onError('Enter a number');
      return;
    }

    // Use MetricRegistry field validator
    final isValid = _registry.validateField(
      widget.type,
      'heartRate',
      parsed,
    );

    if (!isValid) {
      widget.onError('Heart rate must be 40-220 BPM');
    } else {
      widget.onError(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: 'Heart Rate'),
      onChanged: _onChanged,
    );
  }
}
```

#### Implementation Pattern: Form-Level (ValidationService)

```dart
// Called on form submit
Future<void> _submitWorkoutSet(Map<String, dynamic> formData) async {
  final validation = validationService.validateAll(exerciseType, formData);

  if (!validation.isValid) {
    // Show errors to user
    _showValidationErrors(validation.errors);
    return;
  }

  if (validation.hasWarnings) {
    // Show warnings but allow proceed
    final confirmed = await _showConfirmation(validation.warnings);
    if (!confirmed) return;
  }

  // Save to database
  try {
    await workoutSetDao.createWorkoutSet(formData);
    _showSuccess();
  } catch (e) {
    _showError(e);
  }
}
```

---

## Best Practices Summary

### 1. Validation Architecture (Recommended)

```
┌─────────────────────────────────────────┐
│           UI WIDGETS                    │
│  (Real-time field validation)           │
│  Uses: MetricRegistry.validateField()   │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│         SERVICE LAYER                   │
│  (Business logic, cross-field checks)   │
│  Uses: ValidationService                │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│         DAO LAYER                       │
│  (Final safety check)                   │
│  Uses: DAO.validateBeforeInsert()       │
└─────────────────────────────────────────┘
                    ↓
┌─────────────────────────────────────────┐
│         DATABASE                        │
│  (Stores valid data only)               │
└─────────────────────────────────────────┘
```

### 2. MetricRegistry Responsibilities

```dart
class MetricRegistry {
  /// Field-specific validation rules
  /// - Type-dependent (ExerciseType required)
  /// - Single field scope
  /// - Reusable in UI, Service, DAO
  /// - Returns boolean (pass/fail)
  bool validateField(ExerciseType type, String fieldName, dynamic value);

  /// Get all validators for a type
  /// - Used by form-level validation
  /// - Enables custom validation logic
  Map<String, bool Function(dynamic)> getValidators(ExerciseType type);

  /// Provide validator functions
  /// - Used for real-time UI feedback
  /// - Decoupled from business logic
  bool Function(dynamic)? getFieldValidator(ExerciseType type, String field);
}
```

### 3. ValidationService Responsibilities

```dart
class ValidationService {
  /// Check required fields present
  ValidationResult validateRequired(ExerciseType type, Map<String, dynamic> data);

  /// Check field value ranges (delegates to MetricRegistry)
  ValidationResult validateRanges(ExerciseType type, Map<String, dynamic> data);

  /// Check cross-field consistency
  ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data);

  /// Comprehensive validation
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data);

  /// User-friendly suggestions for errors
  Map<String, String> getSuggestions(ExerciseType type, ValidationResult result);

  /// Check if data can be saved
  bool canSave(ValidationResult result);
}
```

### 4. Error Handling Patterns

```dart
/// Validation Error (prevents save)
class ValidationError {
  final String fieldName;
  final String message;
  final dynamic invalidValue;
  final String? code; // e.g., 'INVALID_RANGE'
  
  // Suitable for display to user
}

/// Validation Warning (allows save)
class ValidationWarning {
  final String fieldName;
  final String message;
  final dynamic suspiciousValue;
  final String? suggestion; // Helpful hint
  
  // Show to user but allow proceed
}

/// Validation Result
class ValidationResult {
  final bool isValid; // true if no errors (warnings OK)
  final List<ValidationError> errors; // Critical issues
  final List<ValidationWarning> warnings; // Non-critical issues
  
  // Helper methods
  bool get hasErrors => errors.isNotEmpty;
  bool get hasWarnings => warnings.isNotEmpty;
  bool get isClean => !hasErrors && !hasWarnings;
}
```

### 5. DAO Safety Pattern

```dart
// DAO should be defensive but not verbose
class WorkoutSetDao {
  Future<void> createWorkoutSet(
    WorkoutSetsTableCompanion set,
    ExerciseType type,
  ) async {
    // Quick sanity check (should rarely fail if service did its job)
    if (set.duration.present && set.duration.value != null) {
      if (set.duration.value! <= 0 || set.duration.value! > 86400) {
        throw const FormatException('Invalid duration');
      }
    }

    await into(workoutSetsTable).insert(set);
  }
}
```

---

## Integration with MetricRegistry Design

The MetricRegistry should provide:

```dart
/// TypeConfig - holds field metadata and validators
class TypeConfig {
  final List<String> requiredFields;
  final List<String> optionalFields;
  final Map<String, String> units;
  final Map<String, bool Function(dynamic)> validators; // ← KEY
  final Map<String, dynamic Function(Map<String, dynamic>)> derivedMetrics;
  final String description;
}

/// MetricRegistry - central configuration
abstract class IMetricRegistry {
  TypeConfig getConfig(ExerciseType type);
  
  /// Core validation method - used everywhere
  bool validateField(ExerciseType type, String fieldName, dynamic value) {
    final config = getConfig(type);
    final validator = config.validators[fieldName];
    return validator?.call(value) ?? true;
  }
}
```

---

## Recommendations for fitly Implementation

### 1. Create ValidationService (New)

**File**: `lib/services/validation_service.dart`

```dart
import 'package:fitly/database/metric_registry.dart';

class ValidationService {
  final MetricRegistry _registry;
  
  ValidationService(this._registry);
  
  // Implement IValidationService interface
  // Use MetricRegistry for field-level rules
  // Add form-level consistency checks
}
```

### 2. Update MetricRegistry (In Progress)

Ensure it provides `validators` map in TypeConfig:

```dart
class TypeConfig {
  final Map<String, bool Function(dynamic)> validators;
  // ... other fields
}
```

### 3. Update DAO Layer (Minimal Change)

```dart
class WorkoutSetDao {
  Future<void> createWorkoutSet(
    WorkoutSetsTableCompanion set,
    ExerciseType type,
  ) async {
    // Optionally validate before insert
    // await validationService.validateAll(type, data);
    
    await into(workoutSetsTable).insert(set);
  }
}
```

### 4. Update UI Widgets (Gradual)

Start with new cardio/HIIT forms:

```dart
class WorkoutSetInputForm extends ConsumerWidget {
  final ExerciseType type;
  
  void _onFieldChanged(String fieldName, dynamic value) {
    // Use MetricRegistry for real-time validation
    final registry = MetricRegistry.instance;
    final isValid = registry.validateField(type, fieldName, value);
    
    // Update UI error state
    setState(() => _fieldErrors[fieldName] = !isValid);
  }
  
  void _onSubmit() {
    // Use ValidationService for comprehensive check
    final validation = validationService.validateAll(type, _formData);
    
    if (!validation.isValid) {
      _showErrors(validation);
      return;
    }
    
    // Save
  }
}
```

### 5. Testing Strategy

```
├── Unit Tests
│   ├── MetricRegistry validators (30+ test cases)
│   ├── ValidationService.validateAll() (50+ test cases)
│   ├── ValidationService.validateConsistency() (20+ test cases)
│   └── ValidationService.getSuggestions() (15+ test cases)
│
├── Widget Tests
│   ├── HeartRateInput real-time validation
│   ├── DistanceInput error display
│   └── WorkoutSetForm submit validation
│
└── Integration Tests
    ├── End-to-end cardio workout creation
    ├── End-to-end HIIT workout creation
    └── Error recovery flows
```

---

## Decision Matrix: Where Should Validators Live?

| Location | Cardio Distance | Cardio HR | HIIT Rounds | Cross-field |
|----------|-----------------|-----------|-------------|------------|
| **Model** | ❌ (not testable) | ❌ | ❌ | ❌ |
| **DAO** | ⚠️ (not reusable) | ⚠️ | ⚠️ | ✅ |
| **Service** | ✅ (recommended) | ✅ | ✅ | ✅ |
| **Registry** | ✅ (recommended) | ✅ | ✅ | ❌ |

**Recommendation**:
- **Field-level**: MetricRegistry (reusable, testable)
- **Cross-field**: ValidationService (business logic)
- **Safety net**: DAO (defensive check)

---

## Conclusion

For the fitly app implementing MetricRegistry pattern:

1. **Store validators in MetricRegistry** - Field-specific rules belong in type configuration
2. **Implement ValidationService** - Form-level cross-field validation separate from registry
3. **Use both UI and Service validation** - Real-time feedback + comprehensive checks
4. **DAO is safety net** - Final check before database write
5. **Follow the research contracts** - `validation_contract.dart` and `metric_registry_api.dart` are well-designed

This architecture provides:
- ✅ Single source of truth (MetricRegistry)
- ✅ Clear separation of concerns
- ✅ Reusable validation logic
- ✅ Type-safe with Drift integration
- ✅ Excellent testability
- ✅ Extensible for future exercise types

