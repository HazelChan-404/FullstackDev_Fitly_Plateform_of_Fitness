import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/database/app_database.dart';

void main() {
  group('Workout Model Tests', () {
    test('Workout should create with required fields', () {
      // Arrange
      const workoutId = 'test-workout-id';
      const name = 'Morning Workout';
      final startTime = DateTime.now();
      final userId = 'test-user';

      // Act
      final workout = Workout(
        id: workoutId,
        name: name,
        userId: userId,
        startTime: startTime,
        status: 'active',
        createdAt: startTime,
        updatedAt: startTime,
      );

      // Assert
      expect(workout.id, equals(workoutId));
      expect(workout.name, equals(name));
      expect(workout.userId, equals(userId));
      expect(workout.startTime, equals(startTime));
      expect(workout.status, equals('active'));
      expect(workout.endTime, isNull);
      expect(workout.notes, isNull);
      expect(workout.totalVolume, equals(0));
      expect(workout.totalExercises, equals(0));
      expect(workout.totalSets, equals(0));
      expect(workout.duration, isNull);
      expect(workout.createdAt, isNotNull);
      expect(workout.updatedAt, isNotNull);
    });

    test('Workout should create with optional fields', () {
      // Arrange
      const workoutId = 'test-workout-id';
      const name = 'Morning Workout';
      final startTime = DateTime.now();
      final endTime = startTime.add(const Duration(minutes: 45));
      final userId = 'test-user';
      const notes = 'Felt great today!';
      const totalVolume = 1000.0;
      const totalExercises = 5;
      const totalSets = 15;
      const duration = 2700; // 45 minutes in seconds

      // Act
      final workout = Workout(
        id: workoutId,
        name: name,
        userId: userId,
        startTime: startTime,
        endTime: endTime,
        status: 'completed',
        notes: notes,
        totalVolume: totalVolume,
        totalExercises: totalExercises,
        totalSets: totalSets,
        duration: duration,
        createdAt: startTime,
        updatedAt: startTime,
      );

      // Assert
      expect(workout.endTime, equals(endTime));
      expect(workout.status, equals('completed'));
      expect(workout.notes, equals(notes));
      expect(workout.totalVolume, equals(totalVolume));
      expect(workout.totalExercises, equals(totalExercises));
      expect(workout.totalSets, equals(totalSets));
      expect(workout.duration, equals(duration));
    });

    test('Workout should support equality comparison', () {
      // Arrange
      final workout1 = Workout(
        id: 'test-workout-id',
        name: 'Morning Workout',
        userId: 'test-user',
        startTime: DateTime(2023, 1, 1),
        status: 'active',
        createdAt: DateTime(2023, 1, 1),
        updatedAt: DateTime(2023, 1, 1),
      );

      final workout2 = Workout(
        id: 'test-workout-id',
        name: 'Morning Workout',
        userId: 'test-user',
        startTime: DateTime(2023, 1, 1),
        status: 'active',
        createdAt: DateTime(2023, 1, 1),
        updatedAt: DateTime(2023, 1, 1),
      );

      final workout3 = Workout(
        id: 'different-workout-id',
        name: 'Morning Workout',
        userId: 'test-user',
        startTime: DateTime(2023, 1, 1),
        status: 'active',
        createdAt: DateTime(2023, 1, 1),
        updatedAt: DateTime(2023, 1, 1),
      );

      // Assert
      expect(workout1, equals(workout2));
      expect(workout1, isNot(equals(workout3)));
    });

    test('Workout should have correct toString representation', () {
      // Arrange
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Morning Workout',
        userId: 'test-user',
        startTime: DateTime(2023, 1, 1),
        status: 'active',
        createdAt: DateTime(2023, 1, 1),
        updatedAt: DateTime(2023, 1, 1),
      );

      // Act
      final stringRepresentation = workout.toString();

      // Assert
      expect(stringRepresentation, contains('Workout'));
      expect(stringRepresentation, contains('test-workout-id'));
      expect(stringRepresentation, contains('Morning Workout'));
    });

    test('Workout should handle different status values', () {
      final statuses = ['active', 'completed', 'paused', 'discarded'];
      
      for (final status in statuses) {
        final workout = Workout(
          id: 'test-workout-id-$status',
          name: 'Test Workout $status',
          userId: 'test-user',
          startTime: DateTime.now(),
          status: status,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(workout.status, equals(status));
      }
    });

    test('Workout should calculate duration from start and end times', () {
      // Arrange
      final startTime = DateTime.now();
      final endTime = startTime.add(const Duration(minutes: 45, seconds: 30));

      // Act
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Test Workout',
        userId: 'test-user',
        startTime: startTime,
        endTime: endTime,
        status: 'completed',
        createdAt: startTime,
        updatedAt: endTime,
      );

      // Assert
      expect(workout.endTime, equals(endTime));
      expect(workout.endTime!.difference(workout.startTime), equals(const Duration(minutes: 45, seconds: 30)));
    });

    test('Workout should handle null end time for active workouts', () {
      // Arrange
      final startTime = DateTime.now();

      // Act
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Active Workout',
        userId: 'test-user',
        startTime: startTime,
        status: 'active',
        createdAt: startTime,
        updatedAt: startTime,
      );

      // Assert
      expect(workout.endTime, isNull);
      expect(workout.status, equals('active'));
    });

    test('Workout should track workout metrics', () {
      // Arrange
      final startTime = DateTime.now();

      // Act
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Heavy Workout',
        userId: 'test-user',
        startTime: startTime,
        status: 'completed',
        totalVolume: 2500.5,
        totalExercises: 8,
        totalSets: 24,
        duration: 3600, // 1 hour
        createdAt: startTime,
        updatedAt: startTime.add(const Duration(hours: 1)),
      );

      // Assert
      expect(workout.totalVolume, equals(2500.5));
      expect(workout.totalExercises, equals(8));
      expect(workout.totalSets, equals(24));
      expect(workout.duration, equals(3600));
    });

    test('Workout should handle notes correctly', () {
      // Arrange
      final startTime = DateTime.now();
      const notes = 'Great workout! Pushed hard on squats.';

      // Act
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Leg Day',
        userId: 'test-user',
        startTime: startTime,
        status: 'completed',
        notes: notes,
        createdAt: startTime,
        updatedAt: startTime,
      );

      // Assert
      expect(workout.notes, equals(notes));
    });

    test('Workout should handle null notes', () {
      // Arrange
      final startTime = DateTime.now();

      // Act
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Quick Workout',
        userId: 'test-user',
        startTime: startTime,
        status: 'active',
        createdAt: startTime,
        updatedAt: startTime,
      );

      // Assert
      expect(workout.notes, isNull);
    });

    test('Workout should validate required fields', () {
      // Test with empty ID
      expect(
        () => Workout(
          id: '',
          name: 'Test Workout',
          userId: 'test-user',
          startTime: DateTime.now(),
          status: 'active',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        throwsA(isA<ArgumentError>()),
      );

      // Test with empty name
      expect(
        () => Workout(
          id: 'test-id',
          name: '',
          userId: 'test-user',
          startTime: DateTime.now(),
          status: 'active',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        throwsA(isA<ArgumentError>()),
      );

      // Test with empty userId
      expect(
        () => Workout(
          id: 'test-id',
          name: 'Test Workout',
          userId: '',
          startTime: DateTime.now(),
          status: 'active',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Workout should handle different user IDs', () {
      final userIds = ['user1', 'user2', 'user123', 'user-with-dash'];
      
      for (final userId in userIds) {
        final workout = Workout(
          id: 'workout-for-$userId',
          name: 'Workout for $userId',
          userId: userId,
          startTime: DateTime.now(),
          status: 'active',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(workout.userId, equals(userId));
      }
    });

    test('Workout should handle creation and update timestamps', () {
      // Arrange
      final createdAt = DateTime.now().subtract(const Duration(minutes: 5));
      final updatedAt = DateTime.now();

      // Act
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Timestamp Test Workout',
        userId: 'test-user',
        startTime: createdAt,
        status: 'active',
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      // Assert
      expect(workout.createdAt, equals(createdAt));
      expect(workout.updatedAt, equals(updatedAt));
      expect(workout.updatedAt.isAfter(workout.createdAt), isTrue);
    });

    group('Workout Status Validation', () {
      test('should accept valid workout statuses', () {
        final validStatuses = ['active', 'completed', 'paused', 'discarded'];
        
        for (final status in validStatuses) {
          final workout = Workout(
            id: 'test-$status-workout',
            name: 'Test $status Workout',
            userId: 'test-user',
            startTime: DateTime.now(),
            status: status,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          expect(workout.status, equals(status));
        }
      });
    });

    group('Workout Metrics Validation', () {
      test('should handle zero metrics', () {
        final workout = Workout(
          id: 'test-zero-workout',
          name: 'Zero Metrics Workout',
          userId: 'test-user',
          startTime: DateTime.now(),
          status: 'completed',
          totalVolume: 0.0,
          totalExercises: 0,
          totalSets: 0,
          duration: 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(workout.totalVolume, equals(0.0));
        expect(workout.totalExercises, equals(0));
        expect(workout.totalSets, equals(0));
        expect(workout.duration, equals(0));
      });

      test('should handle large metrics', () {
        final workout = Workout(
          id: 'test-large-workout',
          name: 'Large Metrics Workout',
          userId: 'test-user',
          startTime: DateTime.now(),
          status: 'completed',
          totalVolume: 999999.9,
          totalExercises: 999,
          totalSets: 9999,
          duration: 86400, // 24 hours
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        expect(workout.totalVolume, equals(999999.9));
        expect(workout.totalExercises, equals(999));
        expect(workout.totalSets, equals(9999));
        expect(workout.duration, equals(86400));
      });
    });
  });
}
