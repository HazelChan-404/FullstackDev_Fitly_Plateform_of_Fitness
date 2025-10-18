# Implementation Plan

## Overview
Enable users to create, manage, and use custom exercises in the workout tracking system, replacing the current dual-source exercise approach with a unified database-driven solution.

This implementation will migrate from the current hardcoded exercise list in ExerciseSearchDialog and limited JSON-based exercise library to a comprehensive system where users can create custom exercises that persist in the database, while maintaining the existing default exercises. The solution addresses the current inconsistency where "Treadmill Running" in search becomes "Running" in the workout card by establishing a single source of truth for all exercise data.

## Types
Define enhanced data models and enums to support user-created exercises with proper categorization and metadata.

### Enhanced Exercise Model
```dart
class Exercise {
  String id;
  String name;
  ExerciseCategory category;
  ExerciseType exerciseType;
  String description;
  List<String> instructions;
  List<String> equipment;
  List<String> muscleGroups;
  List<String> images;
  String? userNotes;
  bool isUserCreated;
  String? userId;
  DateTime createdAt;
  DateTime updatedAt;
  bool isActive;
}
```

### Exercise Type Enum (moved from UI to database layer)
```dart
enum ExerciseType {
  strength,      // reps + weight tracking
  bodyweight,    // reps only tracking
  cardio,        // duration + calories tracking
  hiit;          // rounds + work/rest intervals tracking
  
  String get displayName => {
    'Strength / Resistance',
    'Bodyweight', 
    'Cardio',
    'HIIT'
  }[index];
  
  String toJson => ['strength', 'bodyweight', 'cardio', 'hiit'][index];
  
  static ExerciseType fromJson(String json) => values.firstWhere(
    (e) => e.toJson == json,
    orElse: () => ExerciseType.strength,
  );
}
```

### Enhanced Exercise Category
```dart
enum ExerciseCategory {
  strength,
  cardio,
  bodyweight,
  flexibility,
  hiit,
  circuit,
  crossfit;
  
  // Include existing display name logic and add new categories
}
```

### Exercise Creation Form Model
```dart
class ExerciseCreationForm {
  String name;
  ExerciseType exerciseType;
  String category;
  List<String> equipment;
  String description;
  List<String> instructions;
  List<String> muscleGroups;
  
  bool get isValid => name.isNotEmpty && category.isNotEmpty;
}
```

## Files
Create new components and modify existing files to implement the custom exercise functionality.

### New Files
- `specs/005-custom-exercise/implementation_plan.md` - This implementation plan
- `specs/005-custom-exercise/data-model.md` - Enhanced data model specifications
- `specs/005-custom-exercise/migration-plan.md` - Database migration details
- `workout_tracker/lib/features/workout/screens/exercise_management_screen.dart` - Exercise management interface
- `workout_tracker/lib/features/workout/widgets/create_exercise_dialog.dart` - Exercise creation form
- `workout_tracker/lib/features/workout/widgets/edit_exercise_dialog.dart` - Exercise editing form
- `workout_tracker/lib/features/workout/widgets/exercise_tile.dart` - Reusable exercise display component
- `workout_tracker/lib/features/workout/widgets/exercise_equipment_selector.dart` - Equipment selection widget
- `workout_tracker/lib/features/workout/providers/exercise_providers.dart` - Exercise state management
- `workout_tracker/lib/models/exercise_creation_form.dart` - Form validation model

### Modified Files
- `workout_tracker/lib/models/exercise.dart` - Add new fields for user-created exercises
- `workout_tracker/lib/database/app_database.dart` - Update schema version and add migration logic
- `workout_tracker/lib/database/daos.dart` - Add new exercise management methods
- `workout_tracker/lib/features/workout/widgets/exercise_search_dialog.dart` - Replace hardcoded list with database queries
- `workout_tracker/lib/features/workout/screens/workout_session_screen.dart` - Update exercise matching logic
- `workout_tracker/lib/app/router/app_router.dart` - Add exercise management route
- `workout_tracker/lib/features/settings/ui/settings_page.dart` - Add exercise management option

## Functions
Implement new functions for exercise management and modify existing functions to support the enhanced exercise system.

### New Functions
- `ExerciseDao.createCustomExercise()` - Insert new user-created exercise
- `ExerciseDao.updateCustomExercise()` - Modify existing custom exercise
- `ExerciseDao.softDeleteExercise()` - Mark exercise as inactive
- `ExerciseDao.getAllActiveExercises()` - Get active exercises (default + user)
- `ExerciseDao.getUserExercises()` - Get exercises specific to a user
- `ExerciseProvider.createExercise()` - Handle exercise creation with validation
- `ExerciseProvider.updateExercise()` - Handle exercise updates
- `ExerciseProvider.deleteExercise()` - Handle soft deletion
- `ExerciseCreationForm.validate()` - Form validation logic
- `ExerciseMigrationHelper.migrateFromVersion1()` - Database migration logic

