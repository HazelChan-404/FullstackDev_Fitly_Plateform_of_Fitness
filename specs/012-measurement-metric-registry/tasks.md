# Tasks: Measurement Model & Metric Registry

**Feature**: 012-measurement-metric-registry
**Branch**: `012-measurement-metric-registry`
**Input**: Design documents from `/Users/yuan/Documents/fitness_app/specs/012-measurement-metric-registry/`
**Tech Stack**: Dart 3.x, Flutter 3.x, Drift (SQLite ORM), Riverpod
**Prerequisites**: plan.md, data-model.md, contracts/, research.md, quickstart.md

---

## Execution Flow Summary
```
1. Setup ’ Database schema & dependencies
2. Tests First (TDD) ’ Contract tests & integration tests MUST FAIL
3. Core Implementation ’ Models, services, utilities (make tests pass)
4. UI Integration ’ Dynamic forms & validation
5. Polish ’ Performance validation & documentation
```

---

## Format: `[ID] [P?] Description`
- **[P]**: Can run in parallel (different files, no shared dependencies)
- All file paths are absolute from repository root: `/Users/yuan/Documents/fitness_app/fitly/`

---

## Phase 3.1: Setup & Database Schema

### T001: Update Database Schema to v6
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/models/workout_set.dart`
**Action**: Add 9 new nullable fields to WorkoutSetsTable class:
- Cardio fields: `distanceKm` (RealColumn), `heartRate` (IntColumn), `powerWatts` (RealColumn), `cadence` (IntColumn)
- HIIT fields: `workSec` (IntColumn), `restSec` (IntColumn), `rounds` (IntColumn)
- Stretch field: `holdType` (TextColumn)

All fields must be `.nullable()()` for backward compatibility.

**Acceptance**: Schema compiles without errors, Drift generator runs successfully.

---

### T002: Create Database Migration v5’v6
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/database/app_database.dart`
**Action**:
1. Update `schemaVersion` from 5 to 6
2. Add migration logic in `MigrationStrategy.onUpgrade`:
```dart
if (from == 5 && to == 6) {
  debugPrint('= Running migration from v5 to v6');
  await m.addColumn(workoutSets, workoutSets.distanceKm);
  await m.addColumn(workoutSets, workoutSets.heartRate);
  await m.addColumn(workoutSets, workoutSets.powerWatts);
  await m.addColumn(workoutSets, workoutSets.cadence);
  await m.addColumn(workoutSets, workoutSets.workSec);
  await m.addColumn(workoutSets, workoutSets.restSec);
  await m.addColumn(workoutSets, workoutSets.rounds);
  await m.addColumn(workoutSets, workoutSets.holdType);
}
```

**Acceptance**: Migration runs without errors on existing database.

---

