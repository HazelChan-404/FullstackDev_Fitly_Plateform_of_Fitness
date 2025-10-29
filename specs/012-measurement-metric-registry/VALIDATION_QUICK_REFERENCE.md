# Validation Quick Reference Guide

**Quick lookup table for implementing validation in fitly**

---

## Where to Put Validation Code

### Field-Level Validators (MetricRegistry)

**Single field, type-specific, reusable rules**

Location: `lib/database/metric_registry.dart` → `TypeConfig.validators`

```dart
// Example: Heart rate validation
'heartRate': (v) => v is int && v >= 40 && v <= 220
```

Used by:
- UI widgets (onChange events)
- ValidationService (range checks)
- DAO layer (safety net)

### Cross-Field Validators (ValidationService)

**Multiple fields, business logic, consistency checks**

Location: `lib/services/validation_service.dart`

Methods:
- `validateRequired()` - Check mandatory fields present
- `validateRanges()` - Delegate to MetricRegistry
- `validateConsistency()` - Cross-field rules
- `validateAll()` - Combines all three

Used by:
- Service layer (on form submit)
- DAO layer (before insert)

### UI Real-Time Validation

**Immediate feedback to user**

Location: `lib/features/workout/widgets/*.dart` (input widgets)

```dart
onChanged: (value) {
  final isValid = MetricRegistry.validateField(type, fieldName, value);
  setState(() => _error = isValid ? null : 'Invalid value');
}
```

---

## Decision Tree: Where Does This Validation Go?

```
Is it checking a single field?
├─ Yes
│  └─ Is it type-specific (depends on ExerciseType)?
│     ├─ Yes → MetricRegistry validators
│     └─ No → UI widget validation
│
└─ No (multiple fields)
   └─ ValidationService.validateConsistency()
```

---

## Examples by Exercise Type

### Cardio Validation

```dart
// Field-level (MetricRegistry)
final config = TypeConfig(
  requiredFields: ['duration'],
  optionalFields: ['distanceKm', 'heartRate', 'powerWatts', 'cadence'],
  validators: {
    'duration': (v) => v is int && v > 0 && v <= 86400,
    'distanceKm': (v) => v is double && v > 0 && v <= 500,
    'heartRate': (v) => v is int && v >= 40 && v <= 220,
    'powerWatts': (v) => v is double && v > 0 && v <= 5000,
    'cadence': (v) => v is int && v > 0 && v <= 200,
  },
);

// Form-level (ValidationService)
ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data) {
  // Check pace (distance / duration)
  final distance = data['distanceKm'] as double?;
  final duration = data['duration'] as int?;
  
  if (distance != null && duration != null && duration > 0) {
    final paceKmh = distance / (duration / 3600);
    if (paceKmh > 40) {
      return ValidationResult.warning([
        ValidationWarning(
          fieldName: 'distanceKm',
          message: 'Very fast pace - verify distance',
          suggestion: 'World record pace is 45 km/h',
        ),
      ]);
    }
  }
}
```

### HIIT Validation

```dart
// Field-level (MetricRegistry)
final config = TypeConfig(
  requiredFields: ['duration', 'workSec', 'restSec', 'rounds'],
  optionalFields: ['reps'],
  validators: {
    'duration': (v) => v is int && v > 0 && v <= 3600,
    'workSec': (v) => v is int && v > 0 && v <= 600,
    'restSec': (v) => v is int && v >= 0 && v <= 600,
    'rounds': (v) => v is int && v > 0 && v <= 100,
    'reps': (v) => v is int && v > 0 && v <= 1000,
  },
);

// Form-level (ValidationService)
ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data) {
  // Check work:rest ratio
  final workSec = data['workSec'] as int?;
  final restSec = data['restSec'] as int?;
  
  if (workSec != null && restSec != null && workSec > 0) {
    final ratio = restSec / workSec;
    if (ratio > 3) {
      return ValidationResult.warning([
        ValidationWarning(
          fieldName: 'restSec',
          message: 'Long rest relative to work',
          suggestion: 'Typical 1:1 to 1:2 ratio',
        ),
      ]);
    }
  }
}
```

---

## Error vs Warning

### Error (Prevents Save)

Critical issues that make data invalid:
- Required field missing
- Value out of valid range
- Invalid type/format

```dart
ValidationError(
  fieldName: 'heartRate',
  message: 'Heart rate must be 40-220 BPM',
  code: ValidationCodes.invalidRange,
)
```

### Warning (Allows Save)

Non-critical issues that seem unusual:
- Pace seems too fast (but possible)
- Heart rate outside typical range
- Work:rest ratio seems unbalanced

```dart
ValidationWarning(
  fieldName: 'heartRate',
  message: 'Unusual heart rate',
  suggestion: 'Typical cardio is 100-180 BPM',
)
```

---

## Common Validation Rules by Type

### Strength

```dart
{
  'weight': (v) => v is double && v > 0 && v <= 1000,
  'reps': (v) => v is int && v > 0 && v <= 1000,
}
```

### Bodyweight

```dart
{
  'reps': (v) => v is int && v > 0 && v <= 1000,
}
```

### Cardio

```dart
{
  'duration': (v) => v is int && v > 0 && v <= 86400, // 24h max
  'distanceKm': (v) => v is double && v > 0 && v <= 500,
  'heartRate': (v) => v is int && v >= 40 && v <= 220,
  'powerWatts': (v) => v is double && v > 0 && v <= 5000,
  'cadence': (v) => v is int && v > 0 && v <= 200,
}
```

### HIIT

