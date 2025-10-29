# Flutter Dynamic Form Patterns - Quick Reference

Research Document: `/specs/012-measurement-metric-registry/flutter_dynamic_forms_research.md`
Date: October 28, 2025

## Key Recommendations

### 1. Widget Pattern Decision

**Recommendation: Custom Widgets + Metric Registry (NOT FormBuilder)**

| Criteria | FormBuilder | Custom Widgets |
|----------|-------------|---|
| External Dependency | Yes | No |
| Bundle Size | Larger | Smaller |
| Learning Curve | Steep | Minimal |
| Flexibility | Limited | Full |
| Current Fit | Poor | Excellent |
| **Choose** | ❌ | ✅ |

**Why**: fitly already has custom set widgets (BodyweightSetRow, IntervalSetRow), uses Riverpod, and has simple field requirements.

---

### 2. Enum to Widget Mapping Solution

**Pattern: Centralized MetricRegistry**

Current problem:
```dart
// Scattered switch statements in multiple files
switch (exerciseType) {
  case ExerciseType.cardio:
    defaultSet = ExerciseSet(duration: 30.0, calories: 200);
  // ...
}
```

Solution structure:
```
lib/features/workout/models/metric_registry.dart
├── MetricRegistry (static registry)
├── ExerciseMetrics (abstract base)
├── StrengthMetrics extends ExerciseMetrics
├── CardioMetrics extends ExerciseMetrics
├── HiitMetrics extends ExerciseMetrics
├── BodyweightMetrics extends ExerciseMetrics
├── StretchMetrics extends ExerciseMetrics
├── SetFieldDefinition (field descriptor)
├── FieldType enum
├── FieldValidator interface
└── ValidationResult class
```

Benefits:
- Single source of truth
- Type-safe (compile-time checking)
- Easy to extend with new types
- Testable in isolation

---

### 3. Performance Strategy

#### Key Findings
- Current implementation is solid (separate widgets avoid rebuilds)
- Main risks: large lists, excessive rebuilds, sync validation

#### Optimization Checklist
- [ ] Use RepaintBoundary for expensive widgets
- [ ] Debounce validation (300-500ms)
- [ ] Use const constructors where possible
- [ ] Lazy loading with ListView.builder
- [ ] Cache field definitions in metrics

#### Performance Limits
- Max 10 fields per set form ✓
- Max 100 sets per exercise (with lazy loading)
- Max 50 exercises per workout
- Metric lookup <1ms (use const registry)

#### Monitoring
```dart
// Benchmark metric registry
final stopwatch = Stopwatch()..start();
final metrics = MetricRegistry.getMetrics(ExerciseType.cardio);
stopwatch.stop();  // Should be <1ms
```

---

### 4. State Management Architecture

#### Recommended Hybrid Approach

```
Parent Level (WorkoutSessionScreen)
└── setState() for exercise list
    └── Riverpod for individual set forms
```

Implementation:
```dart
// Parent: Simple setState
setState(() {
  _exercises[index].sets.removeAt(setIndex);
});

// Individual sets: Riverpod
final setForm = ref.watch(setFormProvider((exerciseId, setIndex)));
ref.read(setFormProvider(...).notifier).updateField('reps', 10);
```

#### Why Hybrid?
1. Parent state (exercise list) is simple and stable
2. Individual set forms benefit from Riverpod's reactivity
3. Avoids massive callback chains (callback hell)
4. Each set form is independently testable

#### Comparison Table

| Aspect | setState | Riverpod |
|--------|----------|----------|
| Simplicity | Simple for lists | Better for forms |
| Performance | Manual tuning | Auto fine-grained |
| Testability | Hard | Easy |
| Scalability | Poor | Excellent |
| Riverpod Fit | OK | Natural |

---

## Implementation Plan

### Phase 1: Foundation (2-3 days)
1. Create `metric_registry.dart` with all metrics
2. Define `SetFieldDefinition` and `FieldValidator`
3. Add new fields to ExerciseSet model
4. Database migration for new columns
5. Unit tests for metrics

**Deliverables**:
- MetricRegistry with 5 exercise types
- Full validation system
- Unit test coverage >90%

### Phase 2: Dynamic Forms (2-3 days)
1. Create `type_driven_set_form.dart` widget
2. Implement field rendering by FieldType
3. Add error display logic
4. Performance optimization

**Deliverables**:
- DynamicSetForm widget
- Field-specific input widgets
- Validation error display

### Phase 3: Riverpod Integration (1-2 days)
1. Create `set_form_provider.dart`
2. Integrate into WorkoutSessionScreen
3. Refactor set update callbacks
4. Add validation state watching

**Deliverables**:
- SetFormNotifier with full field updates
- Riverpod providers for set state
- Integration with existing screen

### Phase 4: Polish & Testing (1-2 days)
1. UI refinements (labels, help text, required indicators)
2. Derived field displays (pace, speed)
3. Widget tests
4. Integration tests

