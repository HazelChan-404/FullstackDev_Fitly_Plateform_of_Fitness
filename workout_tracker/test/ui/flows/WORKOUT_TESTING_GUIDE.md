# Workout UI Testing Guide

This guide demonstrates how to test UI flows in Flutter applications, specifically for workout tracking scenarios.

## Overview

UI testing in Flutter allows you to simulate user interactions and verify that your application behaves as expected. This guide covers testing complete workout lifecycle scenarios.

## Test Files Created

### 1. `complete_workout_lifecycle_test.dart`
A comprehensive test file that demonstrates testing the complete workout flow:

- **Starting a workout session**
- **Adding different types of exercises** (strength, cardio, bodyweight)
- **Entering workout data** (weights, reps, duration, calories)
- **Completing workouts and saving data**
- **Verifying workout history**

### 2. `workout_ui_flow_test.dart`
A simplified UI test file focusing on basic app interactions:

- **Main screen display**
- **Button interactions**
- **Navigation behavior**
- **Theme handling**
- **Scrolling behavior**
- **Text input handling**
- **Dialog interactions**

## Testing Scenarios Covered

### Complete Workout Lifecycle

```dart
testWidgets('should complete full workout lifecycle: start workout -> add exercises -> complete -> view in history', 
    (WidgetTester tester) async {
  // 1. Start workout
  await tester.tap(find.text('Start Workout'));
  
  // 2. Add strength exercise (Bench Press)
  await tester.tap(find.text('Add Exercise'));
  await tester.enterText(find.byType(TextField), 'bench');
  await tester.tap(find.text('Bench Press'));
  
  // 3. Add workout data
  await tester.enterText(find.byType(TextField).first, '135'); // Weight
  await tester.enterText(find.byType(TextField).at(1), '10');  // Reps
  
  // 4. Add cardio exercise (Running)
  await tester.tap(find.text('Add Exercise'));
  await tester.enterText(find.byType(TextField), 'running');
  await tester.tap(find.text('Running'));
  
  // 5. Add cardio data
  await tester.enterText(find.byType(TextField).first, '30');  // Duration
  await tester.enterText(find.byType(TextField).at(1), '300'); // Calories
  
  // 6. Complete workout
  await tester.tap(find.text('Complete'));
  await tester.tap(find.text('Finish Workout'));
  
  // 7. Verify completion
  expect(find.text('Start Workout'), findsOneWidget);
});
```

### Workout Pause/Resume

```dart
testWidgets('should handle workout pause and resume during session', (WidgetTester tester) async {
  // Start workout and add exercise
  
  // Pause workout
  await tester.tap(find.text('Pause'));
  expect(find.text('Resume'), findsOneWidget);
  
  // Resume workout
  await tester.tap(find.text('Resume'));
  expect(find.text('Pause'), findsOneWidget);
});
```

### Workout Cancellation

```dart
testWidgets('should handle workout cancellation', (WidgetTester tester) async {
  // Start workout and add exercise
  
  // Cancel workout
  await tester.tap(find.text('Cancel'));
  await tester.tap(find.text('Cancel Workout'));
  
  // Verify back to main screen
  expect(find.text('Start Workout'), findsOneWidget);
});
```

### Different Exercise Types

```dart
testWidgets('should handle different exercise types correctly', (WidgetTester tester) async {
  // Test strength exercise (weight + reps)
  await tester.tap(find.text('Bench Press'));
  expect(find.text('Weight'), findsOneWidget);
  expect(find.text('Reps'), findsOneWidget);
  
  // Test cardio exercise (duration + calories)
  await tester.tap(find.text('Running'));
  expect(find.byIcon(Icons.timer), findsWidgets);
  
  // Test bodyweight exercise (reps only)
  await tester.tap(find.text('Push-ups'));
  expect(find.text('Reps'), findsWidgets);
});
```

## Key Testing Concepts

### 1. Widget Setup

```dart
Widget createAppUnderTest() {
  return ProviderScope(
    overrides: [
      // Override providers with mocks if needed
      exerciseProvider.overrideWithValue(mockExerciseProvider),
    ],
    child: const FitnessTrackerApp(),
  );
}
```

### 2. Mock Data Setup

```dart
setUp(() {
  // Create mock exercises
  mockExercises = [
    Exercise(
      id: 'bench-press',
      name: 'Bench Press',
      category: 'strength',
      exerciseType: 'strength',
      // ... other properties
    ),
    // ... more exercises
  ];
  
  // Setup mock provider behavior
  when(() => mockExerciseProvider.exercises).thenReturn(mockExercises);
});
```

### 3. User Interaction Simulation