### T003: [P] Add `stretch` to ExerciseType Enum
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/models/exercise.dart`
**Action**:
1. Add `stretch` value to ExerciseType enum
2. Add new getters:
   - `bool get usesDistance => this == ExerciseType.cardio;`
   - `bool get usesHeartRate => this == ExerciseType.cardio;`
   - `bool get usesPower => this == ExerciseType.cardio;`
   - `bool get usesCadence => this == ExerciseType.cardio;`
   - `bool get usesWorkRest => this == ExerciseType.hiit;`
   - `bool get usesHoldType => this == ExerciseType.stretch;`
3. Update `displayName` switch to include `stretch` case

**Acceptance**: Enum compiles, all existing switch statements updated.

---

## Phase 3.2: Tests First (TDD)   MUST COMPLETE BEFORE 3.3

**CRITICAL**: These tests MUST be written and MUST FAIL before ANY implementation in Phase 3.3.

---

### T004: [P] Contract Test - MetricRegistry API
**File**: `/Users/yuan/Documents/fitness_app/fitly/test/contract/metric_registry_contract_test.dart`
**Action**: Create test file with the following test cases (tests MUST FAIL initially):
1. `getConfig` returns TypeConfig for all ExerciseType values
2. `getRequiredFields` returns correct fields for strength, cardio, hiit, stretch
3. `getOptionalFields` returns correct fields for cardio
4. `validateField` rejects invalid values:
   - `weight < 0` ’ false
   - `heartRate > 220` ’ false
   - `heartRate < 40` ’ false
   - `reps > 1000` ’ false
5. `computeDerivedMetric` calculates:
   - `volume` for strength (weight × reps)
   - `speedKmh` for cardio (distance / (duration/3600))
   - `paceMinPerKm` for cardio ((duration/60) / distance)
   - `totalWorkSec` for hiit (rounds × workSec)

**Acceptance**: Test file created, all tests fail with "not implemented" errors.

---

### T005: [P] Contract Test - ValidationService API
**File**: `/Users/yuan/Documents/fitness_app/fitly/test/contract/validation_service_contract_test.dart`
**Action**: Create test file with test cases (tests MUST FAIL initially):
1. `validateRequired` fails when required field missing
2. `validateRequired` succeeds when all required fields present
3. `validateRanges` warns on suspicious HR (300 bpm)
4. `validateRanges` errors on negative weight
5. `validateRanges` errors on excessive rounds (> 100)
6. `validateConsistency` detects missing optional fields
7. `validateAll` combines all checks correctly
8. `canSave` returns true for warnings, false for errors

**Acceptance**: Test file created, all tests fail with "not implemented" errors.

---

### T006: [P] Unit Test - UnitConverter
**File**: `/Users/yuan/Documents/fitness_app/fitly/test/unit/services/unit_converter_test.dart`
**Action**: Create test file with test cases (tests MUST FAIL initially):
1. `kgToLb` converts 100kg ’ 220.462lb
2. `lbToKg` converts 220.462lb ’ 100kg
3. `kmToMi` converts 5km ’ 3.106855mi
4. `miToKm` converts 3.106855mi ’ 5km
5. Round-trip conversion preserves value (kg’lb’kg)
6. `formatWeight` displays correct unit suffix
7. `formatDistance` displays correct unit suffix
8. `formatPace` displays as "6:30 /km"

**Acceptance**: Test file created, all tests fail.

---

### T007: [P] Unit Test - DerivedMetrics
**File**: `/Users/yuan/Documents/fitness_app/fitly/test/unit/utils/derived_metrics_test.dart`
**Action**: Create test file with test cases (tests MUST FAIL initially):
1. `calculateVolume(50.0, 10)` ’ 500.0
2. `calculateVolume(null, 10)` ’ null
3. `calculateVolume(50.0, 0)` ’ null
4. `calculateSpeed(5.0, 1800)` ’ 10.0 km/h
5. `calculateSpeed(null, 1800)` ’ null
6. `calculateSpeed(5.0, 0)` ’ null
7. `calculatePace(5.0, 1800)` ’ 6.0 min/km
8. `calculateTotalWorkSec(8, 20)` ’ 160 seconds
9. `formatPace(6.5)` ’ "6:30 /km"
10. `formatSpeed(10.5)` ’ "10.5 km/h"

**Acceptance**: Test file created, all tests fail.

---

### T008: [P] Integration Test - Cardio Workout E2E
**File**: `/Users/yuan/Documents/fitness_app/fitly/test/integration/cardio_workout_test.dart`
**Action**: Create integration test (test MUST FAIL initially):
1. User selects cardio exercise (Running)
2. User enters: duration=1800 sec, distance=5.0 km, HR=165 bpm
3. System calculates: speed=10.0 km/h, pace=6:00 /km
4. User saves workout
5. System persists all fields to database
6. User reloads workout ’ all data correct

**Acceptance**: Test file created, test fails (implementation not yet done).

---

### T009: [P] Integration Test - HIIT Workout E2E
**File**: `/Users/yuan/Documents/fitness_app/fitly/test/integration/hiit_workout_test.dart`
**Action**: Create integration test (test MUST FAIL initially):
1. User selects HIIT exercise (Burpees)
2. User enters: workSec=20, restSec=10, rounds=8
3. System calculates: totalWorkSec=160 seconds
4. User saves workout
5. System persists all interval fields
6. User reloads workout ’ all data correct

**Acceptance**: Test file created, test fails.

---

### T010: [P] Widget Test - Dynamic Form for Cardio
**File**: `/Users/yuan/Documents/fitness_app/fitly/test/widget/set_form_widget_test.dart`
**Action**: Create widget test (test MUST FAIL initially):
1. Render SetFormWidget with ExerciseType.cardio
2. Assert Duration field is visible
3. Assert Distance field is visible
4. Assert HeartRate field is visible (optional)
5. Assert Weight field is NOT visible
6. Assert Reps field is NOT visible

**Acceptance**: Test file created, test fails.

---

### T011: [P] Widget Test - Dynamic Form for HIIT
**File**: `/Users/yuan/Documents/fitness_app/fitly/test/widget/set_form_hiit_test.dart`
**Action**: Create widget test (test MUST FAIL initially):
1. Render SetFormWidget with ExerciseType.hiit
2. Assert workSec field is visible
3. Assert restSec field is visible
4. Assert rounds field is visible
5. Assert totalWorkSec is displayed (read-only)
6. Assert distance field is NOT visible

**Acceptance**: Test file created, test fails.

---

## Phase 3.3: Core Implementation (ONLY after tests are failing)

**GATE**: Do NOT proceed unless all tests in Phase 3.2 are written and failing.

---

### T012: [P] Implement TypeConfig Class
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/models/type_config.dart`
**Action**: Create TypeConfig class matching contract:
```dart
class TypeConfig {
  final List<String> requiredFields;
  final List<String> optionalFields;
  final Map<String, String> units;
  final Map<String, bool Function(dynamic)> validators;
  final Map<String, dynamic Function(Map<String, dynamic>)> derivedMetrics;
  final String description;

  const TypeConfig({...});

  List<String> get allFields => [...requiredFields, ...optionalFields];
  bool isRequiredField(String field) => requiredFields.contains(field);
  bool isOptionalField(String field) => optionalFields.contains(field);
  String? getUnit(String field) => units[field];
}
```

