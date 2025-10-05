import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/feedback.dart';

void main() {
  group('Feedback Model Tests', () {
    test('Feedback should create with required fields', () {
      // Arrange
      const feedbackId = 'test-feedback-id';
      const type = FeedbackType.bugReport;
      const title = 'App Crash Issue';
      const description = 'App crashes when opening workout screen';

      // Act
      final feedback = Feedback(
        id: feedbackId,
        type: type,
        title: title,
        description: description,
      );

      // Assert
      expect(feedback.id, equals(feedbackId));
      expect(feedback.type, equals(type));
      expect(feedback.title, equals(title));
      expect(feedback.description, equals(description));
      expect(feedback.userId, isNull);
      expect(feedback.rating, isNull);
      expect(feedback.email, isNull);
      expect(feedback.screenshot, isNull);
      expect(feedback.createdAt, isNotNull);
      expect(feedback.updatedAt, isNotNull);
      expect(feedback.isResolved, isFalse);
    });

    test('Feedback should create with optional fields', () {
      // Arrange
      const feedbackId = 'test-feedback-id';
      const type = FeedbackType.featureRequest;
      const title = 'Add Exercise Timer';
      const description = 'Would like to see a timer for exercises';
      const userId = 'test-user-id';
      const rating = 5;
      const email = 'user@example.com';
      const screenshot = 'screenshot-path.jpg';
      final createdAt = DateTime.now().subtract(const Duration(days: 1));
      final updatedAt = DateTime.now();

      // Act
      final feedback = Feedback(
        id: feedbackId,
        type: type,
        title: title,
        description: description,
        userId: userId,
        rating: rating,
        email: email,
        screenshot: screenshot,
        createdAt: createdAt,
        updatedAt: updatedAt,
        isResolved: true,
      );

      // Assert
      expect(feedback.userId, equals(userId));
      expect(feedback.rating, equals(rating));
      expect(feedback.email, equals(email));
      expect(feedback.screenshot, equals(screenshot));
      expect(feedback.createdAt, equals(createdAt));
      expect(feedback.updatedAt, equals(updatedAt));
      expect(feedback.isResolved, isTrue);
    });

    test('Feedback should copy with updated values', () {
      // Arrange
      final originalFeedback = Feedback(
        id: 'test-feedback-id',
        type: FeedbackType.bugReport,
        title: 'App Crash Issue',
        description: 'App crashes when opening workout screen',
      );

      // Act
      final updatedFeedback = originalFeedback.copyWith(
        title: 'Updated App Crash Issue',
        isResolved: true,
      );

      // Assert
      expect(updatedFeedback.id, equals(originalFeedback.id));
      expect(updatedFeedback.type, equals(originalFeedback.type));
      expect(updatedFeedback.title, equals('Updated App Crash Issue'));
      expect(updatedFeedback.isResolved, isTrue);
      expect(updatedFeedback.updatedAt.isAfter(originalFeedback.updatedAt), isTrue);
    });

    test('Feedback should serialize to JSON correctly', () {
      // Arrange
      final feedback = Feedback(
        id: 'test-feedback-id',
        type: FeedbackType.bugReport,
        title: 'App Crash Issue',
        description: 'App crashes when opening workout screen',
        userId: 'test-user-id',
        rating: 3,
        email: 'user@example.com',
        screenshot: 'screenshot-path.jpg',
        isResolved: false,
      );

      // Act
      final json = feedback.toJson();

      // Assert
      expect(json['id'], equals('test-feedback-id'));
      expect(json['type'], equals('bugReport'));
      expect(json['title'], equals('App Crash Issue'));
      expect(json['description'], equals('App crashes when opening workout screen'));
      expect(json['userId'], equals('test-user-id'));
      expect(json['rating'], equals(3));
      expect(json['email'], equals('user@example.com'));
      expect(json['screenshot'], equals('screenshot-path.jpg'));
      expect(json['isResolved'], isFalse);
      expect(json['createdAt'], isA<String>());
      expect(json['updatedAt'], isA<String>());
    });

    test('Feedback should deserialize from JSON correctly', () {
      // Arrange
      final json = {
        'id': 'test-feedback-id',
        'type': 'bugReport',
        'title': 'App Crash Issue',
        'description': 'App crashes when opening workout screen',
        'userId': 'test-user-id',
        'rating': 3,
        'email': 'user@example.com',
        'screenshot': 'screenshot-path.jpg',
        'isResolved': false,
        'createdAt': '2023-01-01T00:00:00.000Z',
        'updatedAt': '2023-01-01T00:00:00.000Z',
      };

      // Act
      final feedback = Feedback.fromJson(json);

      // Assert
      expect(feedback.id, equals('test-feedback-id'));
      expect(feedback.type, equals(FeedbackType.bugReport));
      expect(feedback.title, equals('App Crash Issue'));
      expect(feedback.description, equals('App crashes when opening workout screen'));
      expect(feedback.userId, equals('test-user-id'));
      expect(feedback.rating, equals(3));
      expect(feedback.email, equals('user@example.com'));
      expect(feedback.screenshot, equals('screenshot-path.jpg'));
      expect(feedback.isResolved, isFalse);
    });

    test('Feedback should handle partial JSON data', () {
      // Arrange
      final json = {
        'id': 'test-feedback-id',
        'type': 'featureRequest',
        'title': 'Add Exercise Timer',
        'description': 'Would like to see a timer for exercises',
      };

      // Act
      final feedback = Feedback.fromJson(json);

      // Assert
      expect(feedback.id, equals('test-feedback-id'));
      expect(feedback.type, equals(FeedbackType.featureRequest));
      expect(feedback.title, equals('Add Exercise Timer'));
      expect(feedback.description, equals('Would like to see a timer for exercises'));
      expect(feedback.userId, isNull);
      expect(feedback.rating, isNull);
      expect(feedback.email, isNull);
      expect(feedback.screenshot, isNull);
      expect(feedback.isResolved, isFalse); // Default value
    });

    test('Feedback should validate required fields', () {
      // Test with empty ID
      expect(
        () => Feedback(
          id: '',
          type: FeedbackType.bugReport,
          title: 'Test Feedback',
          description: 'Test description',
        ),
        throwsA(isA<ArgumentError>()),
      );

      // Test with empty title
      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.bugReport,
          title: '',
          description: 'Test description',
        ),
        throwsA(isA<ArgumentError>()),
      );

      // Test with empty description
      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.bugReport,
          title: 'Test Feedback',
          description: '',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Feedback should validate rating range', () {
      // Test valid ratings
      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.uiUx,
          title: 'Test Feedback',
          description: 'Test description',
          rating: 1,
        ),
        returnsNormally,
      );

      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.uiUx,
          title: 'Test Feedback',
          description: 'Test description',
          rating: 5,
        ),
        returnsNormally,
      );

      // Test invalid ratings
      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.uiUx,
          title: 'Test Feedback',
          description: 'Test description',
          rating: 0,
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.uiUx,
          title: 'Test Feedback',
          description: 'Test description',
          rating: 6,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Feedback should validate email format', () {
      // Test valid emails
      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.general,
          title: 'Test Feedback',
          description: 'Test description',
          email: 'user@example.com',
        ),
        returnsNormally,
      );

      // Test invalid emails
      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.general,
          title: 'Test Feedback',
          description: 'Test description',
          email: 'invalid-email',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('Feedback should support equality comparison', () {
      // Arrange
      final feedback1 = Feedback(
        id: 'test-feedback-id',
        type: FeedbackType.bugReport,
        title: 'App Crash Issue',
        description: 'App crashes when opening workout screen',
      );

      final feedback2 = Feedback(
        id: 'test-feedback-id',
        type: FeedbackType.bugReport,
        title: 'App Crash Issue',
        description: 'App crashes when opening workout screen',
      );

      final feedback3 = Feedback(
        id: 'different-feedback-id',
        type: FeedbackType.bugReport,
        title: 'App Crash Issue',
        description: 'App crashes when opening workout screen',
      );

      // Assert
      expect(feedback1, equals(feedback2));
      expect(feedback1, isNot(equals(feedback3)));
    });

    test('Feedback should have correct toString representation', () {
      // Arrange
      final feedback = Feedback(
        id: 'test-feedback-id',
        type: FeedbackType.bugReport,
        title: 'App Crash Issue',
        description: 'App crashes when opening workout screen',
      );

      // Act
      final stringRepresentation = feedback.toString();

      // Assert
      expect(stringRepresentation, contains('Feedback'));
      expect(stringRepresentation, contains('test-feedback-id'));
      expect(stringRepresentation, contains('App Crash Issue'));
    });

    test('Feedback should trim whitespace from string fields', () {
      // Arrange
      final feedback = Feedback(
        id: 'test-feedback-id',
        type: FeedbackType.bugReport,
        title: '  App Crash Issue  ',
        description: '  App crashes when opening workout screen  ',
        email: '  user@example.com  ',
      );

      // Assert
      expect(feedback.title, equals('App Crash Issue'));
      expect(feedback.description, equals('App crashes when opening workout screen'));
      expect(feedback.email, equals('user@example.com'));
    });

    test('Feedback should handle rating validation by type', () {
      // Bug reports and feature requests should not require rating
      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.bugReport,
          title: 'Bug Report',
          description: 'Bug description',
          rating: null,
        ),
        returnsNormally,
      );

      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.featureRequest,
          title: 'Feature Request',
          description: 'Feature description',
          rating: null,
        ),
        returnsNormally,
      );

      // UI/UX and general feedback should have rating
      expect(
        () => Feedback(
          id: 'test-id',
          type: FeedbackType.uiUx,
          title: 'UI Feedback',
          description: 'UI description',
          rating: null,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    group('FeedbackType Tests', () {
      test('should convert FeedbackType to string correctly', () {
        expect(FeedbackType.bugReport.toString(), equals('bugReport'));
        expect(FeedbackType.featureRequest.toString(), equals('featureRequest'));
        expect(FeedbackType.uiUx.toString(), equals('uiUx'));
        expect(FeedbackType.general.toString(), equals('general'));
      });

      test('should parse FeedbackType from string correctly', () {
        expect(FeedbackType.fromString('bugReport'), equals(FeedbackType.bugReport));
        expect(FeedbackType.fromString('featureRequest'), equals(FeedbackType.featureRequest));
        expect(FeedbackType.fromString('uiUx'), equals(FeedbackType.uiUx));
        expect(FeedbackType.fromString('general'), equals(FeedbackType.general));
        expect(FeedbackType.fromString('invalid'), equals(FeedbackType.general)); // Default
      });

      test('should get display names correctly', () {
        expect(FeedbackType.bugReport.displayName, equals('Bug Report'));
        expect(FeedbackType.featureRequest.displayName, equals('Feature Request'));
        expect(FeedbackType.uiUx.displayName, equals('UI/UX'));
        expect(FeedbackType.general.displayName, equals('General'));
      });
    });

    group('Feedback Serialization Edge Cases', () {
      test('should handle invalid type in JSON', () {
        final json = {
          'id': 'test-feedback-id',
          'type': 'invalidType',
          'title': 'Test Feedback',
          'description': 'Test description',
        };

        final feedback = Feedback.fromJson(json);
        expect(feedback.type, equals(FeedbackType.general)); // Default fallback
      });

      test('should handle invalid rating in JSON', () {
        final json = {
          'id': 'test-feedback-id',
          'type': 'uiUx',
          'title': 'Test Feedback',
          'description': 'Test description',
          'rating': 10, // Invalid rating
        };

        final feedback = Feedback.fromJson(json);
        expect(feedback.rating, isNull); // Invalid rating should be null
      });

      test('should handle missing optional fields in JSON', () {
        final json = {
          'id': 'test-feedback-id',
          'type': 'bugReport',
          'title': 'Test Feedback',
          'description': 'Test description',
          // Optional fields are missing
        };

        final feedback = Feedback.fromJson(json);
        expect(feedback.userId, isNull);
        expect(feedback.rating, isNull);
        expect(feedback.email, isNull);
        expect(feedback.screenshot, isNull);
        expect(feedback.isResolved, isFalse); // Default value
      });
    });

    group('Feedback Business Logic Tests', () {
      test('should determine if feedback is actionable', () {
        final bugReport = Feedback(
          id: 'test-id',
          type: FeedbackType.bugReport,
          title: 'Bug Report',
          description: 'Bug description',
        );

        final featureRequest = Feedback(
          id: 'test-id',
          type: FeedbackType.featureRequest,
          title: 'Feature Request',
          description: 'Feature description',
        );

        final resolvedFeedback = Feedback(
          id: 'test-id',
          type: FeedbackType.bugReport,
          title: 'Resolved Bug',
          description: 'Resolved bug description',
          isResolved: true,
        );

        expect(bugReport.isActionable, isTrue);
        expect(featureRequest.isActionable, isTrue);
        expect(resolvedFeedback.isActionable, isFalse);
      });

      test('should get priority based on type and rating', () {
        final highPriorityBug = Feedback(
          id: 'test-id',
          type: FeedbackType.bugReport,
          title: 'Critical Bug',
          description: 'Critical bug description',
        );

        final lowRatingUx = Feedback(
          id: 'test-id',
          type: FeedbackType.uiUx,
          title: 'UX Issue',
          description: 'UX description',
          rating: 2,
        );

        final highRatingUx = Feedback(
          id: 'test-id',
          type: FeedbackType.uiUx,
          title: 'Great UX',
          description: 'Great UX description',
          rating: 5,
        );

        expect(highPriorityBug.priority, equals(FeedbackPriority.high));
        expect(lowRatingUx.priority, equals(FeedbackPriority.high));
        expect(highRatingUx.priority, equals(FeedbackPriority.low));
      });

      test('should format submission time correctly', () {
        final now = DateTime.now();
        final feedback = Feedback(
          id: 'test-id',
          type: FeedbackType.general,
          title: 'Test Feedback',
          description: 'Test description',
          createdAt: now,
        );

        expect(feedback.timeSinceSubmission, isA<String>());
        expect(feedback.timeSinceSubmission, isNotEmpty);
      });
    });
  });
}