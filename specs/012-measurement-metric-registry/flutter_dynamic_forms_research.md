# Flutter Dynamic Form Patterns Research

**Date**: October 28, 2025
**Context**: fitly workout tracking app - type-driven form rendering for exercises
**Branch**: 012-measurement-metric-registry
**Focus**: Implementing dynamic forms for Cardio, HIIT, Strength, and Stretch exercises

---

## Executive Summary

This research analyzes Flutter patterns for rendering dynamic forms based on exercise type. The fitly app needs to display type-specific fields for different exercise types (Strength, Bodyweight, Cardio, HIIT, Stretch) without external form builder packages. 

**Recommendation**: Use a custom widget pattern with a type-safe field registry, avoiding external FormBuilder packages due to simplicity and performance needs.

---

## Questions Answered

### 1. FormBuilder Package vs Custom Widgets

#### FormBuilder Package (flutter_form_builder)
**Pros**:
- Rich ecosystem of field types
- Automatic validation management
- Built-in state management
- Cross-field validation support
- Good documentation

**Cons**:
- External dependency (not in current pubspec.yaml)
- Heavier bundle size
- Learning curve for custom field types
- Overkill for type-driven, simple field sets
- Adds complexity when most fields are TextFormField variants

#### Custom Widget Pattern (Recommended)
**Pros**:
- No external dependencies
- Full control over form logic
- Lightweight and performant
- Easy to integrate with existing Riverpod state management
- Each set form widget can be tailored to exercise type
- Easier testing and debugging

**Cons**:
- More boilerplate code initially
- Manual validation management
- Need custom state handling

**Verdict**: Use custom widgets. The fitly app already has:
- Existing custom set row widgets (BodyweightSetRow, IntervalSetRow)
- Riverpod for state management
- Simple validation requirements
- Performance-conscious architecture

---

### 2. Mapping ExerciseType Enum to Widget Lists

#### Current Implementation Analysis

The app already uses this pattern in `workout_session_screen.dart`:

```dart
switch (exerciseType) {
  case exercise_model.ExerciseType.cardio:
    defaultSet = ExerciseSet(
      reps: 1,
      weight: 0,
      isCompleted: false,
      duration: 30.0,
      calories: 200,
    );
    break;
  case exercise_model.ExerciseType.hiit:
    defaultSet = ExerciseSet(
      reps: 1,
      weight: 0,
      isCompleted: false,
      rounds: 3,
      workDuration: 30.0,
      restDuration: 15.0,
    );
    break;
  // ... etc
}
```

#### Recommended Approach: Field Registry Pattern

Instead of switch statements scattered throughout the codebase, create a centralized metric registry:

