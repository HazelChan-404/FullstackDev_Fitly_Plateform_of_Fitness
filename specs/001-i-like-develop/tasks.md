# Tasks: Cross-Platform Workout Session Tracker

**Input**: Design documents from `/specs/001-i-like-develop/`
**Prerequisites**: plan.md (required), research.md, data-model.md, contracts/

## Execution Flow (main)
```
1. Load plan.md from feature directory
   → If not found: ERROR "No implementation plan found"
   → Extract: tech stack, libraries, structure
2. Load optional design documents:
   → data-model.md: Extract entities → model tasks
   → contracts/: Each file → contract test task
   → research.md: Extract decisions → setup tasks
3. Generate tasks by category:
   → Setup: project init, dependencies, linting
   → Tests: contract tests, integration tests
   → Core: models, services, CLI commands
   → Integration: DB, middleware, logging
   → Polish: unit tests, performance, docs
4. Apply task rules:
   → Different files = mark [P] for parallel
   → Same file = sequential (no [P])
   → Tests before implementation (TDD)
5. Number tasks sequentially (T001, T002...)
6. Generate dependency graph
7. Create parallel execution examples
8. Validate task completeness:
   → All contracts have tests?
   → All entities have models?
   → All endpoints implemented?
9. Return: SUCCESS (tasks ready for execution)
```

## Format: `[ID] [P?] Description`
- **[P]**: Can run in parallel (different files, no dependencies)
- Include exact file paths in descriptions

## Path Conventions
- **Single project**: `src/`, `tests/` at repository root
- **Web app**: `backend/src/`, `frontend/src/`
- **Mobile**: `api/src/`, `ios/src/` or `android/src/`
- Paths shown below assume single project - adjust based on plan.md structure

## Phase 3.1: Setup
- [x] T001 Create Flutter project structure per implementation plan in lib/
- [x] T002 Initialize Flutter project with required dependencies (riverpod, drift, firebase_auth, go_router)
- [x] T003 [P] Configure linting and formatting tools (analysis_options.yaml, dart format)

## Phase 3.2: Tests First (TDD) ⚠️ MUST COMPLETE BEFORE 3.3
**CRITICAL: These tests MUST be written and MUST FAIL before ANY implementation**
- [x] T004 [P] Contract test POST /feedback in test/contract/test_feedback_post.dart
- [x] T005 [P] Contract test GET /feedback/{id} in test/contract/test_feedback_get.dart
- [x] T006 [P] Contract test POST /export/workouts in test/contract/test_export_post.dart
- [x] T007 [P] Integration test user authentication flow in test/integration/test_auth_flow.dart
- [x] T008 [P] Integration test workout session creation in test/integration/test_workout_creation.dart
- [x] T009 [P] Integration test offline workout functionality in test/integration/test_offline_workout.dart
- [x] T010 [P] Integration test exercise library browsing in test/integration/test_exercise_library.dart
- [x] T011 [P] Integration test feedback submission with screenshot in test/integration/test_feedback_submission.dart

## Phase 3.3: Core Implementation (ONLY after tests are failing)

### Database Models
- [x] T012 [P] User entity model in lib/models/user.dart
- [x] T013 [P] UserPreferences entity model in lib/models/user_preferences.dart
- [x] T014 [P] Exercise entity model in lib/models/exercise.dart
- [x] T015 [P] Workout entity model in lib/models/workout.dart
- [x] T016 [P] ExerciseEntry entity model in lib/models/exercise_entry.dart
- [x] T017 [P] WorkoutSet entity model in lib/models/workout_set.dart
- [x] T018 [P] Feedback entity model in lib/models/feedback.dart
- [x] T019 [P] Database setup and migrations in lib/database/app_database.dart

### Services
- [x] T020 [P] Authentication service in lib/services/auth_service.dart
- [x] T021 [P] Workout manager service in lib/services/workout_manager.dart
- [x] T022 [P] Exercise library service in lib/services/exercise_library.dart
- [x] T023 [P] Feedback service in lib/services/feedback_service.dart
- [x] T024 [P] Data export service in lib/services/export_service.dart
- [x] T025 [P] Statistics calculation service in lib/services/statistics_service.dart

### Riverpod Providers
- [x] T026 [P] Authentication providers in lib/providers/auth_providers.dart
- [x] T027 [P] Workout providers in lib/providers/workout_providers.dart
- [x] T028 [P] Exercise providers in lib/providers/exercise_providers.dart
- [x] T029 [P] Feedback providers in lib/providers/feedback_providers.dart

### UI Screens
- [x] T030 Authentication screen in lib/screens/auth/auth_screen.dart
- [x] T031 Main navigation and workout list screen in lib/screens/workout/workout_list_screen.dart
- [x] T032 Active workout session screen in lib/screens/workout/active_workout_screen.dart
- [x] T033 Exercise library screen in lib/screens/exercises/exercise_library_screen.dart
- [x] T034 Exercise detail screen in lib/screens/exercises/exercise_detail_screen.dart
- [x] T035 Statistics and analytics screen in lib/screens/statistics/statistics_screen.dart
- [x] T036 Feedback submission screen in lib/screens/feedback/feedback_screen.dart

