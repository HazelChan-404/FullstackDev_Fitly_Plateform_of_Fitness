# Workout Metric Widgets Contract

## Overview
Widget contracts for displaying workout metrics in a responsive grid layout.

---

## 1. WorkoutMetricTile Widget

### Purpose
Display a single metric with icon, value, and label in a compact tile format.

### Widget Signature
```dart
class WorkoutMetricTile extends StatelessWidget {
  const WorkoutMetricTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    this.unit,
    this.isLoading = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final String? unit;
  final bool isLoading;

  @override
  Widget build(BuildContext context);
}
```

### Layout Contract

```
┌─────────────────────────┐
│ 🏋️  12                  │  ← Icon + Value (Row, fontSize: 24, bold)
│ Workouts                │  ← Label (fontSize: 12, gray)
└─────────────────────────┘
```

**Structure**:
```dart
Card(
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8),
    side: BorderSide(color: Colors.grey.shade300, width: 1),
  ),
  child: Padding(
    padding: EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Row: Icon + Value
        Row(
          children: [
            Icon(icon, color: color, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        SizedBox(height: 4),
        // Label
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    ),
  ),
)
```

### Behavior

**Normal State**:
- Display icon, value, label
- Icon color matches metric category
- Value is bold and prominent
- Label is subtle and small

**Loading State** (`isLoading: true`):
- Show shimmer effect on value text
- Icon and label remain visible but grayed out

**Responsive**:
- Minimum width: 150dp
- Expands to fill grid cell
- Text truncates with ellipsis if too long

### Preconditions
- `icon` must be a valid Material icon
- `value` must be a formatted string (not null)
- `label` must not be empty
- `color` must be a valid Color

### Postconditions
- Widget renders without overflow
- Touch target is at least 48×48dp
- Text is readable (sufficient contrast)

### Example Usage
```dart
WorkoutMetricTile(
  icon: Icons.fitness_center,
  value: '12',
  label: 'Workouts',
  color: Colors.blue,
)

WorkoutMetricTile(
  icon: Icons.flash_on,
  value: '450 kg',
  label: 'Total Volume',
  color: Colors.purple,
  unit: 'kg',
)

WorkoutMetricTile(
  icon: Icons.timer,
  value: '5h 30m',
  label: 'Active Time',
  color: Colors.orange,
  isLoading: true, // Shows shimmer
)
```

---

## 2. WorkoutMetricsGrid Widget

### Purpose
Layout metric tiles in a 2-column grid (responsive).

### Widget Signature
```dart
class WorkoutMetricsGrid extends StatelessWidget {
  const WorkoutMetricsGrid({
    super.key,
    required this.metrics,
  });

  final WorkoutMetricsData metrics;

  @override
  Widget build(BuildContext context);
}
```

### Layout Contract

**Grid Structure**: 2 columns × 3 rows (6 tiles)

```
┌─────────────────┬─────────────────┐
│ Workouts        │ Total Volume    │
├─────────────────┼─────────────────┤
│ Active Time     │ Calories Burned │
├─────────────────┼─────────────────┤
│ Current Streak  │ Personal Records│
└─────────────────┴─────────────────┘
```

**Implementation**:
```dart
GridView.count(
  crossAxisCount: 2,
  shrinkWrap: true,
  physics: NeverScrollableScrollPhysics(),
  crossAxisSpacing: 12,
  mainAxisSpacing: 12,
  childAspectRatio: 1.5, // Width:Height ratio
  children: [
    WorkoutMetricTile(
      icon: Icons.fitness_center,
      value: metrics.totalWorkouts.toString(),
      label: 'Workouts',
      color: Color(0xFF2196F3),
    ),
    WorkoutMetricTile(
      icon: Icons.flash_on,
      value: _formatVolume(metrics.totalVolume),
      label: 'Total Volume',
      color: Color(0xFF9C27B0),
    ),
    WorkoutMetricTile(
      icon: Icons.timer,
      value: _formatDuration(metrics.totalDuration),
      label: 'Active Time',
      color: Color(0xFFFF9800),
    ),
    WorkoutMetricTile(
      icon: Icons.local_fire_department,
      value: _formatCalories(metrics.caloriesBurned),
      label: 'Calories Burned',
      color: Color(0xFFF44336),
    ),
    WorkoutMetricTile(
      icon: Icons.trending_up,
      value: metrics.currentStreak.toString(),
      label: 'Current Streak',
      color: Color(0xFF4CAF50),
    ),
    WorkoutMetricTile(
      icon: Icons.emoji_events,
      value: metrics.personalRecordsCount.toString(),
      label: 'Personal Records',
      color: Color(0xFFFFEB3B),
    ),
  ],
)
```

### Behavior

**Normal State**:
- Display all 6 metric tiles in grid
- Equal spacing between tiles (12dp)
- Aspect ratio maintains readable layout

