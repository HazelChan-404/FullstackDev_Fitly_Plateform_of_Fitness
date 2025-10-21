# Quick Start: Testing Workout Metrics Display

## Overview
Guide for testing the workout history metrics display feature on the Main tab.

---

## Prerequisites
- Flutter development environment set up
- Workout tracker app running (iOS or Android) in **DEBUG MODE**
- Test user with workout history data (or use debug data injection)
- StatisticsService and database properly initialized

## Quick Setup: Inject Test Data (DEBUG MODE ONLY)

**Fastest way to test metrics without manual workout creation:**

1. Launch app in debug mode: `flutter run`
2. Navigate to **Workout tab**
3. Look for orange **DEBUG MODE** panel at top
4. Tap **"Inject 20 Workouts"** button
5. Confirm the action
6. Wait ~3 seconds for data generation
7. Navigate to **Main tab**
8. Scroll to **Workout Metrics Card** to see populated metrics

**What gets generated:**
- 20 workout sessions distributed over last 30 days
- 5 consecutive workouts (for streak testing)
- Mix of Strength (50%), Cardio (30%), and Mixed (20%) workouts
- Realistic weights (20-100kg), reps (8-15), sets (3-5)
- Cardio data: duration (10-45 min), distance (2-10 km), calories
- Personal records at various timestamps

**To reset:** Tap **"Clear All Data"** button in debug panel

---

## Testing Steps

### 1. Launch the App
```bash
cd /Users/yuan/Documents/fitness_app/workout_tracker
flutter run
```

### 2. Navigate to Main Tab

**Path**: App Launch → Main Tab (default landing page)

**Expected Initial State**:
- Main page loads
- Existing sections visible: Welcome Card, Quick Stats, Recent Activity
- **NEW**: Workout Metrics Card visible below Recent Activity

---

## Phase 1: Data Layer Testing

### Test 1: WorkoutMetricsProvider Loads Data

**Steps**:
1. Open Main page
2. Scroll to Workout Metrics Card section
3. Observe loading state

**Expected Results**:
- ✅ CircularProgressIndicator visible initially
- ✅ Loading completes within 100ms (with warm cache)
- ✅ No errors in console

**Validation**:
```dart
// In test environment
final container = ProviderContainer();
final metrics = await container.read(workoutMetricsProvider.future);

expect(metrics.totalWorkouts, greaterThanOrEqualTo(0));
expect(metrics.totalVolume, greaterThanOrEqualTo(0.0));
expect(metrics.currentStreak, lessThanOrEqualTo(metrics.longestStreak));
```

### Test 2: Time Range Selection Changes Data

**Steps**:
1. Note metrics displayed for "This Week" (default)
2. Tap "Month" button in time range selector
3. Observe metrics update

**Expected Results**:
- ✅ Provider rebuilds automatically
- ✅ Metrics change to reflect monthly data
- ✅ Loading state shown during rebuild
- ✅ New metrics displayed within 200ms

**Validation**:
- Week total workouts: X
- Month total workouts: Y (where Y >= X, since month includes week)

### Test 3: Mixed Workout Aggregation

**Setup**: Create a workout with mixed exercises
1. Start new workout session
2. Add strength exercise: "Bench Press" (3 sets × 10 reps × 50 kg)
3. Add cardio exercise: "Running" (20 min, 3 km, 200 kcal)
4. Complete workout

**Steps**:
1. Return to Main tab
2. Scroll to Workout Metrics Card
3. Verify metrics

**Expected Results**:
- ✅ Total Workouts: +1
- ✅ Total Volume: +1500 kg (only strength: 3×10×50)
- ✅ Active Time: +20 min (includes both strength and cardio)
- ✅ Calories: +200 kcal (tracked from cardio) + estimated from strength
- ✅ Streak: Increments if workout is on new day

**Validation**:
```dart
// Volume should NOT include cardio distance
expect(metrics.totalVolume, equals(strengthVolume));

// Duration should include ALL exercises
expect(metrics.totalDuration.inMinutes, equals(strengthTime + cardioTime));

// Calories should include tracked + estimated
expect(metrics.caloriesBurned, greaterThanOrEqualTo(trackedCalories));
```

---

## Phase 2: UI Layer Testing

### Test 4: WorkoutMetricTile Renders Correctly

**Steps**:
1. Locate "Workouts" tile (top-left)
2. Inspect visual elements

**Expected Results**:
- ✅ Icon: 🏋️ (fitness_center), Blue color
- ✅ Value: Large, bold number (e.g., "12")
- ✅ Label: "Workouts", small gray text
- ✅ Card has subtle border, rounded corners (8px)
- ✅ No overflow errors

**Visual Validation**:
```
┌─────────────────┐
│ 🏋️  12          │  ← Icon + Value
│ Workouts        │  ← Label
└─────────────────┘
```

### Test 5: WorkoutMetricsGrid Layout

**Steps**:
1. View all 6 metric tiles
2. Check grid layout

