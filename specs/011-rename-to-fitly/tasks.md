# Tasks: App Rename from workout_tracker to fitly

**Input**: Design documents from `/specs/011-rename-to-fitly/`
**Prerequisites**: plan.md (required), research.md, data-model.md, contracts/

## Execution Flow (main)
```
1. Load plan.md from feature directory
   → Found implementation plan
   → Extract: Flutter/Dart tech stack, configuration updates
2. Load optional design documents:
   → data-model.md: No changes required
   → contracts/: Minimal configuration contracts
   → research.md: Standard rename approach confirmed
3. Generate tasks by category:
   → Setup: Clean build environment
   → Configuration: Update platform-specific files
   → Tests: Build and run verification
   → Validation: Cross-platform functionality
4. Apply task rules:
   → Different platforms = mark [P] for parallel
   → Same platform = sequential (no [P])
   → Tests before implementation (TDD)
5. Number tasks sequentially (T001, T002...)
6. Generate dependency graph
7. Create parallel execution examples
8. Validate task completeness:
   → All platforms covered?
   → All configurations updated?
   → All validation steps included?
9. Return: SUCCESS (tasks ready for execution)
```

## Format: `[ID] [P?] Description`
- **[P]**: Can run in parallel (different platforms, no dependencies)
- Include exact file paths in descriptions

## Path Conventions
- **Flutter project**: `workout_tracker/` at repository root
- **Platform configs**: `android/`, `ios/`, `web/` subdirectories
- **Tests**: `test/` directory for existing tests

## Phase 3.1: Setup
- [ ] T001 Clean Flutter build environment with `flutter clean`
- [ ] T002 Update dependencies with `flutter pub get`

## Phase 3.2: Configuration Updates ⚠️ CORE RENAME TASKS
- [ ] T003 Update Flutter package name in workout_tracker/pubspec.yaml
- [ ] T004 [P] Update iOS display name in ios/Runner/Info.plist
- [ ] T005 [P] Update Android app name in android/app/src/main/AndroidManifest.xml
- [ ] T006 [P] Update Android applicationId in android/app/build.gradle
- [ ] T007 [P] Update web app name in web/manifest.json
- [ ] T008 [P] Update web page title in web/index.html

## Phase 3.3: Build Verification Tests (TDD)
- [ ] T009 [P] iOS build test in workout_tracker/ (flutter build ios --debug)
- [ ] T010 [P] Android build test in workout_tracker/ (flutter build apk --debug)
- [ ] T011 [P] Web build test in workout_tracker/ (flutter build web)
- [ ] T012 [P] Run existing widget tests in workout_tracker/ (flutter test)

## Phase 3.4: Platform-Specific Validation
- [ ] T013 [P] iOS app launch test on simulator/device
- [ ] T014 [P] Android app launch test on emulator/device
- [ ] T015 [P] Web app launch test in browser
- [ ] T016 [P] Verify app name displays correctly on iOS
- [ ] T017 [P] Verify app name displays correctly on Android
- [ ] T018 [P] Verify app name displays correctly on web

## Phase 3.5: Data Integrity & Functionality
- [ ] T019 [P] Test existing workout data loads correctly
- [ ] T020 [P] Test user preferences persist after rename
- [ ] T021 [P] Test basic navigation functionality
- [ ] T022 [P] Test exercise creation and editing
- [ ] T023 [P] Run integration tests in workout_tracker/integration_test/

## Phase 3.6: Final Validation
- [ ] T024 Run complete test suite (flutter test)
- [ ] T025 Verify no hardcoded "workout_tracker" references remain
- [ ] T026 Validate quickstart.md steps all pass
- [ ] T027 Create git commit with all rename changes

## Dependencies
- Setup (T001-T002) before configuration (T003-T008)
- Configuration (T003-T008) before build tests (T009-T012)
- Build tests (T009-T012) before validation (T013-T018)
- Validation (T013-T018) before functionality tests (T019-T023)
- All tests before final validation (T024-T027)

## Parallel Example
```
# Launch T004-T008 together (different platforms):
Task: "Update iOS display name in ios/Runner/Info.plist"
Task: "Update Android app name in android/app/src/main/AndroidManifest.xml"
Task: "Update Android applicationId in android/app/build.gradle"
Task: "Update web app name in web/manifest.json"
Task: "Update web page title in web/index.html"

# Launch T009-T012 together (different build targets):
Task: "iOS build test in workout_tracker/ (flutter build ios --debug)"
Task: "Android build test in workout_tracker/ (flutter build apk --debug)"
Task: "Web build test in workout_tracker/ (flutter build web)"
Task: "Run existing widget tests in workout_tracker/ (flutter test)"
```

## Notes
- [P] tasks = different platforms, no dependencies
- Verify builds succeed before proceeding to validation
- Commit after each major phase completion
- Avoid: changing app logic, modifying database schema

## Task Generation Rules
*Applied during main() execution*

1. **From Configuration Requirements**:
   - Each platform config → update task [P]
   - Each build target → verification task [P]
   
2. **From Validation Requirements**:
   - Each platform → launch test [P]
   - Each functionality → integrity test [P]
   
3. **From Quickstart Scenarios**:
   - Each quickstart step → validation task
   - Each success criterion → test task

4. **Ordering**:
   - Setup → Configuration → Build Tests → Validation → Functionality → Final
   - Platform independence allows parallel execution

## Validation Checklist
*GATE: Checked by main() before returning*

- [x] All platforms have configuration tasks
- [x] All build targets have verification tasks
- [x] All tests come before implementation validation
- [x] Parallel tasks truly independent (different platforms)
- [x] Each task specifies exact file path
- [x] No task modifies same file as another [P] task