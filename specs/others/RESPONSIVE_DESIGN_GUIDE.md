# Responsive Design Guide for Workout Tracker

## Overview
This guide outlines best practices for creating responsive UI components that work across different iOS devices (iPhone SE to iPhone 16 Pro Max) and Android devices (various screen sizes from ~320px to 428px width).

## Fixed Issues ✅

### 1. Checkbox Overflow (bodyweight_set_row.dart, interval_set_row.dart)
**Problem**: Checkbox wrapped in `SizedBox(width: 40)` caused 8px overflow
**Solution**: Removed fixed width, used compact sizing:
```dart
// ✅ GOOD - Flexible checkbox
Checkbox(
  value: set.isCompleted,
  onChanged: (_) => onToggle(),
  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
  visualDensity: VisualDensity.compact,
),
```

```dart
// ❌ BAD - Fixed width
SizedBox(
  width: 40,
  child: Checkbox(...)
),
```

### 2. IconButton Constraints
**Problem**: IconButton in fixed-width SizedBox caused layout issues
**Solution**: Use constraints instead of SizedBox:
```dart
// ✅ GOOD
IconButton(
  icon: const Icon(Icons.close, size: 16),
  onPressed: onRemove,
  padding: EdgeInsets.zero,
  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
)

// ❌ BAD
SizedBox(
  width: 40,
  child: IconButton(...)
)
```

## Best Practices

### 1. Use Flexible Layouts

**Preferred approach**:
```dart
Row(
  children: [
    // Fixed-size items first (icons, checkboxes)
    Icon(Icons.fitness_center, size: 20),
    const SizedBox(width: 8),

    // Flexible content
    Expanded(
      child: Text('Exercise Name'),
    ),

    // Another fixed-size item
    IconButton(icon: Icon(Icons.close)),
  ],
)
```

### 2. Avoid Hardcoded Pixel Widths

**Exceptions** (when fixed widths are acceptable):
- Icon sizes: `size: 24`
- Spacing: `SizedBox(width: 8)`, `EdgeInsets.all(16)`
- Decorative elements: `Container(width: 48, height: 48)` for avatars/icons

**Never use fixed widths for**:
- Interactive elements (Checkbox, Radio, Switch)
- Text containers
- Main content areas
- Buttons with text labels

### 3. Screen Size Breakpoints

Use `MediaQuery` for different screen sizes:

```dart
@override
Widget build(BuildContext context) {
  final screenWidth = MediaQuery.of(context).size.width;
  final isSmallScreen = screenWidth < 375; // iPhone SE
  final isLargeScreen = screenWidth > 400;  // iPhone Pro Max

  return Container(
    padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
    child: ...,
  );
}
```

### 4. Responsive Text

```dart
// ✅ GOOD - Handles overflow
Text(
  exercise.name,
  style: Theme.of(context).textTheme.titleMedium,
  maxLines: 2,
  overflow: TextOverflow.ellipsis,
)

// ✅ GOOD - Flexible text in Row
Expanded(
  child: Text(
    'Long exercise name that might overflow',
    overflow: TextOverflow.ellipsis,
  ),
)
```

### 5. Safe Area and Notches

Always account for device notches and safe areas:

```dart
return Scaffold(
  body: SafeArea(
    child: YourContent(),
  ),
);
```

### 6. Testing Checklist

Test your UI on these device dimensions:

**iOS**:
- iPhone SE (375 × 667)
- iPhone 13/14 (390 × 844)
- iPhone 16 Pro Max (430 × 932)

**Android**:
- Small phone (360 × 640)
- Medium phone (393 × 851)
- Large phone (412 × 915)

## Common Patterns in This Codebase

### Exercise List Items (exercise_search_dialog.dart)
```dart
Row(
  children: [
    // Fixed-size icon container
    Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(...),
      child: Icon(...),
    ),
    const SizedBox(width: 16),

    // Flexible exercise info
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(exercise.name),
          Text(exercise.category),
        ],
      ),
    ),

    // Fixed-size action icon
    Icon(Icons.add_circle, size: 28),
  ],
)
```

### Stats Cards (workout_history_panel.dart)
```dart
Row(
  children: [
    Expanded(child: StatCard(label: 'Total', ...)),
    const SizedBox(width: 8),
    Expanded(child: StatCard(label: 'Streak', ...)),
    const SizedBox(width: 8),
    Expanded(child: StatCard(label: 'Best', ...)),
  ],
)
```

### Set Input Rows (bodyweight_set_row.dart, interval_set_row.dart)
```dart
Row(
  children: [
    // Compact checkbox
    Checkbox(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      ...
    ),
    const SizedBox(width: 4),

    // Label
    Text('Set $setNumber'),
    const SizedBox(width: 8),

    // Flexible input area
    Expanded(
      child: Container(
        height: 48,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(...), // Decrement
            Text('$value'),
            IconButton(...), // Increment
          ],
        ),
      ),
    ),

    // Remove button
    IconButton(
      constraints: BoxConstraints(minWidth: 40, minHeight: 40),
      ...
    ),
  ],
)
```

## Tools for Testing

### 1. Flutter DevTools
```bash
flutter run --debug
# Then press 'p' to show performance overlay
# Press 'w' to toggle widget inspector
```

### 2. Device Preview Package
Add to pubspec.yaml:
```yaml
dev_dependencies:
  device_preview: ^1.1.0
```

Wrap your app:
```dart
void main() {
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MyApp(),
    ),
  );
}
```

### 3. iOS Simulator Testing
```bash
# List available simulators
xcrun simctl list devices

# Boot specific device
xcrun simctl boot "iPhone SE (3rd generation)"
xcrun simctl boot "iPhone 16 Pro Max"

# Run app on device
flutter run -d "iPhone SE (3rd generation)"
```

## Summary

### Key Takeaways
1. ✅ Use `Expanded` and `Flexible` for dynamic content
2. ✅ Use `materialTapTargetSize: MaterialTapTargetSize.shrinkWrap` for compact interactive elements
3. ✅ Use `constraints` instead of `SizedBox` for IconButtons
4. ✅ Always test on smallest target device (iPhone SE / 360px Android)
5. ✅ Use `TextOverflow.ellipsis` and `maxLines` for text
6. ❌ Avoid fixed widths on interactive elements
7. ❌ Never assume minimum screen width > 375px

### Current Status
- ✅ bodyweight_set_row.dart - Fixed
- ✅ interval_set_row.dart - Fixed
- ⚠️ exercise_search_dialog.dart - OK (fixed-width icon container is acceptable)
- ✅ workout_history_panel.dart - Good (uses Expanded properly)

Your app should now work well across all iOS and Android devices!