```dart
// lib/features/workout/models/metric_registry.dart

/// Defines which fields are valid for each exercise type
abstract class MetricRegistry {
  static const Map<ExerciseType, ExerciseMetrics> typeMetrics = {
    ExerciseType.strength: StrengthMetrics(),
    ExerciseType.bodyweight: BodyweightMetrics(),
    ExerciseType.cardio: CardioMetrics(),
    ExerciseType.hiit: HiitMetrics(),
    ExerciseType.stretch: StretchMetrics(),
  };

  static ExerciseMetrics getMetrics(ExerciseType type) {
    return typeMetrics[type] ?? StrengthMetrics();
  }

  /// Get list of field definitions for a type
  static List<SetFieldDefinition> getFieldsForType(ExerciseType type) {
    return getMetrics(type).fields;
  }
}

/// Abstract base for metric definitions
abstract class ExerciseMetrics {
  String get name;
  String get description;
  List<SetFieldDefinition> get fields;
  
  /// Create default set values for this exercise type
  ExerciseSet createDefaultSet();
  
  /// Validate set data
  ValidationResult validate(ExerciseSet set);
}

/// Field definitions for strength exercises
class StrengthMetrics extends ExerciseMetrics {
  @override
  final String name = 'Strength / Resistance';
  
  @override
  final String description = 'Track sets, reps, and weight';
  
  @override
  final List<SetFieldDefinition> fields = [
    SetFieldDefinition(
      name: 'weight',
      label: 'Weight',
      unit: 'kg',
      hint: 'e.g., 50',
      fieldType: FieldType.number,
      isRequired: false,
      validators: [RangeValidator(min: 0, max: 500)],
    ),
    SetFieldDefinition(
      name: 'reps',
      label: 'Reps',
      unit: null,
      hint: 'e.g., 10',
      fieldType: FieldType.number,
      isRequired: true,
      validators: [RangeValidator(min: 1, max: 1000)],
    ),
  ];
  
  @override
  ExerciseSet createDefaultSet() => ExerciseSet(
    reps: 10,
    weight: 0,
    isCompleted: false,
  );
  
  @override
  ValidationResult validate(ExerciseSet set) {
    final errors = <String>[];
    if (set.reps == null || set.reps! <= 0) {
      errors.add('Reps must be greater than 0');
    }
    if (set.weight != null && set.weight! < 0) {
      errors.add('Weight cannot be negative');
    }
    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }
}

/// Field definitions for cardio exercises
class CardioMetrics extends ExerciseMetrics {
  @override
  final String name = 'Cardio';
  
  @override
  final String description = 'Track duration, distance, heart rate';
  
  @override
  final List<SetFieldDefinition> fields = [
    SetFieldDefinition(
      name: 'duration',
      label: 'Duration',
      unit: 'min',
      hint: 'e.g., 30',
      fieldType: FieldType.number,
      isRequired: true,
      validators: [RangeValidator(min: 1, max: 480)],
    ),
    SetFieldDefinition(
      name: 'distanceKm',
      label: 'Distance',
      unit: 'km',
      hint: 'e.g., 5.5',
      fieldType: FieldType.decimal,
      isRequired: false,
      validators: [RangeValidator(min: 0, max: 100)],
    ),
    SetFieldDefinition(
      name: 'heartRate',
      label: 'Heart Rate',
      unit: 'bpm',
      hint: 'e.g., 150',
      fieldType: FieldType.number,
      isRequired: false,
      validators: [RangeValidator(min: 40, max: 220)],
      helpText: 'Optional - use 40-220 bpm range',
    ),
    SetFieldDefinition(
      name: 'calories',
      label: 'Calories Burned',
      unit: 'kcal',
      hint: 'e.g., 300',
      fieldType: FieldType.number,
      isRequired: false,
      validators: [RangeValidator(min: 0)],
    ),
  ];
  
  @override
  ExerciseSet createDefaultSet() => ExerciseSet(
    reps: 1,
    weight: 0,
    isCompleted: false,
    duration: 30.0,
    calories: 200,
  );
  
  @override
  ValidationResult validate(ExerciseSet set) {
    final errors = <String>[];
    
    if (set.duration == null || set.duration! <= 0) {
      errors.add('Duration is required');
    }
    
    if (set.heartRate != null) {
      if (set.heartRate! < 40 || set.heartRate! > 220) {
        errors.add('Heart rate should be between 40-220 bpm');
      }
    }
    
    if (set.distanceKm != null && set.distanceKm! < 0) {
      errors.add('Distance cannot be negative');
    }
    
    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }
}

/// Field definitions for HIIT exercises
class HiitMetrics extends ExerciseMetrics {
  @override
  final String name = 'HIIT';
  
  @override
  final String description = 'Track intervals and rounds';
  
  @override
  final List<SetFieldDefinition> fields = [
    SetFieldDefinition(
      name: 'rounds',
      label: 'Rounds',
      unit: null,
      hint: 'e.g., 4',
      fieldType: FieldType.number,
      isRequired: true,
      validators: [RangeValidator(min: 1, max: 100)],
    ),
    SetFieldDefinition(
      name: 'workDuration',
      label: 'Work Duration',
      unit: 's',
      hint: 'e.g., 30',
      fieldType: FieldType.number,
      isRequired: true,
      validators: [RangeValidator(min: 1, max: 300)],
    ),
    SetFieldDefinition(
      name: 'restDuration',
      label: 'Rest Duration',
      unit: 's',
      hint: 'e.g., 15',
      fieldType: FieldType.number,
      isRequired: true,
      validators: [RangeValidator(min: 1, max: 300)],
    ),
    SetFieldDefinition(
      name: 'reps',
      label: 'Reps per Round',
      unit: null,
      hint: 'e.g., 10',
      fieldType: FieldType.number,
      isRequired: false,
      validators: [RangeValidator(min: 1)],
      helpText: 'Average reps per round',
    ),
  ];
  
  @override
  ExerciseSet createDefaultSet() => ExerciseSet(
    reps: 1,
    weight: 0,
    isCompleted: false,
    rounds: 3,
    workDuration: 30.0,
    restDuration: 15.0,
  );
  
  @override
  ValidationResult validate(ExerciseSet set) {
    final errors = <String>[];
    
    if (set.rounds == null || set.rounds! <= 0) {
      errors.add('Rounds must be greater than 0');
    }
    if (set.workDuration == null || set.workDuration! <= 0) {
      errors.add('Work duration must be greater than 0');
    }
    if (set.restDuration == null || set.restDuration! <= 0) {
      errors.add('Rest duration must be greater than 0');
    }
    
    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }
}

/// Stretch exercise metrics
class StretchMetrics extends ExerciseMetrics {
  @override
  final String name = 'Stretch / Mobility';
  
  @override
  final String description = 'Track stretching sessions';
  
  @override
  final List<SetFieldDefinition> fields = [
    SetFieldDefinition(
      name: 'duration',
      label: 'Duration',
      unit: 'min',
      hint: 'e.g., 10',
      fieldType: FieldType.number,
      isRequired: true,
      validators: [RangeValidator(min: 1, max: 120)],
    ),
    SetFieldDefinition(
      name: 'holdType',
      label: 'Stretch Type',
      unit: null,
      hint: 'Static or dynamic',
      fieldType: FieldType.dropdown,
      isRequired: false,
      dropdownOptions: ['static', 'dynamic'],
    ),
  ];
  
  @override
  ExerciseSet createDefaultSet() => ExerciseSet(
    reps: 1,
    weight: 0,
    isCompleted: false,
    duration: 10.0,
  );
  
  @override
  ValidationResult validate(ExerciseSet set) {
    final errors = <String>[];
    if (set.duration == null || set.duration! <= 0) {
      errors.add('Duration is required');
    }
    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }
}

/// Field definition - describes a single form field
class SetFieldDefinition {
  final String name;           // Key for accessing data (e.g., 'weight', 'reps')
  final String label;          // Display label
  final String? unit;          // Unit symbol (e.g., 'kg', 'min')
  final String? hint;          // Placeholder hint
  final FieldType fieldType;   // Type of input field
  final bool isRequired;       // Whether field is required
  final List<FieldValidator> validators;  // Validation rules
  final String? helpText;      // Additional help text
  final List<String>? dropdownOptions;    // For dropdown fields
  
  const SetFieldDefinition({
    required this.name,
    required this.label,
    this.unit,
    this.hint,
    required this.fieldType,
    this.isRequired = false,
    this.validators = const [],
    this.helpText,
    this.dropdownOptions,
  });
}

enum FieldType {
  number,      // Integer input
  decimal,     // Float input
  text,        // Text input
  dropdown,    // Dropdown selection
  checkbox,    // Boolean toggle
  timer,       // Built-in timer
}

/// Validator interface
abstract class FieldValidator {
  ValidationError? validate(dynamic value);
}

/// Range validator
class RangeValidator extends FieldValidator {
  final num? min;
  final num? max;
  
  RangeValidator({this.min, this.max});
  
  @override
  ValidationError? validate(dynamic value) {
    if (value == null) return null;
    
    final num val = value is num ? value : num.tryParse(value.toString()) ?? 0;
    
    if (min != null && val < min!) {
      return ValidationError('Must be at least $min');
    }
    if (max != null && val > max!) {
      return ValidationError('Must not exceed $max');
    }
    
    return null;
  }
}

class ValidationError {
  final String message;
  ValidationError(this.message);
}

class ValidationResult {
  final bool isValid;
  final List<String> errors;
  
  ValidationResult({required this.isValid, this.errors = const []});
}
```

