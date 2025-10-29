# Validation Architecture Decision

**Date**: 2025-10-28  
**Status**: DECIDED  
**Scope**: Where validators live in MetricRegistry pattern

---

## Final Decision: Three-Layer Validation

### Layers

1. **MetricRegistry** (Field-level validators)
   - Store: `validators` map in TypeConfig
   - Usage: UI real-time validation, Service layer field checks
   - Example: `bool validateField(ExerciseType, String fieldName, dynamic value)`

2. **ValidationService** (Form-level validators)
   - Check: Required fields, cross-field consistency, business rules
   - Usage: Service layer comprehensive validation before save
   - Example: `ValidationResult validateAll(ExerciseType, Map<String, dynamic> data)`

3. **DAO Layer** (Safety net)
   - Check: Final sanity check before database insert
   - Usage: Defensive programming, should rarely fail
   - Example: Basic range checks on critical fields

### Why This Works

✅ **Single Source of Truth**: MetricRegistry defines all field rules  
✅ **Clear Separation**: UI feedback vs Business logic vs Database safety  
✅ **Reusable**: Validators work in UI, Service, and DAO  
✅ **Type-Safe**: Works cleanly with Drift  
✅ **Testable**: Each layer tested independently  
✅ **Maintainable**: Changes to rules in one place  

---

## What Goes Where

### MetricRegistry (via TypeConfig)

```dart
class TypeConfig {
  // Field validators - type-dependent, reusable
  final Map<String, bool Function(dynamic)> validators = {
    'distanceKm': (v) => v is double && v > 0 && v <= 500,
    'heartRate': (v) => v is int && v >= 40 && v <= 220,
    'workSec': (v) => v is int && v > 0 && v <= 600,
  };
}
```

### ValidationService

```dart
class ValidationService {
  // Required fields - which fields must be present
  ValidationResult validateRequired(ExerciseType type, Map<String, dynamic> data)
  
  // Ranges - delegates to MetricRegistry validators
  ValidationResult validateRanges(ExerciseType type, Map<String, dynamic> data)
  
  // Cross-field consistency - pace, HR, work:rest ratios
  ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data)
  
  // Comprehensive - combines all three
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data)
}
```

### DAO Layer

```dart
class WorkoutSetDao {
  // Quick sanity check - should rarely fail
  Future<void> createWorkoutSet(WorkoutSetsTableCompanion set) async {
    if (set.heartRate.present && set.heartRate.value != null) {
      if (set.heartRate.value! < 40 || set.heartRate.value! > 220) {
        throw FormatException('Invalid HR');
      }
    }
    await insert(set);
  }
}
```

---

## Validation Flow in Practice

```
User types "200" in Heart Rate field
         ↓
UI validates immediately (real-time feedback)
  - Call MetricRegistry.validateField()
  - Show error under field: "Max 220 BPM"
         ↓
User clicks Submit
  - Disable button until form passes UI validation
         ↓
Service validates comprehensively
  - Call ValidationService.validateAll()
  - Check required fields (MetricRegistry)
  - Check ranges (MetricRegistry)
  - Check consistency (custom rules)
  - Return ValidationResult with errors + warnings
         ↓
If valid, save to database
  - DAO does final sanity check (should pass)
  - Insert into database
         ↓
Success / Error shown to user
```

---

## Key Decisions

### NOT Drift Custom Types
Rejected because:
- Verbose for many fields
- Can't compose rules
- Throws on deserialize (bad UX)
- Hard to test

### NOT DAO-Only Validation
Rejected because:
- Can't reuse in UI
- Becomes god object
- Hard to test
- No real-time feedback

### NOT Model Validation
Rejected because:
- Models are data, not logic
- Hard to test
- Mixes concerns
- Not reusable

---

## Implementation Checklist

- [ ] Add `validators` map to TypeConfig in MetricRegistry
- [ ] Implement ValidationService with validateAll(), validateRequired(), etc.
- [ ] Update DAO layer with basic safety checks
- [ ] Add UI real-time validation using MetricRegistry
- [ ] Create unit tests for validators (80+ test cases)
- [ ] Create widget tests for form validation
- [ ] Integration tests for complete workflow

---

## File References

- **Contracts**: `/specs/012-measurement-metric-registry/contracts/`
  - `metric_registry_api.dart` - Field-level validation interface
  - `validation_contract.dart` - Form-level validation interface

- **Detailed Research**: `/specs/012-measurement-metric-registry/validation-placement-research.md`
  - Complete analysis with examples
  - Decision matrix
  - Best practices

---

## Next Steps

1. Implement MetricRegistry with validators in TypeConfig
2. Create ValidationService with cross-field logic
3. Update UI forms to use real-time validation
4. Add DAO safety checks
5. Write comprehensive tests

