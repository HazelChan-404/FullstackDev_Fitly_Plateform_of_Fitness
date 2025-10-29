# Fitly Constitution

## Core Principles

### I. UI-First Development
Focus on user interface and local app functionality first. All features must be designed around the user experience with local data storage. No cloud services or authentication required for initial development.

### II. Local-First Architecture
All data storage and processing happens locally on the device. The app must function fully without network connectivity. Database operations, state management, and business logic reside entirely within the Flutter application.

### III. Test-First (NON-NEGOTIABLE)
TDD mandatory: Widget tests written → UI approved → Tests fail → Then implement. Red-Green-Refactor cycle strictly enforced. Integration tests for critical user flows.

### IV. Platform-Specific Optimization
Leverage Flutter's cross-platform capabilities while optimizing for iOS and Android native behaviors. Use platform channels when necessary for native functionality.

### V. Simplicity & YAGNI
Start simple, implement only what's needed for the current user story. Avoid over-engineering features that may never be used. Focus on core fitness tracking functionality.

### VI. Documentation Organization (NON-NEGOTIABLE)
All feature development documents must remain within the feature directory. No research, planning, or implementation documents should be created outside `specs/[feature-number]-[feature-name]/`. Every feature must maintain a progress tracking document showing task completion status.

## Technology Constraints

### Flutter Framework
- Use Flutter 3.x with Dart 3.x
- Follow Flutter best practices for widget composition
- Use Provider or Riverpod for state management
- Implement responsive design for multiple screen sizes

### Local Storage
- Use SQLite for local database via drift/sembast
- SharedPreferences for app settings
- File system for workout data export/import

### No Cloud Services
- No AWS, Firebase, or other cloud providers
- No authentication systems
- No remote APIs or backend services
- All functionality must work offline

## Development Workflow

### Feature Development
1. Create specification using /specify command in `specs/[number]-[feature-name]/`
2. Create progress tracking document (PROGRESS.md) listing all tasks
3. Write widget tests for UI components
4. Implement UI with local data handling
5. Add integration tests for user flows
6. Update progress document as tasks complete
7. Manual testing on target platforms

### Documentation Requirements (NON-NEGOTIABLE)
Each feature directory must contain:
- `spec.md` - Feature specification (created by /specify)
- `plan.md` - Implementation plan (created by /plan)
- `tasks.md` - Task breakdown (created by /tasks)
- `PROGRESS.md` - Task completion tracker (updated during implementation)
- All research documents related to the feature
- Completion report when feature is done

**Rule**: No feature-related documents outside the feature directory. All research, notes, summaries, and reports must be kept in `specs/[number]-[feature-name]/`.

### Code Quality
- All code must pass flutter analyze
- Minimum 80% test coverage for UI components
- Integration tests for all critical user journeys
- Code review required for all changes

### Quality Gates
- flutter analyze must pass without issues
- All tests must pass on both debug and release builds
- Manual testing on at least one target platform
- Performance profiling for smooth 60fps UI

## Governance

This constitution supersedes all other development practices. Amendments require documentation, team approval, and migration plan. All PRs and reviews must verify compliance with these principles.

**Version**: 1.1.0 | **Ratified**: 2025-10-26 | **Last Amended**: 2025-10-28

## Amendment History

### v1.1.0 (2025-10-28)
- Added Section VI: Documentation Organization (NON-NEGOTIABLE)
- Added mandatory PROGRESS.md requirement
- Enforced rule: All feature documents must stay in feature directory
- Updated Feature Development workflow to include progress tracking