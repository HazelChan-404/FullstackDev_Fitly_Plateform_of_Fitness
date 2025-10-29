# Validation Placement Research - Summary

**Date**: 2025-10-28  
**Status**: COMPLETE  
**Requested by**: fitly team  
**Context**: Designing validation architecture for MetricRegistry pattern

---

## What Was Researched

1. **Drift Custom Types and Validation Enforcement** - Can database-level types enforce validation?
2. **UI vs Service Layer Validation** - When should validation happen?
3. **MetricRegistry Integration** - How to structure validators for the registry pattern?
4. **Form vs Field Validation** - Best practices for different validation scopes?

---

## Key Findings

### Finding 1: Drift Custom Types Have Limited Use

Drift supports custom types for validation, but they're verbose and not ideal for this use case:

- Option A (Recommended): Custom type validators in MetricRegistry - clean, reusable
- Option B (Not recommended): Drift TypeConverter - adds schema complexity
- Option C (Current approach): DAO-level validation - not reusable in UI
- Option D (Not viable): Database constraints - not exposed via Drift

**Decision**: Store validators in MetricRegistry as simple boolean functions.

### Finding 2: Validation Should Happen in THREE Layers

Not either/or, but a clear three-layer approach:

1. **UI Layer** - Real-time feedback (onChange events)
2. **Service Layer** - Comprehensive validation (on submit)
3. **DAO Layer** - Safety net (before database insert)

Each layer uses the same validators from MetricRegistry, ensuring consistency.

### Finding 3: MetricRegistry Pattern Works Well

The existing contracts (`metric_registry_api.dart` and `validation_contract.dart`) are well-designed:

- MetricRegistry provides field-level validators
- ValidationService adds form-level consistency checks
- Clear separation of concerns
- Easy to test
- Reusable across all layers

### Finding 4: Error vs Warning Distinction is Important

Not all validation failures should prevent saving:

- **Errors**: Critical issues (missing fields, out of range)
- **Warnings**: Non-critical issues (unusual values, but valid)

Example: Heart rate of 180 BPM in cardio is unusual but not impossible.

---

## Recommended Architecture

### Three-Layer Validation

```
UI Widgets                    Real-time feedback
      ↓
Service Layer                 Comprehensive validation
      ↓
DAO Layer                     Final safety check
      ↓
Database                      Store valid data only
```

### Where Validators Live

| Layer | Responsibility | Validators | Location |
|-------|-----------------|-----------|----------|
| **MetricRegistry** | Field-specific rules | `Map<String, bool Function(dynamic)>` | `TypeConfig.validators` |
| **ValidationService** | Form-level checks | Required, consistency, cross-field | `lib/services/validation_service.dart` |
| **UI Widgets** | Real-time feedback | Type checks, format | `lib/features/workout/widgets/` |
| **DAO Layer** | Safety net | Basic sanity checks | `lib/database/daos.dart` |

---

## Decision Matrix: Where Should Each Type of Validation Go?

| Validation Type | Field-Level | Form-Level | Cross-Field | Result |
|-----------------|-------------|-----------|------------|--------|
| **Heart rate range** | MetricRegistry | ValidationService | - | 40-220 BPM |
| **Required fields** | - | ValidationService | Yes | Must be present |
| **Pace consistency** | - | ValidationService | Yes | distance/duration |
| **Work:rest ratio** | - | ValidationService | Yes | workSec/restSec |
| **Type validation** | UI Widget | - | - | int vs string |
| **Empty check** | UI Widget | - | - | .isEmpty |

---

## What Gets Implemented

### 1. MetricRegistry (Enhance Existing)

Add `validators` to TypeConfig:

```dart
class TypeConfig {
  final Map<String, bool Function(dynamic)> validators; // NEW
}

class MetricRegistry {
  bool validateField(ExerciseType type, String fieldName, dynamic value) {
    // Use validators from TypeConfig
  }
}
```

### 2. ValidationService (Create New)

Comprehensive form validation:

```dart
class ValidationService {
  // Required fields check
  ValidationResult validateRequired(ExerciseType type, Map<String, dynamic> data)
  
  // Range validation (delegates to MetricRegistry)
  ValidationResult validateRanges(ExerciseType type, Map<String, dynamic> data)
  
  // Cross-field consistency
  ValidationResult validateConsistency(ExerciseType type, Map<String, dynamic> data)
  
  // Combined validation
  ValidationResult validateAll(ExerciseType type, Map<String, dynamic> data)
}
```

### 3. UI Widgets (Update Gradually)

Real-time validation using MetricRegistry:

```dart
void _onFieldChanged(String fieldName, dynamic value) {
  final isValid = MetricRegistry.validateField(type, fieldName, value);
  setState(() => _fieldErrors[fieldName] = !isValid);
}
```

### 4. DAO Layer (Add Safety Checks)

Final defensive checks:

```dart
Future<void> createWorkoutSet(WorkoutSetsTableCompanion set) async {
  // Basic sanity check
  if (set.heartRate.present && set.heartRate.value != null) {
    if (set.heartRate.value! < 40 || set.heartRate.value! > 220) {
      throw FormatException('Invalid heart rate');
    }
  }
  
  await into(workoutSetsTable).insert(set);
}
```