**Acceptance**: Class compiles, matches contract specification.

---

### T013: [P] Implement MetricRegistry
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/models/metric_registry.dart`
**Action**: Create MetricRegistry implementing IMetricRegistry interface:
1. Define `static final Map<ExerciseType, TypeConfig> _registry` with configurations for:
   - `ExerciseType.strength`: requiredFields=['weight', 'reps'], derivedMetrics={'volume'}
   - `ExerciseType.bodyweight`: requiredFields=['reps'], derivedMetrics={'totalReps'}
   - `ExerciseType.cardio`: requiredFields=['duration'], optionalFields=['distanceKm', 'heartRate', 'powerWatts', 'cadence'], derivedMetrics={'speedKmh', 'paceMinPerKm'}
   - `ExerciseType.hiit`: requiredFields=['duration', 'workSec', 'restSec', 'rounds'], optionalFields=['reps'], derivedMetrics={'totalWorkSec'}
   - `ExerciseType.stretch`: requiredFields=['duration'], optionalFields=['holdType'], derivedMetrics={'totalStretchTime'}

2. Implement all interface methods:
   - `getConfig(ExerciseType type)`
   - `getRequiredFields(ExerciseType type)`
   - `getOptionalFields(ExerciseType type)`
   - `validateField(ExerciseType type, String field, dynamic value)`
   - `getUnit(ExerciseType type, String field)`
   - `computeDerivedMetric(ExerciseType type, String metric, Map<String, dynamic> data)`
   - `isRequiredField`, `isOptionalField`, `getAllFields`, `getDerivedMetrics`, `hasRequiredFields`, `getTypeDescription`

**Dependencies**: Requires T012 (TypeConfig)

**Acceptance**: All contract tests in T004 pass.

---

### T014: [P] Implement ValidationResult Classes
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/models/validation_result.dart`
**Action**: Create classes matching contract:
1. `ValidationResult` with fields: `isValid`, `errors`, `warnings`, `context`
2. `ValidationError` with fields: `fieldName`, `message`, `invalidValue`, `severity`, `code`
3. `ValidationWarning` with fields: `fieldName`, `message`, `suspiciousValue`, `suggestion`
4. `ValidationSeverity` enum: `error`, `warning`, `info`
5. Factory methods: `ValidationResult.success()`, `.error()`, `.warning()`, `.mixed()`

**Acceptance**: Classes compile, match contract types.

---