**Expected Results**:
- ✅ 2 columns × 3 rows grid
- ✅ Equal spacing between tiles (12dp)
- ✅ Tiles expand to fill available width
- ✅ Aspect ratio maintains readability

**Tile Order**:
```
Row 1: Workouts (blue) | Total Volume (purple)
Row 2: Active Time (orange) | Calories (red)
Row 3: Current Streak (green) | Personal Records (yellow)
```

### Test 6: WorkoutMetricsCard States

#### 6a. Loading State
**Steps**:
1. Clear app cache
2. Restart app
3. Immediately navigate to Main tab

**Expected Results**:
- ✅ "Workout History" header visible
- ✅ Time range selector visible (Week/Month buttons)
- ✅ CircularProgressIndicator in center
- ✅ Height: ~300dp (consistent with empty state)

#### 6b. Data State
**Steps**:
1. Wait for data to load
2. Verify grid appears

**Expected Results**:
- ✅ WorkoutMetricsGrid visible
- ✅ All 6 tiles populated with data
- ✅ Values formatted correctly (see Test 7)

#### 6c. Empty State
**Steps**:
1. Create new test user with no workout history
2. Login and navigate to Main tab

**Expected Results**:
- ✅ Icon: 🏋️ (fitness_center), large, gray
- ✅ Title: "No workouts this week"
- ✅ Message: "Start your first workout to see your metrics"
- ✅ Button: "Start Workout" (elevated button)
- ✅ Tapping button navigates to workout start

#### 6d. Error State
**Steps**:
1. Simulate database error (disconnect database or force exception)
2. Observe error state

**Expected Results**:
- ✅ Icon: ⚠️ (error_outline), red
- ✅ Message: "Unable to load metrics"
- ✅ Button: "Retry" (text button)
- ✅ Tapping retry calls provider refresh

---

## Phase 3: Data Formatting Testing

### Test 7: Value Formatting

#### 7a. Total Workouts
- **Input**: 12
- **Expected**: "12"

#### 7b. Total Volume
- **Input**: 450.0 kg
- **Expected**: "450"

- **Input**: 1500.0 kg
- **Expected**: "1.5k"

- **Input**: 0.0 kg
- **Expected**: "0"

#### 7c. Active Time
- **Input**: Duration(hours: 5, minutes: 30)
- **Expected**: "5h 30m"

- **Input**: Duration(minutes: 45)
- **Expected**: "45m"

- **Input**: Duration.zero
- **Expected**: "0m"

#### 7d. Calories Burned
- **Input**: 1850 kcal
- **Expected**: "1,850" or "1.9k"

- **Input**: 450 kcal
- **Expected**: "450"

#### 7e. Current Streak
- **Input**: 7 days
- **Expected**: "7"

- **Input**: 0 days
- **Expected**: "0"

#### 7f. Personal Records
- **Input**: 5 PRs
- **Expected**: "5"

- **Input**: 0 PRs
- **Expected**: "0"

---

## Phase 4: Integration Testing

### Test 8: Main Page Integration

**Steps**:
1. Navigate to Main tab
2. Scroll through entire page
3. Verify section order

**Expected Results**:
- ✅ Welcome Card at top
- ✅ Quick Stats (2×2 grid)
- ✅ Recent Activity (3 items)
- ✅ **Workout Metrics Card (NEW)**
- ✅ Bottom spacing for FAB
- ✅ No layout overflow
- ✅ Smooth scrolling (60 fps)

### Test 9: Time Range Persistence

**Steps**:
1. Select "Month" in time range selector
2. Navigate away from Main tab (e.g., to Workout tab)
3. Navigate back to Main tab

**Expected Results**:
- ✅ Time range still set to "Month" (persisted)
- ✅ Metrics still show monthly data
- ✅ No unnecessary reload

**Note**: If persistence is not implemented, this is acceptable (resets to default "Week")

### Test 10: Refresh on New Workout

**Steps**:
1. Note current metrics (e.g., 12 workouts, 450 kg volume)
2. Start and complete a new workout:
   - Add "Squat" exercise
   - Perform 3 sets × 10 reps × 60 kg
   - Total volume: 1800 kg
3. Return to Main tab

**Expected Results**:
- ✅ Workouts: 13 (was 12)
- ✅ Total Volume: 2,250 kg (was 450, +1800)
- ✅ Metrics update automatically (or after manual refresh)

**Manual Refresh**:
- If auto-refresh not implemented, pull-to-refresh or reopen app

---

## Phase 5: Performance Testing

### Test 11: Load Time

**Steps**:
1. Clear app cache
2. Restart app
3. Time from app launch to metrics displayed

**Expected Results**:
- ✅ Metrics visible within 100ms (warm cache)
- ✅ Metrics visible within 200ms (cold cache)
- ✅ No frame drops during load

**Tools**:
- Flutter DevTools → Performance tab
- Look for build times <16ms

### Test 12: Scroll Performance

**Steps**:
1. Scroll Main page up and down rapidly
2. Observe frame rate

**Expected Results**:
- ✅ Consistent 60 fps
- ✅ No jank or stuttering
- ✅ Metrics card renders smoothly

