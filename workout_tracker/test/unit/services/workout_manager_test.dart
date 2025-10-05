import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:workout_tracker/services/workout_manager.dart';
import 'package:workout_tracker/database/app_database.dart';

import 'workout_manager_test.mocks.dart';

@GenerateMocks([AppDatabase])
void main() {
  group('Workout Manager Tests', () {
    late WorkoutManager workoutManager;
    late MockAppDatabase mockDatabase;

    setUp(() {
      mockDatabase = MockAppDatabase();
      workoutManager = WorkoutManager(database: mockDatabase);
    });

    tearDown(() {
      workoutManager.dispose();
    });

    group('Workout Creation Tests', () {
      test('should create new workout successfully', () async {
        // Arrange
        const workoutName = 'Morning Workout';
        final workoutDate = DateTime.now();
        final expectedWorkout = Workout(
          id: anyNamed('id'),
          name: workoutName,
          date: workoutDate,
        );

        when(mockDatabase.into(any)).thenReturn(mockInto);
        when(mockInto.insertReturning(any)).thenAnswer((_) async => expectedWorkout);

        // Act
        final workout = await workoutManager.createWorkout(
          name: workoutName,
          date: workoutDate,
        );

        // Assert
        expect(workout.name, equals(workoutName));
        expect(workout.date, equals(workoutDate));
        verify(mockDatabase.into(any)).called(1);
        verify(mockInto.insertReturning(any)).called(1);
      });

      test('should handle empty workout name', () async {
        // Act & Assert
        expect(
          () async => await workoutManager.createWorkout(name: '', date: DateTime.now()),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('should auto-generate workout name if not provided', () async {
        // Arrange
        final workoutDate = DateTime.now();
        final expectedWorkout = Workout(
          id: anyNamed('id'),
          name: anyNamed('name'),
          date: workoutDate,
        );

        when(mockDatabase.into(any)).thenReturn(mockInto);
        when(mockInto.insertReturning(any)).thenAnswer((_) async => expectedWorkout);

        // Act
        final workout = await workoutManager.createWorkout(date: workoutDate);

        // Assert
        expect(workout.name, isNotEmpty);
        expect(workout.date, equals(workoutDate));
      });
    });

    group('Active Workout Management Tests', () {
      test('should start workout session', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );

        // Act
        await workoutManager.startWorkout(workout);

        // Assert
        expect(workoutManager.activeWorkout, equals(workout));
        expect(workoutManager.isWorkoutActive, isTrue);
        expect(workoutManager.workoutStartTime, isNotNull);
      });

      test('should stop workout session', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );
        await workoutManager.startWorkout(workout);

        // Act
        final duration = await workoutManager.stopWorkout();

        // Assert
        expect(workoutManager.isWorkoutActive, isFalse);
        expect(workoutManager.activeWorkout, isNull);
        expect(duration, isNotNull);
        expect(duration.inSeconds, greaterThan(0));
      });

      test('should handle stopping workout without active session', () async {
        // Act & Assert
        expect(
          () async => await workoutManager.stopWorkout(),
          throwsA(isA<StateError>()),
        );
      });
    });

    group('Exercise Entry Management Tests', () {
      test('should add exercise to active workout', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );
        final exercise = Exercise(
          id: 'test-exercise-id',
          name: 'Bench Press',
          category: 'Chest',
        );

        await workoutManager.startWorkout(workout);

        when(mockDatabase.into(any)).thenReturn(mockInto);
        when(mockInto.insertReturning(any)).thenAnswer((_) async => ExerciseEntry(
          id: 'test-entry-id',
          workoutId: workout.id,
          exerciseId: exercise.id,
        ));

        // Act
        final entry = await workoutManager.addExercise(
          exerciseId: exercise.id,
          sets: [],
        );

        // Assert
        expect(entry.workoutId, equals(workout.id));
        expect(entry.exerciseId, equals(exercise.id));
        verify(mockDatabase.into(any)).called(1);
      });

      test('should handle adding exercise without active workout', () async {
        // Act & Assert
        expect(
          () async => await workoutManager.addExercise(
            exerciseId: 'test-exercise-id',
            sets: [],
          ),
          throwsA(isA<StateError>()),
        );
      });

      test('should update exercise entry', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );
        await workoutManager.startWorkout(workout);

        final entry = ExerciseEntry(
          id: 'test-entry-id',
          workoutId: workout.id,
          exerciseId: 'test-exercise-id',
        );

        final updatedSets = [
          WorkoutSet(
            id: 'set-1',
            exerciseEntryId: entry.id,
            reps: 10,
            weight: 50.0,
          ),
        ];

        when(mockDatabase.update(any)).thenReturn(mockUpdate);
        when(mockUpdate.replace(any)).thenAnswer((_) async {});

        // Act
        await workoutManager.updateExerciseEntry(
          entryId: entry.id,
          sets: updatedSets,
        );

        // Assert
        verify(mockDatabase.update(any)).called(1);
        verify(mockUpdate.replace(any)).called(1);
      });

      test('should remove exercise from workout', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );
        await workoutManager.startWorkout(workout);

        when(mockDatabase.delete(any)).thenReturn(mockDelete);
        when(mockDelete.go()).thenAnswer((_) async => 1);

        // Act
        await workoutManager.removeExercise('test-entry-id');

        // Assert
        verify(mockDatabase.delete(any)).called(1);
        verify(mockDelete.go()).called(1);
      });
    });

    group('Workout Auto-Save Tests', () {
      test('should auto-save workout periodically', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );
        await workoutManager.startWorkout(workout);

        // Mock periodic save
        when(mockDatabase.update(any)).thenReturn(mockUpdate);
        when(mockUpdate.replace(any)).thenAnswer((_) async {});

        // Act
        await workoutManager.performAutoSave();

        // Assert
        verify(mockDatabase.update(any)).called(1);
        verify(mockUpdate.replace(any)).called(1);
      });

      test('should not auto-save when no active workout', () async {
        // Act
        await workoutManager.performAutoSave();

        // Assert
        verifyNever(mockDatabase.update(any));
      });
    });

    group('Workout History Tests', () {
      test('should get workout history', () async {
        // Arrange
        final mockWorkouts = [
          Workout(
            id: '1',
            name: 'Workout 1',
            date: DateTime.now().subtract(const Duration(days: 1)),
          ),
          Workout(
            id: '2',
            name: 'Workout 2',
            date: DateTime.now().subtract(const Duration(days: 2)),
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockWorkouts);

        // Act
        final history = await workoutManager.getWorkoutHistory(limit: 10);

        // Assert
        expect(history.length, equals(2));
        expect(history.first.name, equals('Workout 1'));
        verify(mockDatabase.select(any)).called(1);
      });

      test('should get workouts by date range', () async {
        // Arrange
        final startDate = DateTime.now().subtract(const Duration(days: 7));
        final endDate = DateTime.now();
        final mockWorkouts = [
          Workout(
            id: '1',
            name: 'Workout 1',
            date: DateTime.now().subtract(const Duration(days: 3)),
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockWorkouts);

        // Act
        final workouts = await workoutManager.getWorkoutsByDateRange(
          startDate,
          endDate,
        );

        // Assert
        expect(workouts.length, equals(1));
        expect(workouts.first.date, isAfter(startDate));
        expect(workouts.first.date, isBefore(endDate));
      });
    });

    group('Workout Deletion Tests', () {
      test('should delete workout successfully', () async {
        // Arrange
        const workoutId = 'test-workout-id';

        when(mockDatabase.delete(any)).thenReturn(mockDelete);
        when(mockDelete.go()).thenAnswer((_) async => 1);

        // Act
        await workoutManager.deleteWorkout(workoutId);

        // Assert
        verify(mockDatabase.delete(any)).called(1);
        verify(mockDelete.go()).called(1);
      });

      test('should handle deleting non-existent workout', () async {
        // Arrange
        const workoutId = 'non-existent-id';

        when(mockDatabase.delete(any)).thenReturn(mockDelete);
        when(mockDelete.go()).thenAnswer((_) async => 0);

        // Act
        await workoutManager.deleteWorkout(workoutId);

        // Assert
        verify(mockDatabase.delete(any)).called(1);
        verify(mockDelete.go()).called(1);
      });
    });

    group('Error Handling Tests', () {
      test('should handle database errors during workout creation', () async {
        // Arrange
        when(mockDatabase.into(any)).thenReturn(mockInto);
        when(mockInto.insertReturning(any)).thenThrow(Exception('Database error'));

        // Act & Assert
        expect(
          () async => await workoutManager.createWorkout(
            name: 'Test Workout',
            date: DateTime.now(),
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('should handle database errors during exercise addition', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );
        await workoutManager.startWorkout(workout);

        when(mockDatabase.into(any)).thenReturn(mockInto);
        when(mockInto.insertReturning(any)).thenThrow(Exception('Database error'));

        // Act & Assert
        expect(
          () async => await workoutManager.addExercise(
            exerciseId: 'test-exercise-id',
            sets: [],
          ),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('Workout State Management Tests', () {
      test('should maintain workout state correctly', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );

        // Act
        await workoutManager.startWorkout(workout);
        expect(workoutManager.isWorkoutActive, isTrue);

        await workoutManager.pauseWorkout();
        expect(workoutManager.isWorkoutPaused, isTrue);

        await workoutManager.resumeWorkout();
        expect(workoutManager.isWorkoutPaused, isFalse);

        await workoutManager.stopWorkout();
        expect(workoutManager.isWorkoutActive, isFalse);
      });

      test('should handle pausing non-active workout', () async {
        // Act & Assert
        expect(
          () async => await workoutManager.pauseWorkout(),
          throwsA(isA<StateError>()),
        );
      });

      test('should handle resuming non-paused workout', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );
        await workoutManager.startWorkout(workout);

        // Act & Assert
        expect(
          () async => await workoutManager.resumeWorkout(),
          throwsA(isA<StateError>()),
        );
      });
    });

    group('Workout Completion Tests', () {
      test('should complete workout with summary', () async {
        // Arrange
        final workout = Workout(
          id: 'test-workout-id',
          name: 'Test Workout',
          date: DateTime.now(),
        );
        await workoutManager.startWorkout(workout);

        when(mockDatabase.update(any)).thenReturn(mockUpdate);
        when(mockUpdate.replace(any)).thenAnswer((_) async {});

        // Act
        final summary = await workoutManager.completeWorkout();

        // Assert
        expect(summary.workoutId, equals(workout.id));
        expect(summary.duration.inSeconds, greaterThan(0));
        expect(summary.exerciseCount, greaterThanOrEqualTo(0));
        expect(workoutManager.isWorkoutActive, isFalse);
      });
    });
  });
}

// Mock objects for testing
final mockInto = MockInto();
final mockUpdate = MockUpdate();
final mockDelete = MockDelete();
final mockSelect = MockSelect();