### T015: Implement ValidationService
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/services/validation_service.dart`
**Action**: Create ValidationService implementing IValidationService interface:
1. `validateRequired(ExerciseType type, Map<String, dynamic> data)` - Check required fields from MetricRegistry
2. `validateRanges(ExerciseType type, Map<String, dynamic> data)` - Use validators from MetricRegistry
3. `validateConsistency(ExerciseType type, Map<String, dynamic> data)` - Cross-field checks (e.g., pace consistency)
4. `validateAll(ExerciseType type, Map<String, dynamic> data)` - Combine all validations
5. `validateField`, `validateDataTypes`, `getSuggestions`, `canSave`

**Dependencies**: Requires T013 (MetricRegistry), T014 (ValidationResult)

**Acceptance**: All contract tests in T005 pass.

---

### T016: [P] Implement UnitConverter
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/services/unit_converter.dart`
**Action**: Create static utility class:
1. Weight conversions: `kgToLb(double kg)`, `lbToKg(double lb)`
2. Distance conversions: `kmToMi(double km)`, `miToKm(double mi)`
3. Speed conversions: `kmhToMph(double kmh)`, `mphToKmh(double mph)`
4. Pace conversions: `paceKmToMi(double paceKm)`, `paceMiToKm(double paceMi)`
5. Format functions: `formatWeight(double kg, WeightUnit unit)`, `formatDistance(double km, DistanceUnit unit)`, `formatPace(double paceMinPerKm, DistanceUnit unit)`
6. Parse functions: `parseWeight(String input, WeightUnit unit)`, `parseDistance(String input, DistanceUnit unit)`

**Acceptance**: All unit tests in T006 pass.

---

### T017: [P] Implement DerivedMetrics
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/utils/derived_metrics.dart`
**Action**: Create static utility class with pure functions:
1. `calculateVolume(double? weight, int? reps)` ’ weight × reps
2. `calculateSpeed(double? distanceKm, int? durationSec)` ’ km/h
3. `calculatePace(double? distanceKm, int? durationSec)` ’ min/km
4. `calculateTotalWorkSec(int? rounds, int? workSec)` ’ rounds × workSec
5. `calculateTotalDurationSec(int? rounds, int? workSec, int? restSec)` ’ full HIIT duration
6. `formatPace(double? paceMinPerKm)` ’ "6:30 /km" format
7. `formatSpeed(double? speedKmh)` ’ "10.5 km/h" format

All functions must handle null inputs gracefully (return null).

**Acceptance**: All unit tests in T007 pass.

---

## Phase 3.4: UI Integration

---

### T018: Update SetFormWidget for Dynamic Fields
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/features/workout/widgets/set_form_widget.dart`
**Action**: Modify widget to use MetricRegistry for dynamic field rendering:
1. Get TypeConfig for current ExerciseType: `final config = MetricRegistry.getConfig(exerciseType);`
2. Render required fields: `...config.requiredFields.map((field) => buildFieldInput(field, required: true))`
3. Render optional fields: `...config.optionalFields.map((field) => buildFieldInput(field, required: false))`
4. Display derived metrics (read-only): `...buildDerivedMetrics(exerciseType, workoutSet)`
5. Implement `buildFieldInput(String fieldName, {required bool required})` with switch for field types:
   - `'weight'` ’ WeightInput widget
   - `'reps'` ’ RepsInput widget
   - `'duration'` ’ DurationInput widget
   - `'distanceKm'` ’ DistanceInput widget
   - `'heartRate'` ’ HeartRateInput widget
   - `'powerWatts'` ’ PowerInput widget
   - `'cadence'` ’ CadenceInput widget
   - `'workSec'` ’ WorkSecInput widget
   - `'restSec'` ’ RestSecInput widget
   - `'rounds'` ’ RoundsInput widget
   - `'holdType'` ’ HoldTypeSelector widget

**Dependencies**: Requires T013 (MetricRegistry), T017 (DerivedMetrics)

**Acceptance**: Widget tests in T010 and T011 pass.

---