#### Benefits of This Approach

1. **Single Source of Truth**: All metric definitions in one place
2. **Maintainability**: Easy to add new exercise types
3. **Testability**: Each metric class can be tested independently
4. **Type Safety**: Dart enums prevent typos
5. **Extensibility**: Easy to add derived fields, custom validators
6. **Performance**: No runtime lookups, compile-time optimization

---

### 3. Performance Considerations for Dynamic Form Rendering

#### Key Findings

**Current Implementation Strengths**:
- Two separate widgets (BodyweightSetRow, IntervalSetRow) avoid excessive rebuilds
- Direct setState() updates in parent keep widget tree shallow
- ExerciseSet class holds all data, reducing prop drilling

**Potential Performance Issues**:

1. **Over-rebuilding**: If entire form tree rebuilds on single field change
2. **Large Lists**: Many exercises/sets can cause performance degradation
3. **Complex Validators**: Synchronous validation on each keystroke

#### Optimization Strategies

```dart
// 1. Use RepaintBoundary for expensive widgets
class _SetInputField extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        // Field content
      ),
    );
  }
}

// 2. Debounce validation for async operations
class _ValidatingTextField extends StatefulWidget {
  // ...
  @override
  State<_ValidatingTextField> createState() => _ValidatingTextFieldState();
}

class _ValidatingTextFieldState extends State<_ValidatingTextField> {
  Timer? _validationTimer;
  
  @override
  void dispose() {
    _validationTimer?.cancel();
    super.dispose();
  }
  
  void _onChanged(String value) {
    _validationTimer?.cancel();
    _validationTimer = Timer(const Duration(milliseconds: 500), () {
      // Run validation
      final error = widget.validator?.validate(value);
      setState(() => _lastError = error);
    });
  }
  
  @override
  Widget build(BuildContext context) {
    // Build field
  }
}

// 3. Use const widgets where possible
const SizedBox(height: 8),  // Reuse constant instances

// 4. ListView with item builder (lazy loading)
ListView.builder(
  itemCount: exercise.sets.length,
  itemBuilder: (context, index) => _SetRow(...),
)

// 5. Memoization for expensive calculations
class ExerciseMetrics {
  late final List<SetFieldDefinition> _cachedFields = _computeFields();
  
  List<SetFieldDefinition> get fields => _cachedFields;
  
  List<SetFieldDefinition> _computeFields() {
    // Complex field computation once
  }
}
```

