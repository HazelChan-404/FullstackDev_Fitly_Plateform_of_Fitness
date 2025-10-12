
# Implementation Plan: UI-First MVP Fitness Tracker

**Branch**: `004-UI-First-MVP` | **Date**: 2025-10-11 | **Spec**: /specs/004-UI-First-MVP/spec.md
**Input**: Feature specification from `/specs/004-UI-First-MVP/spec.md`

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
Build a complete UI-first MVP for a fitness and diet tracker app with full navigation and interactive components, implemented in Flutter with Riverpod state management, focusing on user experience before adding data functionality.

## Technical Context
**Language/Version**: Dart 3.6.1+
**Primary Dependencies**: Flutter, Riverpod, go_router
**Storage**: N/A for UI-first phase (local-only for later phases)
**Testing**: flutter_test (disabled for UI-first phase)
**Target Platform**: iOS, Android, Web
**Project Type**: mobile (Flutter app)
**Performance Goals**: 60fps animations, <100ms navigation transitions
**Constraints**: UI-only implementation, no data persistence, no network calls
**Scale/Scope**: 5 main screens, 15+ UI components, tab-based navigation

## Constitution Check
*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

**Current Constitution Status**: Template constitution (no active principles enforced)
- No conflicting principles detected for UI-first approach
- Flutter project structure follows mobile app conventions
- UI-first development acceptable for MVP phase

**Gate Status**: PASS - Ready to proceed

## Project Structure

### Documentation (this feature)
```
specs/[###-feature]/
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
│   ├── app/
│   │   ├── app.dart
│   │   ├── router/
│   │   │   └── app_router.dart
│   │   └── theme/
│   │       └── app_theme.dart
│   ├── features/
│   │   ├── main/
│   │   │   ├── ui/
│   │   │   │   ├── main_page.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── metrics_card.dart
│   │   │   │       └── calorie_progress_bar.dart
│   │   ├── diet/
│   │   │   ├── ui/
│   │   │   │   ├── diet_page.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── log_food_button.dart
│   │   │   │       ├── daily_diet_target_bar.dart
│   │   │   │       └── nutrition_consumed_panel.dart
│   │   ├── workout/
│   │   │   ├── ui/
│   │   │   │   ├── workout_page.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── start_workout_button.dart
│   │   │   │       ├── routine_template_panel.dart
│   │   │   │       ├── workout_history_calendar.dart
│   │   │   │       └── workout_history_panel.dart
│   │   ├── settings/
│   │   │   ├── ui/
│   │   │   │   ├── settings_page.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── private_profile_panel.dart
│   │   │   │       └── feedback_panel.dart
│   │   └── quick_entry/
│   │       ├── ui/
│   │       │   └── quick_entry_button.dart
│   │       └── widgets/
│   │           └── quick_entry_options.dart
│   └── shared/
│       ├── widgets/
│       │   ├── app_tab_bar.dart
│       │   ├── base_scaffold.dart
│       │   └── loading_widget.dart
│       └── theme/
│           ├── colors.dart
│           └── text_styles.dart
└── test/
    └── (disabled for UI-first phase)
```

**Structure Decision**: Feature-based Flutter app structure with clear separation of UI components, using existing workout_tracker directory with Riverpod state management.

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
- UI-first approach: Focus on navigation and visual components before functionality
- Each UI contract → component implementation task [P]
- Each data model → mock provider creation task [P]
- Each user story → screen implementation task

**Ordering Strategy**:
- Foundation first: App structure, navigation, theme
- Component-by-component: Main → Diet → Workout → Settings → QuickEntry
- Parallel execution: Independent UI components can be built simultaneously
- Mock data integration: Add mock providers after UI components

**Estimated Output**: 20-25 numbered, ordered tasks in tasks.md organized by development stages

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
- [x] Phase 0: Research complete (/plan command) - research.md generated
- [x] Phase 1: Design complete (/plan command) - data-model.md, contracts/, quickstart.md generated
- [x] Phase 2: Task planning complete (/plan command - approach documented)
- [ ] Phase 3: Tasks generated (/tasks command)
- [ ] Phase 4: Implementation complete
- [ ] Phase 5: Validation passed

**Gate Status**:
- [x] Initial Constitution Check: PASS
- [x] Post-Design Constitution Check: PASS
- [x] All NEEDS CLARIFICATION resolved
- [x] Complexity deviations documented (none required)

**Artifacts Generated**:
- ✅ research.md - Flutter navigation and UI research findings
- ✅ data-model.md - Mock data models for UI development
- ✅ contracts/ui-contracts.md - UI component interaction contracts
- ✅ quickstart.md - Development workflow and setup guide
- ✅ plan.md - Complete implementation plan with phases

---
*Based on Constitution v2.1.1 - See `/memory/constitution.md`*
