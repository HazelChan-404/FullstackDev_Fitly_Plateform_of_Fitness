import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:mocktail/mocktail.dart';
import 'package:workout_tracker/app/providers/exercise_provider.dart';

// Mock classes for testing
class MockDio extends Mock implements Dio {}

class MockResponse extends Mock implements Response {}

void main() {
  group('Exercise API Tests', () {
    late MockDio mockDio;
    late ExerciseProvider exerciseProvider;

    setUp(() {
      mockDio = MockDio();
      exerciseProvider = ExerciseProvider(dio: mockDio);
    });

    test('should fetch exercises from API successfully', () async {
      // Arrange
      final mockResponse = MockResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.data).thenReturn({
        'exercises': [
          {
            'id': 'bench-press',
            'name': 'Bench Press',
            'category': 'strength',
            'description': 'Compound chest exercise',
            'equipment': ['barbell', 'bench'],
            'muscle_groups': ['chest', 'shoulders', 'triceps'],
          },
          {
            'id': 'squat',
            'name': 'Squat',
            'category': 'strength',
            'description': 'Compound leg exercise',
            'equipment': ['barbell', 'squat-rack'],
            'muscle_groups': ['quadriceps', 'glutes', 'hamstrings'],
          }
        ]
      });

      when(() => mockDio.get(any())).thenAnswer((_) async => mockResponse);

      // Act
      final result = await exerciseProvider.fetchExercisesFromApi();

      // Assert
      expect(result.isSuccess, isTrue);
      expect(result.data?.length, equals(2));
      expect(result.data?.first.name, equals('Bench Press'));
      expect(result.data?.first.category, equals('strength'));

      verify(() => mockDio.get('/exercises')).called(1);
    });

    test('should handle API error response', () async {
      // Arrange
      final mockResponse = MockResponse();
      when(() => mockResponse.statusCode).thenReturn(404);
      when(() => mockResponse.data).thenReturn({'error': 'Not found'});

      when(() => mockDio.get(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/exercises'),
          response: mockResponse,
          type: DioExceptionType.badResponse,
        ),
      );

      // Act
      final result = await exerciseProvider.fetchExercisesFromApi();

      // Assert
      expect(result.isFailure, isTrue);
      expect(result.error, isNotNull);
      expect(result.error!.contains('404'), isTrue);
    });

    test('should handle network timeout', () async {
      // Arrange
      when(() => mockDio.get(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/exercises'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      // Act
      final result = await exerciseProvider.fetchExercisesFromApi();

      // Assert
      expect(result.isFailure, isTrue);
      expect(result.error, isNotNull);
      expect(result.error!.contains('timeout'), isTrue);
    });

    test('should validate API response format', () async {
      // Arrange
      final mockResponse = MockResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.data).thenReturn({
        'exercises': [
          {
            'id': 'test-exercise',
            'name': 'Test Exercise',
            'category': 'strength',
            // Missing required fields
          }
        ]
      });

      when(() => mockDio.get(any())).thenAnswer((_) async => mockResponse);

      // Act
      final result = await exerciseProvider.fetchExercisesFromApi();

      // Assert
      expect(result.isFailure, isTrue);
      expect(result.error, contains('Invalid response format'));
    });

    test('should handle empty response', () async {
      // Arrange
      final mockResponse = MockResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.data).thenReturn({'exercises': []});

      when(() => mockDio.get(any())).thenAnswer((_) async => mockResponse);

      // Act
      final result = await exerciseProvider.fetchExercisesFromApi();

      // Assert
      expect(result.isSuccess, isTrue);
      expect(result.data?.isEmpty, isTrue);
    });

    test('should retry on temporary failure', () async {
      // Arrange
      final mockResponse = MockResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.data).thenReturn({
        'exercises': [
          {
            'id': 'bench-press',
            'name': 'Bench Press',
            'category': 'strength',
            'description': 'Compound chest exercise',
            'equipment': ['barbell', 'bench'],
            'muscle_groups': ['chest', 'shoulders', 'triceps'],
          }
        ]
      });

      // First call fails, second succeeds
      when(() => mockDio.get(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/exercises'),
          type: DioExceptionType.connectionTimeout,
        ),
      ).thenAnswer((_) async => mockResponse);

      // Act
      final result = await exerciseProvider.fetchExercisesFromApi();

      // Assert
      expect(result.isSuccess, isTrue);
      expect(result.data?.length, equals(1));
      verify(() => mockDio.get('/exercises')).called(2); // Should retry once
    });

    test('should handle malformed JSON response', () async {
      // Arrange
      final mockResponse = MockResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.data).thenReturn('invalid json');

      when(() => mockDio.get(any())).thenAnswer((_) async => mockResponse);

      // Act
      final result = await exerciseProvider.fetchExercisesFromApi();

      // Assert
      expect(result.isFailure, isTrue);
      expect(result.error, contains('Invalid response format'));
    });

    test('should validate exercise data structure', () async {
      // Arrange
      final mockResponse = MockResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.data).thenReturn({
        'exercises': [
          {
            'id': '', // Invalid: empty ID
            'name': 'Test Exercise',
            'category': 'strength',
            'description': 'Test description',
            'equipment': ['barbell'],
            'muscle_groups': ['chest'],
          }
        ]
      });

      when(() => mockDio.get(any())).thenAnswer((_) async => mockResponse);

      // Act
      final result = await exerciseProvider.fetchExercisesFromApi();

      // Assert
      expect(result.isFailure, isTrue);
      expect(result.error, contains('Invalid exercise data'));
    });

    test('should handle partial exercise data', () async {
      // Arrange
      final mockResponse = MockResponse();
      when(() => mockResponse.statusCode).thenReturn(200);
      when(() => mockResponse.data).thenReturn({
        'exercises': [
          {
            'id': 'test-exercise',
            'name': 'Test Exercise',
            'category': 'strength',
            // Optional fields missing
          }
        ]
      });

      when(() => mockDio.get(any())).thenAnswer((_) async => mockResponse);

      // Act
      final result = await exerciseProvider.fetchExercisesFromApi();

      // Assert
      expect(result.isSuccess, isTrue);
      expect(result.data?.length, equals(1));
      expect(result.data?.first.name, equals('Test Exercise'));
      expect(result.data?.first.description, isNull); // Should handle missing optional fields
    });
  });
}