#### Performance Metrics to Monitor

```dart
// Benchmark metric registry lookup
final stopwatch = Stopwatch()..start();
final metrics = MetricRegistry.getMetrics(ExerciseType.cardio);
stopwatch.stop();
print('Metric lookup: ${stopwatch.elapsedMilliseconds}ms');  // Should be <1ms

// Monitor widget rebuild frequency
class DebugBuildCounter extends StatelessWidget {
  static int buildCount = 0;
  
  @override
  Widget build(BuildContext context) {
    buildCount++;
    print('SetField rebuilt: $buildCount times');
    return Container();
  }
}
```

#### Recommended Limits

- **Maximum fields per set**: 10 (current max is 8)
- **Maximum sets per exercise**: 100 (with lazy loading)
- **Maximum exercises per workout**: 50
- **Validation debounce**: 300-500ms

---

### 4. Form State Management for Different Field Sets

#### Current Pattern Analysis

The app uses:
- **Parent widget state** (WorkoutSessionScreen) with setState()
- **Individual field callbacks** for each metric
- **Riverpod providers** for persistent data

Example from workout_session_screen.dart:
```dart
void _updateSetReps(int exerciseIndex, int setIndex, int reps) {
  setState(() {
    _exercises[exerciseIndex].sets[setIndex].reps = reps;
  });
}

void _updateSetDuration(int exerciseIndex, int setIndex, double? duration) {
  setState(() {
    _exercises[exerciseIndex].sets[setIndex].duration = duration;
  });
}
```

#### Recommended Enhanced Pattern: Type-Safe State Management

