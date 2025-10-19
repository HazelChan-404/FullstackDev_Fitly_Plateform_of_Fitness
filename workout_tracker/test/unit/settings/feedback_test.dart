import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/database/app_database.dart';

void main() {
  group('Feedback Model Tests', () {
    test('Feedback should create with required fields', () {
      // Arrange
      const feedbackId = 'test-feedback-id';
      const userId = 'test-user-id';
      const content = 'App crashes when opening workout screen';
      const type = 'bugReport';
      const status = 'pending';
      final submittedAt = DateTime.now();
      final createdAt = DateTime.now();
      final updatedAt = DateTime.now();

      // Act
      final feedback = Feedback(
        id: feedbackId,
        userId: userId,
        content: content,
        type: type,
        status: status,
        deviceInfo: '{"platform": "iOS", "version": "1.0.0"}',
        appVersion: '1.0.0',
        submittedAt: submittedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      // Assert
      expect(feedback.id, equals(feedbackId));
      expect(feedback.userId, equals(userId));
      expect(feedback.content, equals(content));
      expect(feedback.type, equals(type));
      expect(feedback.status, equals(status));
      expect(feedback.screenshot, isNull);
      expect(feedback.submittedAtCloud, isNull);
      expect(feedback.adminResponse, isNull);
      expect(feedback.reviewedAt, isNull);
      expect(feedback.remoteId, isNull);
      expect(feedback.retryCount, equals(0));
      expect(feedback.shouldRetry, isTrue);
      expect(feedback.createdAt, equals(createdAt));
      expect(feedback.updatedAt, equals(updatedAt));
    });

    test('Feedback should create with optional fields', () {
      // Arrange
      const feedbackId = 'test-feedback-id';
      const userId = 'test-user-id';
      const content = 'Would like to see a timer for exercises';
      const type = 'featureRequest';
      const status = 'submitted';
      const screenshot = 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';
      const adminResponse = 'Thanks for the suggestion! We will consider this for future updates.';
      final submittedAt = DateTime.now();
      final submittedAtCloud = DateTime.now().add(const Duration(minutes: 5));
      final reviewedAt = DateTime.now().add(const Duration(hours: 1));
      const remoteId = 'remote-feedback-123';
      const retryCount = 2;
      const shouldRetry = false;
      final createdAt = DateTime.now();
      final updatedAt = DateTime.now();

      // Act
      final feedback = Feedback(
        id: feedbackId,
        userId: userId,
        content: content,
        type: type,
        status: status,
        screenshot: screenshot,
        deviceInfo: '{"platform": "Android", "version": "1.0.0"}',
        appVersion: '1.0.0',
        submittedAt: submittedAt,
        submittedAtCloud: submittedAtCloud,
        adminResponse: adminResponse,
        reviewedAt: reviewedAt,
        remoteId: remoteId,
        retryCount: retryCount,
        shouldRetry: shouldRetry,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      // Assert
      expect(feedback.screenshot, equals(screenshot));
      expect(feedback.status, equals(status));
      expect(feedback.submittedAtCloud, equals(submittedAtCloud));
      expect(feedback.adminResponse, equals(adminResponse));
      expect(feedback.reviewedAt, equals(reviewedAt));
      expect(feedback.remoteId, equals(remoteId));
      expect(feedback.retryCount, equals(retryCount));
      expect(feedback.shouldRetry, equals(shouldRetry));
    });

    test('Feedback should support equality comparison', () {
      // Arrange
      final now = DateTime.now();
      final feedback1 = Feedback(
        id: 'test-feedback-id',
        userId: 'test-user-id',
        content: 'Test feedback content',
        type: 'bugReport',
        status: 'pending',
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      final feedback2 = Feedback(
        id: 'test-feedback-id',
        userId: 'test-user-id',
        content: 'Test feedback content',
        type: 'bugReport',
        status: 'pending',
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      final feedback3 = Feedback(
        id: 'different-feedback-id',
        userId: 'test-user-id',
        content: 'Test feedback content',
        type: 'bugReport',
        status: 'pending',
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      // Assert
      expect(feedback1, equals(feedback2));
      expect(feedback1, isNot(equals(feedback3)));
    });

    test('Feedback should have correct toString representation', () {
      // Arrange
      final now = DateTime.now();
      final feedback = Feedback(
        id: 'test-feedback-id',
        userId: 'test-user-id',
        content: 'App crashes when opening workout screen',
        type: 'bugReport',
        status: 'pending',
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      // Act
      final stringRepresentation = feedback.toString();

      // Assert
      expect(stringRepresentation, contains('Feedback'));
      expect(stringRepresentation, contains('test-feedback-id'));
    });

    test('Feedback should handle different feedback types', () {
      final types = ['bugReport', 'featureRequest', 'general', 'uiUx'];
      final now = DateTime.now();
      
      for (final type in types) {
        final feedback = Feedback(
          id: 'test-$type-feedback',
          userId: 'test-user-id',
          content: 'Test feedback for $type',
          type: type,
          status: 'pending',
          deviceInfo: '{"platform": "iOS"}',
          appVersion: '1.0.0',
          submittedAt: now,
          createdAt: now,
          updatedAt: now,
        );

        expect(feedback.type, equals(type));
      }
    });

    test('Feedback should handle different status values', () {
      final statuses = ['pending', 'submitted', 'reviewed'];
      final now = DateTime.now();
      
      for (final status in statuses) {
        final feedback = Feedback(
          id: 'test-$status-feedback',
          userId: 'test-user-id',
          content: 'Test feedback with status $status',
          type: 'general',
          status: status,
          deviceInfo: '{"platform": "iOS"}',
          appVersion: '1.0.0',
          submittedAt: now,
          createdAt: now,
          updatedAt: now,
        );

        expect(feedback.status, equals(status));
      }
    });

    test('Feedback should handle retry logic', () {
      final now = DateTime.now();
      
      // Feedback that should retry
      final retryFeedback = Feedback(
        id: 'retry-feedback',
        userId: 'test-user-id',
        content: 'Failed feedback that should retry',
        type: 'bugReport',
        status: 'pending',
        retryCount: 3,
        shouldRetry: true,
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      // Feedback that should not retry
      final noRetryFeedback = Feedback(
        id: 'no-retry-feedback',
        userId: 'test-user-id',
        content: 'Successful feedback that should not retry',
        type: 'general',
        status: 'submitted',
        retryCount: 0,
        shouldRetry: false,
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      expect(retryFeedback.retryCount, equals(3));
      expect(retryFeedback.shouldRetry, isTrue);
      expect(noRetryFeedback.retryCount, equals(0));
      expect(noRetryFeedback.shouldRetry, isFalse);
    });

    test('Feedback should handle cloud sync status', () {
      final now = DateTime.now();
      
      // Not yet synced
      final unsyncedFeedback = Feedback(
        id: 'unsynced-feedback',
        userId: 'test-user-id',
        content: 'Not yet synced feedback',
        type: 'bugReport',
        status: 'pending',
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      // Synced to cloud
      final syncedFeedback = Feedback(
        id: 'synced-feedback',
        userId: 'test-user-id',
        content: 'Synced feedback',
        type: 'general',
        status: 'submitted',
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        submittedAtCloud: now.add(const Duration(minutes: 5)),
        remoteId: 'cloud-id-123',
        createdAt: now,
        updatedAt: now,
      );

      expect(unsyncedFeedback.submittedAtCloud, isNull);
      expect(unsyncedFeedback.remoteId, isNull);
      expect(syncedFeedback.submittedAtCloud, isNotNull);
      expect(syncedFeedback.remoteId, equals('cloud-id-123'));
    });

    test('Feedback should handle admin responses', () {
      final now = DateTime.now();
      
      // Feedback without admin response
      final unreviewedFeedback = Feedback(
        id: 'unreviewed-feedback',
        userId: 'test-user-id',
        content: 'Unreviewed feedback',
        type: 'featureRequest',
        status: 'submitted',
        retryCount: 0,
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      // Feedback with admin response
      final reviewedFeedback = Feedback(
        id: 'reviewed-feedback',
        userId: 'test-user-id',
        content: 'Reviewed feedback',
        type: 'bugReport',
        status: 'reviewed',
        adminResponse: 'We have fixed this issue in the latest version.',
        reviewedAt: now.add(const Duration(hours: 2)),
        retryCount: 0,
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      expect(unreviewedFeedback.adminResponse, isNull);
      expect(unreviewedFeedback.reviewedAt, isNull);
      expect(unreviewedFeedback.status, equals('submitted'));
      expect(reviewedFeedback.adminResponse, equals('We have fixed this issue in the latest version.'));
      expect(reviewedFeedback.reviewedAt, equals(now.add(const Duration(hours: 2))));
      expect(reviewedFeedback.status, equals('reviewed'));
    });

    test('Feedback should handle screenshots', () {
      final now = DateTime.now();
      
      // Feedback without screenshot
      final textOnlyFeedback = Feedback(
        id: 'text-only-feedback',
        userId: 'test-user-id',
        content: 'Text only feedback',
        type: 'general',
        status: 'pending',
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      // Feedback with screenshot
      final screenshotFeedback = Feedback(
        id: 'screenshot-feedback',
        userId: 'test-user-id',
        content: 'Feedback with screenshot',
        type: 'uiUx',
        status: 'pending',
        screenshot: 'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      expect(textOnlyFeedback.screenshot, isNull);
      expect(screenshotFeedback.screenshot, isNotNull);
      expect(screenshotFeedback.screenshot!.startsWith('data:image/'), isTrue);
    });

    test('Feedback should handle device information', () {
      final now = DateTime.now();
      final deviceInfo = '{"platform": "iOS", "version": "15.0", "model": "iPhone 13", "appVersion": "1.0.0"}';
      
      final feedback = Feedback(
        id: 'device-info-feedback',
        userId: 'test-user-id',
        content: 'Feedback with device info',
        type: 'bugReport',
        status: 'pending',
        deviceInfo: deviceInfo,
        appVersion: '1.0.0',
        submittedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      expect(feedback.deviceInfo, equals(deviceInfo));
      expect(feedback.appVersion, equals('1.0.0'));
    });

    test('Feedback should handle different user IDs', () {
      final userIds = ['user1', 'user2', 'user123', 'user-with-dash'];
      final now = DateTime.now();
      
      for (final userId in userIds) {
        final feedback = Feedback(
          id: 'feedback-for-$userId',
          userId: userId,
          content: 'Feedback for $userId',
          type: 'general',
          status: 'pending',
          deviceInfo: '{"platform": "iOS"}',
          appVersion: '1.0.0',
          submittedAt: now,
          createdAt: now,
          updatedAt: now,
        );

        expect(feedback.userId, equals(userId));
      }
    });

    test('Feedback should handle creation and update timestamps', () {
      // Arrange
      final createdAt = DateTime.now().subtract(const Duration(minutes: 5));
      final updatedAt = DateTime.now();
      final submittedAt = DateTime.now();

      // Act
      final feedback = Feedback(
        id: 'test-feedback-id',
        userId: 'test-user-id',
        content: 'Timestamp test feedback',
        type: 'general',
        status: 'pending',
        deviceInfo: '{"platform": "iOS"}',
        appVersion: '1.0.0',
        submittedAt: submittedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

      // Assert
      expect(feedback.createdAt, equals(createdAt));
      expect(feedback.updatedAt, equals(updatedAt));
      expect(feedback.submittedAt, equals(submittedAt));
      expect(feedback.updatedAt.isAfter(feedback.createdAt), isTrue);
    });
  });
}
