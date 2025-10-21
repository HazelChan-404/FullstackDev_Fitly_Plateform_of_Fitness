
# Implementation Plan: Workout History Metrics Display

**Branch**: `006-custom-exercise` | **Date**: 2025-10-20 | **Spec**: [New Feature Request]
**Input**: User request to evaluate and plan fundamental metrics from workout history for Main tab display

## Execution Flow (/plan command scope)
```
1. Load feature spec from Input path
   → User input provided: Display workout metrics on Main tab below Recent Activities
2. Fill Technical Context (scan for NEEDS CLARIFICATION)
   → Detect Project Type from file system structure: Mobile (Flutter)
   → Set Structure Decision: Mobile app structure
3. Fill the Constitution Check section
4. Evaluate Constitution Check section
   → Update Progress Tracking: Initial Constitution Check
5. Execute Phase 0 → research.md
6. Execute Phase 1 → contracts, data-model.md, quickstart.md, CLAUDE.md
7. Re-evaluate Constitution Check section
   → Update Progress Tracking: Post-Design Constitution Check
8. Plan Phase 2 → Describe task generation approach
9. STOP - Ready for /tasks command
```

## Summary
Add a comprehensive workout metrics display to the Main tab below the Recent Activities section. Metrics will aggregate historical workout data to show users meaningful progress indicators including total workouts, volume lifted, workout frequency, personal records, and muscle group distribution. The solution must handle mixed-category workouts (e.g., Weight + Cardio in same session) and leverage the existing StatisticsService calculations.

## Technical Context
**Language/Version**: Dart 3.2.0 / Flutter 3.16.0
**Primary Dependencies**: Riverpod 2.4.0 (state management), Drift (SQLite database), fl_chart (charts)
**Storage**: SQLite via Drift ORM (local database)
**Testing**: Flutter widget tests, integration tests
**Target Platform**: iOS 15+ and Android 8.0+
**Project Type**: Mobile (Flutter app with lib/ structure)
**Performance Goals**: <100ms metric calculation, <16ms UI render time (60 fps)
**Constraints**: Must work offline, <50MB additional memory, support 1000+ workout history
**Scale/Scope**: 10-15 key metrics, 2x2 or 2x3 grid layout, responsive design

**Additional Context from User Request**:
- Display metrics below Recent Activities section on Main tab
- Consider users doing combination exercises (Weight + Cardio) in single sessions
- Focus on fundamental and essential metrics users care about
- Integrate with existing StatisticsService (comprehensive calculations already available)
- **Debug Feature**: Add button in Workout tab (debug mode only) to inject random historical workout data for testing

## Constitution Check
*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

**Template Constitution (Not Customized)**:
The constitution file appears to be a template with placeholder values. This feature will follow Flutter/Dart best practices:

✅ **Separation of Concerns**: Use existing StatisticsService, create dedicated provider layer, separate UI widgets
✅ **Testing**: Widget tests for metric cards, integration tests for data flow
✅ **Performance**: Leverage existing cache (15-60min TTL), lazy loading, efficient queries
✅ **Maintainability**: Reuse existing data models (WorkoutStatistics, ExerciseStatistics, etc.)
✅ **Simplicity**: No new database tables, no new complex calculations (leverage existing service)

**No constitutional violations identified** - feature builds on existing infrastructure

## Project Structure

### Documentation (this feature)
```
specs/006-custom-exercise/
├── plan.md              # This file (/plan command output)
├── research.md          # Phase 0 output (metrics evaluation & patterns)
├── data-model.md        # Phase 1 output (metrics data structures)
├── quickstart.md        # Phase 1 output (testing guide)
├── contracts/           # Phase 1 output (provider contracts)
└── tasks.md             # Phase 2 output (/tasks command - NOT created yet)
```