```dart
// lib/features/workout/providers/set_form_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Notifier for managing a single set's form state
class SetFormNotifier extends StateNotifier<ExerciseSet> {
  final ExerciseType exerciseType;
  final ExerciseMetrics metrics;
  
  SetFormNotifier({
    required ExerciseSet initialSet,
    required this.exerciseType,
    required this.metrics,
  }) : super(initialSet) {
    // Initialize with metrics-specific defaults if needed
  }
  
  /// Update a field based on registry definition
  void updateField(String fieldName, dynamic value) {
    // Validate against field definition
    final fieldDef = metrics.fields
        .firstWhereOrNull((f) => f.name == fieldName);
    
    if (fieldDef == null) {
      debugPrint('⚠️ Field not found in metrics: $fieldName');
      return;
    }
    
    // Run field validators
    for (final validator in fieldDef.validators) {
      final error = validator.validate(value);
      if (error != null) {
        debugPrint('Validation error for $fieldName: ${error.message}');
        // Could store error state if needed
        return;
      }
    }
    
    // Update state with new value
    state = _updateSetField(state, fieldName, value);
  }
  
  /// Generic field updater using reflection/pattern matching
  ExerciseSet _updateSetField(
    ExerciseSet set,
    String fieldName,
    dynamic value,
  ) {
    // Use copyWith or manual updates
    switch (fieldName) {
      case 'reps':
        return set.copyWith(reps: value as int?);
      case 'weight':
        return set.copyWith(weight: value as double?);
      case 'duration':
        return set.copyWith(duration: value as double?);
      case 'calories':
        return set.copyWith(calories: value as int?);
      case 'distanceKm':
        return set.copyWith(distanceKm: value as double?);
      case 'heartRate':
        return set.copyWith(heartRate: value as int?);
      case 'rounds':
        return set.copyWith(rounds: value as int?);
      case 'workDuration':
        return set.copyWith(workDuration: value as double?);
      case 'restDuration':
        return set.copyWith(restDuration: value as double?);
      case 'holdType':
        return set.copyWith(holdType: value as String?);
      default:
        debugPrint('⚠️ Unknown field: $fieldName');
        return set;
    }
  }
  
  /// Validate entire set against metrics
  ValidationResult validateSet() {
    return metrics.validate(state);
  }
  
  /// Mark set as complete
  void markComplete() {
    state = state.copyWith(isCompleted: true);
  }
  
  /// Reset to initial state
  void reset() {
    state = metrics.createDefaultSet();
  }
}

/// Provider for set form state - family allows multiple sets
final setFormProvider = StateNotifierProvider.family<
  SetFormNotifier,
  ExerciseSet,
  (String exerciseId, int setIndex)
>((ref, params) {
  final exerciseId = params.$1;
  final setIndex = params.$2;
  
  // Get exercise type from exercise registry
  final exerciseType = _getExerciseType(exerciseId); // TODO: implement
  final metrics = MetricRegistry.getMetrics(exerciseType);
  
  // Create initial set
  final initialSet = metrics.createDefaultSet();
  
  return SetFormNotifier(
    initialSet: initialSet,
    exerciseType: exerciseType,
    metrics: metrics,
  );
});

/// Form validation state provider
final setFormValidationProvider = Provider.family<ValidationResult, (String, int)>(
  (ref, params) {
    final setForm = ref.watch(setFormProvider(params));
    final exerciseType = _getExerciseType(params.$1);
    final metrics = MetricRegistry.getMetrics(exerciseType);
    
    return metrics.validate(setForm);
  },
);

/// Usage in widget
class SetFormFieldWidget extends ConsumerWidget {
  final String exerciseId;
  final int setIndex;
  final SetFieldDefinition fieldDef;
  
  const SetFormFieldWidget({
    required this.exerciseId,
    required this.setIndex,
    required this.fieldDef,
  });
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setForm = ref.watch(setFormProvider((exerciseId, setIndex)));
    final validation = ref.watch(setFormValidationProvider((exerciseId, setIndex)));
    
    return TextField(
      initialValue: _getFieldValue(setForm, fieldDef.name).toString(),
      decoration: InputDecoration(
        labelText: fieldDef.label,
        suffixText: fieldDef.unit,
        hintText: fieldDef.hint,
        errorText: validation.errors.firstOrNull,
      ),
      onChanged: (value) {
        ref
            .read(setFormProvider((exerciseId, setIndex)).notifier)
            .updateField(fieldDef.name, value);
      },
    );
  }
  
  dynamic _getFieldValue(ExerciseSet set, String fieldName) {
    switch (fieldName) {
      case 'reps':
        return set.reps;
      case 'weight':
        return set.weight;
      // ... etc
      default:
        return '';
    }
  }
}
```

