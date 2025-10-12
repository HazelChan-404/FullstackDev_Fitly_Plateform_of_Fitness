# UI-First MVP Quickstart Guide

## Prerequisites
- Flutter 3.6.1+
- Dart SDK
- VS Code with Flutter extension or Android Studio

## Development Setup

### 1. Project Setup
```bash
cd workout_tracker
flutter pub get
```

### 2. Run the App
```bash
flutter run
```

## UI-First Development Workflow

### Current State: Navigation Structure Complete ✅
- [x] Bottom tab navigation with 4 tabs
- [x] App router configuration
- [x] Theme and color system
- [x] Basic page scaffolding

### Phase 1: Main Tab UI Components
```dart
// Target components to implement:
// 1. MetricsCard - Shows daily calorie/protein/carbs/fats overview
// 2. CalorieProgressBar - Visual progress bar with color coding
// 3. QuickStatsRow - Summary metrics in a horizontal row
```

### Phase 2: Diet Tab UI Components
```dart
// Target components to implement:
// 1. LogFoodButton - Large prominent button at top
// 2. DailyDietTargetBar - Horizontal progress bar
// 3. NutritionConsumedPanel - Breakdown panel with percentages
```

### Phase 3: Workout Tab UI Components
```dart
// Target components to implement:
// 1. StartWorkoutButton - Large CTA button
// 2. RoutineTemplatePanel - Grid of routine cards
// 3. WorkoutHistoryCalendar - Calendar with workout markers
// 4. WorkoutHistoryPanel - List of recent workouts
```

### Phase 4: Settings Tab UI Components
```dart
// Target components to implement:
// 1. PrivateProfilePanel - User profile form
// 2. FeedbackPanel - Feedback submission form
```

### Phase 5: Quick Entry System
```dart
// Target components to implement:
// 1. QuickEntryButton - Floating action button
// 2. QuickEntryOptions - Radial menu of entry types
```

## Testing the UI

### Navigation Testing
1. Tap through all 4 tabs - should switch smoothly
2. Test back navigation - should maintain state
3. Test app lifecycle - should preserve UI state

### Component Testing
1. All buttons should have tap feedback
2. All lists should scroll smoothly
3. All inputs should show focus states
4. All progress bars should animate

### Responsive Testing
```bash
# Test different screen sizes
flutter run -d chrome --web-renderer canvaskit
flutter run -d iphone-14-pro
flutter run -d android
```

## Mock Data Strategy

### Current Mock Providers
```dart
// These are already set up:
final mainMetricsProvider = Provider<MainMetrics>((ref) => mockMainMetrics);
final dietEntriesProvider = Provider<List<DietEntry>>((ref) => mockDietEntries);
final workoutSessionsProvider = Provider<List<WorkoutSession>>((ref) => mockWorkoutSessions);
```

### Adding New Mock Data
1. Create mock data in `lib/shared/mock_data/`
2. Create provider in respective feature
3. Consume in UI widget with `ref.watch()`

## Design System Usage

### Colors
```dart
Theme.of(context).colorScheme.primary    // Blue
Theme.of(context).colorScheme.secondary  // Orange
Theme.of(context).colorScheme.error      // Red (for over goals)
```

### Text Styles
```dart
Theme.of(context).textTheme.headlineSmall  // H3 equivalent
Theme.of(context).textTheme.bodyLarge      // Body text
Theme.of(context).textTheme.labelMedium    // Button text
```

### Components
```dart
// Use consistent widgets
ElevatedButton()        // Primary actions
OutlinedButton()        // Secondary actions
Card()                  // Content containers
ListTile()              // List items
```

## Next Steps

### Immediate Tasks
1. Implement Main Tab metrics display
2. Create Diet Tab progress bars
3. Build Workout Tab routine cards

### Future Phases (after UI complete)
1. Add real data providers
2. Implement local storage
3. Add network connectivity
4. Write comprehensive tests

## Troubleshooting

### Common Issues
- **Navigation not working**: Check router configuration
- **Widgets not updating**: Verify provider consumption
- **Animation issues**: Check controller disposal
- **Responsive problems**: Test on multiple devices

### Debug Commands
```bash
flutter doctor                # Check environment
flutter clean && flutter pub get  # Clean dependencies
flutter run --debug          # Debug mode
```