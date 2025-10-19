import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/database/daos.dart';
import 'package:matcher/matcher.dart' as matcher;

void main() {
  // Initialize Flutter test bindings for path_provider
  TestWidgetsFlutterBinding.ensureInitialized();
  group('ExerciseDao Tests', () {
    late AppDatabase database;
    late ExerciseDao exerciseDao;

    setUp(() async {
      // Create in-memory database for testing
      database = AppDatabase();
      exerciseDao = database.exerciseDao;
    });

    tearDown(() async {
      await database.close();
    });

    test('should insert and retrieve exercise', () async {
      // Arrange
      final exercise = ExercisesTableCompanion.insert(
        id: 'test-exercise',
        name: 'Test Exercise',
        category: 'strength',
        exerciseType: const Value('strength'),
        description: 'Test description',
        instructions: '["Step 1", "Step 2"]',
        muscleGroups: '["chest", "shoulders"]',
        images: '[]',
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      );

      // Act
      await exerciseDao.insertExercise(exercise);
      final retrievedExercise = await exerciseDao.getExerciseById('test-exercise');

      // Assert
      expect(retrievedExercise, matcher.isNotNull);
      expect(retrievedExercise!.name, equals('Test Exercise'));
      expect(retrievedExercise.category, equals('strength'));
    });

    test('should get all active exercises', () async {
      // Arrange
      await exerciseDao.insertExercise(ExercisesTableCompanion.insert(
        id: 'active-exercise',
        name: 'Active Exercise',
        category: 'strength',
        exerciseType: const Value('strength'),
        description: 'Active description',
        instructions: '["Step 1"]',
        muscleGroups: '["chest"]',
        images: '[]',
        isActive: const Value(true),
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      ));

      await exerciseDao.insertExercise(ExercisesTableCompanion.insert(
        id: 'inactive-exercise',
        name: 'Inactive Exercise',
        category: 'strength',
        exerciseType: const Value('strength'),
        description: 'Inactive description',
        instructions: '["Step 1"]',
        muscleGroups: '["chest"]',
        images: '[]',
        isActive: const Value(false),
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      ));

      // Act
      final activeExercises = await exerciseDao.getAllActiveExercises();

      // Assert
      expect(activeExercises.length, equals(1));
      expect(activeExercises.first.id, equals('active-exercise'));
    });

    test('should search exercises by name', () async {
      // Arrange
      await exerciseDao.insertExercise(ExercisesTableCompanion.insert(
        id: 'bench-press',
        name: 'Bench Press',
        category: 'strength',
        exerciseType: const Value('strength'),
        description: 'Chest exercise',
        instructions: '["Step 1"]',
        muscleGroups: '["chest"]',
        images: '[]',
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      ));

      await exerciseDao.insertExercise(ExercisesTableCompanion.insert(
        id: 'squat',
        name: 'Squat',
        category: 'strength',
        exerciseType: const Value('strength'),
        description: 'Leg exercise',
        instructions: '["Step 1"]',
        muscleGroups: '["legs"]',
        images: '[]',
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      ));

      // Act
      final searchResults = await exerciseDao.searchExercises('bench');

      // Assert
      expect(searchResults.length, equals(1));
      expect(searchResults.first.name, equals('Bench Press'));
    });

    test('should soft delete exercise', () async {
      // Arrange
      await exerciseDao.insertExercise(ExercisesTableCompanion.insert(
        id: 'test-exercise',
        name: 'Test Exercise',
        category: 'strength',
        exerciseType: const Value('strength'),
        description: 'Test description',
        instructions: '["Step 1"]',
        muscleGroups: '["chest"]',
        images: '[]',
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      ));

      // Act
      await exerciseDao.softDeleteExercise('test-exercise');
      final deletedExercise = await exerciseDao.getExerciseById('test-exercise');

      // Assert
      expect(deletedExercise, matcher.isNotNull);
      expect(deletedExercise!.isActive, isFalse);
    });

    test('should update exercise', () async {
      // Arrange
      await exerciseDao.insertExercise(ExercisesTableCompanion.insert(
        id: 'test-exercise',
        name: 'Test Exercise',
        category: 'strength',
        exerciseType: const Value('strength'),
        description: 'Test description',
        instructions: '["Step 1"]',
        muscleGroups: '["chest"]',
        images: '[]',
        createdAt: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      ));

      final updatedExercise = ExercisesTableCompanion(
        id: const Value('test-exercise'),
        name: const Value('Updated Exercise'),
        description: const Value('Updated description'),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch ~/ 1000),
      );

      // Act
      await exerciseDao.updateExercise(updatedExercise);
      final retrievedExercise = await exerciseDao.getExerciseById('test-exercise');

      // Assert
      expect(retrievedExercise, matcher.isNotNull);
      expect(retrievedExercise!.name, equals('Updated Exercise'));
      expect(retrievedExercise.description, equals('Updated description'));
    });
  });
}