#### Benefits of Riverpod Approach

1. **Reactive**: UI updates automatically on state change
2. **Scoped**: Each set has isolated state
3. **Testable**: Easy to test notifiers in isolation
4. **Debuggable**: Riverpod DevTools shows state changes
5. **No Manual Callbacks**: Eliminates prop drilling

#### Comparison: setState vs Riverpod

| Aspect | setState | Riverpod |
|--------|----------|----------|
| Simplicity | Low (many callbacks) | Higher (declarative) |
| Performance | Manual optimization | Automatic fine-grained |
| Testability | Difficult | Easy |
| Scalability | Poor (callback hell) | Excellent |
| Current App | Actively used | Already integrated |

**Recommendation**: Hybrid approach:
- Keep simple parent workout state in setState (exercise list)
- Use Riverpod for individual set forms (field-level state)

---

## Implementation Roadmap

### Phase 1: Metric Registry Foundation
1. Create `metric_registry.dart` with all metric classes
2. Update ExerciseSet model with new cardio/HIIT fields
3. Database migration to add new columns
4. Unit tests for metrics and validators

### Phase 2: Type-Safe Form Widgets
1. Create `type_driven_set_form.dart` widget builder
2. Implement dynamic field rendering based on metrics
3. Add field-specific validators
4. Performance optimization (debouncing, memoization)

### Phase 3: Riverpod Integration
1. Create `set_form_provider.dart` with state notifiers
2. Integrate into existing workout session screen
3. Refactor set update callbacks to use Riverpod
4. Add validation state watching

### Phase 4: UI/UX Polish
1. Add visual indicators for required fields
2. Implement field-specific help text
3. Add derived field displays (pace, speed, total work time)
4. Error message styling and positioning

### Phase 5: Testing & Optimization
1. Unit tests for metric registry
2. Widget tests for set forms
3. Performance benchmarking
4. Integration tests with full workout flow

---

## Code Examples for Each Pattern

### Pattern 1: Simple Custom Widget (Current)
```dart
class BodyweightSetRow extends StatefulWidget {
  final ExerciseSet set;
  final Function(int) onUpdateReps;
  
  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: (value) {
        final reps = int.tryParse(value) ?? widget.set.reps;
        widget.onUpdateReps(reps);
      },
    );
  }
}
```

**Use when**: Simple type with few fields, parent manages state

---

### Pattern 2: Metric-Driven Dynamic Widget (Recommended)
```dart
class DynamicSetForm extends StatelessWidget {
  final ExerciseSet set;
  final ExerciseType type;
  final Function(String, dynamic) onFieldChanged;
  
  @override
  Widget build(BuildContext context) {
    final metrics = MetricRegistry.getMetrics(type);
    
    return Column(
      children: metrics.fields.map((field) {
        return SetFormField(
          definition: field,
          value: _getFieldValue(set, field.name),
          onChanged: (value) => onFieldChanged(field.name, value),
        );
      }).toList(),
    );
  }
}
```

**Use when**: Multiple field types per exercise, reusable components

---

### Pattern 3: Full Riverpod Integration (Advanced)
```dart
class RiverpodSetForm extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setForm = ref.watch(setFormProvider(key));
    final validation = ref.watch(setFormValidationProvider(key));
    
    return SetFormBuilder(
      fields: setForm.metrics.fields,
      values: setForm,
      errors: validation.errors,
      onFieldChange: (field, value) {
        ref.read(setFormProvider(key).notifier)
            .updateField(field, value);
      },
    );
  }
}
```