### Source Code (repository root)
```
workout_tracker/
├── lib/
│   ├── models/                    # Existing data models (no changes needed)
│   │   ├── workout.dart           # WorkoutsTable, WorkoutStatus
│   │   ├── exercise.dart          # ExercisesTable, ExerciseCategory, ExerciseType
│   │   ├── exercise_entry.dart    # ExerciseEntriesTable
│   │   └── workout_set.dart       # WorkoutSetsTable, SetType
│   │
│   ├── services/
│   │   └── statistics_service.dart # Existing calculations (leverage this)
│   │
│   ├── features/
│   │   ├── main/
│   │   │   ├── ui/
│   │   │   │   └── main_page.dart        # UPDATE: Add metrics section below Recent Activities
│   │   │   │
│   │   │   ├── widgets/
│   │   │   │   ├── metrics_card.dart           # Existing (nutrition metrics)
│   │   │   │   ├── quick_stats_row.dart        # Existing (basic stats)
│   │   │   │   ├── workout_metrics_card.dart   # NEW: Workout history metrics
│   │   │   │   ├── workout_metric_tile.dart    # NEW: Individual metric display
│   │   │   │   └── workout_metrics_grid.dart   # NEW: Grid layout
│   │   │   │
│   │   │   └── providers/
│   │   │       ├── mock_providers.dart         # Existing (has WorkoutStats)
│   │   │       └── workout_metrics_provider.dart # NEW: Real data provider
│   │   │
│   │   └── workout/
│   │       ├── ui/
│   │       │   └── workout_tab.dart      # UPDATE: Add debug data injection button
│   │       │
│   │       └── services/
│   │           └── debug_data_generator.dart   # NEW: Generate random workout data
│   │
│   └── database/
│       ├── app_database.dart      # Existing schema (no changes)
│       └── daos.dart              # Existing DAOs (no changes)
│
└── test/
    ├── widget/
    │   └── workout_metrics_card_test.dart      # NEW: Widget tests
    └── integration/
        └── main_page_metrics_test.dart         # NEW: Integration test
```

**Structure Decision**: Mobile app with feature-based architecture. All new code goes in `lib/features/main/` to maintain cohesion. No database changes required - leverages existing StatisticsService and data models.

## Phase 0: Outline & Research
1. **Extract unknowns from Technical Context**:
   - ✅ Primary Dependencies: Confirmed (Riverpod, Drift, fl_chart)
   - ✅ Testing: Flutter standard testing
   - ✅ Target Platform: iOS 15+ / Android 8.0+
   - **NEEDS RESEARCH**: Which specific metrics are most valuable to users?
   - **NEEDS RESEARCH**: Best practices for metric visualization in fitness apps
   - **NEEDS RESEARCH**: How to aggregate mixed-category workouts (Weight + Cardio)?
   - **NEEDS RESEARCH**: Optimal grid layout for 10-15 metrics

2. **Generate and dispatch research agents**:
   ```
   Task 1: "Research essential fitness metrics users care about (industry standards)"
   Task 2: "Find best practices for workout metric visualization in mobile apps"
   Task 3: "Research Flutter performance patterns for metric dashboard widgets"
   Task 4: "Analyze how to aggregate mixed exercise categories in single workout session"
   ```

3. **Consolidate findings** in `research.md` using format:
   - Decision: [which metrics to display]
   - Rationale: [why these metrics matter to users]
   - Alternatives considered: [other metrics evaluated]

**Output**: research.md with metrics selection, visualization patterns, aggregation strategy

## Phase 1: Design & Contracts
*Prerequisites: research.md complete*

1. **Extract entities from feature spec** → `data-model.md`:
   - WorkoutMetrics (aggregate data structure)
   - MetricType enum (volume, frequency, streak, PR, etc.)
   - MetricDisplayConfig (icon, color, format, unit)
   - TimeRange (today, week, month, year, allTime)

2. **Generate API contracts** from functional requirements:
   - WorkoutMetricsProvider contract (fetch metrics by time range)
   - MetricsState (loading, success, error states)
   - MetricFormatter utilities (display formatting)
   - Output contract definitions to `/contracts/`

