import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:workout_tracker/services/statistics_service.dart';
import 'package:workout_tracker/database/app_database.dart';

import 'statistics_service_test.mocks.dart';

@GenerateMocks([AppDatabase])
void main() {
  group('Statistics Service Tests', () {
    late StatisticsService statisticsService;
    late MockAppDatabase mockDatabase;

    setUp(() {
      mockDatabase = MockAppDatabase();
      statisticsService = StatisticsService(database: mockDatabase);
    });

    tearDown(() {
      statisticsService.dispose();
    });

    group('Workout Statistics Tests', () {
      test('should calculate total workouts correctly', () async {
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

        // Mock database query
        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockWorkouts);

        // Act
        final totalWorkouts = await statisticsService.getTotalWorkouts();

        // Assert
        expect(totalWorkouts, equals(2));
        verify(mockDatabase.select(any)).called(1);
      });

      test('should calculate workouts in date range correctly', () async {
        // Arrange
        final startDate = DateTime.now().subtract(const Duration(days: 7));
        final endDate = DateTime.now();
        final mockWorkouts = [
          Workout(
            id: '1',
            name: 'Workout 1',
            date: DateTime.now().subtract(const Duration(days: 3)),
          ),
          Workout(
            id: '2',
            name: 'Workout 2',
            date: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ];

        // Mock database query with date filter
        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockWorkouts);

        // Act
        final workoutsInRange = await statisticsService.getWorkoutsInRange(
          startDate,
          endDate,
        );

        // Assert
        expect(workoutsInRange, equals(2));
      });

      test('should return zero when no workouts found', () async {
        // Arrange
        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => []);

        // Act
        final totalWorkouts = await statisticsService.getTotalWorkouts();

        // Assert
        expect(totalWorkouts, equals(0));
      });
    });

    group('Personal Records Tests', () {
      test('should calculate personal records correctly', () async {
        // Arrange
        final mockExercises = [
          Exercise(
            id: '1',
            name: 'Bench Press',
            category: 'Chest',
          ),
          Exercise(
            id: '2',
            name: 'Squat',
            category: 'Legs',
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockExercises);

        // Act
        final personalRecords = await statisticsService.getPersonalRecords();

        // Assert
        expect(personalRecords, isA<Map<String, dynamic>>());
        verify(mockDatabase.select(any)).called(1);
      });

      test('should handle empty exercise list gracefully', () async {
        // Arrange
        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => []);

        // Act
        final personalRecords = await statisticsService.getPersonalRecords();

        // Assert
        expect(personalRecords, isEmpty);
      });
    });

    group('Performance Trends Tests', () {
      test('should calculate weekly workout frequency', () async {
        // Arrange
        final now = DateTime.now();
        final mockWorkouts = [
          Workout(
            id: '1',
            name: 'Workout 1',
            date: now.subtract(const Duration(days: 1)),
          ),
          Workout(
            id: '2',
            name: 'Workout 2',
            date: now.subtract(const Duration(days: 3)),
          ),
          Workout(
            id: '3',
            name: 'Workout 3',
            date: now.subtract(const Duration(days: 6)),
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockWorkouts);

        // Act
        final weeklyFrequency = await statisticsService.getWeeklyWorkoutFrequency();

        // Assert
        expect(weeklyFrequency, equals(3));
      });

      test('should calculate monthly workout volume', () async {
        // Arrange
        final now = DateTime.now();
        final mockWorkouts = [
          Workout(
            id: '1',
            name: 'Workout 1',
            date: now.subtract(const Duration(days: 5)),
            duration: const Duration(minutes: 45),
          ),
          Workout(
            id: '2',
            name: 'Workout 2',
            date: now.subtract(const Duration(days: 15)),
            duration: const Duration(minutes: 60),
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockWorkouts);

        // Act
        final monthlyVolume = await statisticsService.getMonthlyWorkoutVolume();

        // Assert
        expect(monthlyVolume, equals(const Duration(minutes: 105)));
      });
    });

    group('Exercise Statistics Tests', () {
      test('should get most performed exercises', () async {
        // Arrange
        final mockExercises = [
          Exercise(
            id: '1',
            name: 'Bench Press',
            category: 'Chest',
          ),
          Exercise(
            id: '2',
            name: 'Squat',
            category: 'Legs',
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockExercises);

        // Act
        final mostPerformed = await statisticsService.getMostPerformedExercises(limit: 5);

        // Assert
        expect(mostPerformed, isA<List<Exercise>>());
        expect(mostPerformed.length, lessThanOrEqualTo(5));
      });

      test('should calculate exercise progression', () async {
        // Arrange
        final exerciseId = 'test-exercise-id';
        final mockExerciseEntries = [
          // Mock exercise entries with progression data
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockExerciseEntries);

        // Act
        final progression = await statisticsService.getExerciseProgression(exerciseId);

        // Assert
        expect(progression, isA<Map<String, dynamic>>());
      });
    });

    group('Caching Tests', () {
      test('should cache workout statistics', () async {
        // Arrange
        final mockWorkouts = [
          Workout(
            id: '1',
            name: 'Workout 1',
            date: DateTime.now().subtract(const Duration(days: 1)),
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockWorkouts);

        // Act - First call should hit database
        await statisticsService.getTotalWorkouts();

        // Act - Second call should use cache
        final cachedResult = await statisticsService.getTotalWorkouts();

        // Assert
        expect(cachedResult, equals(1));
        verify(mockDatabase.select(any)).called(1); // Should only be called once
      });

      test('should invalidate cache when new workout is added', () async {
        // Arrange
        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => []);

        // Act - Initial call
        await statisticsService.getTotalWorkouts();

        // Simulate new workout added (cache invalidation)
        statisticsService.invalidateWorkoutCache();

        // Mock updated database response
        final mockWorkouts = [
          Workout(
            id: '1',
            name: 'New Workout',
            date: DateTime.now(),
          ),
        ];
        when(mockSelect.get()).thenAnswer((_) async => mockWorkouts);

        // Act - Second call should hit database again
        final result = await statisticsService.getTotalWorkouts();

        // Assert
        expect(result, equals(1));
        verify(mockDatabase.select(any)).called(2); // Called twice due to cache invalidation
      });
    });

    group('Error Handling Tests', () {
      test('should handle database errors gracefully', () async {
        // Arrange
        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenThrow(Exception('Database error'));

        // Act & Assert
        expect(
          () async => await statisticsService.getTotalWorkouts(),
          throwsA(isA<Exception>()),
        );
      });

      test('should handle null values gracefully', () async {
        // Arrange
        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => null);

        // Act
        final result = await statisticsService.getTotalWorkouts();

        // Assert
        expect(result, equals(0));
      });
    });

    group('Performance Tests', () {
      test('should calculate statistics efficiently for large datasets', () async {
        // Arrange
        final largeWorkoutList = List.generate(1000, (index) => Workout(
          id: 'workout_$index',
          name: 'Workout $index',
          date: DateTime.now().subtract(Duration(days: index)),
        ));

        final stopwatch = Stopwatch()..start();

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => largeWorkoutList);

        // Act
        await statisticsService.getTotalWorkouts();
        stopwatch.stop();

        // Assert
        expect(stopwatch.elapsedMilliseconds, lessThan(1000)); // Should complete within 1 second
      });
    });

    group('Date Range Tests', () {
      test('should handle different date ranges correctly', () async {
        // Arrange
        final startDate = DateTime(2023, 1, 1);
        final endDate = DateTime(2023, 12, 31);
        final mockWorkouts = [
          Workout(
            id: '1',
            name: 'Workout 1',
            date: DateTime(2023, 6, 15),
          ),
          Workout(
            id: '2',
            name: 'Workout 2',
            date: DateTime(2023, 8, 20),
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockWorkouts);

        // Act
        final workoutsInRange = await statisticsService.getWorkoutsInRange(
          startDate,
          endDate,
        );

        // Assert
        expect(workoutsInRange, equals(2));
      });

      test('should handle invalid date ranges gracefully', () async {
        // Arrange
        final startDate = DateTime(2023, 12, 31);
        final endDate = DateTime(2023, 1, 1); // End date before start date

        // Act & Assert
        expect(
          () async => await statisticsService.getWorkoutsInRange(startDate, endDate),
          throwsA(isA<ArgumentError>()),
        );
      });
    });

    group('Utility Methods Tests', () {
      test('should format duration correctly', () {
        // Act
        final formattedDuration = statisticsService.formatDuration(
          const Duration(hours: 1, minutes: 30, seconds: 45),
        );

        // Assert
        expect(formattedDuration, equals('1h 30m 45s'));
      });

      test('should format weight correctly', () {
        // Act
        final formattedWeight = statisticsService.formatWeight(82.5);

        // Assert
        expect(formattedWeight, equals('82.5 kg'));
      });

      test('should format reps correctly', () {
        // Act
        final formattedReps = statisticsService.formatReps(12);

        // Assert
        expect(formattedReps, equals('12 reps'));
      });
    });
  });
}

// Mock objects for testing
final mockSelect = MockSelect();