### Modified Functions
- `ExerciseDao.getAllExercises()` - Add filter for active exercises only
- `WorkoutSessionScreen._addExercise()` - Remove matching logic, use direct database exercise
- `ExerciseSearchDialog._loadExercises()` - Load from database instead of hardcoded list
- `AppDatabase.migration.onUpgrade` - Add migration from version 1 to 2
- `AppDatabase._seedExerciseLibrary()` - Add exerciseType field to default exercises

### Removed Functions
- `WorkoutSessionScreen._isExerciseMatch()` - No longer needed with single source
- `WorkoutSessionScreen._findSimilarExercise()` - No longer needed with single source
- `WorkoutSessionScreen._getExerciseVariations()` - No longer needed with single source

## Classes
Create new classes for exercise management and enhance existing classes to support user-created exercises.

### New Classes
- `ExerciseManagementScreen` - Main interface for managing custom exercises
- `CreateExerciseDialog` - Form dialog for creating new exercises
- `EditExerciseDialog` - Form dialog for editing existing exercises
- `ExerciseTile` - Reusable component for displaying exercise information
- `ExerciseEquipmentSelector` - Widget for selecting exercise equipment
- `ExerciseCreationForm` - Form validation and state management
- `ExerciseProvider` - Riverpod provider for exercise state management
- `ExerciseMigrationHelper` - Utility class for database migrations

### Modified Classes
- `Exercise` (model) - Add isUserCreated, userId, exerciseType, updatedAt, isActive fields
- `ExercisesTable` (database) - Add new columns for user-created exercise support
- `ExerciseDao` - Add methods for custom exercise CRUD operations
- `ExerciseSearchDialog` - Replace hardcoded exercise list with database integration
- `WorkoutSessionScreen` - Simplify exercise addition with direct database usage
- `AppDatabase` - Update schema version and add migration logic

### Removed Classes
- None (maintaining backward compatibility)

## Dependencies
Add new dependencies for enhanced functionality and update existing ones if needed.

### New Dependencies
- No new dependencies required (using existing Flutter/Dart packages)

### Updated Dependencies
- None (current dependencies sufficient for implementation)

## Testing
Implement comprehensive testing for the new exercise management functionality.

### New Test Files
- `workout_tracker/test/unit/models/exercise_creation_form_test.dart` - Form validation tests
- `workout_tracker/test/unit/providers/exercise_provider_test.dart` - Provider state management tests
- `workout_tracker/test/unit/database/exercise_dao_test.dart` - Database operation tests
- `workout_tracker/test/widget/exercise_management_screen_test.dart` - UI component tests
- `workout_tracker/test/widget/create_exercise_dialog_test.dart` - Creation dialog tests
- `workout_tracker/test/integration/custom_exercise_integration_test.dart` - End-to-end tests

### Modified Test Files
- `workout_tracker/test/unit/models/exercise_test.dart` - Update for enhanced model
- `workout_tracker/test/integration/test_exercise_library.dart` - Update for database integration
- `workout_tracker/test/widget/active_workout_screen_test.dart` - Update for new exercise flow

### Test Validation Requirements
- Exercise creation with all required fields
- Exercise validation and error handling
- Database migration integrity
- UI component interaction
- State management correctness
- Soft deletion functionality
- User-specific exercise isolation

## Implementation Order
Execute implementation steps in logical sequence to ensure successful integration and minimize conflicts.

1. **Database Schema Enhancement** - Update exercise model and database schema with new fields
2. **Migration Implementation** - Create database migration logic and test data migration
3. **Data Access Layer** - Implement enhanced ExerciseDao methods for custom exercise management
4. **Provider Layer** - Create ExerciseProvider for state management and business logic
5. **Form Validation** - Implement ExerciseCreationForm with validation logic
6. **UI Components** - Create exercise management screens and dialogs
7. **Exercise Search Integration** - Update ExerciseSearchDialog to use database
8. **Workout Session Integration** - Update WorkoutSessionScreen to use new exercise system
9. **Navigation Integration** - Add exercise management to app navigation
10. **Testing Implementation** - Create comprehensive test suite for all components
11. **Documentation Updates** - Update user documentation and API documentation