**Tools**:
- Flutter DevTools → Performance → Check for red frames

### Test 13: Memory Usage

**Steps**:
1. Open Main page
2. Monitor memory in DevTools
3. Switch time ranges multiple times
4. Check for memory leaks

**Expected Results**:
- ✅ Memory increase <1MB when metrics load
- ✅ No memory leaks on time range change
- ✅ Memory stable after 5 time range switches

---

## Phase 6: Edge Case Testing

### Test 14: No Data Scenarios

#### 14a. New User
- **Setup**: Create account, no workouts
- **Expected**: Empty state shown

#### 14b. No Workouts This Week (but has history)
- **Setup**: User with only old workouts (>1 week ago)
- **Expected**: Empty state for "This Week", data for "This Month"

#### 14c. Only Cardio Workouts
- **Setup**: User with only cardio exercises
- **Expected**: Total Volume = 0, Duration and Calories populated

#### 14d. Only Strength Workouts
- **Setup**: User with only strength exercises
- **Expected**: Total Volume populated, Calories estimated

### Test 15: Extreme Values

#### 15a. Large Numbers
- **Setup**: User with 1000+ workouts
- **Expected**: Values format correctly (e.g., "1.0k workouts")

#### 15b. Very Long Streak
- **Setup**: User with 100+ day streak
- **Expected**: "100" displays without overflow

#### 15c. High Volume
- **Setup**: User with 100,000+ kg total volume
- **Expected**: "100k" displays correctly

---

## Manual Testing Scenarios

### Scenario 1: Week vs Month Comparison

1. Select "This Week"
   - Note: 5 workouts, 1,200 kg, 3h 30m
2. Select "This Month"
   - Note: 20 workouts, 4,800 kg, 12h 15m
3. Verify monthly values >= weekly values

### Scenario 2: Streak Validation

1. Check current streak: 7 days
2. Complete workout today
3. Check streak: Still 7 (or 8 if new day)
4. Skip 2 days
5. Complete workout
6. Check streak: Reset to 1

### Scenario 3: Personal Records

1. Note PR count: 5
2. Break a PR (e.g., lift heavier weight than before)
3. Complete workout
4. Check PR count: 6 (if PR was in current time range)

---

## Validation Checklist

**Data Layer**:
- [ ] Provider loads data within 100ms
- [ ] Time range changes trigger rebuild
- [ ] Mixed workouts aggregate correctly (volume = strength only)
- [ ] Cache invalidates on new workout

**UI Layer**:
- [ ] All 6 metric tiles render correctly
- [ ] Grid layout is 2×3 with proper spacing
- [ ] Loading state shows CircularProgressIndicator
- [ ] Empty state shows motivational message
- [ ] Error state shows retry button

**Formatting**:
- [ ] Workouts: plain number
- [ ] Volume: "1.5k" for >=1000
- [ ] Duration: "5h 30m" or "45m"
- [ ] Calories: formatted with commas or "k"
- [ ] Streak: plain number
- [ ] PRs: plain number

**Integration**:
- [ ] Metrics card appears below Recent Activity
- [ ] No layout overflow on Main page
- [ ] Smooth scrolling (60 fps)
- [ ] Time range selector updates metrics

**Performance**:
- [ ] Load time <100ms (warm cache)
- [ ] Scroll performance 60 fps
- [ ] Memory usage <1MB increase

**Edge Cases**:
- [ ] Empty state for new users
- [ ] Cardio-only workouts (volume = 0)
- [ ] Strength-only workouts (calories estimated)
- [ ] Large numbers format correctly

---

## Troubleshooting

### Issue: Metrics not loading
**Solutions**:
1. Check StatisticsService is properly initialized
2. Verify database has workout data
3. Check console for provider errors
4. Confirm user is authenticated

### Issue: Wrong values displayed
**Solutions**:
1. Verify time range is correct (Week vs Month)
2. Check database queries return correct data
3. Validate aggregation logic (volume = strength only)
4. Clear app cache and reload

### Issue: Layout overflow
**Solutions**:
1. Check grid childAspectRatio (should be 1.5)
2. Verify padding values (12dp spacing)
3. Test on different screen sizes
4. Check for long value strings (should truncate)

### Issue: Performance lag
**Solutions**:
1. Enable performance overlay (flutter run --profile)
2. Check for excessive rebuilds (use `const` where possible)
3. Verify cache is being used (StatisticsService)
4. Profile with DevTools

---

## Success Criteria

All checklist items above are verified ✅

---

## Next Steps

After verification:
1. Test on both iOS and Android
2. Test on different screen sizes (small, medium, large)
3. Run widget tests: `flutter test test/widget/workout_metrics_card_test.dart`
4. Run integration tests: `flutter test test/integration/main_page_metrics_test.dart`
5. Update UI screenshots in documentation if needed

---

**Document Version**: 1.0
**Last Updated**: 2025-10-20
**Tested By**: [Your Name]
**Test Date**: [Date]
**Test Result**: PASS / FAIL
**Notes**: [Any observations or issues]
