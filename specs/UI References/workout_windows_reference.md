# Workout Tab Windows Reference

This document provides a comprehensive reference of all windows, screens, and dialogs used in the workout tab, along with their names and functions.

## Main Screens

| Window Name | Type | Function/Purpose |
|-------------|------|------------------|
| **WorkoutPage** | Main Screen | The primary workout tab interface that displays workout history, calendar, routine templates, and provides access to start new workouts |
| **WorkoutSessionScreen** | Full Screen | Active workout session interface where users add exercises, track sets, manage workout progress, and complete workouts |
| **WorkoutDetailsScreen** | Full Screen | View detailed information about completed workouts including exercises, sets, stats, and notes |

## Dialogs and Modal Windows

| Window Name | Type | Function/Purpose |
|-------------|------|------------------|
| **ExerciseSearchDialog** | Fullscreen Dialog | Search and select exercises from a categorized library to add to active workout sessions |
| **CustomExerciseDialog** | Fullscreen Dialog (Scaffold) | Create custom exercises with name, category, and measurement selections. Includes real-time Sample Exercise Card preview |
| **WorkoutCategorySelectionDialog** | Modal Dialog | Select workout category type before starting a new workout session (Strength, Bodyweight, Cardio, HIIT, Circuit, CrossFit) |
| **_FinishWorkoutDialog** | Fullscreen Dialog | Review workout summary, edit workout name, and confirm completion before saving workout to database |
| **Workouts BottomSheet** | Bottom Sheet | Display list of workouts for a specific date selected from the calendar |
| **Cancel Workout Dialog** | Alert Dialog | Confirm cancellation of active workout session with warning about data loss |
| **Fix Workout Durations Dialog** | Alert Dialog | Debug dialog to fix workouts with unrealistic durations (debug mode only) |
| **Clear All Workout Data Dialog** | Alert Dialog | Debug dialog to permanently delete all workout data (debug mode only) |

## Interactive Components

| Window Name | Type | Function/Purpose |
|-------------|------|------------------|
| **WorkoutHistoryCalendar** | Widget | Calendar interface to view and select dates with workout history |
| **WorkoutHistoryPanel** | Widget | List view of recent workouts with quick access to details |
| **RoutineTemplatePanel** | Widget | Display available workout routine templates for quick workout initiation |
| **StartWorkoutButton** | Widget | Primary button to initiate new workout sessions |

## Custom Exercise Creation Components

| Window Name | Type | Function/Purpose |
|-------------|------|------------------|
| **ExerciseCategorySelector** | Widget Component | Card-wrapped grid selector for choosing exercise category (Strength, Cardio, Bodyweight, etc.) |
| **MeasurementSelector** | Widget Component | Card-wrapped measurement type selector (Duration, Reps, Weight, Distance, Calories, Rounds). Shows dynamic Sample Exercise Card preview |
| **MuscleGroupSelector** | Widget Component | Multi-select widget for choosing primary and secondary muscle groups |
| **EquipmentSelector** | Widget Component | Multi-select widget for choosing required equipment |
| **InstructionsEditor** | Widget Component | Multi-line text editor for exercise instructions |
| **ExerciseTypeSelector** | Widget Component | Selector for exercise type (Strength, Cardio, HIIT, Bodyweight) |

## Exercise Display Components

| Window Name | Type | Function/Purpose |
|-------------|------|------------------|
| **_ExerciseCard** | Widget Component | Card display for individual exercises in active workout session, showing exercise name, category, equipment, and all associated sets |
| **_ExerciseCard** (in WorkoutDetailsScreen) | Widget Component | Card display for exercises in completed workout details, showing exercise name, completion status, and all performed sets |

## Specialized Set Input Windows

| Window Name | Type | Function/Purpose |
|-------------|------|------------------|
| **_SetRow** | Widget Component | Input interface for strength exercises (reps + weight tracking) |
| **BodyweightSetRow** | Widget Component | Input interface for bodyweight exercises (reps only tracking) |
| **_CardioSetRow** | Widget Component | Input interface for cardio exercises with timer, duration, and calories tracking |
| **IntervalSetRow** | Widget Component | Input interface for HIIT exercises with rounds, work duration, and rest duration tracking |

## Navigation Flow

