# Custom Exercise UI Refinements - Research

## Overview
This document captures research findings for UI refinements to the Custom Exercise creation dialog based on user feedback.

## Research Findings

### 1. Duration vs Time Measurement

**Question**: Should Duration and Time be separate measurement types?

**Decision**: **Merge into single "Duration" option**

**Rationale**:
- Both represent time-based measurements in workout context
- Having both creates user confusion about which to select
- In fitness tracking, "duration" is the standard term (e.g., "30 min cardio")
- No practical fitness scenario requires differentiating between them
- Simplifies UI and reduces cognitive load

**Implementation**:
- Keep `duration` in MeasurementType enum
- Remove `time` from MeasurementType enum
- Update any existing exercises using `time` to use `duration` (migration if needed)

**Alternatives Considered**:
- Keep both: Rejected due to semantic overlap causing confusion
- Use only "Time": Rejected because "Duration" is more precise in fitness context

---

### 2. RenderFlex Overflow Fix

**Issue**: 8-pixel overflow on right side of "What do you want to track?" header

**Root Cause**: Row with title + selection count badge doesn't have proper flex constraints

**Decision**: Remove selection count badge entirely

**Rationale**:
- User requested simplification
- Count is visible in the chips display below
- Reduces visual clutter
- Fixes overflow issue
- Cleaner, more minimal design

**Implementation**:
- Remove conditional badge rendering in measurement_selector.dart:59-74
- Remove Row with spaceBetween alignment
- Use simple Text widget for title

---

### 3. Terminology Simplification

**Decision**: Rename "What do you want to track?" to "Measurement"

**Rationale**:
- More concise and professional
- Aligns with fitness industry terminology
- Reduces text length (helps prevent overflow)
- Clearer intent - user knows they're selecting measurements
- Consistent with other section labels (Category, Equipment, etc.)

---

### 4. Helper Text Removal

**Decision**: Remove descriptive text below Category and Measurement labels

**Rationale**:
- User feedback: "keep this simple"
- Visual design: Icons and labels are self-explanatory
- Reduces visual noise and vertical space
- Cleaner, more focused UI
- Users can infer purpose from context

**Implementation**:
- Remove lines 29-34 in exercise_category_selector.dart
- Remove lines 78-83 in measurement_selector.dart

---

### 5. Panel Design Enhancement

**Decision**: Wrap Category and Measurement selectors in Material Card panels

**Rationale**:
- Creates visual hierarchy and grouping
- More appealing and modern design
- Separates sections clearly
- Follows Material Design elevation patterns
- Improves scannability

**Implementation**:
- Wrap selector content in Card widget with:
  - Elevation: 0 (flat design)
  - Border: subtle border for definition
  - Padding: 16px for breathing room
  - BorderRadius: 12px for modern look
  - Background: slight tint to distinguish from page background

---

### 6. Sample Exercise Card

**Decision**: Rename bottom preview to "Sample Exercise Card" with dynamic updates

**Rationale**:
- Clearer naming - user knows it's a preview
- Card terminology aligns with how exercise appears in workout session
- Reinforces that this preview persists when added to workout
- Sets user expectation for consistency

**Current State**: Need to verify where this preview is rendered (likely in _buildSelectedMeasurementsDisplay or separate widget)

**Requirements**:
1. Label as "Sample Exercise Card"
2. Updates dynamically as user changes selections
3. Maintains same visual design when added to actual workout
4. Shows realistic preview of tracked measurements

---

### 7. Flutter Best Practices for These Changes

**Widget Testing**:
- Test measurement selector without time option
- Test panel rendering
- Test overflow scenarios at different screen sizes

**Performance**:
- Card elevation impacts: Use elevation 0 with border to avoid shadow rendering cost
- No additional rebuilds needed - changes are static

**Accessibility**:
- Ensure semantic labels remain clear
- Panel borders must have sufficient contrast
- Touch targets remain 48x48dp minimum

---

### 8. Rounds vs Reps Analysis