```dart
{
  'duration': (v) => v is int && v > 0 && v <= 3600,
  'workSec': (v) => v is int && v > 0 && v <= 600,
  'restSec': (v) => v is int && v >= 0 && v <= 600,
  'rounds': (v) => v is int && v > 0 && v <= 100,
  'reps': (v) => v is int && v > 0 && v <= 1000,
}
```

### Stretch

```dart
{
  'duration': (v) => v is int && v > 0 && v <= 3600,
  'holdType': (v) => v is String && (v == 'static' || v == 'dynamic'),
}
```

---

## Validation Service Methods Quick Reference

```dart
class ValidationService {
  // Check required fields present
  ValidationResult validateRequired(
    ExerciseType type,
    Map<String, dynamic> data,
  ) {
    final config = registry.getConfig(type);
    final errors = <ValidationError>[];
    
    for (final field in config.requiredFields) {
      if (!data.containsKey(field) || data[field] == null) {
        errors.add(ValidationError(
          fieldName: field,
          message: 'Required for ${type.displayName}',
          code: ValidationCodes.requiredFieldMissing,
        ));
      }
    }
    
    return ValidationResult(isValid: errors.isEmpty, errors: errors, warnings: []);
  }

  // Check value ranges (delegates to registry)
  ValidationResult validateRanges(
    ExerciseType type,
    Map<String, dynamic> data,
  ) {
    final errors = <ValidationError>[];
    
    for (final entry in data.entries) {
      if (entry.value == null) continue;
      
      if (!registry.validateField(type, entry.key, entry.value)) {
        errors.add(ValidationError(
          fieldName: entry.key,
          message: 'Invalid value for ${entry.key}',
          code: ValidationCodes.invalidRange,
        ));
      }
    }
    
    return ValidationResult(isValid: errors.isEmpty, errors: errors, warnings: []);
  }

  // Check consistency across fields
  ValidationResult validateConsistency(
    ExerciseType type,
    Map<String, dynamic> data,
  ) {
    // Type-specific consistency checks
    // Return warnings for unusual values
  }

  // Comprehensive validation
  ValidationResult validateAll(
    ExerciseType type,
    Map<String, dynamic> data,
  ) {
    return ValidationResult(
      isValid: required.isValid && ranges.isValid,
      errors: [...required.errors, ...ranges.errors],
      warnings: consistency.warnings,
    );
  }
}
```

---

## UI Integration Pattern

```dart
class CardioSetInput extends StatefulWidget {
  @override
  State<CardioSetInput> createState() => _CardioSetInputState();
}

class _CardioSetInputState extends State<CardioSetInput> {
  late TextEditingController _hrController;
  String? _hrError;
  
  void _onHeartRateChanged(String value) {
    setState(() {
      if (value.isEmpty) {
        _hrError = null; // Optional
      } else {
        final parsed = int.tryParse(value);
        if (parsed == null) {
          _hrError = 'Enter a number';
        } else if (!registry.validateField(
          ExerciseType.cardio,
          'heartRate',
          parsed,
        )) {
          _hrError = 'Heart rate must be 40-220 BPM';
        } else {
          _hrError = null;
        }
      }
    });
  }
  
  void _onSubmit() {
    final data = {
      'duration': _durationValue,
      'distanceKm': _distanceValue,
      'heartRate': _hrValue,
    };
    
    final validation = validationService.validateAll(
      ExerciseType.cardio,
      data,
    );
    
    if (!validation.isValid) {
      // Show errors
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Fix these errors'),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: validation.errors
                .map((e) => Text('${e.fieldName}: ${e.message}'))
                .toList(),
          ),
        ),
      );
      return;
    }
    
    if (validation.hasWarnings) {
      // Show warnings but allow proceed
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Review these values'),
          content: Column(
            children: validation.warnings
                .map((w) => Text(w.message))
                .toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Edit'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _save(data);
              },
              child: Text('Continue'),
            ),
          ],
        ),
      );
      return;
    }
    
    // All valid, save
    _save(data);
  }
  
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _hrController,
      decoration: InputDecoration(
        labelText: 'Heart Rate (BPM)',
        errorText: _hrError,
      ),
      keyboardType: TextInputType.number,
      onChanged: _onHeartRateChanged,
    );
  }
}
```

---

## Testing Checklist

### Unit Tests (MetricRegistry)

- [ ] Each validator function (80+ test cases)
- [ ] Boundary values (0, max, min, null)
- [ ] Type checks (int vs double, etc)
- [ ] Each exercise type separately

### Unit Tests (ValidationService)

- [ ] validateRequired() for each type (10 tests)
- [ ] validateRanges() for each type (20 tests)
- [ ] validateConsistency() for each type (20 tests)
- [ ] validateAll() integration (20 tests)

### Widget Tests

- [ ] Real-time field validation
- [ ] Error message display
- [ ] Submit button enable/disable
- [ ] Form layout for each type

### Integration Tests

- [ ] Complete cardio workout flow
- [ ] Complete HIIT workout flow
- [ ] Complete stretch workflow
- [ ] Error handling and recovery

---

## Performance Targets

- Field validation: <1ms (MetricRegistry)
- Form validation: <5ms (ValidationService)
- UI update: <16ms (60fps)
- Database insert: <100ms

---

## Migration Checklist

- [ ] Add validators to TypeConfig
- [ ] Implement ValidationService
- [ ] Update DAO layer
- [ ] Add UI validation to forms
- [ ] Create unit tests
- [ ] Create widget tests
- [ ] Integration testing
- [ ] Documentation update