**Responsive**:
- Maintains 2-column grid on all screen sizes
- Tiles expand to fill available width
- Minimum tile height: 100dp

**Scrolling**:
- Grid itself does not scroll (shrinkWrap: true)
- Parent ScrollView handles scrolling

### Preconditions
- `metrics` must be valid WorkoutMetricsData
- Parent widget must be scrollable or have bounded height

### Postconditions
- Grid renders without overflow
- All 6 tiles visible
- Spacing is consistent

---

## 3. WorkoutMetricsCard Widget

### Purpose
Top-level container for metrics display with header, time range selector, and grid.

### Widget Signature
```dart
class WorkoutMetricsCard extends ConsumerWidget {
  const WorkoutMetricsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref);
}
```

### Layout Contract

```
┌─────────────────────────────────────────────┐
│ Workout History            [Week] [Month]   │  ← Header + Time Range Selector
├─────────────────────────────────────────────┤
│                                             │
│  [Workouts Grid - 2×3 tiles]                │  ← WorkoutMetricsGrid
│                                             │
└─────────────────────────────────────────────┘
```

**Structure**:
```dart
Card(
  margin: EdgeInsets.all(16),
  elevation: 0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
    side: BorderSide(color: Colors.grey.shade300, width: 1),
  ),
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Workout History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            _TimeRangeSelector(), // SegmentedButton
          ],
        ),
        SizedBox(height: 16),

        // Metrics Content (state-dependent)
        metricsAsync.when(
          loading: () => _LoadingState(),
          error: (e, st) => _ErrorState(),
          data: (metrics) => metrics.hasData
              ? WorkoutMetricsGrid(metrics: metrics)
              : _EmptyState(),
        ),
      ],
    ),
  ),
)
```

### States

#### 1. Loading State
```dart
Widget _LoadingState() {
  return SizedBox(
    height: 300,
    child: Center(
      child: CircularProgressIndicator(),
    ),
  );
}
```

#### 2. Data State
```dart
// If metrics.hasData == true
WorkoutMetricsGrid(metrics: metrics)
```

#### 3. Empty State
```dart
Widget _EmptyState() {
  return SizedBox(
    height: 300,
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'No workouts this week',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Start your first workout to see your metrics',
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => _navigateToStartWorkout(context),
            child: Text('Start Workout'),
          ),
        ],
      ),
    ),
  );
}
```

#### 4. Error State
```dart
Widget _ErrorState(Object error, WidgetRef ref) {
  return SizedBox(
    height: 300,
    child: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.red),
          SizedBox(height: 16),
          Text('Unable to load metrics'),
          SizedBox(height: 8),
          TextButton(
            onPressed: () => ref.refresh(workoutMetricsProvider),
            child: Text('Retry'),
          ),
        ],
      ),
    ),
  );
}
```

### Time Range Selector

```dart
Widget _TimeRangeSelector(WidgetRef ref) {
  final selectedRange = ref.watch(metricsTimeRangeProvider);

  return SegmentedButton<MetricTimeRange>(
    segments: [
      ButtonSegment(
        value: MetricTimeRange.week,
        label: Text('Week'),
      ),
      ButtonSegment(
        value: MetricTimeRange.month,
        label: Text('Month'),
      ),
    ],
    selected: {selectedRange},
    onSelectionChanged: (Set<MetricTimeRange> newSelection) {
      ref.read(metricsTimeRangeProvider.notifier).state = newSelection.first;
    },
    style: ButtonStyle(
      textStyle: MaterialStateProperty.all(
        TextStyle(fontSize: 12),
      ),
    ),
  );
}
```

### Behavior

**Initialization**:
1. Provider loads metrics for default time range (This Week)
2. Show loading state
3. Once data loaded, show grid

**Time Range Change**:
1. User taps Week or Month button
2. metricsTimeRangeProvider updates
3. workoutMetricsProvider auto-rebuilds (watches time range)
4. Grid updates with new metrics

**Pull-to-Refresh** (Optional):
```dart
RefreshIndicator(
  onRefresh: () async {
    await ref.read(workoutMetricsProvider.notifier).refresh();
  },
  child: SingleChildScrollView(
    child: WorkoutMetricsCard(),
  ),
)
```

### Preconditions
- `workoutMetricsProvider` is registered
- `metricsTimeRangeProvider` is registered
- User is authenticated

### Postconditions
- Card renders correctly in all states
- Time range selector is responsive
- Grid updates on time range change

---

## 4. Integration into Main Page

### Placement
**Location**: Below "Recent Activity" section on Main page