**Question**: Should Rounds and Reps be separate measurement types?

**Decision**: **Keep separate**

**Rationale**:
- **Reps (Repetitions)**: Used for counting individual exercise repetitions
  - Example: "10 push-ups", "15 squats", "8 pull-ups"
  - Applies to: Strength, Bodyweight exercises

- **Rounds (Circuit Rounds)**: Used for HIIT/circuit training to count complete cycles
  - Example: "3 rounds of (30s burpees + 15s rest)"
  - Applies to: HIIT, Circuit training, Tabata workouts
  - Often combined with work/rest duration intervals

**Use Cases**:
- **Strength Exercise**: Track Reps + Weight (e.g., "10 reps × 50 kg")
- **HIIT Exercise**: Track Rounds + Work/Rest Duration (e.g., "3 rounds × 30s work / 15s rest")
- Both can exist on same exercise if user wants mixed tracking

**Implementation in Code** (workout_session_screen.dart:118, 198):
```dart
// HIIT exercises use rounds
ExerciseSet(
  rounds: 3,
  workDuration: 30.0,
  restDuration: 15.0,
)

// Strength/Bodyweight use reps
ExerciseSet(
  reps: 10,
  weight: 50.0,
)
```

**Alternatives Considered**:
- Merge into single "Count" option: Rejected - loses semantic meaning and context
- Rename Rounds to "Sets": Confusing - "Set" already has meaning in workout tracking

---

### 9. Full-Screen Exercise Creation

**Decision**: Change from Dialog to full-screen Scaffold

**Rationale**:
- More space for form fields and selectors
- Better mobile UX (especially on smaller screens)
- Follows platform conventions for complex forms
- Allows proper keyboard management
- Easier to add more fields in future
- Better accessibility with more screen real estate

**Implementation**:
- Changed from `Dialog` widget to `Scaffold`
- Use `bottomNavigationBar` for action buttons (Cancel/Create)
- Navigate via `Navigator.push` with `fullscreenDialog: true`
- Material Design pattern for form-heavy screens

---

### 10. Sample Exercise Card Enhancement

**Decision**: Update Sample Exercise Card to match actual _ExerciseCard appearance

**Rationale**:
- WYSIWYG principle: "What You See Is What You Get"
- User can preview exactly how exercise will appear in workout
- Reduces cognitive load and uncertainty
- Improves user confidence during creation
- Sets accurate expectations

**Current _ExerciseCard Structure** (workout_session_screen.dart:831-950):
- Card with elevation: 2, rounded corners (12px)
- Exercise name in titleLarge, bold
- Category badge (blue background, rounded)
- Equipment text in gray
- Set rows with measurement-specific fields
- Delete button in top-right

**Sample Exercise Card Should Show**:
- Exercise name (from form input)
- Category badge (from selected category)
- Equipment (from selected equipment)
- Measurement indicators (from selected measurements)
- Visual styling matching _ExerciseCard exactly

---

## Summary of Changes

| Component | Change | Impact |
|-----------|--------|--------|
| MeasurementType enum | Remove `time`, keep `duration` | Simplifies choice, prevents confusion |
| Measurement section title | "What do you want to track?" → "Measurement" | Fixes overflow, cleaner |
| Measurement count badge | Remove completely | Fixes overflow, reduces clutter |
| Helper text | Remove from Category and Measurement | Cleaner UI, less noise |
| Category selector | Wrap in Card panel | Better visual hierarchy |
| Measurement selector | Wrap in Card panel | Better visual hierarchy |
| Bottom preview | Label as "Sample Exercise Card" | Clearer purpose and persistence |

---

## Migration Considerations

**Database Impact**:
- If any exercises use `time` measurement, need to migrate to `duration`
- Check existing custom exercises in database
- Low risk: Feature appears to be new/in development

**Backward Compatibility**:
- Check if any code references MeasurementType.time
- Update any exercise type mappings that use time

---

**Research Completed**: 2025-10-19
**Next Phase**: Implementation (Phase 1 - Design & Contracts)
