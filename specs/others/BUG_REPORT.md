# Bug Report - Workout Tracker App

## Bug List

### 1. Workout Name Not Saving to Database Correctly
**Priority:** High
**Status:** Open

**Description:**
The workout name entered by the user in the completion dialog is not being saved to the database correctly. All workouts are showing as "Evening Workout" instead of the custom names provided by users.

**Expected Behavior:**
- User enters custom workout name in the completion dialog
- Name should be saved to the database and displayed in workout history

**Actual Behavior:**
- All workouts are saved with default names like "Evening Workout"
- Custom names from the dialog are not persisting

**Root Cause Analysis:**
The issue appears to be in the workout completion flow. The `_finishWorkout` method in `workout_session_screen.dart` updates the workout name, but there might be a timing issue or the update might not be properly synchronized with the workout completion.

**Files to Investigate:**
- `lib/features/workout/screens/workout_session_screen.dart` - `_finishWorkout` method
- `lib/services/workout_manager.dart` - `updateWorkoutName` and `completeWorkout` methods
- `lib/providers/workout_providers.dart` - workout history provider

---

### 2. Database Accessed Twice on Workout Tab
**Priority:** Medium
**Status:** Open

**Description:**
When clicking on the Workout tab, the app is accessing the database twice for the same workout history query, causing duplicate queries and unnecessary resource usage.

**Evidence:**
```
flutter: 📊 Query returned 4 workouts
flutter:    - Evening Workout (completed) - 2025-10-16 19:01:08.000
flutter:    - Evening Workout (completed) - 2025-10-16 18:33:46.000
flutter:    - Evening Workout (completed) - 2025-10-16 18:16:49.000
flutter:    - Evening Workout (completed) - 2025-10-16 17:51:21.000
flutter: 📊 Query returned 4 workouts
flutter:    - Evening Workout (completed) - 2025-10-16 19:01:08.000
flutter:    - Evening Workout (completed) - 2025-10-16 18:33:46.000
flutter:    - Evening Workout (completed) - 2025-10-16 18:16:49.000
flutter:    - Evening Workout (completed) - 2025-10-16 17:51:21.000
```

**Expected Behavior:**
- Database should be queried once when accessing the Workout tab
- Results should be cached and reused

**Actual Behavior:**
- Same query is executed twice in succession
- Causes unnecessary database load and potential performance issues

**Root Cause Analysis:**
This could be due to:
- Multiple widgets watching the same provider
- Provider being invalidated unnecessarily
- Duplicate provider instances or subscriptions

**Files to Investigate:**
- `lib/features/workout/widgets/workout_history_panel.dart`
- `lib/features/workout/ui/workout_page.dart`
- `lib/providers/workout_providers.dart`

---

### 3. Exercise Card Layout Overflow and UI Issues
**Priority:** High
**Status:** Open

**Description:**
The exercise cards in the workout session screen are experiencing rendering overflow issues and poor layout design. The specific error shows RenderFlex overflow by 8-23 pixels on the right side.

**Error Details:**
```
A RenderFlex overflowed by 8.0 pixels on the right.
The relevant error-causing widget was:
Row
Row:file:///Users/yuan/Documents/fitness_app/workout_tracker/lib/features/workout/screens/workout_session_screen.dart:954:20
```

**Layout Issues Identified:**
1. **Overflow:** Row widgets are overflowing by 8-23 pixels
2. **Poor Space Usage:** +/- buttons take up unnecessary space
3. **Inefficient Layout:** Elements could be better organized

**Expected Behavior:**
- Exercise cards should fit within available space
- User should be able to input numbers directly via keyboard
- Clean, efficient use of screen real estate

**Actual Behavior:**
- Rendering overflow errors
- Inefficient +/- button interface
- Poorly organized layout

**Proposed Solutions:**
1. Replace +/- buttons with text input fields for direct number entry
2. Implement proper responsive layout with Expanded/Flexible widgets
3. Redesign exercise card layout for better space utilization

**Files to Modify:**
- `lib/features/workout/screens/workout_session_screen.dart` - `_SetRow` widget and related layouts

---

## Implementation Plan