```dart
// Tapping buttons
await tester.tap(find.text('Start Workout'));

// Entering text
await tester.enterText(find.byType(TextField), '135');

// Scrolling
await tester.fling(find.byType(Scrollable), Offset(0, -300), 1000);

// Waiting for animations
await tester.pumpAndSettle();
```

### 4. Verification

```dart
// Check for widgets
expect(find.text('Start Workout'), findsOneWidget);
expect(find.byType(WorkoutSessionScreen), findsOneWidget);

// Check for multiple widgets
expect(find.byType(TextField), findsWidgets);

// Check absence of widgets
expect(find.byType(WorkoutSessionScreen), findsNothing);
```

## Best Practices

### 1. Test Structure
- Use **ARRANGE-ACT-VERIFY** pattern
- Group related tests in logical groups
- Use descriptive test names

### 2. Widget Finding
- Use specific finders when possible (`find.text`, `find.byKey`)
- Use robust finders for dynamic content (`find.byType`)
- Avoid brittle selectors that might break with UI changes

### 3. State Management
- Use `pumpAndSettle()` after async operations
- Handle loading states and animations
- Test both success and error scenarios

### 4. Mock Strategy
- Mock external dependencies (APIs, databases)
- Use realistic mock data
- Setup and teardown mocks properly

## Running Tests

### Single Test File
```bash
flutter test test/ui/flows/complete_workout_lifecycle_test.dart
```

### All Tests
```bash
flutter test
```

### With Coverage
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

## Common Test Scenarios

### 1. Navigation Testing
```dart
// Test navigation between screens
await tester.tap(find.text('Start Workout'));
await tester.pumpAndSettle();
expect(find.byType(WorkoutSessionScreen), findsOneWidget);
```

### 2. Form Validation
```dart
// Test form submission with invalid data
await tester.tap(find.text('Submit'));
await tester.pumpAndSettle();
expect(find.text('Please enter a valid value'), findsOneWidget);
```

### 3. Error Handling
```dart
// Test error states
when(() => mockProvider.error).thenReturn('Network error');
await tester.pumpWidget(createAppUnderTest());
expect(find.text('Network error'), findsOneWidget);
```

### 4. Loading States
```dart
// Test loading indicators
when(() => mockProvider.isLoading).thenReturn(true);
await tester.pumpWidget(createAppUnderTest());
expect(find.byType(CircularProgressIndicator), findsOneWidget);
```

## Integration with CI/CD

### GitHub Actions Example
```yaml
- name: Run Flutter Tests
  run: flutter test
  
- name: Generate Test Coverage
  run: |
    flutter test --coverage
    genhtml coverage/lcov.info -o coverage/html
    
- name: Upload Coverage
  uses: codecov/codecov-action@v1
```

## Troubleshooting

### Common Issues

1. **Tests not finding widgets**
   - Use `pumpAndSettle()` to wait for async operations
   - Check if widgets are actually rendered
   - Verify widget hierarchy

2. **Timer/Animation issues**
   - Use `tester.pump(Duration)` for specific time advances
   - Use `pumpAndSettle()` for complete animations

3. **Provider/State management issues**
   - Properly setup provider overrides
   - Ensure correct widget wrapping (ProviderScope)

4. **Platform channel issues**
   - Mock platform channels if needed
   - Use `DefaultBinaryMessenger` for platform messages

## Advanced Testing Techniques

### 1. Custom Matchers
```dart
Matcher hasCorrectWorkoutData() {
  return allOf([
    findsOneWidget,
    isA<WorkoutSessionScreen>(),
  ]);
}
```

### 2. Test Utilities
```dart
class TestHelpers {
  static Future<void> completeWorkoutFlow(WidgetTester tester) async {
    await tester.tap(find.text('Start Workout'));
    await tester.pumpAndSettle();
    // ... complete flow
  }
}
```

### 3. Golden Tests
```dart
testWidgets('workout screen golden test', (WidgetTester tester) async {
  await tester.pumpWidget(createAppUnderTest());
  await expectLater(
    find.byType(WorkoutScreen),
    matchesGoldenFile('goldens/workout_screen.png'),
  );
});
```

## Conclusion

UI testing is crucial for ensuring a reliable user experience. The tests demonstrated in this guide provide a comprehensive approach to testing workout application flows, from basic interactions to complex workout scenarios.

Remember to:
- Keep tests maintainable and readable
- Test user behavior, not implementation details
- Use realistic data and scenarios
- Run tests regularly in CI/CD pipelines

For more information, refer to the [Flutter Testing Documentation](https://flutter.dev/docs/testing).
