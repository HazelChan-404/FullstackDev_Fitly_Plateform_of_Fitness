import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/workout.dart';
import 'package:workout_tracker/models/exercise_entry.dart';

void main() {
  group('Workout Model Tests', () {
    test('Workout should create with required fields', () {
      // Arrange
      const workoutId = 'test-workout-id';
      const name = 'Morning Workout';
      final date = DateTime.now();

      // Act
      final workout = Workout(
        id: workoutId,
        name: name,
        date: date,
      );

      // Assert
      expect(workout.id, equals(workoutId));
      expect(workout.name, equals(name));
      expect(workout.date, equals(date));
      expect(workout.duration, isNull);
      expect(workout.notes, isNull);
      expect(workout.createdAt, isNotNull);
      expect(workout.updatedAt, isNotNull);
      expect(workout.isCompleted, isFalse);
      expect(workout.needsSync, isFalse);
    });

    test('Workout should create with optional fields', () {
      // Arrange
      const workoutId = 'test-workout-id';
      const name = 'Morning Workout';
      final date = DateTime.now();
      final duration = const Duration(minutes: 45);
      const notes = 'Felt great today!';
      final createdAt = DateTime.now().subtract(const Duration(days: 1));
      final updatedAt = DateTime.now();

      // Act
      final workout = Workout(
        id: workoutId,
        name: name,
        date: date,
        duration: duration,
        notes: notes,
        createdAt: createdAt,
        updatedAt: updatedAt,
        isCompleted: true,
        needsSync: true,
      );

      // Assert
      expect(workout.duration, equals(duration));
      expect(workout.notes, equals(notes));
      expect(workout.createdAt, equals(createdAt));
      expect(workout.updatedAt, equals(updatedAt));
      expect(workout.isCompleted, isTrue);
      expect(workout.needsSync, isTrue);
    });

    test('Workout should copy with updated values', () {
      // Arrange
      final originalWorkout = Workout(
        id: 'test-workout-id',
        name: 'Morning Workout',
        date: DateTime.now(),
      );

      // Act
      final updatedWorkout = originalWorkout.copyWith(
        name: 'Updated Workout',
        duration: const Duration(minutes: 60),
        isCompleted: true,
      );

      // Assert
      expect(updatedWorkout.id, equals(originalWorkout.id));
      expect(updatedWorkout.name, equals('Updated Workout'));
      expect(updatedWorkout.duration, equals(const Duration(minutes: 60)));
      expect(updatedWorkout.isCompleted, isTrue);
      expect(updatedWorkout.updatedAt.isAfter(originalWorkout.updatedAt), isTrue);
    });

    test('Workout should serialize to JSON correctly', () {
      // Arrange
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Morning Workout',
        date: DateTime(2023, 1, 1),
        duration: const Duration(minutes: 45),
        notes: 'Felt great today!',
        isCompleted: true,
        needsSync: false,
      );

      // Act
      final json = workout.toJson();

      // Assert
      expect(json['id'], equals('test-workout-id'));
      expect(json['name'], equals('Morning Workout'));
      expect(json['date'], equals('2023-01-01T00:00:00.000Z'));
      expect(json['duration'], equals(45 * 60)); // Duration in seconds
      expect(json['notes'], equals('Felt great today!'));
      expect(json['isCompleted'], isTrue);
      expect(json['needsSync'], isFalse);
      expect(json['createdAt'], isA<String>());
      expect(json['updatedAt'], isA<String>());
    });

    test('Workout should deserialize from JSON correctly', () {
      // Arrange
      final json = {
        'id': 'test-workout-id',
        'name': 'Morning Workout',
        'date': '2023-01-01T00:00:00.000Z',
        'duration': 2700, // 45 minutes in seconds
        'notes': 'Felt great today!',
        'isCompleted': true,
        'needsSync': false,
        'createdAt': '2023-01-01T00:00:00.000Z',
        'updatedAt': '2023-01-01T00:00:00.000Z',
      };

      // Act
      final workout = Workout.fromJson(json);

      // Assert
      expect(workout.id, equals('test-workout-id'));
      expect(workout.name, equals('Morning Workout'));
      expect(workout.date, equals(DateTime(2023, 1, 1)));
      expect(workout.duration, equals(const Duration(minutes: 45)));
      expect(workout.notes, equals('Felt great today!'));
      expect(workout.isCompleted, isTrue);
      expect(workout.needsSync, isFalse);
    });

    test('Workout should handle partial JSON data', () {
      // Arrange
      final json = {
        'id': 'test-workout-id',
        'name': 'Morning Workout',
        'date': '2023-01-01T00:00:00.000Z',
      };

      // Act
      final workout = Workout.fromJson(json);

      // Assert
      expect(workout.id, equals('test-workout-id'));
      expect(workout.name, equals('Morning Workout'));
      expect(workout.date, equals(DateTime(2023, 1, 1)));
      expect(workout.duration, isNull);
      expect(workout.notes, isNull);
      expect(workout.isCompleted, isFalse); // Default value
      expect(workout.needsSync, isFalse); // Default value
    });

    test('Workout should validate required fields', () {
      // Test with empty ID
      expect(
        () => Workout(
          id: '',
          name: 'Test Workout',
          date: DateTime.now(),
        ),
        throwsA(isA<ArgumentError>()),
      );

      // Test with empty name
      expect(
        () => Workout(
          id: 'test-id',
          name: '',
          date: DateTime.now(),
        ),
        throwsA(isA<ArgumentError>()),
      );

      // Test with null date
      expect(
        () => Workout(
          id: 'test-id',
          name: 'Test Workout',
          date: null!,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Workout should format duration correctly', () {
      // Arrange
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Test Workout',
        date: DateTime.now(),
        duration: const Duration(minutes: 45, seconds: 30),
      );

      // Act
      final durationString = workout.durationString;

      // Assert
      expect(durationString, equals('45:30'));
    });

    test('Workout should handle null duration', () {
      // Arrange
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Test Workout',
        date: DateTime.now(),
      );

      // Act
      final durationString = workout.durationString;

      // Assert
      expect(durationString, equals('--:--'));
    });

    test('Workout should calculate total volume correctly', () {
      // Arrange
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Test Workout',
        date: DateTime.now(),
      );

      // Act - This would require ExerciseEntry mock or real implementation
      final totalVolume = workout.totalVolume;

      // Assert
      expect(totalVolume, equals(0)); // Default implementation
    });

    test('Workout should count exercises correctly', () {
      // Arrange
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Test Workout',
        date: DateTime.now(),
      );

      // Act
      final exerciseCount = workout.exerciseCount;

      // Assert
      expect(exerciseCount, equals(0)); // Default implementation
    });

    test('Workout should support equality comparison', () {
      // Arrange
      final workout1 = Workout(
        id: 'test-workout-id',
        name: 'Morning Workout',
        date: DateTime(2023, 1, 1),
      );

      final workout2 = Workout(
        id: 'test-workout-id',
        name: 'Morning Workout',
        date: DateTime(2023, 1, 1),
      );

      final workout3 = Workout(
        id: 'different-workout-id',
        name: 'Morning Workout',
        date: DateTime(2023, 1, 1),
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
        date: DateTime(2023, 1, 1),
      );

      // Act
      final stringRepresentation = workout.toString();

      // Assert
      expect(stringRepresentation, contains('Workout'));
      expect(stringRepresentation, contains('test-workout-id'));
      expect(stringRepresentation, contains('Morning Workout'));
    });

    test('Workout should trim name whitespace', () {
      // Arrange
      final workout = Workout(
        id: 'test-workout-id',
        name: '  Morning Workout  ',
        date: DateTime.now(),
      );

      // Assert
      expect(workout.name, equals('Morning Workout'));
    });

    test('Workout should handle future dates', () {
      // Arrange
      final futureDate = DateTime.now().add(const Duration(days: 1));

      // Act
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Future Workout',
        date: futureDate,
      );

      // Assert
      expect(workout.date, equals(futureDate));
    });

    test('Workout should calculate workout age correctly', () {
      // Arrange
      final pastDate = DateTime.now().subtract(const Duration(days: 2));
      final workout = Workout(
        id: 'test-workout-id',
        name: 'Past Workout',
        date: pastDate,
      );

      // Act
      final age = workout.age;

      // Assert
      expect(age, isNotNull);
      expect(age.inDays, greaterThanOrEqualTo(2));
    });

    group('Workout Validation Tests', () {
      test('should validate workout name length', () {
        // Test valid names
        expect(Workout.isValidName('Leg Day'), isTrue);
        expect(Workout.isValidName('Upper Body Strength'), isTrue);
        expect(Workout.isValidName('Cardio Blast'), isTrue);

        // Test invalid names
        expect(Workout.isValidName(''), isFalse);
        expect(Workout.isValidName(null), isFalse);
        expect(Workout.isValidName('a' * 101), isFalse); // Too long
      });

      test('should validate workout date', () {
        // Test valid dates
        expect(Workout.isValidDate(DateTime.now()), isTrue);
        expect(Workout.isValidDate(DateTime.now().subtract(const Duration(days: 1))), isTrue);
        expect(Workout.isValidDate(DateTime.now().add(const Duration(days: 1))), isTrue);

        // Test invalid dates
        expect(Workout.isValidDate(null), isFalse);
      });

      test('should validate workout duration', () {
        // Test valid durations
        expect(Workout.isValidDuration(const Duration(minutes: 30)), isTrue);
        expect(Workout.isValidDuration(const Duration(hours: 1)), isTrue);
        expect(Workout.isValidDuration(null), isTrue); // Null is allowed

        // Test invalid durations
        expect(Workout.isValidDuration(const Duration(seconds: -1)), isFalse);
        expect(Workout.isValidDuration(const Duration(hours: 24)), isFalse); // Too long
      });
    });

    group('Workout Serialization Edge Cases', () {
      test('should handle missing duration in JSON', () {
        final json = {
          'id': 'test-workout-id',
          'name': 'Morning Workout',
          'date': '2023-01-01T00:00:00.000Z',
          // duration is missing
        };

        final workout = Workout.fromJson(json);
        expect(workout.duration, isNull);
      });

      test('should handle invalid duration in JSON', () {
        final json = {
          'id': 'test-workout-id',
          'name': 'Morning Workout',
          'date': '2023-01-01T00:00:00.000Z',
          'duration': -1, // Invalid negative duration
        };

        final workout = Workout.fromJson(json);
        expect(workout.duration, isNull);
      });

      test('should handle invalid date format in JSON', () {
        final json = {
          'id': 'test-workout-id',
          'name': 'Morning Workout',
          'date': 'invalid-date',
        };

        expect(
          () => Workout.fromJson(json),
          throwsA(isA<FormatException>()),
        );
      });
    });
  });
}