**Deliverables**:
- Polished UI
- Full test suite
- Documentation

---

## Code Structure

### File Layout
```
lib/features/workout/
├── models/
│   ├── metric_registry.dart          (New)
│   └── exercise_set.dart            (Update)
├── providers/
│   └── set_form_provider.dart       (New)
└── widgets/
    ├── dynamic_set_form.dart        (New)
    ├── set_form_field.dart          (New)
    ├── bodyweight_set_row.dart      (Existing)
    └── interval_set_row.dart        (Existing)
```

### Key Classes

**MetricRegistry** (registry.dart)
- Static `getMetrics(ExerciseType)` → ExerciseMetrics
- Static field lookup by type
- Default set factory methods

**ExerciseMetrics** (registry.dart)
- Abstract base: name, description, fields
- `createDefaultSet()` → ExerciseSet
- `validate(ExerciseSet)` → ValidationResult

**SetFieldDefinition** (registry.dart)
- name, label, unit, hint, fieldType
- isRequired, validators, helpText
- Describes one form field

**SetFormNotifier** (set_form_provider.dart)
- Manages single set's form state
- `updateField(name, value)` with validation
- `validateSet()` runs all validators

---

## Field Mapping by Exercise Type

### Strength
- weight (kg) - required
- reps - required

### Bodyweight
- reps - required

### Cardio
- duration (min) - required
- distanceKm (km) - optional
- heartRate (bpm) - optional [40-220]
- calories - optional

### HIIT
- rounds - required
- workDuration (s) - required
- restDuration (s) - required
- reps - optional (per round)

### Stretch
- duration (min) - required
- holdType (static/dynamic) - optional

---

## Validation Rules

### Field-Level
- RangeValidator(min, max)
- RequiredValidator()
- PatternValidator(regex)
- Custom validators as needed

### Set-Level
- Cross-field validation (pace realism)
- Required field combinations
- Unit consistency checks

### Error Handling
- Show inline errors below fields
- Disable Save button if invalid
- Validation on blur or debounced keystroke

---

## Integration with Existing Code

### WorkoutSessionScreen Changes
```dart
// OLD: Individual callbacks
void _updateSetReps(int idx, int setIdx, int reps) {
  setState(() => _exercises[idx].sets[setIdx].reps = reps);
}

// NEW: Use Riverpod providers
final setForm = ref.watch(setFormProvider((exerciseId, setIndex)));
ref.read(setFormProvider(...).notifier).updateField('reps', reps);
```

### Set Rendering
```dart
// OLD: Separate widgets per type
if (exercise.type == ExerciseType.bodyweight) {
  BodyweightSetRow(...)
} else if (exercise.type == ExerciseType.hiit) {
  IntervalSetRow(...)
}

// NEW: Dynamic rendering
DynamicSetForm(
  exerciseType: exercise.type,
  exerciseId: exercise.id,
  setIndex: index,
)
```

---

## Testing Strategy

### Unit Tests
```dart
test('CardioMetrics has distance field', () {
  final cardio = MetricRegistry.getMetrics(ExerciseType.cardio);
  expect(cardio.fields.map((f) => f.name), contains('distanceKm'));
});

test('HeartRate validation rejects >220bpm', () {
  final validator = RangeValidator(min: 40, max: 220);
  expect(validator.validate(250), isNotNull);
});
```

### Widget Tests
```dart
testWidgets('DynamicSetForm renders all fields', (tester) async {
  await tester.pumpWidget(
    DynamicSetForm(
      exerciseType: ExerciseType.cardio,
      exerciseId: '123',
      setIndex: 0,
    ),
  );
  
  expect(find.byType(TextField), findsWidgets);
  expect(find.text('Duration'), findsOneWidget);
});
```

### Integration Tests
```dart
testWidgets('Full cardio workout flow', (tester) async {
  // Add exercise
  // Enter distance, duration
  // Verify calculated pace
  // Save workout
});
```

---

## Performance Targets

- Metric lookup: <1ms
- Field render: <10ms
- Validation: <50ms (debounced)
- Full form render: <100ms

Monitor with:
```dart
// In performance test
final stopwatch = Stopwatch()..start();
// ... operation
print('Time: ${stopwatch.elapsedMilliseconds}ms');
```

---

## Questions & Decisions Locked

1. **FormBuilder vs Custom**: CUSTOM WIDGETS ✓
2. **Enum Mapping**: Centralized MetricRegistry ✓
3. **Performance**: Debounce + const widgets ✓
4. **State Management**: Hybrid (setState + Riverpod) ✓
5. **External Dependencies**: None needed ✓

---

## Next Steps

1. Review this research with team
2. Create metric_registry.dart skeleton
3. Begin Phase 1 implementation
4. Update database schema
5. Create unit test suite

---

## References

- Full research: `flutter_dynamic_forms_research.md` (1056 lines)
- Spec: `spec.md`
- Data model: `data-model.md`
- Implementation plan: `implementation_plan.md`