1. **WorkoutPage** (Main Entry)
   - → **WorkoutSessionScreen** (via Start Workout or Routine selection)
   - → **WorkoutDetailsScreen** (via workout history items)
   - → **ExerciseSearchDialog** (via Add Exercise in session)
   - → **WorkoutCategorySelectionDialog** (via category selection)
   - → **Workouts BottomSheet** (via calendar date selection)

2. **WorkoutSessionScreen** (Active Workout)
   - → **ExerciseSearchDialog** (Add Exercise)
   - → **_FinishWorkoutDialog** (Complete Workout)
   - → **Cancel Workout Dialog** (Cancel Workout)

3. **ExerciseSearchDialog** (Exercise Selection)
   - → **CustomExerciseDialog** (Create New Exercise - fullscreen)
   - ← Returns exercise to **WorkoutSessionScreen**

4. **CustomExerciseDialog** (Create Custom Exercise)
   - Contains: **ExerciseCategorySelector**, **MeasurementSelector** (with Sample Exercise Card preview)
   - ← Returns new exercise to **ExerciseSearchDialog**

5. **WorkoutDetailsScreen** (View Past Workout)
   - ← Returns to **WorkoutPage**

## Debug-Only Windows

| Window Name | Type | Function/Purpose |
|-------------|------|------------------|
| **Fix Workout Durations Dialog** | Alert Dialog | Fix workouts with durations over 6 hours (debug mode only) |
| **Clear All Workout Data Dialog** | Alert Dialog | Permanently delete all workout data (debug mode only) |

## Usage Context

- **Main Navigation**: Users primarily interact with `WorkoutPage` as the entry point
- **Active Workouts**: `WorkoutSessionScreen` is the central hub for live workout tracking
- **Historical Data**: `WorkoutDetailsScreen` provides comprehensive views of past workouts
- **Exercise Selection**: `ExerciseSearchDialog` is the primary interface for adding exercises
- **Custom Exercise Creation**: `CustomExerciseDialog` provides full-screen interface for creating user-defined exercises with real-time preview
- **Workout Completion**: `_FinishWorkoutDialog` provides final review and confirmation

## Sample Exercise Card Preview

The **MeasurementSelector** component includes an intelligent preview system that shows exactly how the exercise will appear in workout sessions:

| Preview Type | Triggered By | Shows |
|--------------|--------------|-------|
| **Strength Set Preview** | Reps + Weight selected | Checkbox, Reps input (10), Weight input (50 kg), Subtotal (500), with column headers |
| **Bodyweight Set Preview** | Reps only selected | Checkbox, Reps input (15) in wide format |
| **Cardio Set Preview** | Duration + (Calories or Distance) | Checkbox with timer icon, Duration input (30 min), Calories (200 cal) or Distance (5 km) |
| **HIIT Interval Preview** | Rounds selected OR (Duration + Reps) | Checkbox with loop icon, Rounds (3), Work duration (30s), Rest duration (15s) |
| **Generic Preview** | Other measurement combinations | Checkbox with measurement chips |

All inputs in the preview are **disabled** (gray background) to indicate preview-only mode.

## Measurement Types

| Measurement | Icon | Use Case | Example |
|-------------|------|----------|---------|
| **Duration** | timer | Time-based exercises | 30 min run, 2 min plank |
| **Reps** | repeat | Repetition counting | 10 push-ups, 15 squats |
| **Weight** | fitness_center | Load tracking | 50 kg bench press |
| **Distance** | straighten | Distance tracking | 5 km run, 100m sprint |
| **Calories** | local_fire_department | Energy expenditure | 200 cal burned |
| **Rounds** | loop | Circuit/interval rounds | 3 rounds HIIT |
| **None** | block | No measurement tracking | Stretching, warm-up |

**Note**: "Time" was merged with "Duration" to avoid confusion. "Rounds" and "Reps" remain separate as they serve different purposes (circuit rounds vs individual repetitions).

## Window Naming Convention

- **Screens**: End with "Screen" (e.g., `WorkoutSessionScreen`)
- **Dialogs**: End with "Dialog" (e.g., `ExerciseSearchDialog`)
- **Widgets**: Descriptive names (e.g., `WorkoutHistoryPanel`)
- **Components**: Prefix with underscore for private components (e.g., `_SetRow`)

This reference should help you address each window by its proper name when discussing or modifying the workout functionality.
