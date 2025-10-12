# Tasks: UI-First MVP Fitness Tracker

**Input**: Design documents from `/specs/004-UI-First-MVP/`
**Prerequisites**: plan.md, research.md, data-model.md, contracts/, quickstart.md

## Execution Flow (main)
```
1. Load plan.md from feature directory ✅
   → Extract: Flutter + Riverpod + go_router, feature-based structure
2. Load design documents ✅
   → data-model.md: Extract UI entities → mock provider tasks
   → contracts/ui-contracts.md: 8 UI contracts → component implementation tasks
   → research.md: Flutter navigation decisions → setup tasks
   → quickstart.md: 5 development phases → organized task structure
3. Generate UI-first tasks by category:
   → Setup: app structure, navigation, theme system
   → Mock Data: providers for UI development
   → Foundation: shared widgets, base components
   → Main Tab: metrics display, progress indicators
   → Diet Tab: food logging, nutrition panels
   → Workout Tab: routine cards, history views
   → Settings Tab: profile, feedback forms
   → Quick Entry: floating button, radial menu
4. Apply task rules:
   → Different feature files = mark [P] for parallel
   → Same feature file = sequential (no [P])
   → Mock providers before UI components
5. Number tasks sequentially (T001, T002...)
6. Generate dependency graph respecting UI-first approach
7. Create parallel execution examples
8. Validate task completeness:
   → All UI contracts have component tasks?
   → All mock models have providers?
   → All navigation implemented?
9. Return: SUCCESS (tasks ready for execution)
```

## Format: `[ID] [P?] Description`
- **[P]**: Can run in parallel (different feature files, no shared dependencies)
- File paths based on feature-based structure from plan.md

## Phase 3.1: Foundation Setup
- [ ] T001 Create feature-based directory structure in workout_tracker/lib/
- [ ] T002 Initialize Flutter app with Riverpod and go_router dependencies
- [ ] T003 [P] Configure app theme and color system in workout_tracker/lib/shared/theme/

## Phase 3.2: Mock Data Providers (TDD) ⚠️ MUST COMPLETE BEFORE 3.3
**CRITICAL: These mock providers MUST be created before ANY UI implementation**
- [ ] T004 [P] Create MainMetrics mock provider in workout_tracker/lib/features/main/providers/
- [ ] T005 [P] Create DietEntry and DailyNutrition mock providers in workout_tracker/lib/features/diet/providers/
- [ ] T006 [P] Create WorkoutSession and WorkoutRoutine mock providers in workout_tracker/lib/features/workout/providers/
- [ ] T007 [P] Create UserProfile and Feedback mock providers in workout_tracker/lib/features/settings/providers/
- [ ] T008 [P] Create NavigationState mock provider in workout_tracker/lib/app/providers/

## Phase 3.3: Navigation and App Structure
- [ ] T009 Implement app router with bottom tab navigation in workout_tracker/lib/app/router/app_router.dart
- [ ] T010 Create main app widget with Riverpod provider scope in workout_tracker/lib/app/app.dart
- [ ] T011 [P] Create base scaffold with app tab bar in workout_tracker/lib/shared/widgets/base_scaffold.dart
- [ ] T012 [P] Create app tab bar component in workout_tracker/lib/shared/widgets/app_tab_bar.dart

## Phase 3.4: Main Tab UI Components
- [ ] T013 Create main page widget in workout_tracker/lib/features/main/ui/main_page.dart
- [ ] T014 [P] Implement metrics card widget in workout_tracker/lib/features/main/widgets/metrics_card.dart
- [ ] T015 [P] Implement calorie progress bar in workout_tracker/lib/features/main/widgets/calorie_progress_bar.dart
- [ ] T016 [P] Create quick stats row component in workout_tracker/lib/features/main/widgets/quick_stats_row.dart

## Phase 3.5: Diet Tab UI Components
- [ ] T017 Create diet page widget in workout_tracker/lib/features/diet/ui/diet_page.dart
- [ ] T018 [P] Implement log food button in workout_tracker/lib/features/diet/widgets/log_food_button.dart
- [ ] T019 [P] Create daily diet target bar in workout_tracker/lib/features/diet/widgets/daily_diet_target_bar.dart
- [ ] T020 [P] Implement nutrition consumed panel in workout_tracker/lib/features/diet/widgets/nutrition_consumed_panel.dart

## Phase 3.6: Workout Tab UI Components
- [ ] T021 Create workout page widget in workout_tracker/lib/features/workout/ui/workout_page.dart
- [ ] T022 [P] Implement start workout button in workout_tracker/lib/features/workout/widgets/start_workout_button.dart
- [ ] T023 [P] Create routine template panel in workout_tracker/lib/features/workout/widgets/routine_template_panel.dart
- [ ] T024 [P] Implement workout history calendar in workout_tracker/lib/features/workout/widgets/workout_history_calendar.dart
- [ ] T025 [P] Create workout history panel in workout_tracker/lib/features/workout/widgets/workout_history_panel.dart