**Update to main_page.dart**:
```dart
// lib/features/main/ui/main_page.dart

Widget build(BuildContext context) {
  return SingleChildScrollView(
    child: Column(
      children: [
        // Existing Welcome Card
        _buildWelcomeCard(),

        // Existing Quick Stats
        _buildQuickStats(),

        // Existing Recent Activity
        _buildRecentActivity(),

        // NEW: Workout Metrics Section
        WorkoutMetricsCard(),

        // Bottom spacing for FAB
        SizedBox(height: 100),
      ],
    ),
  );
}
```

### Visual Hierarchy
```
Main Page (Scrollable)
├─ Welcome Card (Greeting)
├─ Quick Stats (2×2 grid: Calories, Workout, Water, Steps)
├─ Recent Activity (3 recent items)
├─ Workout Metrics Card (NEW - 2×3 grid of history metrics)  ← NEW
└─ FAB Spacing
```

---

## 5. Accessibility Contract

### Requirements

1. **Screen Reader Support**:
   - All tiles have semantic labels
   - Values are announced with units
   - Example: "12 workouts", "450 kilograms total volume"

```dart
Semantics(
  label: '$value $unit $label',
  child: WorkoutMetricTile(...),
)
```

2. **Touch Targets**:
   - Minimum 48×48dp for interactive elements
   - Time range selector buttons meet minimum size

3. **Color Contrast**:
   - Icon colors pass WCAG AA (4.5:1 contrast)
   - Text colors pass WCAG AA
   - Label gray: #757575 (sufficient contrast on white)

4. **Focus Indicators**:
   - Time range selector shows focus state
   - Keyboard navigation supported

---

## 6. Testing Contract

### Widget Tests Required

#### WorkoutMetricTile Tests
1. **Test: Renders icon, value, label correctly**
   - Given: Tile with all properties
   - When: Widget builds
   - Then: All elements visible with correct text

2. **Test: Applies correct color to icon**
   - Given: Tile with color = Colors.blue
   - When: Widget builds
   - Then: Icon has blue color

3. **Test: Shows loading state**
   - Given: isLoading = true
   - When: Widget builds
   - Then: Shimmer effect visible

4. **Test: Truncates long values**
   - Given: Value = "12,345,678 kg"
   - When: Widget builds
   - Then: Text truncates with ellipsis

#### WorkoutMetricsGrid Tests
1. **Test: Renders 6 tiles in 2×3 grid**
   - Given: Valid WorkoutMetricsData
   - When: Widget builds
   - Then: 6 tiles visible in grid layout

2. **Test: Formats values correctly**
   - Given: metrics.totalVolume = 1500.0
   - When: Widget builds
   - Then: Displays "1.5k"

3. **Test: Handles zero values**
   - Given: metrics.totalWorkouts = 0
   - When: Widget builds
   - Then: Displays "0"

#### WorkoutMetricsCard Tests
1. **Test: Shows loading state initially**
   - Given: Provider is loading
   - When: Widget builds
   - Then: CircularProgressIndicator visible

2. **Test: Shows grid when data loaded**
   - Given: Provider has data
   - When: Widget builds
   - Then: WorkoutMetricsGrid visible

3. **Test: Shows empty state for new user**
   - Given: metrics.hasData = false
   - When: Widget builds
   - Then: Empty state message visible

4. **Test: Shows error state on failure**
   - Given: Provider has error
   - When: Widget builds
   - Then: Error icon and retry button visible

5. **Test: Time range selector updates provider**
   - Given: Default is Week
   - When: User taps Month button
   - Then: metricsTimeRangeProvider updates to Month

6. **Test: Grid updates on time range change**
   - Given: Provider watching time range
   - When: Time range changes
   - Then: Provider rebuilds with new data

### Integration Tests Required

1. **Test: Main page includes metrics card**
   - Given: Navigate to Main page
   - When: Page loads
   - Then: WorkoutMetricsCard visible below Recent Activity

2. **Test: Metrics load on app start**
   - Given: User has workout history
   - When: App launches to Main page
   - Then: Metrics display within 100ms

3. **Test: Metrics refresh on new workout**
   - Given: User completes workout
   - When: Returns to Main page
   - Then: Metrics reflect new workout

---

## 7. Performance Contract

**Requirements**:
- Widget build time: <16ms (60 fps)
- No excessive rebuilds (use const where possible)
- Grid scrolling: 60 fps (no jank)

**Optimization**:
- `const` constructors for static widgets
- Memoized formatters (don't recalculate on rebuild)
- Lazy rendering (only render visible tiles)

---

## Summary

| Widget | Purpose | Key Props | State |
|--------|---------|-----------|-------|
| WorkoutMetricTile | Display single metric | icon, value, label, color | Stateless |
| WorkoutMetricsGrid | 2×3 grid layout | metrics | Stateless |
| WorkoutMetricsCard | Top-level container | none | ConsumerWidget (watches provider) |

---

**Next Step**: Write failing widget tests, then implement widgets

---

**Document Version**: 1.0
**Created**: 2025-10-20
**Status**: Contract Defined (Implementation Pending)
