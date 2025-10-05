
# Implementation Plan: Enhanced Workout Tracking System

**Branch**: `002-workout-tracking-v2-spec` | **Date**: 2025-10-05 | **Spec**: /Users/yuan/Documents/fitness_app/specs/002-workout-tracking-v2-spec/spec.md
**Input**: Feature specification from `/specs/002-workout-tracking-v2-spec/spec.md`

## Execution Flow (/plan command scope)
```
1. Load feature spec from Input path
   → If not found: ERROR "No feature spec at {path}"
2. Fill Technical Context (scan for NEEDS CLARIFICATION)
   → Detect Project Type from file system structure or context (web=frontend+backend, mobile=app+api)
   → Set Structure Decision based on project type
3. Fill the Constitution Check section based on the content of the constitution document.
4. Evaluate Constitution Check section below
   → If violations exist: Document in Complexity Tracking
   → If no justification possible: ERROR "Simplify approach first"
   → Update Progress Tracking: Initial Constitution Check
5. Execute Phase 0 → research.md
   → If NEEDS CLARIFICATION remain: ERROR "Resolve unknowns"
6. Execute Phase 1 → contracts, data-model.md, quickstart.md, agent-specific template file (e.g., `CLAUDE.md` for Claude Code, `.github/copilot-instructions.md` for GitHub Copilot, `GEMINI.md` for Gemini CLI, `QWEN.md` for Qwen Code, or `AGENTS.md` for all other agents).
7. Re-evaluate Constitution Check section
   → If new violations: Refactor design, return to Phase 1
   → Update Progress Tracking: Post-Design Constitution Check
8. Plan Phase 2 → Describe task generation approach (DO NOT create tasks.md)
9. STOP - Ready for /tasks command
```

**IMPORTANT**: The /plan command STOPS at step 7. Phases 2-4 are executed by other commands:
- Phase 2: /tasks command creates tasks.md
- Phase 3-4: Implementation execution (manual or via tools)

## Summary
Enhanced workout tracking system with comprehensive exercise library, workout creation with set tracking, and detailed statistics with trend analysis. Built on Flutter with Riverpod state management, using mock data providers for development. Focus exclusively on workout tracking functionality without social, profile, or settings features.

## Technical Context
**Language/Version**: Dart 3.x with Flutter 3.x
**Primary Dependencies**: Flutter Riverpod (^2.4.9), go_router (^12.1.3), http (^1.1.0), intl (^0.18.1), material_design_icons_flutter (^7.0.7296)
**Storage**: Mock providers (in-memory data storage for development)
**Testing**: Flutter test framework, widget tests, integration tests
**Target Platform**: iOS 15+, Android 8.0+, Web (Chrome)
**Project Type**: mobile - single Flutter application
**Performance Goals**: 60fps UI responsiveness, <100ms state updates, offline-capable
**Constraints**: Cross-platform compatibility, mock data architecture, Material Design 3 compliance
**Scale/Scope**: Single user app, 4 main screens, 50+ exercises, comprehensive statistics

## Constitution Check
*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

Constitution is template-based with no active constraints. All requirements are clear and implementation-ready with no constitutional violations detected.

## Project Structure

### Documentation (this feature)
```
specs/002-workout-tracking-v2-spec/
├── plan.md              # This file (/plan command output)
├── research.md          # Phase 0 output (/plan command)
├── data-model.md        # Phase 1 output (/plan command)
├── quickstart.md        # Phase 1 output (/plan command)
├── contracts/           # Phase 1 output (/plan command)
└── tasks.md             # Phase 2 output (/tasks command - NOT created by /plan)
```

### Source Code (repository root)
```
workout_tracker/
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── models/
│   │   ├── workout.dart
│   │   ├── exercise.dart
│   │   └── statistics.dart
│   ├── providers/
│   │   ├── workout_providers_mock.dart
│   │   ├── exercise_providers_mock.dart
│   │   └── exercise_stats_providers_mock.dart
│   ├── screens/
│   │   ├── workout/
│   │   │   ├── workout_list_screen_simple.dart
│   │   │   ├── workout_creation_screen.dart
│   │   │   └── workout_detail_screen.dart
│   │   ├── exercise/
│   │   │   ├── exercise_library_screen.dart
│   │   │   └── exercise_stats_screen.dart
│   │   ├── statistics/
│   │   │   └── statistics_screen.dart
│   │   └── feedback/
│   │       └── feedback_screen.dart
│   ├── widgets/
│   │   ├── app_bar.dart
│   │   ├── loading_widget.dart
│   │   └── error_widget.dart
│   └── utils/
│       └── constants.dart

test/
├── unit/
├── widget/
└── integration/

pubspec.yaml
```

