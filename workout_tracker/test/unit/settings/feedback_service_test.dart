import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';
import 'package:workout_tracker/services/feedback_service.dart';
import 'package:workout_tracker/database/app_database.dart';

import 'feedback_service_test.mocks.dart';

@GenerateMocks([AppDatabase])
void main() {
  group('Feedback Service Tests', () {
    late FeedbackService feedbackService;
    late MockAppDatabase mockDatabase;

    setUp(() {
      mockDatabase = MockAppDatabase();
      feedbackService = FeedbackService(database: mockDatabase);
    });

    tearDown(() {
      feedbackService.dispose();
    });

    group('Feedback Creation Tests', () {
      test('should create feedback successfully', () async {
        // Arrange
        const type = FeedbackType.bugReport;
        const title = 'App Crash Issue';
        const description = 'App crashes when opening workout screen';

        final expectedFeedback = Feedback(
          id: anyNamed('id'),
          type: type,
          title: title,
          description: description,
        );

        when(mockDatabase.into(any)).thenReturn(mockInto);
        when(mockInto.insertReturning(any)).thenAnswer((_) async => expectedFeedback);

        // Act
        final feedback = await feedbackService.createFeedback(
          type: type,
          title: title,
          description: description,
        );

        // Assert
        expect(feedback.type, equals(type));
        expect(feedback.title, equals(title));
        expect(feedback.description, equals(description));
        verify(mockDatabase.into(any)).called(1);
        verify(mockInto.insertReturning(any)).called(1);
      });

      test('should create feedback with optional fields', () async {
        // Arrange
        const type = FeedbackType.uiUx;
        const title = 'UI Improvement';
        const description = 'Better button placement needed';
        const userId = 'test-user-id';
        const rating = 4;
        const email = 'user@example.com';

        final expectedFeedback = Feedback(
          id: anyNamed('id'),
          type: type,
          title: title,
          description: description,
          userId: userId,
          rating: rating,
          email: email,
        );

        when(mockDatabase.into(any)).thenReturn(mockInto);
        when(mockInto.insertReturning(any)).thenAnswer((_) async => expectedFeedback);

        // Act
        final feedback = await feedbackService.createFeedback(
          type: type,
          title: title,
          description: description,
          userId: userId,
          rating: rating,
          email: email,
        );

        // Assert
        expect(feedback.userId, equals(userId));
        expect(feedback.rating, equals(rating));
        expect(feedback.email, equals(email));
      });

      test('should handle empty title', () async {
        // Act & Assert
        expect(
          () async => await feedbackService.createFeedback(
            type: FeedbackType.bugReport,
            title: '',
            description: 'Test description',
          ),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('should handle empty description', () async {
        // Act & Assert
        expect(
          () async => await feedbackService.createFeedback(
            type: FeedbackType.bugReport,
            title: 'Test title',
            description: '',
          ),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('should validate rating range', () async {
        // Act & Assert
        expect(
          () async => await feedbackService.createFeedback(
            type: FeedbackType.uiUx,
            title: 'Test title',
            description: 'Test description',
            rating: 6, // Invalid rating
          ),
          throwsA(isA<ArgumentError>()),
        );
      });
    });

    group('Feedback Retrieval Tests', () {
      test('should get feedback by id', () async {
        // Arrange
        const feedbackId = 'test-feedback-id';
        final mockFeedback = Feedback(
          id: feedbackId,
          type: FeedbackType.bugReport,
          title: 'Test Feedback',
          description: 'Test description',
        );

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.getSingleOrNull()).thenAnswer((_) async => mockFeedback);

        // Act
        final feedback = await feedbackService.getFeedbackById(feedbackId);

        // Assert
        expect(feedback?.id, equals(feedbackId));
        expect(feedback?.title, equals('Test Feedback'));
        verify(mockDatabase.select(any)).called(1);
      });

      test('should return null for non-existent feedback', () async {
        // Arrange
        const feedbackId = 'non-existent-id';

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.getSingleOrNull()).thenAnswer((_) async => null);

        // Act
        final feedback = await feedbackService.getFeedbackById(feedbackId);

        // Assert
        expect(feedback, isNull);
        verify(mockDatabase.select(any)).called(1);
      });

      test('should get feedback by user', () async {
        // Arrange
        const userId = 'test-user-id';
        final mockFeedbacks = [
          Feedback(
            id: '1',
            type: FeedbackType.bugReport,
            title: 'Bug 1',
            description: 'Description 1',
            userId: userId,
          ),
          Feedback(
            id: '2',
            type: FeedbackType.featureRequest,
            title: 'Feature 1',
            description: 'Description 2',
            userId: userId,
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockFeedbacks);

        // Act
        final feedbacks = await feedbackService.getFeedbackByUser(userId);

        // Assert
        expect(feedbacks.length, equals(2));
        expect(feedbacks.every((f) => f.userId == userId), isTrue);
        verify(mockDatabase.select(any)).called(1);
      });

      test('should get feedback by type', () async {
        // Arrange
        const type = FeedbackType.bugReport;
        final mockFeedbacks = [
          Feedback(
            id: '1',
            type: type,
            title: 'Bug 1',
            description: 'Description 1',
          ),
          Feedback(
            id: '2',
            type: type,
            title: 'Bug 2',
            description: 'Description 2',
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockFeedbacks);

        // Act
        final feedbacks = await feedbackService.getFeedbackByType(type);

        // Assert
        expect(feedbacks.length, equals(2));
        expect(feedbacks.every((f) => f.type == type), isTrue);
        verify(mockDatabase.select(any)).called(1);
      });
    });

    group('Feedback Resolution Tests', () {
      test('should mark feedback as resolved', () async {
        // Arrange
        const feedbackId = 'test-feedback-id';
        final mockFeedback = Feedback(
          id: feedbackId,
          type: FeedbackType.bugReport,
          title: 'Test Feedback',
          description: 'Test description',
          isResolved: false,
        );

        when(mockDatabase.update(any)).thenReturn(mockUpdate);
        when(mockUpdate.replace(any)).thenAnswer((_) async {});

        // Act
        await feedbackService.markFeedbackAsResolved(feedbackId);

        // Assert
        verify(mockDatabase.update(any)).called(1);
        verify(mockUpdate.replace(any)).called(1);
      });

      test('should mark feedback as unresolved', () async {
        // Arrange
        const feedbackId = 'test-feedback-id';

        when(mockDatabase.update(any)).thenReturn(mockUpdate);
        when(mockUpdate.replace(any)).thenAnswer((_) async {});

        // Act
        await feedbackService.markFeedbackAsUnresolved(feedbackId);

        // Assert
        verify(mockDatabase.update(any)).called(1);
        verify(mockUpdate.replace(any)).called(1);
      });
    });

    group('Feedback Statistics Tests', () {
      test('should get feedback statistics', () async {
        // Arrange
        final mockFeedbacks = [
          Feedback(
            id: '1',
            type: FeedbackType.bugReport,
            title: 'Bug 1',
            description: 'Description 1',
            isResolved: false,
          ),
          Feedback(
            id: '2',
            type: FeedbackType.featureRequest,
            title: 'Feature 1',
            description: 'Description 2',
            isResolved: true,
          ),
          Feedback(
            id: '3',
            type: FeedbackType.uiUx,
            title: 'UI Issue',
            description: 'Description 3',
            rating: 3,
            isResolved: false,
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockFeedbacks);

        // Act
        final stats = await feedbackService.getFeedbackStatistics();

        // Assert
        expect(stats.totalFeedback, equals(3));
        expect(stats.bugReports, equals(1));
        expect(stats.featureRequests, equals(1));
        expect(stats.uiUxFeedback, equals(1));
        expect(stats.resolvedCount, equals(1));
        expect(stats.pendingCount, equals(2));
        expect(stats.averageRating, equals(3.0));
      });

      test('should handle empty feedback list for statistics', () async {
        // Arrange
        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => []);

        // Act
        final stats = await feedbackService.getFeedbackStatistics();

        // Assert
        expect(stats.totalFeedback, equals(0));
        expect(stats.bugReports, equals(0));
        expect(stats.featureRequests, equals(0));
        expect(stats.uiUxFeedback, equals(0));
        expect(stats.resolvedCount, equals(0));
        expect(stats.pendingCount, equals(0));
        expect(stats.averageRating, equals(0.0));
      });
    });

    group('Feedback Deletion Tests', () {
      test('should delete feedback successfully', () async {
        // Arrange
        const feedbackId = 'test-feedback-id';

        when(mockDatabase.delete(any)).thenReturn(mockDelete);
        when(mockDelete.go()).thenAnswer((_) async => 1);

        // Act
        await feedbackService.deleteFeedback(feedbackId);

        // Assert
        verify(mockDatabase.delete(any)).called(1);
        verify(mockDelete.go()).called(1);
      });

      test('should handle deleting non-existent feedback', () async {
        // Arrange
        const feedbackId = 'non-existent-id';

        when(mockDatabase.delete(any)).thenReturn(mockDelete);
        when(mockDelete.go()).thenAnswer((_) async => 0);

        // Act
        await feedbackService.deleteFeedback(feedbackId);

        // Assert
        verify(mockDatabase.delete(any)).called(1);
        verify(mockDelete.go()).called(1);
      });
    });

    group('Feedback Search Tests', () {
      test('should search feedback by title', () async {
        // Arrange
        const searchTerm = 'crash';
        final mockFeedbacks = [
          Feedback(
            id: '1',
            type: FeedbackType.bugReport,
            title: 'App crash issue',
            description: 'App crashes on startup',
          ),
          Feedback(
            id: '2',
            type: FeedbackType.bugReport,
            title: 'UI crash',
            description: 'UI elements crash',
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockFeedbacks);

        // Act
        final results = await feedbackService.searchFeedback(searchTerm);

        // Assert
        expect(results.length, equals(2));
        expect(results.every((f) => f.title.toLowerCase().contains(searchTerm)), isTrue);
      });

      test('should search feedback by description', () async {
        // Arrange
        const searchTerm = 'button';
        final mockFeedbacks = [
          Feedback(
            id: '1',
            type: FeedbackType.uiUx,
            title: 'UI Issue',
            description: 'Button placement is confusing',
          ),
        ];

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockFeedbacks);

        // Act
        final results = await feedbackService.searchFeedback(searchTerm);

        // Assert
        expect(results.length, equals(1));
        expect(results.first.description.toLowerCase().contains(searchTerm), isTrue);
      });

      test('should handle empty search term', () async {
        // Act
        final results = await feedbackService.searchFeedback('');

        // Assert
        expect(results, isEmpty);
      });
    });

    group('Error Handling Tests', () {
      test('should handle database errors during feedback creation', () async {
        // Arrange
        when(mockDatabase.into(any)).thenReturn(mockInto);
        when(mockInto.insertReturning(any)).thenThrow(Exception('Database error'));

        // Act & Assert
        expect(
          () async => await feedbackService.createFeedback(
            type: FeedbackType.bugReport,
            title: 'Test Feedback',
            description: 'Test description',
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('should handle database errors during feedback retrieval', () async {
        // Arrange
        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.getSingleOrNull()).thenThrow(Exception('Database error'));

        // Act & Assert
        expect(
          () async => await feedbackService.getFeedbackById('test-id'),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('Feedback Pagination Tests', () {
      test('should get feedback with pagination', () async {
        // Arrange
        final mockFeedbacks = List.generate(20, (index) => Feedback(
          id: 'feedback_$index',
          type: FeedbackType.general,
          title: 'Feedback $index',
          description: 'Description $index',
        ));

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockFeedbacks);

        // Act
        final page1 = await feedbackService.getFeedbackPage(page: 1, limit: 10);
        final page2 = await feedbackService.getFeedbackPage(page: 2, limit: 10);

        // Assert
        expect(page1.length, equals(10));
        expect(page2.length, equals(10));
        expect(page1.first.id, equals('feedback_0'));
        expect(page2.first.id, equals('feedback_10'));
      });

      test('should handle page beyond available data', () async {
        // Arrange
        final mockFeedbacks = List.generate(5, (index) => Feedback(
          id: 'feedback_$index',
          type: FeedbackType.general,
          title: 'Feedback $index',
          description: 'Description $index',
        ));

        when(mockDatabase.select(any)).thenReturn(mockSelect);
        when(mockSelect.get()).thenAnswer((_) async => mockFeedbacks);

        // Act
        final results = await feedbackService.getFeedbackPage(page: 2, limit: 10);

        // Assert
        expect(results, isEmpty);
      });
    });
  });
}

// Mock objects for testing
final mockInto = MockInto();
final mockUpdate = MockUpdate();
final mockDelete = MockDelete();
final mockSelect = MockSelect();