**Use when**: Complex validation, cross-field dependencies, multi-step forms

---

## Validation Strategy

### Field-Level Validation
```dart
class SetFieldDefinition {
  final List<FieldValidator> validators;
  
  ValidationError? validate(dynamic value) {
    for (final validator in validators) {
      final error = validator.validate(value);
      if (error != null) return error;
    }
    return null;
  }
}

// Usage
final repsField = SetFieldDefinition(
  validators: [
    RangeValidator(min: 1, max: 1000),
    RequiredValidator(),
  ],
);
```

### Set-Level Validation
```dart
abstract class ExerciseMetrics {
  ValidationResult validate(ExerciseSet set) {
    final errors = <String>[];
    
    // Cross-field validation
    if (set.duration != null && set.distance != null) {
      final pace = set.duration! / set.distance!;
      if (pace < 2 || pace > 30) {
        errors.add('Pace seems unrealistic');
      }
    }
    
    return ValidationResult(isValid: errors.isEmpty, errors: errors);
  }
}
```

### Derived Field Calculation
```dart
extension CardioSetExtension on ExerciseSet {
  // Calculate speed from duration and distance
  double? get speedKmh {
    if (duration == null || distanceKm == null) return null;
    if (duration == 0) return null;
    final hours = duration! / 3600;
    return distanceKm! / hours;
  }
  
  // Calculate pace from duration and distance
  Duration? get pace {
    if (duration == null || distanceKm == null) return null;
    if (distanceKm == 0) return null;
    final secondsPerKm = (duration! / distanceKm!).toInt();
    return Duration(seconds: secondsPerKm);
  }
}
```

---

## Testing Strategy

```dart
// test/features/workout/models/metric_registry_test.dart

void main() {
  group('MetricRegistry', () {
    test('CardioMetrics has all required fields', () {
      final cardio = MetricRegistry.getMetrics(ExerciseType.cardio);
      expect(cardio.fields.map((f) => f.name), contains('duration'));
      expect(cardio.fields.map((f) => f.name), contains('distanceKm'));
    });
    
    test('StrangthMetrics validates weight', () {
      final strength = MetricRegistry.getMetrics(ExerciseType.strength);
      final invalidSet = ExerciseSet(weight: -10);
      final result = strength.validate(invalidSet);
      expect(result.isValid, false);
      expect(result.errors, contains(anything));
    });
  });
}
```

---

## Migration Path from Current Implementation

### Step 1: Keep Existing Widgets
- BodyweightSetRow, IntervalSetRow remain for now
- Add new CardioSetRow, StretchSetRow for new types

### Step 2: Extract Shared Logic
- Create SetFieldDefinition models
- Extract validation logic to registry

### Step 3: Unified Form Widget
- Create DynamicSetForm that renders any type
- Gradually migrate existing rows to use it

### Step 4: Full Rollout
- Replace all custom set rows with DynamicSetForm
- Switch to Riverpod-based state management

---

## Summary Table

| Approach | Complexity | Performance | Maintainability | Recommendation |
|----------|-----------|-------------|-----------------|---|
| **Raw switch statements** | Low | High | Poor | Legacy, phase out |
| **Custom set widgets** | Medium | High | Medium | Current state, OK |
| **Metric registry** | Medium | High | Excellent | **Adopt now** |
| **FormBuilder package** | High | Medium | Good | Not needed |
| **Full Riverpod forms** | High | High | Excellent | Future enhancement |

---

## Conclusion

For fitly's 012-measurement-metric-registry feature:

1. **Widget Pattern**: Use custom widgets + metric registry (no FormBuilder)
2. **Enum Mapping**: Build centralized MetricRegistry with type-safe field definitions
3. **Performance**: Implement field-level debouncing, const widgets, lazy loading
4. **State Management**: Hybrid approach - setState for parent, Riverpod for field state
5. **Validation**: Multi-level (field, set, cross-field) with error messages
6. **Testing**: Unit test metrics, widget test forms, integration test flows

This approach balances simplicity with flexibility, avoiding over-engineering while providing a solid foundation for future exercise type additions.