### Core Features Implementation
- [x] T037 Firebase Authentication integration
- [x] T038 Offline-first data synchronization logic
- [x] T039 Auto-save functionality for active workouts
- [x] T040 Rest timer implementation
- [x] T041 Workout auto-naming logic
- [x] T042 Exercise search and filtering
- [x] T043 Statistics calculation and caching
- [x] T044 Screenshot capture and attachment for feedback
- [x] T045 Rate limiting for feedback submissions
- [x] T046 Data export functionality (JSON/CSV/PDF)
- [x] T047 App crash recovery and data integrity

### API Integration
- [x] T048 Feedback API client implementation
- [x] T049 Data export API client implementation
- [x] T050 Network connectivity monitoring
- [x] T051 Offline request queuing

## Phase 3.4: Integration
- [x] T052 Connect all services to Drift database
- [x] T053 Firebase Auth state persistence
- [x] T054 Offline data synchronization
- [x] T055 Error handling and logging
- [x] T056 Performance optimization and caching
- [x] T057 Memory management and cleanup

## Phase 3.5: Polish
- [ ] T058 [P] Unit tests for all models in test/unit/models/
- [ ] T059 [P] Unit tests for all services in test/unit/services/
- [ ] T060 [P] Widget tests for all screens in test/widget/
- [ ] T061 Performance tests and optimization (<3s startup, <150MB memory)
- [ ] T062 Accessibility improvements
- [ ] T063 Error boundary implementation
- [ ] T064 Comprehensive integration testing
- [ ] T065 Run quickstart.md validation scenarios

## Dependencies
- Tests (T004-T011) before implementation (T012-T051)
- Database models (T012-T019) block services (T020-T025)
- Services (T020-T025) block providers (T026-T029)
- Providers (T026-T029) block UI screens (T030-T036)
- Integration (T052-T057) before polish (T058-T065)

## Parallel Example
```
# Launch T004-T011 together (all contract/integration tests):
Task: "Contract test POST /feedback in test/contract/test_feedback_post.dart"
Task: "Contract test GET /feedback/{id} in test/contract/test_feedback_get.dart"
Task: "Contract test POST /export/workouts in test/contract/test_export_post.dart"
Task: "Integration test user authentication flow in test/integration/test_auth_flow.dart"
Task: "Integration test workout session creation in test/integration/test_workout_creation.dart"
Task: "Integration test offline workout functionality in test/integration/test_offline_workout.dart"
Task: "Integration test exercise library browsing in test/integration/test_exercise_library.dart"
Task: "Integration test feedback submission with screenshot in test/integration/test_feedback_submission.dart"

# Launch T012-T019 together (all database models):
Task: "User entity model in lib/models/user.dart"
Task: "UserPreferences entity model in lib/models/user_preferences.dart"
Task: "Exercise entity model in lib/models/exercise.dart"
Task: "Workout entity model in lib/models/workout.dart"
Task: "ExerciseEntry entity model in lib/models/exercise_entry.dart"
Task: "WorkoutSet entity model in lib/models/workout_set.dart"
Task: "Feedback entity model in lib/models/feedback.dart"
Task: "Database setup and migrations in lib/database/app_database.dart"
```

## Notes
- [P] tasks = different files, no dependencies
- Verify tests fail before implementing
- Commit after each task
- Avoid: vague tasks, same file conflicts

## Task Generation Rules
*Applied during main() execution*

1. **From Contracts**:
   - feedback-api.yaml → contract test tasks T004, T005
   - data-export-api.yaml → contract test task T006
   - Each endpoint → implementation tasks T048, T049

2. **From Data Model**:
   - 7 entities (Users, UserPreferences, Exercises, Workouts, ExerciseEntries, WorkoutSets, Feedback) → model creation tasks T012-T018 [P]
   - Relationships → service layer tasks T020-T025

3. **From User Stories**:
   - Authentication flow → integration test T007
   - Workout creation → integration test T008
   - Offline functionality → integration test T009
   - Exercise browsing → integration test T010
   - Feedback submission → integration test T011
   - Quickstart scenarios → validation task T065

4. **Ordering**:
   - Setup → Tests → Models → Services → Endpoints → Polish
   - Dependencies block parallel execution

## Validation Checklist
*GATE: Checked by main() before returning*

- [x] All contracts have corresponding tests (feedback-api.yaml: T004,T005; data-export-api.yaml: T006)
- [x] All entities have model tasks (7 entities → T012-T018)
- [x] All tests come before implementation (T004-T011 before T012-T051)
- [x] Parallel tasks truly independent (different files, no shared dependencies)
- [x] Each task specifies exact file path
- [x] No task modifies same file as another [P] task

## Key Architecture Components Covered
- Flutter project setup with proper dependency management
- Firebase Authentication integration with offline support
- Complete Drift database schema with all 7 entities and relationships
- Riverpod providers for state management across all features
- Core services (auth, workout, exercise, feedback, statistics, export)
- Comprehensive UI screens for all user journeys
- Offline-first functionality with data synchronization
- API integration for feedback and data export endpoints
- Complete testing infrastructure (unit, widget, integration, contract tests)
- Performance optimization and memory management
- Error handling, logging, and crash recovery