### T019: Create Field Input Widgets for New Fields
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/features/workout/widgets/field_inputs.dart`
**Action**: Create input widgets for new fields (if they don't exist):
1. `DistanceInput` - TextFormField for distance (km/mi)
2. `HeartRateInput` - TextFormField for HR (bpm) with validation warning
3. `PowerInput` - TextFormField for power (watts)
4. `CadenceInput` - TextFormField for cadence (rpm/spm)
5. `WorkSecInput` - TextFormField for work interval (seconds)
6. `RestSecInput` - TextFormField for rest interval (seconds)
7. `RoundsInput` - TextFormField for rounds count
8. `HoldTypeSelector` - DropdownButton for 'static' or 'dynamic'

Each widget should:
- Use appropriate keyboard type (number for numeric fields)
- Display unit label
- Call validator from MetricRegistry
- Show real-time validation feedback

**Dependencies**: Requires T013 (MetricRegistry)

**Acceptance**: Widgets render correctly, validation works.

---

### T020: Create Derived Metric Display Widgets
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/features/workout/widgets/derived_metric_display.dart`
**Action**: Create read-only display widget for derived metrics:
1. `DerivedMetricDisplay` widget accepts metric name and value
2. Format displays:
   - `volume` ’ "500.0 kg"
   - `speedKmh` ’ "10.0 km/h"
   - `paceMinPerKm` ’ "6:00 /km"
   - `totalWorkSec` ’ "160 sec"
3. Show "N/A" for null values
4. Use unit-aware formatting from UnitConverter

**Dependencies**: Requires T016 (UnitConverter), T017 (DerivedMetrics)

**Acceptance**: Displays show correct formatted values.

---

### T021: Integrate Real-time Validation in Forms
**File**: `/Users/yuan/Documents/fitness_app/fitly/lib/features/workout/screens/workout_session_detail_screen.dart`
**Action**: Add validation feedback to workout session screen:
1. On field change, call `ValidationService.validateField`
2. Display errors in red below field
3. Display warnings in yellow below field (allow save)
4. Before save, call `ValidationService.validateAll`
5. Block save if `validationResult.hasErrors`
6. Show confirmation dialog if `validationResult.hasWarnings`

**Dependencies**: Requires T015 (ValidationService), T018 (SetFormWidget)

**Acceptance**: Validation errors/warnings display correctly, save behavior correct.

---

## Phase 3.5: Integration & Testing

---

### T022: Test Database Migration with Existing Data
**File**: Manual testing task
**Action**:
1. Create test database with sample v5 data (strength workouts)
2. Run migration to v6
3. Verify all existing records load without errors
4. Verify new fields are NULL for old records
5. Create new cardio workout with all fields
6. Verify data persists correctly
7. Verify old and new workouts coexist

**Acceptance**: Migration works, backward compatibility verified.

---

### T023: Run Integration Tests E2E
**File**: Run `flutter test test/integration/`
**Action**: Execute all integration tests:
- T008: Cardio workout E2E
- T009: HIIT workout E2E
- Verify all tests pass
- Check test coverage e 70%

**Dependencies**: Requires T008, T009, all implementation tasks complete

**Acceptance**: All integration tests pass.

---

### T024: Performance Validation
**File**: Manual testing with Flutter DevTools
**Action**: Measure and verify performance targets:
1. Field validation: <10ms per field (target: <5ms)
2. Derived metric calculation: <20ms (target: <10ms)
3. Form rendering: <16ms for 60fps
4. Save operation: <500ms for 20 exercises

Test with:
- Single set entry
- 20 exercises with 100 sets total
- All field types populated

**Acceptance**: All performance targets met or within acceptable margin.

---

## Phase 3.6: Polish & Documentation

---

### T025: [P] Add Code Comments for Complex Logic
**File**: Multiple files
**Action**: Add documentation comments:
1. MetricRegistry: Document validation ranges (why HR 40-220)
2. ValidationService: Document error vs warning semantics
3. DerivedMetrics: Document formulas (pace, speed, volume)
4. Migration: Document why nullable columns
5. SetFormWidget: Document dynamic rendering approach

**Acceptance**: All public APIs have dartdoc comments.

---

### T026: [P] Run `flutter analyze` and Fix Warnings
**File**: All Dart files
**Action**:
1. Run `flutter analyze`
2. Fix all warnings
3. Fix all linting issues
4. Ensure no analyzer errors