---

## Example: Cardio Heart Rate Validation

### Field-Level (MetricRegistry)

```dart
TypeConfig(
  validators: {
    'heartRate': (v) => v is int && v >= 40 && v <= 220,
  },
)
```

### Form-Level (ValidationService)

```dart
// Check if field is required
// Check if value passes field validator
// Check consistency with other fields
if (hr != null && (hr < 100 || hr > 180)) {
  warnings.add(ValidationWarning(
    fieldName: 'heartRate',
    message: 'Unusual value',
    suggestion: 'Typical cardio HR: 100-180 BPM',
  ));
}
```

### UI Level

```dart
void _onHeartRateChanged(String value) {
  final parsed = int.tryParse(value);
  if (parsed != null && !registry.validateField(
    ExerciseType.cardio,
    'heartRate',
    parsed,
  )) {
    showError('Heart rate must be 40-220 BPM');
  }
}
```

---

## Benefits of This Approach

✅ **Single Source of Truth**
- All validation rules defined in MetricRegistry
- Changes in one place affect all layers
- Easy to maintain and extend

✅ **Clear Separation of Concerns**
- UI handles user feedback
- Service handles business logic
- DAO handles safety
- Registry handles configuration

✅ **Reusable Validation**
- Same validators used in UI, Service, DAO
- DRY principle - don't repeat validation logic
- Easy to test independently

✅ **Type-Safe with Drift**
- Works cleanly with Drift's structure
- No custom type converters needed
- Minimal schema complexity

✅ **Testable**
- Unit test validators (80+ test cases)
- Unit test service logic (60+ test cases)
- Widget tests for UI
- Integration tests for workflows

✅ **User Experience**
- Real-time feedback on field changes
- Clear error messages on submit
- Warnings don't prevent save
- Helpful suggestions for fixing issues

✅ **Extensible**
- Easy to add new exercise types
- Easy to add new validation rules
- Support for future fitness features

---

## Files Provided

### 1. validation-placement-research.md (28 KB)
Deep-dive research document covering:
- All four research questions
- Detailed analysis of each option
- Complete code examples
- Architecture patterns
- Best practices
- Testing strategies

### 2. VALIDATION_ARCHITECTURE_DECISION.md (5 KB)
Executive summary with:
- Final decision on three-layer validation
- Where validators live
- Why this approach works
- Key decisions and rejections
- Implementation checklist

### 3. VALIDATION_QUICK_REFERENCE.md (11 KB)
Quick lookup guide with:
- Where to put each type of validation
- Decision tree for new validation
- Examples for each exercise type
- Method signatures
- Testing checklist
- Performance targets

---

## Next Steps for Implementation

1. **Phase 1: Update MetricRegistry**
   - Add validators to TypeConfig
   - Test field validators thoroughly
   - Ensure all exercise types covered

2. **Phase 2: Create ValidationService**
   - Implement required field checks
   - Implement range validation
   - Add type-specific consistency checks
   - Create comprehensive validateAll()

3. **Phase 3: Update DAO Layer**
   - Add basic safety checks
   - Throw exceptions for invalid data
   - Update error handling

4. **Phase 4: Update UI**
   - Add real-time validation to cardio forms
   - Add real-time validation to HIIT forms
   - Add real-time validation to stretch forms
   - Show error messages

5. **Phase 5: Testing**
   - 80+ unit tests for validators
   - 60+ unit tests for service
   - Widget tests for UI
   - Integration tests for workflows

---

## Risk Assessment

### Low Risk
- MetricRegistry validators (simple boolean functions)
- Adding ValidationService (new, doesn't affect existing code)
- DAO safety checks (defensive, doesn't change behavior)

### Medium Risk
- UI validation changes (requires testing with users)
- Form layout updates (visual/UX testing needed)

### Mitigation
- Phased rollout (cardio first, then HIIT, then stretch)
- Comprehensive testing at each phase
- Feature flags if needed
- Backward compatibility maintained

---

## Performance Impact

- Field validation: <1ms (simple boolean checks)
- Form validation: <5ms (aggregating multiple checks)
- UI updates: <16ms (Flutter standard)
- Database insert: <100ms (no change from current)

---

## Conclusion

The recommended three-layer validation architecture:

1. Provides a single source of truth (MetricRegistry)
2. Enables reusable validation across all layers
3. Offers clear separation of concerns
4. Integrates cleanly with Drift
5. Is easy to test and maintain
6. Provides excellent user experience
7. Is extensible for future features

All provided documents align with the existing research contracts and represent the best practice approach for Flutter/Drift validation architecture.

---

## References

**Contract Documents** (already in repo):
- `contracts/metric_registry_api.dart` - Field-level validation API
- `contracts/validation_contract.dart` - Form-level validation API

**Related Documentation**:
- `spec.md` - Feature requirements
- `implementation_plan.md` - Implementation details
- `research.md` - Technical feasibility research

---

**Research Status**: Complete
**Ready for Implementation**: Yes
**All Questions Answered**: Yes
**Decision Made**: Yes (Three-layer validation)

