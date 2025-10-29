# Feature Specification: Measurement Model & Metric Registry

**Feature ID**: F0 + X1
**Branch**: `012-measurement-metric-registry`
**Priority**: P0
**Effort**: L (5-7 days)
**Status**: Not Started

---

## Problem Statement

The current workout tracking system only supports strength and bodyweight exercises properly. Cardio and HIIT exercises are tracked with duration only, missing critical metrics like distance, pace/speed, heart rate, and interval configuration. This limits the app's usefulness for users who perform varied workout types.

Additionally, there's no centralized system (metric registry) to define which fields are valid for each exercise type, leading to potential inconsistencies and making it difficult to add new exercise types in the future.

---

## User Stories

### US1: Log Cardio Workouts
**As a** runner/cyclist
**I want to** log distance, pace/speed, heart rate, power, and cadence
**So that** I can track my cardio performance over time

**Acceptance Criteria**:
- User can enter distance (km) for cardio exercises
- Pace and speed are automatically calculated from distance and duration (read-only)
- Heart rate, power, and cadence fields are optional
- Invalid values (HR > 220 or < 40) show validation warning but allow save

### US2: Log HIIT/Tabata Workouts
**As a** HIIT practitioner
**I want to** configure work intervals, rest intervals, and rounds
**So that** I can accurately track interval training sessions

**Acceptance Criteria**:
- User can set work_sec, rest_sec, and rounds for HIIT exercises
- Total work time is calculated automatically (rounds × work_sec)
- HIIT exercises can optionally track reps per round (v1: average reps per round)

### US3: Log Stretching/Mobility Work
**As a** user who does stretching
**I want to** specify if a stretch is static or dynamic
**So that** I can differentiate between hold stretches and movement-based stretches

**Acceptance Criteria**:
- User can select hold_type: static or dynamic
- Duration tracking remains the primary metric

### US4: Type-Specific Forms
**As a** user
**I want to** see only relevant fields for the exercise type I'm logging
**So that** I'm not confused by irrelevant input fields

**Acceptance Criteria**:
- Strength exercises show: weight, reps
- Bodyweight exercises show: reps only
- Cardio exercises show: duration, distance, optional (HR, power, cadence)
- HIIT exercises show: duration, work_sec, rest_sec, rounds, reps (optional)
- Stretch exercises show: duration, hold_type
- Time-only exercises show: duration

### US5: Unit Consistency
**As a** user
**I want** all my data stored in consistent units
**So that** calculations are accurate regardless of my display preferences

**Acceptance Criteria**:
- All weights stored in kg internally
- All distances stored in km internally
- All durations stored in seconds internally
- UI displays values in user's preferred units (future: Settings)

---

## Current State

### Implemented
- ✅ Strength exercises: weight (kg), reps, volume calculation
- ✅ Bodyweight exercises: reps-only tracking
- ✅ Database table: `workout_sets` with basic fields

### Gaps
- ⚠️ Cardio: Only duration tracked; missing distance, pace/speed, HR, power, cadence
- ⚠️ HIIT: Only duration tracked; missing work_sec, rest_sec, rounds, reps
- ❌ Stretch/Mobility: No specific fields (duration only)
- ❌ Metric Registry: No centralized type → fields mapping
- ❌ Field validation: No constraints on valid ranges

---

## Technical Requirements

### Database Schema Changes

**Current `workout_sets` table** (relevant fields):
```dart
class WorkoutSets extends Table {
  TextColumn get id => text()();
  TextColumn get entryId => text()();
  IntColumn get setNumber => integer()();

  // Current fields
  RealColumn get weight => real().nullable()();
  IntColumn get reps => integer().nullable()();
  IntColumn get duration => integer().nullable()();

  // Missing fields (to be added)
  // - distance_km
  // - heart_rate
  // - power_watts
  // - cadence
  // - work_sec
  // - rest_sec
  // - rounds
  // - hold_type (enum or string?)
}
```

**Required new fields**:
```dart
// Cardio-specific
RealColumn get distanceKm => real().nullable()();
IntColumn get heartRate => integer().nullable()();      // bpm (40-220)
RealColumn get powerWatts => real().nullable()();       // watts
IntColumn get cadence => integer().nullable()();        // rpm or spm

// HIIT-specific
IntColumn get workSec => integer().nullable()();
IntColumn get restSec => integer().nullable()();
IntColumn get rounds => integer().nullable()();

// Stretch-specific
TextColumn get holdType => text().nullable()();         // 'static' or 'dynamic'
```