**Acceptance**: `flutter analyze` passes with 0 warnings.

---

### T027: Update CLAUDE.md with Feature Summary
**File**: `/Users/yuan/Documents/fitness_app/CLAUDE.md`
**Action**: Add feature summary to Recent Changes:
```
- 012-measurement-metric-registry: Enhanced workout tracking with MetricRegistry system
  - Added 9 new fields for Cardio, HIIT, Stretch exercises
  - Implemented type-safe validation with MetricRegistry
  - Dynamic forms with derived metrics (pace, speed, volume)
  - Database migration v5’v6 with backward compatibility
```

**Acceptance**: CLAUDE.md updated, under 150 lines.

---

### T028: Final Manual Testing Checklist
**File**: Execute `specs/012-measurement-metric-registry/quickstart.md`
**Action**: Manual testing checklist:
1.  Create cardio workout (Running) with distance 5km, duration 30min, HR 165
2.  Verify pace and speed calculated correctly
3.  Create HIIT workout (Burpees) with 20s work, 10s rest, 8 rounds
4.  Verify total work time calculated correctly
5.  Create stretch workout with static hold type
6.  Load old strength workout ’ verify no errors
7.  Verify validation errors block save
8.  Verify validation warnings allow save with confirmation

**Acceptance**: All scenarios pass.

---

## Dependencies Graph

```
Setup (T001-T003)
  “
Tests First (T004-T011) [ALL MUST FAIL]
  “
Core Models (T012-T014) [P]
  “
Core Services (T015-T017) [P]
  “
UI Integration (T018-T021)
  “
Integration Testing (T022-T024)
  “
Polish (T025-T028) [P]
```

---

## Parallel Execution Examples

### Example 1: Contract Tests (After T003)
```bash
# Launch T004-T007 together (different test files, no dependencies):
flutter test test/contract/metric_registry_contract_test.dart &
flutter test test/contract/validation_service_contract_test.dart &
flutter test test/unit/services/unit_converter_test.dart &
flutter test test/unit/utils/derived_metrics_test.dart &
wait
```

### Example 2: Core Models (After Tests Fail)
```bash
# Launch T012-T014 together (different files):
# Edit fitly/lib/models/type_config.dart
# Edit fitly/lib/models/metric_registry.dart
# Edit fitly/lib/models/validation_result.dart
# All in parallel (different files)
```

### Example 3: Polish Tasks (After T024)
```bash
# Launch T025-T026 together:
# Add comments to all files (T025)
# Run flutter analyze (T026)
# Can work on both simultaneously
```

---

## Validation Checklist

**GATE: Verify before marking feature complete**

- [x] All contracts have corresponding tests (T004, T005)
- [x] All entities have model tasks (T012-T014)
- [x] All tests come before implementation (T004-T011 before T012-T028)
- [x] Parallel tasks truly independent (verified [P] markers)
- [x] Each task specifies exact file path ()
- [x] No task modifies same file as another [P] task ()
- [x] TDD order enforced (Phase 3.2 before 3.3)
- [x] Integration tests exist for user stories (T008, T009)
- [x] Performance targets specified (T024)
- [x] Documentation tasks included (T025, T027)

---

## Notes

- **TDD Critical**: Do NOT implement T012-T028 until tests in T004-T011 are written and failing
- **[P] Tasks**: Can run in parallel if team has multiple developers
- **Commit Strategy**: Commit after each task passes
- **Test Coverage Target**: e 70% for new code
- **Performance**: Must meet targets in T024 before feature complete
- **Backward Compatibility**: Verified in T022 - existing workouts must load without errors

---

## Estimated Effort

- **Setup (T001-T003)**: 0.5 days
- **Tests (T004-T011)**: 1.5 days
- **Core (T012-T017)**: 2 days
- **UI (T018-T021)**: 1.5 days
- **Integration (T022-T024)**: 0.5 days
- **Polish (T025-T028)**: 0.5 days

**Total**: 6.5 days (within 5-7 day estimate from spec)

---

**Tasks generated**: 2025-10-28
**Total tasks**: 28
**Parallel tasks**: 12 (marked with [P])
**Sequential tasks**: 16
**Ready for execution**: 