## Phase 3.7: Settings Tab UI Components
- [ ] T026 Create settings page widget in workout_tracker/lib/features/settings/ui/settings_page.dart
- [ ] T027 [P] Implement private profile panel in workout_tracker/lib/features/settings/widgets/private_profile_panel.dart
- [ ] T028 [P] Create feedback panel in workout_tracker/lib/features/settings/widgets/feedback_panel.dart

## Phase 3.8: Quick Entry System
- [ ] T029 Create quick entry button widget in workout_tracker/lib/features/quick_entry/ui/quick_entry_button.dart
- [ ] T030 [P] Implement quick entry options radial menu in workout_tracker/lib/features/quick_entry/widgets/quick_entry_options.dart
- [ ] T031 Integrate quick entry system with main navigation in workout_tracker/lib/shared/widgets/base_scaffold.dart

## Phase 3.9: Integration and Polish
- [ ] T032 Update main.dart to bootstrap the complete app
- [ ] T033 [P] Add loading states and error handling to all UI components
- [ ] T034 [P] Implement smooth animations and transitions per contracts
- [ ] T035 Test responsive design on multiple screen sizes
- [ ] T036 Validate all UI contracts are properly implemented

## Dependencies
- Mock providers (T004-T008) before UI components (T013-T031)
- Navigation structure (T009-T012) before page implementation (T013, T017, T021, T026)
- Foundation widgets (T011-T012) before feature components
- Integration tasks (T032-T036) after all UI components complete

## Parallel Execution Examples

### Mock Data Providers (Can run together)
```
Task: "Create MainMetrics mock provider in workout_tracker/lib/features/main/providers/"
Task: "Create DietEntry and DailyNutrition mock providers in workout_tracker/lib/features/diet/providers/"
Task: "Create WorkoutSession and WorkoutRoutine mock providers in workout_tracker/lib/features/workout/providers/"
Task: "Create UserProfile and Feedback mock providers in workout_tracker/lib/features/settings/providers/"
```

### Main Tab Components (Can run together after T013)
```
Task: "Implement metrics card widget in workout_tracker/lib/features/main/widgets/metrics_card.dart"
Task: "Implement calorie progress bar in workout_tracker/lib/features/main/widgets/calorie_progress_bar.dart"
Task: "Create quick stats row component in workout_tracker/lib/features/main/widgets/quick_stats_row.dart"
```

### Diet Tab Components (Can run together after T017)
```
Task: "Implement log food button in workout_tracker/lib/features/diet/widgets/log_food_button.dart"
Task: "Create daily diet target bar in workout_tracker/lib/features/diet/widgets/daily_diet_target_bar.dart"
Task: "Implement nutrition consumed panel in workout_tracker/lib/features/diet/widgets/nutrition_consumed_panel.dart"
```

### Workout Tab Components (Can run together after T021)
```
Task: "Implement start workout button in workout_tracker/lib/features/workout/widgets/start_workout_button.dart"
Task: "Create routine template panel in workout_tracker/lib/features/workout/widgets/routine_template_panel.dart"
Task: "Implement workout history calendar in workout_tracker/lib/features/workout/widgets/workout_history_calendar.dart"
Task: "Create workout history panel in workout_tracker/lib/features/workout/widgets/workout_history_panel.dart"
```

## Task Generation Rules Applied

1. **From UI Contracts**:
   - NavigationContract → T009 (router implementation)
   - QuickEntryContract → T029-T031 (quick entry system)
   - LogFoodButtonContract → T018 (button component)
   - DailyDietTargetBarContract → T019 (progress bar)
   - StartWorkoutButtonContract → T022 (workout button)
   - RoutineTemplatePanelContract → T023 (routine panel)
   - PrivateProfilePanelContract → T027 (profile panel)
   - FeedbackPanelContract → T028 (feedback panel)

2. **From Mock Data Models**:
   - MainMetrics → T004 (provider)
   - DietEntry/DailyNutrition → T005 (providers)
   - WorkoutSession/WorkoutRoutine → T006 (providers)
   - UserProfile/Feedback → T007 (providers)
   - NavigationState → T008 (provider)

3. **From Quickstart Phases**:
   - Phase 1 (Main Tab) → T013-T016
   - Phase 2 (Diet Tab) → T017-T020
   - Phase 3 (Workout Tab) → T021-T025
   - Phase 4 (Settings Tab) → T026-T028
   - Phase 5 (Quick Entry) → T029-T031

## Validation Checklist
✅ All UI contracts have corresponding component implementation tasks
✅ All mock models have provider creation tasks
✅ Mock providers come before UI component implementation (TDD approach)
✅ Parallel tasks use different feature files (no conflicts)
✅ Each task specifies exact file path following feature-based structure
✅ Dependencies respect UI-first development approach
✅ Tasks organized by logical development phases

**Ready for execution**: 36 specific, actionable tasks for implementing complete UI-first MVP fitness tracker.