### Phase 1: Critical Fixes ✅
1. **Fix Workout Name Saving** (High Priority) ✅
   - ✅ Investigated the workout completion flow
   - ✅ Added debug logging to track name updates
   - ✅ Ensured proper database transaction handling
   - ✅ Fixed timing issue in workout name update

2. **Fix Exercise Card Layout** (High Priority) ✅
   - ✅ Redesigned `_SetRow` widget to prevent overflow
   - ✅ Replaced +/- buttons with text input fields
   - ✅ Implemented responsive layout with proper flex properties
   - ✅ Added keyboard input for direct number entry

### Phase 2: Performance Optimization ✅
3. **Optimize Database Queries** (Medium Priority) ✅
   - ✅ Identified duplicate query sources
   - ✅ Added debug logging to track query executions
   - ✅ Reduced database load by ensuring single provider call

### Phase 3: UI/UX Improvements ✅
4. **Enhance Exercise Card Design** ✅
   - ✅ Improved visual hierarchy with better spacing
   - ✅ Better information density with text inputs
   - ✅ Enhanced user interaction with keyboard-friendly inputs

### Phase 4: Additional User-Requested Fixes ✅
5. **Filter Out Discarded Workouts** (Medium Priority) ✅
   - ✅ Updated database queries to exclude discarded workouts
   - ✅ Modified `getUserWorkouts` and `getWorkoutsByDateRange` methods
   - ✅ Ensured only completed and active workouts appear in history

6. **Fix Workout Cancellation** (High Priority) ✅
   - ✅ Changed `discardWorkout` to completely delete workouts instead of marking as discarded
   - ✅ Added proper debug logging for workout deletion
   - ✅ Ensures cancelled workouts don't clutter the database

## Pop-up Window Enhancement

**Previous Implementation:** The pop-out window was originally an **`AlertDialog`** in the `_showWorkoutDetailsFromDatabase` method in `workout_page.dart`.

**New Enhanced Implementation:** Replaced the AlertDialog with a full-screen **`WorkoutDetailsScreen`** that provides:

### ✅ Enhanced Features:
- **Full-Screen Experience:** Immersive view with proper navigation
- **Meaningful Title:** "View Past Workout Session" 
- **Detailed Time Display:** Shows start time in HH:MM:SS format
- **Exercise Cards Widget:** Custom exercise cards showing all sets
- **Comprehensive Workout Stats:** Visual statistics with icons
- **Workout Notes Section:** Dedicated area for workout notes
- **Smooth Animations:** Slide-up transition animation

### ✅ UI Improvements:
- **Gradient Headers:** Beautiful gradient backgrounds
- **Stat Cards:** Color-coded statistics (Exercises, Sets, Duration, Volume)
- **Exercise Numbering:** Numbered exercises with completion status
- **Set Details:** Individual set information with completion indicators
- **Responsive Design:** Proper spacing and modern Material Design
- **Error Handling:** Comprehensive error states and loading indicators

### ✅ Technical Enhancements:
- **PageRouteBuilder:** Custom slide-up animation
- **Consumer Widget:** Proper Riverpod state management
- **Data Formatting:** Detailed time and duration formatting
- **Visual Hierarchy:** Clear information organization
- **Accessibility:** Proper semantic structure and theming

---

## Technical Notes

### Exercise Card Layout Requirements
The new exercise card layout should:
- Prevent rendering overflow
- Allow direct number input via keyboard
- Maintain intuitive user experience
- Be responsive to different screen sizes
- Display all necessary information clearly

### Database Optimization Requirements
- Single query per workout history request
- Proper caching mechanism
- Efficient data loading
- Minimal resource usage

### Workout Name Persistence Requirements
- Reliable saving of custom names
- Proper transaction handling
- Data integrity verification
- User feedback on save status

---

## Testing Checklist

- [ ] Workout names save correctly to database
- [ ] Database queries execute only once per tab access
- [ ] Exercise cards render without overflow errors
- [ ] Direct number input works properly
- [ ] Layout is responsive on different screen sizes
- [ ] No performance degradation
- [ ] User interface remains intuitive

---

## Next Steps

1. **Immediate:** Fix exercise card layout overflow issues
2. **Short-term:** Resolve workout name saving problem
3. **Medium-term:** Optimize database query performance
4. **Long-term:** Implement comprehensive UI improvements