3. **Generate contract tests** from contracts:
   - Provider state management tests
   - Metric calculation accuracy tests
   - Mixed-category aggregation tests
   - Tests must fail (no implementation yet)

4. **Extract test scenarios** from user stories:
   - User opens Main tab → sees loading state → metrics appear
   - User with mixed workouts → sees correct aggregated metrics
   - User with no history → sees empty state
   - Metrics update when new workout completed

5. **Update agent file incrementally**:
   - Run `.specify/scripts/bash/update-agent-context.sh claude`
   - Add workout metrics feature to recent changes
   - Update with new widget names and provider names

**Output**: data-model.md, /contracts/*, failing tests, quickstart.md, CLAUDE.md

## Phase 2: Task Planning Approach
*This section describes what the /tasks command will do - DO NOT execute during /plan*

**Task Generation Strategy**:
- Load `.specify/templates/tasks-template.md` as base
- Generate tasks from Phase 1 design docs
- Each provider contract → provider test task [P]
- Each widget → widget test task [P]
- Each metric type → calculation verification task
- Integration test for Main page flow

**Ordering Strategy**:
1. **Phase A - Debug Tools** (First, for testing):
   - Implement DebugDataGenerator service [P]
   - Add debug controls to Workout tab [P]
   - Test data injection (verify 20 workouts created)

2. **Phase B - Data Layer** (TDD):
   - Write provider contract tests [P]
   - Write metric calculation tests [P]
   - Implement WorkoutMetricsProvider (make tests pass)
   - Implement metric aggregation logic (make tests pass)

3. **Phase C - UI Layer** (TDD):
   - Write widget tests for WorkoutMetricTile [P]
   - Write widget tests for WorkoutMetricsGrid [P]
   - Write widget tests for WorkoutMetricsCard [P]
   - Implement WorkoutMetricTile (make tests pass)
   - Implement WorkoutMetricsGrid (make tests pass)
   - Implement WorkoutMetricsCard (make tests pass)

4. **Phase D - Integration**:
   - Update main_page.dart to include metrics section
   - Write integration test for full flow
   - Run integration test (should pass)

5. **Phase E - Polish**:
   - Add loading states
   - Add error states
   - Add empty states
   - Performance validation (<100ms)

**Estimated Output**: 25-30 numbered, ordered tasks in tasks.md (includes debug tools phase)

**IMPORTANT**: This phase is executed by the /tasks command, NOT by /plan

## Phase 3+: Future Implementation
*These phases are beyond the scope of the /plan command*

**Phase 3**: Task execution (/tasks command creates tasks.md)
**Phase 4**: Implementation (execute tasks.md following TDD principles)
**Phase 5**: Validation (run all tests, verify Main tab metrics display, performance check)

## Complexity Tracking
*Fill ONLY if Constitution Check has violations that must be justified*

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| N/A | No constitutional violations | N/A |

## Progress Tracking
*This checklist is updated during execution flow*

**Phase Status**:
- [x] Phase 0: Research complete (/plan command) - See metrics-research.md
- [x] Phase 1: Design complete (/plan command) - See metrics-data-model.md, contracts/, metrics-quickstart.md, CLAUDE.md
- [x] Phase 2: Task planning complete (/plan command - approach described below)
- [x] Phase 3: Tasks generated (/tasks command) - See tasks.md (28 tasks ready for execution)
- [ ] Phase 4: Implementation complete
- [ ] Phase 5: Validation passed

**Gate Status**:
- [x] Initial Constitution Check: PASS
- [x] Post-Design Constitution Check: PASS (no new violations)
- [x] All NEEDS CLARIFICATION resolved (research complete)
- [x] Complexity deviations documented (none)

---
*Based on Constitution v2.1.1 - See `/memory/constitution.md`*