**Structure Decision**: Single Flutter project structure with feature-based screen organization under lib/screens/, shared models in lib/models/, state management in lib/providers/, and reusable widgets in lib/widgets/

## Phase 0: Outline & Research
1. **Extract unknowns from Technical Context** above:
   - For each NEEDS CLARIFICATION → research task
   - For each dependency → best practices task
   - For each integration → patterns task

2. **Generate and dispatch research agents**:
   ```
   For each unknown in Technical Context:
     Task: "Research {unknown} for {feature context}"
   For each technology choice:
     Task: "Find best practices for {tech} in {domain}"
   ```

3. **Consolidate findings** in `research.md` using format:
   - Decision: [what was chosen]
   - Rationale: [why chosen]
   - Alternatives considered: [what else evaluated]

**Output**: research.md with all NEEDS CLARIFICATION resolved

## Phase 1: Design & Contracts
*Prerequisites: research.md complete*

1. **Extract entities from feature spec** → `data-model.md`:
   - Entity name, fields, relationships
   - Validation rules from requirements
   - State transitions if applicable

2. **Generate API contracts** from functional requirements:
   - For each user action → endpoint
   - Use standard REST/GraphQL patterns
   - Output OpenAPI/GraphQL schema to `/contracts/`

3. **Generate contract tests** from contracts:
   - One test file per endpoint
   - Assert request/response schemas
   - Tests must fail (no implementation yet)

4. **Extract test scenarios** from user stories:
   - Each story → integration test scenario
   - Quickstart test = story validation steps

5. **Update agent file incrementally** (O(1) operation):
   - Run `.specify/scripts/bash/update-agent-context.sh claude`
     **IMPORTANT**: Execute it exactly as specified above. Do not add or remove any arguments.
   - If exists: Add only NEW tech from current plan
   - Preserve manual additions between markers
   - Update recent changes (keep last 3)
   - Keep under 150 lines for token efficiency
   - Output to repository root

**Output**: data-model.md, /contracts/*, failing tests, quickstart.md, agent-specific file

## Phase 2: Task Planning Approach
*This section describes what the /tasks command will do - DO NOT execute during /plan*

**Task Generation Strategy**:
- Load `.specify/templates/tasks-template.md` as base
- Generate tasks from Phase 1 design docs (contracts, data model, quickstart)
- Each contract endpoint → contract test task [P]
- Each data model entity → model creation task [P]
- Each user story → integration test task
- Implementation tasks to make tests pass
- UI implementation tasks for each screen
- State management provider tasks

**Ordering Strategy**:
- TDD order: Tests before implementation
- Dependency order: Models → Providers → Screens → Integration
- Parallel tasks marked with [P] for independent development
- Critical path tasks for core functionality prioritized

**Task Categories**:
1. **Foundation Tasks** (5-7): Models, core providers, basic UI structure
2. **Workout Management Tasks** (6-8): Workout CRUD, creation flow, set tracking
3. **Exercise Library Tasks** (4-6): Exercise management, search, filtering
4. **Statistics Tasks** (5-7): Trend calculation, performance analytics, visualization
5. **Integration & Testing Tasks** (4-6): End-to-end flows, cross-feature integration
6. **Polish Tasks** (2-4): Error handling, optimization, UX improvements

**Estimated Output**: 26-32 numbered, ordered tasks in tasks.md

**IMPORTANT**: This phase is executed by the /tasks command, NOT by /plan

## Phase 3+: Future Implementation
*These phases are beyond the scope of the /plan command*

**Phase 3**: Task execution (/tasks command creates tasks.md)  
**Phase 4**: Implementation (execute tasks.md following constitutional principles)  
**Phase 5**: Validation (run tests, execute quickstart.md, performance validation)

## Complexity Tracking
*Fill ONLY if Constitution Check has violations that must be justified*

| Violation | Why Needed | Simpler Alternative Rejected Because |
|-----------|------------|-------------------------------------|
| [e.g., 4th project] | [current need] | [why 3 projects insufficient] |
| [e.g., Repository pattern] | [specific problem] | [why direct DB access insufficient] |


## Progress Tracking
*This checklist is updated during execution flow*

**Phase Status**:
- [x] Phase 0: Research complete (/plan command)
- [x] Phase 1: Design complete (/plan command)
- [ ] Phase 2: Task planning complete (/plan command - describe approach only)
- [ ] Phase 3: Tasks generated (/tasks command)
- [ ] Phase 4: Implementation complete
- [ ] Phase 5: Validation passed

**Gate Status**:
- [x] Initial Constitution Check: PASS
- [x] Post-Design Constitution Check: PASS
- [x] All NEEDS CLARIFICATION resolved
- [x] Complexity deviations documented

---
*Based on Constitution v2.1.1 - See `/memory/constitution.md`*
