# Visual Exercise Test Instructions

## Overview
The Visual Exercise Test screen allows you to **see** all 75 exercises being added to a workout in real-time, with actual UI rendering to verify there are no overflow errors.

## How to Access

### Option 1: Add Temporary Button to Main Screen

Add this to your main screen (e.g., home screen or settings):

```dart
// Add this import
import 'package:workout_tracker/screens/exercise_visual_test_screen.dart';

// Add this button somewhere in your UI
FilledButton.icon(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ExerciseVisualTestScreen(),
      ),
    );
  },
  icon: const Icon(Icons.science),
  label: const Text('Visual Test'),
)
```

### Option 2: Add to Router (Recommended)

Add to `lib/app/router/app_router.dart`:

```dart
// Add this import
import 'package:workout_tracker/screens/exercise_visual_test_screen.dart';

// Add this route
GoRoute(
  path: '/visual-test',
  builder: (context, state) => const ExerciseVisualTestScreen(),
),
```

Then navigate using:
```dart
context.push('/visual-test');
```

### Option 3: Quick Test via Main

Temporarily modify `lib/main.dart`:

```dart
// Replace your home screen temporarily
home: const ExerciseVisualTestScreen(),
```

Then run:
```bash
flutter run
```

## Features

### 1. **Add Next Button**
- Adds exercises one by one
- Shows animation as each exercise is added
- Lets you inspect each exercise type individually

### 2. **Auto Add All Button**
- Automatically adds all filtered exercises
- Shows progress indicator
- Adds one exercise every 200ms (smooth animation)
- You can visually see if any overflow occurs

### 3. **Filter by Type**
- Tap the filter icon (top right)
- Test specific exercise types:
  - Strength Only
  - Bodyweight Only
  - Cardio Only
  - HIIT Only
  - All Types

### 4. **Clear All**
- Reset and start over
- Tap the clear icon (top right)

### 5. **Live Stats**
- **Available**: Number of exercises matching current filter
- **Added**: How many exercises currently in workout
- **Filter**: Current filter applied

## What to Look For

### ✅ Good Signs:
- All exercises render without error messages
- No "RenderFlex overflowed by X pixels" errors
- Smooth scrolling
- All text fields are editable
- Number keyboard appears when tapping input fields

### ❌ Warning Signs:
- Yellow/black striped overflow indicators
- Console errors about RenderFlex
- Widgets cut off or clipped
- Can't tap input fields
- Layout looks broken

## Example Workflow

1. **Test All Exercises**:
   ```
   - Open Visual Test screen
   - Filter: All Types
   - Tap "Auto Add All"
   - Watch all 75 exercises get added
   - Scroll through and verify layouts
   ```

2. **Test HIIT Exercises** (most complex):
   ```
   - Filter: HIIT Only
   - Tap "Auto Add All"
   - Verify: Rounds, Work, Rest fields all visible
   - Try typing in fields to test keyboard input
   ```

3. **Test Bodyweight Exercises**:
   ```
   - Filter: Bodyweight Only
   - Tap "Auto Add All"
   - Verify: Reps field shows correctly
   - Test keyboard input
   ```

4. **Test on Different Screen Sizes**:
   ```
   - Run on iPhone SE (small: 375px)
   - Run on iPhone 16 Pro Max (large: 430px)
   - Verify no overflow on either
   ```

## Comparison: Automated Test vs Visual Test

| Feature | Automated Test | Visual Test |
|---------|---------------|-------------|
| **See UI** | ❌ No | ✅ Yes |
| **Speed** | ⚡ Fast (3 sec) | 🐢 Slow (15-30 sec) |
| **Interaction** | ❌ No | ✅ Yes - can tap/type |
| **CI/CD** | ✅ Yes | ❌ No |
| **Debugging** | Limited | ✅ Excellent |
| **Coverage** | All 75 exercises | All 75 exercises |

**Use both**: Automated tests for CI/CD, Visual tests for debugging and verification during development.

## Screenshots Expected

### Empty State
```
┌─────────────────────────┐
│  Visual Test   🔍 🗑️  │
├─────────────────────────┤
│ Available  Added Filter │
│    75        0    All   │
├─────────────────────────┤
│                         │
│       🏋️                 │
│                         │
│  No exercises added yet │
│                         │
│ Tap "Add Next" or       │
│ "Auto Add All" below    │
│                         │
├─────────────────────────┤
│ [Add Next] [Auto Add All]│
└─────────────────────────┘
```

### After Adding Exercises
```
┌─────────────────────────┐
│  Visual Test   🔍 🗑️  │
├─────────────────────────┤
│ Available  Added Filter │
│    75       10    All   │
├─────────────────────────┤
│ #1 Push-ups             │
│    Bodyweight           │
│    [10 reps input]  [X] │
├─────────────────────────┤
│ #2 Burpees              │
│    HIIT                 │
│    [Timer controls]     │
│    [3 rnds][30s][15s][X]│
├─────────────────────────┤
│         ...             │
├─────────────────────────┤
│ [Add Next] [Auto Add All]│
└─────────────────────────┘
```

## Tips

1. **Start Small**: Try "Add Next" button first to see exercises one at a time
2. **Test Filters**: Test each exercise type separately to isolate issues
3. **Check Console**: Watch for any error messages in the console
4. **Interact**: Try tapping text fields to ensure keyboard input works
5. **Different Devices**: Test on both small and large simulators

## Troubleshooting

### Visual Test Screen Doesn't Appear
- Check that the file is at: `lib/screens/exercise_visual_test_screen.dart`
- Verify you added the navigation code correctly
- Try hot restart instead of hot reload: `r` in terminal

### No Exercises Show Up
- Check database is initialized
- Look for errors in console
- Verify `_loadExercises()` is being called

### Overflow Errors Still Appear
- Note which exercise causes the error
- Check the exercise type
- Look at the specific set row widget for that type
- Report the issue with exercise name and type

## Clean Up After Testing

When done testing, remember to:

1. Remove the temporary navigation button
2. Remove the route from router (if added)
3. Restore original main.dart (if modified)

The test screen file can stay in the project - it won't affect production builds.

## Running Automated Tests Afterward

After visual verification, run automated tests:

```bash
flutter test test/ui/exercise_layout_test.dart
```

This ensures both visual and automated verification pass! ✅
