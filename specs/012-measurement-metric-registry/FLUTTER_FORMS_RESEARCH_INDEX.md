# Flutter Dynamic Forms Research - Complete Index

**Feature**: 012-measurement-metric-registry
**Date**: October 28, 2025
**Status**: Research Complete

---

## Document Overview

This research addresses **four critical design questions** for implementing dynamic workout set forms based on exercise type.

### Files Created

| File | Size | Purpose |
|------|------|---------|
| **flutter_dynamic_forms_research.md** | 28KB | Complete technical research with code examples |
| **RESEARCH_SUMMARY.md** | 9KB | Quick reference guide for implementation |
| **FLUTTER_FORMS_RESEARCH_INDEX.md** | This file | Navigation guide |

---

## Four Key Questions Answered

### 1. Should we use FormBuilder package or custom widgets?

**Decision**: CUSTOM WIDGETS (no FormBuilder)

**Location**: `flutter_dynamic_forms_research.md` → Section 1

**Key Points**:
- FormBuilder is overkill for simple type-driven forms
- fitly already has custom set widgets (BodyweightSetRow, IntervalSetRow)
- Custom approach integrates seamlessly with existing Riverpod setup
- No external dependencies needed

**Code Pattern**:
```dart
class DynamicSetForm extends StatelessWidget {
  final ExerciseSet set;
  final ExerciseType type;
  
  @override
  Widget build(BuildContext context) {
    final metrics = MetricRegistry.getMetrics(type);
    return Column(
      children: metrics.fields.map((field) {
        return SetFormField(definition: field, value: _getValue(field));
      }).toList(),
    );
  }
}
```

---

### 2. How to efficiently map ExerciseType enum to widget lists?

**Decision**: CENTRALIZED METRIC REGISTRY

**Location**: `flutter_dynamic_forms_research.md` → Section 2

**Architecture**:
```
MetricRegistry (static registry)
├── ExerciseMetrics (abstract)
│   ├── StrengthMetrics
│   ├── BodyweightMetrics
│   ├── CardioMetrics
│   ├── HiitMetrics
│   └── StretchMetrics
├── SetFieldDefinition (field descriptor)
├── FieldType (enum)
└── FieldValidator (interface)
```

**Benefits**:
- Single source of truth
- Type-safe at compile-time
- Extensible to new exercise types
- Testable in isolation
- <1ms lookup time

**Usage**:
```dart
final metrics = MetricRegistry.getMetrics(ExerciseType.cardio);
final fields = metrics.fields;  // List<SetFieldDefinition>
final defaultSet = metrics.createDefaultSet();
final validation = metrics.validate(set);
```

---

### 3. What are performance considerations for dynamic form rendering?

**Decision**: OPTIMIZED CUSTOM WIDGETS

**Location**: `flutter_dynamic_forms_research.md` → Section 3

**Current Strengths** ✓:
- Separate widgets (BodyweightSetRow, IntervalSetRow) avoid rebuilds
- Direct setState() keeps tree shallow
- ExerciseSet holds all data, no prop drilling

**Optimization Strategies**:
1. RepaintBoundary for expensive widgets
2. Debounce validation (300-500ms)
3. Const constructors throughout
4. Lazy loading with ListView.builder
5. Cached metric definitions

**Performance Targets**:
- Metric lookup: <1ms ✓
- Field render: <10ms
- Validation: <50ms (debounced)
- Full form: <100ms

**Recommended Limits**:
- Max 10 fields per set ✓
- Max 100 sets per exercise (lazy load)
- Max 50 exercises per workout

---

### 4. How to handle form state management for different field sets?

**Decision**: HYBRID STATE MANAGEMENT

**Location**: `flutter_dynamic_forms_research.md` → Section 4

**Architecture**:
```
WorkoutSessionScreen (Parent)
├── Parent state (setState) → Exercise list
└── Riverpod providers → Individual set forms
    ├── setFormProvider → ExerciseSet state
    ├── setFormValidationProvider → ValidationResult
    └── SetFormNotifier → Field updates
```

**Parent Level** (setState - simple, stable):
```dart
void _removeExercise(int index) {
  setState(() => _exercises.removeAt(index));
}
```

**Form Level** (Riverpod - reactive, testable):
```dart
final setForm = ref.watch(setFormProvider((exerciseId, setIndex)));
ref.read(setFormProvider(...).notifier).updateField('reps', 10);
```

**Benefits**:
- Reactive UI updates (automatic)
- Scoped state (each set isolated)
- No callback hell
- Easy to test
- Scales well

**vs setState**: Riverpod eliminates massive callback chains

---

## Implementation Roadmap

### Phase 1: Foundation (2-3 days)
- [ ] Create metric_registry.dart
- [ ] Define SetFieldDefinition & validators
- [ ] Update ExerciseSet model
- [ ] Database migration
- [ ] Unit tests

### Phase 2: Dynamic Forms (2-3 days)
- [ ] Create DynamicSetForm widget
- [ ] Implement field rendering by FieldType
- [ ] Add error display
- [ ] Performance optimization

### Phase 3: Riverpod Integration (1-2 days)
- [ ] Create set_form_provider.dart
- [ ] Integrate with WorkoutSessionScreen
- [ ] Refactor set callbacks
- [ ] Validation state watching