**Derived fields** (calculate, don't store):
- `speed_kmh = distanceKm / (duration / 3600)` for cardio
- `pace_min_per_km = (duration / 60) / distanceKm` for cardio
- `total_work_sec = rounds * workSec` for HIIT

### Naming Conventions
- Database columns: snake_case (e.g., `distance_km`, `heart_rate`, `power_watts`)
- Dart/Drift getters and registry keys: camelCase (e.g., `distanceKm`, `heartRate`, `powerWatts`)
- This spec documents both when helpful to avoid ambiguity

### Metric Registry

Create a centralized registry that maps `ExerciseType` → allowed fields, units, validators, and derived metrics.

**Structure**:
```dart
class MetricRegistry {
  static final Map<ExerciseType, TypeConfig> registry = {
    ExerciseType.strength: TypeConfig(
      requiredFields: ['weight', 'reps'],
      optionalFields: [],
      units: {'weight': 'kg'},
      validators: {
        'weight': (v) => v != null && v > 0,
        'reps': (v) => v != null && v > 0 && v < 1000,
      },
      derivedMetrics: {
        'volume': (data) => data['weight'] * data['reps'],
      },
    ),

    ExerciseType.bodyweight: TypeConfig(
      requiredFields: ['reps'],
      optionalFields: [],
      units: {},
      validators: {
        'reps': (v) => v != null && v > 0 && v < 1000,
      },
      derivedMetrics: {
        'totalReps': (data) => data['reps'],
      },
    ),

    ExerciseType.cardio: TypeConfig(
      requiredFields: ['duration'],
      optionalFields: ['distanceKm', 'heartRate', 'powerWatts', 'cadence'],
      units: {'distanceKm': 'km', 'duration': 'sec'},
      validators: {
        'duration': (v) => v != null && v > 0,
        'distanceKm': (v) => v == null || v > 0,
        'heartRate': (v) => v == null || (v >= 40 && v <= 220),
        'powerWatts': (v) => v == null || v >= 0,
        'cadence': (v) => v == null || v >= 0,
      },
      derivedMetrics: {
        'speedKmh': (data) =>
          (data['distanceKm'] != null && data['duration'] != null && data['duration'] > 0)
            ? data['distanceKm'] / (data['duration'] / 3600)
            : null,
        'paceMinPerKm': (data) =>
          (data['distanceKm'] != null && data['distanceKm'] > 0 && data['duration'] != null)
            ? (data['duration'] / 60) / data['distanceKm']
            : null,
      },
    ),

    ExerciseType.hiit: TypeConfig(
      requiredFields: ['duration', 'workSec', 'restSec', 'rounds'],
      optionalFields: ['reps'], // v1: average reps per round if provided
      units: {'duration': 'sec'},
      validators: {
        'duration': (v) => v != null && v > 0,
        'workSec': (v) => v != null && v > 0,
        'restSec': (v) => v != null && v >= 0,
        'rounds': (v) => v != null && v > 0 && v < 100,
        'reps': (v) => v == null || v >= 0,
      },
      derivedMetrics: {
        'totalWorkSec': (data) => data['rounds'] * data['workSec'],
      },
    ),

    ExerciseType.stretch: TypeConfig(
      requiredFields: ['duration'],
      optionalFields: ['holdType'],
      units: {'duration': 'sec'},
      validators: {
        'duration': (v) => v != null && v > 0,
        'holdType': (v) => v == null || ['static', 'dynamic'].contains(v),
      },
      derivedMetrics: {
        'totalStretchTime': (data) => data['duration'],
      },
    ),

    // Time-only: generic duration-based logging
    ExerciseType.timeOnly: TypeConfig(
      requiredFields: ['duration'],
      optionalFields: [],
      units: {'duration': 'sec'},
      validators: {
        'duration': (v) => v != null && v > 0,
      },
      derivedMetrics: {
        'totalTime': (data) => data['duration'],
      },
    ),
  };

  static TypeConfig getConfig(ExerciseType type) => registry[type]!;
  static List<String> getRequiredFields(ExerciseType type) =>
    registry[type]!.requiredFields;
  static List<String> getOptionalFields(ExerciseType type) =>
    registry[type]!.optionalFields;
  static bool validateField(ExerciseType type, String field, dynamic value) =>
    registry[type]!.validators[field]?.call(value) ?? true;
}

class TypeConfig {
  final List<String> requiredFields;
  final List<String> optionalFields;
  final Map<String, String> units;
  final Map<String, bool Function(dynamic)> validators;
  final Map<String, dynamic Function(Map<String, dynamic>)> derivedMetrics;

  TypeConfig({
    required this.requiredFields,
    required this.optionalFields,
    required this.units,
    required this.validators,
    required this.derivedMetrics,
  });
}
```

### UI Changes

**Exercise Set Form Widget** must dynamically show/hide fields based on exercise type:

```dart
Widget buildSetForm(ExerciseType type, WorkoutSet set) {
  final config = MetricRegistry.getConfig(type);

  return Column(
    children: [
      // Always show set number
      Text('Set ${set.setNumber}') ,

      // Dynamically render fields
      ...config.requiredFields.map((field) => buildFieldInput(field, required: true)),
      ...config.optionalFields.map((field) => buildFieldInput(field, required: false)),

      // Show derived metrics (read-only)
      ...buildDerivedMetrics(type, set),
    ],
  );
}
```

### Unit Conversion Helpers

```dart
class UnitConverter {
  // Weight
  static double kgToLb(double kg) => kg * 2.20462;
  static double lbToKg(double lb) => lb / 2.20462;

  // Distance
  static double kmToMi(double km) => km * 0.621371;
  static double miToKm(double mi) => mi / 0.621371;

  // Time
  static int secToMin(int sec) => sec ~/ 60;
  static int minToSec(int min) => min * 60;

  // Speed
  static double kmhToMph(double kmh) => kmh * 0.621371;

  // Pace (min/km to min/mi)
  static double paceKmToMi(double paceKm) => paceKm * 1.60934;
}
```

---

## Performance Requirements

| Operation | Target P50 | Target P95 | Context |
|-----------|-----------|-----------|---------|
| Validate single field | <5ms | <10ms | Per keystroke |
| Calculate derived metric | <10ms | <20ms | On field change |
| Save workout set (all fields) | <200ms | <500ms | Including validation |
| Load exercise type config | <1ms | <2ms | From registry cache |

---

## Edge Cases

### EC1: Exercise Type Change Mid-Session
**Scenario**: User starts logging an exercise as "Cardio" but realizes it should be "Strength"
**Decision**: Block type changes after first set is logged. User must delete entry and re-add with correct type.
**Rationale**: Prevents data loss and confusion from incompatible field sets.

### EC2: Missing Optional Fields
**Scenario**: User logs cardio without distance (e.g., stationary bike, elliptical)
**Decision**: Allow save. Show "N/A" or "--" for derived metrics like pace/speed.
**Rationale**: Not all cardio activities track distance (rowing machine, stair climber, etc.)

### EC3: Invalid Heart Rate Data
**Scenario**: HR monitor sends invalid reading (HR = 0 or 300 bpm)
**Decision**: Show validation warning in yellow. Allow save with warning flag.
**Rationale**: Equipment malfunctions shouldn't block workout logging. User can edit later.

### EC4: Multiple Distance Units in Same Session
**Scenario**: User switches from treadmill (km) to outdoor run (mi tracking)
**Decision**: Not supported in v1. Store canonical km; convert on display only.
**Rationale**: Simplifies storage and calculations. Display preference is app-wide.

### EC5: HIIT Rounds with Uneven Work
**Scenario**: User does Tabata but final round is shorter (incomplete)
**Decision**: Log actual duration; rounds field represents intended rounds.
**Rationale**: Duration is source of truth. Rounds are metadata for planning.

---

## Non-Functional Requirements

### NFR1: Backward Compatibility
- Existing workout data (strength, bodyweight) must load without errors
- New fields are nullable; old records have NULL values
- Use simple Drift migrations to add nullable columns (no data backfill required during development)

### NFR2: Forward Compatibility
- Metric registry design must support adding new exercise types (e.g., swimming, climbing)
- Adding a new type should only require updating the registry, not modifying forms

### NFR3: Testability
- Each validator function must be unit-testable independently
- Derived metric calculations must be pure functions
- Form rendering must be widget-testable with mock data

### NFR4: Maintainability
- Single source of truth: Metric registry drives all UI and validation
- No hardcoded field lists in UI components
- Enum-driven types, not string comparisons
- Naming conventions enforced (snake_case DB, camelCase code)

---

## Out of Scope (v1)

- ❌ User-configurable unit preferences (kg/lb, km/mi) - hardcoded to kg/km for now
- ❌ Custom exercise types created by users
- ❌ Advanced cardio metrics (VO2 max, training zones)
- ❌ GPS tracking for outdoor activities
- ❌ Wearable device integration (Apple Watch, Fitbit)
- ❌ Historical data migration scripts
- ❌ Multi-language support for hold types

---

## Dependencies

### Requires
- ✅ Drift database setup (already implemented)
- ✅ ExerciseType enum (already exists)
- ✅ WorkoutSet data model (already exists)

### Blocks
- F2: Exercise Card Enhancements (needs accurate metrics for PRs)
- F3: Session Overview (needs accurate volume/stats calculations)
- F5: Exercise Trends (needs correct data for all types)

---

## Definition of Done

### Functionality
- [ ] All user stories acceptance criteria met
- [ ] All edge cases handled as specified
- [ ] Backward compatibility verified (old workouts load)

### Testing
- [ ] Unit tests: Field validators (5+ test cases per type)
- [ ] Unit tests: Derived metric calculations (speed, pace, volume, totalWork)
- [ ] Widget tests: Forms render correct fields per type
- [ ] Integration test: Save/load cardio workout end-to-end
- [ ] Integration test: Save/load HIIT workout end-to-end
- [ ] Integration test: Strength workouts still work unchanged

### Code Quality
- [ ] Metric registry is single source of truth (no field duplication)
- [ ] All new code passes `flutter analyze` with no warnings
- [ ] Code review completed
- [ ] Comments added for validation ranges and derived formulas

### Documentation
- [ ] Data model updated with new fields
- [ ] Metric registry structure documented
- [ ] Edge case decisions documented in code comments
- [ ] Naming conventions documented

### Performance
- [ ] Field validation <10ms P95
- [ ] Derived metric calculation <20ms P95
- [ ] Save operation <500ms P95 (20 exercises, 100 sets)

---

## Clarifications

### Session 1: Initial Planning (2025-10-27)

**Q1**: Should pace be stored in the database or calculated on-the-fly?
**A1**: Calculate on-the-fly from distance and duration. Avoids data staleness if duration is edited later.

**Q2**: What heart rate validation range should be used?
**A2**: 40-220 bpm. Values outside this range show yellow warning but still save (equipment errors shouldn't block logging).

**Q3**: Should HIIT "reps" field be per-round or total?
**A3**: v1: Interpret `reps` as average reps per round when provided. Detailed per-round reps are out of scope for v1.

**Q4**: What format for hold_type: enum or string?
**A4**: String in database ('static', 'dynamic'), but use enum in Dart code for type safety. Map on serialization.

**Q5**: Should metric registry be code-based or JSON config file?
**A5**: Code-based (Dart class). Provides type safety, autocomplete, and easier refactoring. JSON adds complexity without benefit at this stage.

### Session 2: Naming, Pace/Speed, Heart Rate Strategy (2025-10-28)

**Q6**: Pace vs speed — which to standardize?
**A6**: Compute both on-the-fly. Do not store either in DB. Expose `speedKmh` and `paceMinPerKm` as derived metrics in the registry.

**Q7**: Naming conventions across DB and code?
**A7**: DB uses snake_case (e.g., `distance_km`), code uses camelCase (e.g., `distanceKm`). Document mapping for every new field.

**Q8**: Best strategy for heart rate given no current wearable integration?
**A8**: Stage it:
- Stage 1 (now): Optional manual `heartRate` at set-level; validate 40–220 with warning semantics.
- Stage 2 (future): Integrate Apple Health/Google Fit; ingest time-series HR samples.
- Stage 3 (future): Add `heart_rate_samples` table (id, workout_id, timestamp_ms, bpm). Derive per-set average HR by intersecting sample windows with set timestamps. Keep set-level `heartRate` as manual override/fallback.
- Never store derived averages in DB; compute on-demand for accuracy.

**Q9**: Time-only exercise type support?
**A9**: Add `ExerciseType.timeOnly` with required `duration` only; use for generic timers.

---

**Last Updated**: 2025-10-28
**Author**: Planning Agent
**Approved**: Pending
