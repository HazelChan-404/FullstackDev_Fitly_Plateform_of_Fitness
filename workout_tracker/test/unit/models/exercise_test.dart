import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/exercise.dart';

void main() {
  group('Exercise Model Tests', () {
    test('Exercise should create with required fields', () {
      // Arrange
      const exerciseId = 'test-exercise-id';
      const name = 'Bench Press';
      const category = 'Chest';

      // Act
      final exercise = Exercise(
        id: exerciseId,
        name: name,
        category: category,
      );

      // Assert
      expect(exercise.id, equals(exerciseId));
      expect(exercise.name, equals(name));
      expect(exercise.category, equals(category));
      expect(exercise.description, isNull);
      expect(exercise.equipment, isNull);
      expect(exercise.muscleGroups, isEmpty);
      expect(exercise.difficulty, isNull);
      expect(exercise.instructions, isNull);
      expect(exercise.createdAt, isNotNull);
      expect(exercise.updatedAt, isNotNull);
      expect(exercise.isActive, isTrue);
    });

    test('Exercise should create with optional fields', () {
      // Arrange
      const exerciseId = 'test-exercise-id';
      const name = 'Bench Press';
      const category = 'Chest';
      const description = 'Classic chest exercise';
      const equipment = 'Barbell';
      const muscleGroups = ['Chest', 'Shoulders', 'Triceps'];
      const difficulty = 'Intermediate';
      const instructions = 'Lie on bench, press bar up';
      final createdAt = DateTime.now().subtract(const Duration(days: 1));
      final updatedAt = DateTime.now();

      // Act
      final exercise = Exercise(
        id: exerciseId,
        name: name,
        category: category,
        description: description,
        equipment: equipment,
        muscleGroups: muscleGroups,
        difficulty: difficulty,
        instructions: instructions,
        createdAt: createdAt,
        updatedAt: updatedAt,
        isActive: false,
      );

      // Assert
      expect(exercise.description, equals(description));
      expect(exercise.equipment, equals(equipment));
      expect(exercise.muscleGroups, equals(muscleGroups));
      expect(exercise.difficulty, equals(difficulty));
      expect(exercise.instructions, equals(instructions));
      expect(exercise.createdAt, equals(createdAt));
      expect(exercise.updatedAt, equals(updatedAt));
      expect(exercise.isActive, isFalse);
    });

    test('Exercise should copy with updated values', () {
      // Arrange
      final originalExercise = Exercise(
        id: 'test-exercise-id',
        name: 'Bench Press',
        category: 'Chest',
      );

      // Act
      final updatedExercise = originalExercise.copyWith(
        name: 'Incline Bench Press',
        description: 'Upper chest focus',
        difficulty: 'Advanced',
      );

      // Assert
      expect(updatedExercise.id, equals(originalExercise.id));
      expect(updatedExercise.name, equals('Incline Bench Press'));
      expect(updatedExercise.description, equals('Upper chest focus'));
      expect(updatedExercise.difficulty, equals('Advanced'));
      expect(updatedExercise.updatedAt.isAfter(originalExercise.updatedAt), isTrue);
    });

    test('Exercise should serialize to JSON correctly', () {
      // Arrange
      final exercise = Exercise(
        id: 'test-exercise-id',
        name: 'Bench Press',
        category: 'Chest',
        description: 'Classic chest exercise',
        equipment: 'Barbell',
        muscleGroups: ['Chest', 'Shoulders', 'Triceps'],
        difficulty: 'Intermediate',
        instructions: 'Lie on bench, press bar up',
        isActive: true,
      );

      // Act
      final json = exercise.toJson();

      // Assert
      expect(json['id'], equals('test-exercise-id'));
      expect(json['name'], equals('Bench Press'));
      expect(json['category'], equals('Chest'));
      expect(json['description'], equals('Classic chest exercise'));
      expect(json['equipment'], equals('Barbell'));
      expect(json['muscleGroups'], equals(['Chest', 'Shoulders', 'Triceps']));
      expect(json['difficulty'], equals('Intermediate'));
      expect(json['instructions'], equals('Lie on bench, press bar up'));
      expect(json['isActive'], isTrue);
      expect(json['createdAt'], isA<String>());
      expect(json['updatedAt'], isA<String>());
    });

    test('Exercise should deserialize from JSON correctly', () {
      // Arrange
      final json = {
        'id': 'test-exercise-id',
        'name': 'Bench Press',
        'category': 'Chest',
        'description': 'Classic chest exercise',
        'equipment': 'Barbell',
        'muscleGroups': ['Chest', 'Shoulders', 'Triceps'],
        'difficulty': 'Intermediate',
        'instructions': 'Lie on bench, press bar up',
        'isActive': true,
        'createdAt': '2023-01-01T00:00:00.000Z',
        'updatedAt': '2023-01-01T00:00:00.000Z',
      };

      // Act
      final exercise = Exercise.fromJson(json);

      // Assert
      expect(exercise.id, equals('test-exercise-id'));
      expect(exercise.name, equals('Bench Press'));
      expect(exercise.category, equals('Chest'));
      expect(exercise.description, equals('Classic chest exercise'));
      expect(exercise.equipment, equals('Barbell'));
      expect(exercise.muscleGroups, equals(['Chest', 'Shoulders', 'Triceps']));
      expect(exercise.difficulty, equals('Intermediate'));
      expect(exercise.instructions, equals('Lie on bench, press bar up'));
      expect(exercise.isActive, isTrue);
    });

    test('Exercise should handle partial JSON data', () {
      // Arrange
      final json = {
        'id': 'test-exercise-id',
        'name': 'Bench Press',
        'category': 'Chest',
      };

      // Act
      final exercise = Exercise.fromJson(json);

      // Assert
      expect(exercise.id, equals('test-exercise-id'));
      expect(exercise.name, equals('Bench Press'));
      expect(exercise.category, equals('Chest'));
      expect(exercise.description, isNull);
      expect(exercise.equipment, isNull);
      expect(exercise.muscleGroups, isEmpty);
      expect(exercise.difficulty, isNull);
      expect(exercise.instructions, isNull);
      expect(exercise.isActive, isTrue); // Default value
    });

    test('Exercise should validate required fields', () {
      // Test with empty ID
      expect(
        () => Exercise(
          id: '',
          name: 'Test Exercise',
          category: 'Test Category',
        ),
        throwsA(isA<ArgumentError>()),
      );

      // Test with empty name
      expect(
        () => Exercise(
          id: 'test-id',
          name: '',
          category: 'Test Category',
        ),
        throwsA(isA<ArgumentError>()),
      );

      // Test with empty category
      expect(
        () => Exercise(
          id: 'test-id',
          name: 'Test Exercise',
          category: '',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Exercise should support equality comparison', () {
      // Arrange
      final exercise1 = Exercise(
        id: 'test-exercise-id',
        name: 'Bench Press',
        category: 'Chest',
      );

      final exercise2 = Exercise(
        id: 'test-exercise-id',
        name: 'Bench Press',
        category: 'Chest',
      );

      final exercise3 = Exercise(
        id: 'different-exercise-id',
        name: 'Bench Press',
        category: 'Chest',
      );

      // Assert
      expect(exercise1, equals(exercise2));
      expect(exercise1, isNot(equals(exercise3)));
    });

    test('Exercise should have correct toString representation', () {
      // Arrange
      final exercise = Exercise(
        id: 'test-exercise-id',
        name: 'Bench Press',
        category: 'Chest',
      );

      // Act
      final stringRepresentation = exercise.toString();

      // Assert
      expect(stringRepresentation, contains('Exercise'));
      expect(stringRepresentation, contains('test-exercise-id'));
      expect(stringRepresentation, contains('Bench Press'));
    });

    test('Exercise should trim whitespace from string fields', () {
      // Arrange
      final exercise = Exercise(
        id: 'test-exercise-id',
        name: '  Bench Press  ',
        category: '  Chest  ',
        description: '  Classic chest exercise  ',
        equipment: '  Barbell  ',
      );

      // Assert
      expect(exercise.name, equals('Bench Press'));
      expect(exercise.category, equals('Chest'));
      expect(exercise.description, equals('Classic chest exercise'));
      expect(exercise.equipment, equals('Barbell'));
    });

    test('Exercise should handle empty muscle groups list', () {
      // Arrange
      final exercise = Exercise(
        id: 'test-exercise-id',
        name: 'Bench Press',
        category: 'Chest',
        muscleGroups: [],
      );

      // Assert
      expect(exercise.muscleGroups, isEmpty);
    });

    test('Exercise should deduplicate muscle groups', () {
      // Arrange
      final exercise = Exercise(
        id: 'test-exercise-id',
        name: 'Bench Press',
        category: 'Chest',
        muscleGroups: ['Chest', 'Shoulders', 'Chest', 'Triceps', 'Shoulders'],
      );

      // Assert
      expect(exercise.muscleGroups, equals(['Chest', 'Shoulders', 'Triceps']));
    });

    group('Exercise Validation Tests', () {
      test('should validate exercise name length', () {
        // Test valid names
        expect(Exercise.isValidName('Bench Press'), isTrue);
        expect(Exercise.isValidName('Squat'), isTrue);
        expect(Exercise.isValidName('Deadlift'), isTrue);

        // Test invalid names
        expect(Exercise.isValidName(''), isFalse);
        expect(Exercise.isValidName(null), isFalse);
        expect(Exercise.isValidName('a' * 101), isFalse); // Too long
      });

      test('should validate exercise category', () {
        // Test valid categories
        expect(Exercise.isValidCategory('Chest'), isTrue);
        expect(Exercise.isValidCategory('Back'), isTrue);
        expect(Exercise.isValidCategory('Legs'), isTrue);

        // Test invalid categories
        expect(Exercise.isValidCategory(''), isFalse);
        expect(Exercise.isValidCategory(null), isFalse);
        expect(Exercise.isValidCategory('a' * 51), isFalse); // Too long
      });

      test('should validate difficulty levels', () {
        // Test valid difficulties
        expect(Exercise.isValidDifficulty('Beginner'), isTrue);
        expect(Exercise.isValidDifficulty('Intermediate'), isTrue);
        expect(Exercise.isValidDifficulty('Advanced'), isTrue);
        expect(Exercise.isValidDifficulty(null), isTrue); // Null is allowed

        // Test invalid difficulties
        expect(Exercise.isValidDifficulty(''), isFalse);
        expect(Exercise.isValidDifficulty('Expert'), isFalse); // Not in allowed list
      });

      test('should validate muscle groups', () {
        // Test valid muscle groups
        expect(Exercise.isValidMuscleGroups(['Chest']), isTrue);
        expect(Exercise.isValidMuscleGroups(['Chest', 'Shoulders']), isTrue);
        expect(Exercise.isValidMuscleGroups([]), isTrue); // Empty list is allowed
        expect(Exercise.isValidMuscleGroups(null), isTrue); // Null is allowed

        // Test invalid muscle groups
        expect(Exercise.isValidMuscleGroups(['']), isFalse);
        expect(Exercise.isValidMuscleGroups(['Invalid Muscle']), isFalse);
        expect(Exercise.isValidMuscleGroups(['a' * 31]), isFalse); // Too long
      });
    });

    group('Exercise Serialization Edge Cases', () {
      test('should handle missing optional fields in JSON', () {
        final json = {
          'id': 'test-exercise-id',
          'name': 'Bench Press',
          'category': 'Chest',
          // Optional fields are missing
        };

        final exercise = Exercise.fromJson(json);
        expect(exercise.description, isNull);
        expect(exercise.equipment, isNull);
        expect(exercise.muscleGroups, isEmpty);
        expect(exercise.difficulty, isNull);
        expect(exercise.instructions, isNull);
        expect(exercise.isActive, isTrue); // Default value
      });

      test('should handle empty muscle groups array in JSON', () {
        final json = {
          'id': 'test-exercise-id',
          'name': 'Bench Press',
          'category': 'Chest',
          'muscleGroups': [],
        };

        final exercise = Exercise.fromJson(json);
        expect(exercise.muscleGroups, isEmpty);
      });

      test('should handle invalid muscle groups in JSON', () {
        final json = {
          'id': 'test-exercise-id',
          'name': 'Bench Press',
          'category': 'Chest',
          'muscleGroups': ['Chest', 123, null], // Mixed types
        };

        final exercise = Exercise.fromJson(json);
        expect(exercise.muscleGroups, equals(['Chest'])); // Only valid strings
      });

      test('should handle invalid difficulty in JSON', () {
        final json = {
          'id': 'test-exercise-id',
          'name': 'Bench Press',
          'category': 'Chest',
          'difficulty': 'Invalid Difficulty',
        };

        final exercise = Exercise.fromJson(json);
        expect(exercise.difficulty, isNull); // Invalid difficulty should be null
      });
    });

    group('Exercise Business Logic Tests', () {
      test('should determine if exercise is compound or isolation', () {
        final compoundExercise = Exercise(
          id: 'test-id',
          name: 'Squat',
          category: 'Legs',
          muscleGroups: ['Quadriceps', 'Glutes', 'Hamstrings', 'Calves'],
        );

        final isolationExercise = Exercise(
          id: 'test-id-2',
          name: 'Bicep Curl',
          category: 'Arms',
          muscleGroups: ['Biceps'],
        );

        expect(compoundExercise.isCompound, isTrue);
        expect(isolationExercise.isCompound, isFalse);
      });

      test('should get primary muscle group', () {
        final exercise = Exercise(
          id: 'test-id',
          name: 'Bench Press',
          category: 'Chest',
          muscleGroups: ['Chest', 'Shoulders', 'Triceps'],
        );

        expect(exercise.primaryMuscleGroup, equals('Chest'));
      });

      test('should handle no muscle groups for primary muscle group', () {
        final exercise = Exercise(
          id: 'test-id',
          name: 'Cardio',
          category: 'Cardio',
          muscleGroups: [],
        );

        expect(exercise.primaryMuscleGroup, isNull);
      });

      test('should format exercise display name correctly', () {
        final exercise = Exercise(
          id: 'test-id',
          name: 'Bench Press',
          category: 'Chest',
          difficulty: 'Intermediate',
        );

        expect(exercise.displayName, equals('Bench Press (Intermediate)'));
      });

      test('should format display name without difficulty', () {
        final exercise = Exercise(
          id: 'test-id',
          name: 'Bench Press',
          category: 'Chest',
        );

        expect(exercise.displayName, equals('Bench Press'));
      });
    });
  });
}