### Phase 4: Polish & Testing (1-2 days)
- [ ] UI refinements (labels, help text)
- [ ] Derived fields (pace, speed)
- [ ] Widget tests
- [ ] Integration tests

---

## File Structure (New)

```
lib/features/workout/
├── models/
│   └── metric_registry.dart          ← Create here
│       ├── MetricRegistry
│       ├── ExerciseMetrics (abstract)
│       ├── StrengthMetrics
│       ├── CardioMetrics
│       ├── HiitMetrics
│       ├── BodyweightMetrics
│       ├── StretchMetrics
│       ├── SetFieldDefinition
│       ├── FieldType
│       ├── FieldValidator
│       └── ValidationResult
├── providers/
│   └── set_form_provider.dart        ← Create here
│       ├── SetFormNotifier
│       └── setFormProvider
└── widgets/
    ├── dynamic_set_form.dart         ← Create here
    └── set_form_field.dart           ← Create here
```

---

## Field Definitions by Type

### Strength (2 fields)
- weight (kg) - required
- reps - required

### Bodyweight (1 field)
- reps - required

### Cardio (4 fields)
- duration (min) - required
- distanceKm (km) - optional
- heartRate (bpm) - optional [40-220]
- calories - optional

### HIIT (4 fields)
- rounds - required
- workDuration (s) - required
- restDuration (s) - required
- reps (per round) - optional

### Stretch (2 fields)
- duration (min) - required
- holdType (static/dynamic) - optional

---

## Validation Multi-Level Approach

### Field-Level
- Range validation (min/max)
- Required field checks
- Pattern matching
- Custom validators

### Set-Level
- Cross-field validation
- Unit consistency
- Business logic checks

### Error Handling
- Inline error display
- Save button disabled if invalid
- Debounced keystroke validation
- Blur validation for required fields

---

## Testing Strategy

### Unit Tests
```dart
test('CardioMetrics has distance field', () {...});
test('HeartRate validation rejects >220bpm', () {...});
```

### Widget Tests
```dart
testWidgets('DynamicSetForm renders all fields', (tester) {...});
```

### Integration Tests
```dart
testWidgets('Full cardio workout flow', (tester) {...});
```

**Target Coverage**: >90%

---

## Migration from Current Code

### Step 1: Parallel Implementation
- Keep existing set row widgets
- Add new MetricRegistry alongside
- No breaking changes

### Step 2: Gradual Adoption
- Use DynamicSetForm for new types
- Existing widgets continue to work
- Slow migration over sprints

### Step 3: Full Rollout
- Migrate BodyweightSetRow → DynamicSetForm
- Migrate IntervalSetRow → DynamicSetForm
- Unified form system

---

## Key Decisions Locked

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Widget Framework | Custom + Registry | Simplicity, no dependencies |
| Enum Mapping | Centralized Registry | Single source of truth |
| Performance Approach | Debounce + Const | Proven pattern, scalable |
| State Management | Hybrid (setState + Riverpod) | Plays to both strengths |
| External Packages | None | Self-contained solution |
| Validation | Multi-level | Flexible, reusable |

---

## References & Links

### Primary Documents
- **Flutter Dynamic Forms Research**: `flutter_dynamic_forms_research.md` (1056 lines)
- **Quick Reference**: `RESEARCH_SUMMARY.md` (400+ lines)

### Related Specs
- Feature Spec: `spec.md`
- Data Model: `data-model.md`
- Implementation Plan: `implementation_plan.md`
- Current State: `../Current-State-Baseline.md`

### Code Locations
- Exercise Model: `/lib/models/exercise.dart`
- Set Row Widgets: `/lib/features/workout/widgets/`
- Workout Screen: `/lib/features/workout/screens/workout_session_screen.dart`
- Providers: `/lib/providers/workout_providers.dart`

---

## Quick Start

### 1. Review Documents
- Read RESEARCH_SUMMARY.md first (9KB)
- Then full research if needed (28KB)

### 2. Understand Architecture
- MetricRegistry = single source of truth
- SetFieldDefinition = field descriptor
- DynamicSetForm = renders any type
- SetFormNotifier = manages state

### 3. Start Implementation
- Phase 1: Create metric_registry.dart
- Phase 2: Create dynamic form widgets
- Phase 3: Add Riverpod integration
- Phase 4: Polish and test

---

## Questions?

If clarification needed:
1. Check RESEARCH_SUMMARY.md for decisions
2. Check flutter_dynamic_forms_research.md for details
3. Look at code examples in both documents
4. Refer to related spec files for context

---

## Document Stats

| Document | Lines | Size | Focus |
|----------|-------|------|-------|
| flutter_dynamic_forms_research.md | 1,056 | 28KB | Technical deep-dive |
| RESEARCH_SUMMARY.md | 400+ | 9KB | Implementation guide |
| This index | 300+ | 8KB | Navigation & quick ref |

**Total Research**: 1,700+ lines, 45+ KB

---

## Status

- [x] Question 1: Widget pattern analyzed
- [x] Question 2: Enum mapping designed
- [x] Question 3: Performance optimized
- [x] Question 4: State management architected
- [x] Code examples provided
- [x] Implementation roadmap created
- [ ] Implementation begins (Phase 1)

Ready for implementation!

---

**Created**: October 28, 2025
**By**: Claude Code (claude-haiku-4-5-20251001)
**For**: fitly development team
