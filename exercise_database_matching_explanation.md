# How Exercise Names Are Retrieved from Database in _ExerciseCard

## Overview of the Data Flow

When you select "Treadmill Running" from the ExerciseSearchDialog, here's exactly how it gets matched and displayed in the _ExerciseCard:

## Step 1: UI Exercise Selection (ExerciseSearchDialog)

The ExerciseSearchDialog contains a hardcoded list of UI exercises:

```dart
final List<Exercise> _allExercises = [
  // ... other exercises
  Exercise('Treadmill Running', 'Cardio', 'Treadmill', ExerciseType.cardio),
  // ... other exercises
];
```

When you tap "Treadmill Running", it returns this UI Exercise object:
- name: "Treadmill Running"
- category: "Cardio" 
- equipment: "Treadmill"
- type: ExerciseType.cardio

## Step 2: Database Matching Logic (in _addExercise method)

In WorkoutSessionScreen's `_addExercise()` method, the following happens:

```dart
Future<void> _addExercise() async {
  final ui.Exercise? selectedExercise = await showDialog<ui.Exercise>(
    context: context,
    builder: (context) => const ui.ExerciseSearchDialog(),
  );

  if (selectedExercise != null && _activeWorkoutId != null) {
    try {
      // 1. Get all exercises from database
      final database = ref.read(databaseProvider);
      final dbExercises = await database.exerciseDao.getAllExercises();
      
      // 2. Try to find matching exercise in database
      Exercise? dbExercise;
      try {
        // First try exact name match
        dbExercise = dbExercises.firstWhere(
          (e) => e.name.toLowerCase() == selectedExercise.name.toLowerCase(),
        );
      } catch (e) {
        // If no exact match, try partial match
        try {
          dbExercise = dbExercises.firstWhere(
            (e) => e.name.toLowerCase().contains(selectedExercise.name.toLowerCase()) ||
                   selectedExercise.name.toLowerCase().contains(e.name.toLowerCase()),
          );
        } catch (e) {
          // If still no match, try category-based matching
          try {
            dbExercise = dbExercises.firstWhere(
              (e) => _isExerciseMatch(selectedExercise.name, e.name, selectedExercise.type),
            );
          } catch (e) {
            // Final fallback: find similar exercise by keywords
            dbExercise = _findSimilarExercise(selectedExercise.name, dbExercises);
          }
        }
      }
```

## Step 3: The "Treadmill Running" Matching Problem

Here's the issue with "Treadmill Running":

**UI Exercise:** "Treadmill Running"  
**Database Exercise:** "Running" (from exercise_library.json)

The matching logic will try:
1. **Exact match:** "treadmill running" vs "running" ❌
2. **Partial match:** "treadmill running" contains "running" ✅ **MATCH FOUND!**

So "Treadmill Running" from the UI will match with "Running" from the database.

## Step 4: Creating the Hybrid Exercise

Once a match is found, a HybridExercise is created:

```dart
final hybridExercise = HybridExercise(
  id: dbExercise!.id,        // "running" (from database)
  name: dbExercise.name,     // "Running" (from database)
  category: dbExercise.category, // "cardio" (from database)
  equipment: dbExercise.equipment ?? 'None', // "none" (from database)
  type: selectedExercise.type, // ExerciseType.cardio (from UI)
);
```

## Step 5: Display in _ExerciseCard

The _ExerciseCard displays the database name:

```dart
Text(
  exercise.exercise.name,  // This shows "Running" (from database)
  style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
),
```

## Result: What You Actually See

- **You selected:** "Treadmill Running" in ExerciseSearchDialog
- **_ExerciseCard shows:** "Running" (the database name)

## Why This Happens

The database only has basic exercise names like "Running", "Bench Press", etc., while the UI provides more specific variations like "Treadmill Running", "Barbell Bench Press", etc. The matching logic intentionally finds the closest database match to maintain consistency with the stored exercise data.

## The Database Exercise Library

From `exercise_library.json`, the available cardio exercises are:
- "Running" (id: "running", category: "cardio", equipment: ["none"])

So "Treadmill Running" → "Running" is the expected behavior.

## How to Fix This (If Needed)

If you want "Treadmill Running" to display exactly, you would need to:

1. **Option 1:** Add "Treadmill Running" to exercise_library.json
2. **Option 2:** Modify the matching logic to use UI names instead of database names for display
3. **Option 3:** Create a mapping system for UI-to-database name variations

## Summary

The _ExerciseCard gets exercise names through this process:
1. User selects exercise from UI dialog
2. System searches database for matching exercise
3. Creates hybrid object combining database ID/name with UI type
4. _ExerciseCard displays the database name ("Running" instead of "Treadmill Running")
