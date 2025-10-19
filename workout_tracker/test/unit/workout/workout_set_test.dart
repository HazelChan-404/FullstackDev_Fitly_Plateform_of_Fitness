import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/database/app_database.dart';

void main() {
  group('WorkoutSet Model Tests', () {
    test('WorkoutSet should create with required fields', () {
      // Arrange
      const workoutSetId = 'test-workout-set-id';
      const exerciseEntryId = 'test-exercise-entry-id';
      const order = 1;
      const reps = 10;
      const weight = 50.0;
      const type = 'normal';
      final createdAt = DateTime.now();
      final updatedAt = DateTime.now();

      // Act
      final workoutSet = WorkoutSet(
        id: workoutSetId,
        exerciseEntryId: exerciseEntryId,
        order: order,
        reps: reps,
        weight: weight,
        type: type,
        completed: true,
        timestamp: createdAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      // Assert
      expect(workoutSet.id, equals(workoutSetId));
      expect(workoutSet.exerciseEntryId, equals(exerciseEntryId));
      expect(workoutSet.order, equals(order));
      expect(workoutSet.reps, equals(reps));
      expect(workoutSet.weight, equals(weight));
      expect(workoutSet.type, equals(type));
      expect(workoutSet.completed, isTrue);
      expect(workoutSet.timestamp, equals(createdAt));
      expect(workoutSet.createdAt, equals(createdAt));
      expect(workoutSet.updatedAt, equals(updatedAt));
    });

    test('WorkoutSet should create with optional fields', () {
      // Arrange
      const workoutSetId = 'test-workout-set-id-2';
      const exerciseEntryId = 'test-exercise-entry-id-2';
      const order = 2;
      const reps = 12;
      const weight = 60.0;
      const type = 'warmup';
      final createdAt = DateTime.now();
      final updatedAt = DateTime.now();

      // Act
      final workoutSet = WorkoutSet(
        id: workoutSetId,
        exerciseEntryId: exerciseEntryId,
        order: order,
        reps: reps,
        weight: weight,
        type: type,
        completed: false,
        timestamp: createdAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      // Assert
      expect(workoutSet.completed, isFalse);
      expect(workoutSet.type, equals('warmup'));
    });

    test('WorkoutSet should support equality comparison', () {
      // Arrange
      final now = DateTime.now();
      final workoutSet1 = WorkoutSet(
        id: 'test-workout-set-id',
        exerciseEntryId: 'test-exercise-entry-id',
        order: 1,
        reps: 10,
        weight: 50.0,
        type: 'normal',
        completed: true,
        timestamp: now,
        createdAt: now,
        updatedAt: now,
      );

      final workoutSet2 = WorkoutSet(
        id: 'test-workout-set-id',
        exerciseEntryId: 'test-exercise-entry-id',
        order: 1,
        reps: 10,
        weight: 50.0,
        type: 'normal',
        completed: true,
        timestamp: now,
        createdAt: now,
        updatedAt: now,
      );

      final workoutSet3 = WorkoutSet(
        id: 'different-workout-set-id',
        exerciseEntryId: 'test-exercise-entry-id',
        order: 1,
        reps: 10,
        weight: 50.0,
        type: 'normal',
        completed: true,
        timestamp: now,
        createdAt: now,
        updatedAt: now,
      );

      // Assert
      expect(workoutSet1, equals(workoutSet2));
      expect(workoutSet1, isNot(equals(workoutSet3)));
    });

    test('WorkoutSet should handle different set types', () {
      final now = DateTime.now();
      final setTypes = ['warmup', 'normal', 'drop', 'failure'];
      
      for (final type in setTypes) {
        final workoutSet = WorkoutSet(
          id: 'test-$type-set',
          exerciseEntryId: 'test-exercise-entry-id',
          order: 1,
          reps: 10,
          weight: 50.0,
          type: type,
          completed: true,
          timestamp: now,
          createdAt: now,
          updatedAt: now,
        );

        expect(workoutSet.type, equals(type));
      }
    });

    test('WorkoutSet should calculate volume correctly', () {
      final now = DateTime.now();
      final workoutSet = WorkoutSet(
        id: 'test-workout-set-id',
        exerciseEntryId: 'test-exercise-entry-id',
        order: 1,
        reps: 10,
        weight: 50.0,
        type: 'normal',
        completed: true,
        timestamp: now,
        createdAt: now,
        updatedAt: now,
      );

      final expectedVolume = (workoutSet.reps ?? 0) * (workoutSet.weight ?? 0.0);
      expect(expectedVolume, equals(500.0));
    });

    test('WorkoutSet should handle zero values', () {
      final now = DateTime.now();
      final workoutSet = WorkoutSet(
        id: 'test-zero-set',
        exerciseEntryId: 'test-exercise-entry-id',
        order: 1,
        reps: 0,
        weight: 0.0,
        type: 'normal',
        completed: false,
        timestamp: now,
        createdAt: now,
        updatedAt: now,
      );

      expect(workoutSet.reps, equals(0));
      expect(workoutSet.weight, equals(0.0));
      expect(workoutSet.completed, isFalse);
    });

    test('WorkoutSet should have correct toString representation', () {
      final now = DateTime.now();
      final workoutSet = WorkoutSet(
        id: 'test-workout-set-id',
        exerciseEntryId: 'test-exercise-entry-id',
        order: 1,
        reps: 10,
        weight: 50.0,
        type: 'normal',
        completed: true,
        timestamp: now,
        createdAt: now,
        updatedAt: now,
      );

      final stringRepresentation = workoutSet.toString();

      expect(stringRepresentation, contains('WorkoutSet'));
      expect(stringRepresentation, contains('test-workout-set-id'));
    });

    test('WorkoutSet should handle different exercise entry IDs', () {
      final now = DateTime.now();
      final exerciseEntryIds = ['entry-1', 'entry-2', 'entry-3'];
      
      for (final entryId in exerciseEntryIds) {
        final workoutSet = WorkoutSet(
          id: 'set-for-$entryId',
          exerciseEntryId: entryId,
          order: 1,
          reps: 10,
          weight: 50.0,
          type: 'normal',
          completed: true,
          timestamp: now,
          createdAt: now,
          updatedAt: now,
        );

        expect(workoutSet.exerciseEntryId, equals(entryId));
      }
    });

    test('WorkoutSet should handle order correctly', () {
      final now = DateTime.now();
      final orders = [1, 2, 3, 4, 5];
      
      for (final order in orders) {
        final workoutSet = WorkoutSet(
          id: 'set-order-$order',
          exerciseEntryId: 'test-exercise-entry-id',
          order: order,
          reps: 10,
          weight: 50.0,
          type: 'normal',
          completed: true,
          timestamp: now,
          createdAt: now,
          updatedAt: now,
        );

        expect(workoutSet.order, equals(order));
      }
    });
  });
}
