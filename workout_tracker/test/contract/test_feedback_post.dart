import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Contract test for POST /feedback endpoint
///
/// This test validates that the feedback submission endpoint
/// conforms to the OpenAPI specification in contracts/feedback-api.yaml
///
/// Note: This test is expected to FAIL until the API is implemented
void main() {
  group('POST /feedback Contract Test', () {
    const baseUrl = 'https://api.workouttracker.com/v1';
    const endpoint = '$baseUrl/feedback';

    test('should accept valid feedback submission', () async {
      // Arrange
      final validFeedback = {
        'userId': 'test_user_123',
        'content': 'The exercise timer works great!',
        'type': 'general',
        'deviceInfo': {
          'deviceModel': 'Test Device',
          'operatingSystem': 'Test OS',
          'osVersion': '1.0.0',
          'appVersion': '1.0.0',
          'timestamp': '2023-10-04T12:00:00Z'
        },
        'appVersion': '1.0.0'
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
        body: json.encode(validFeedback),
      );

      // Assert - This should pass when API is implemented
      expect(response.statusCode, 201);

      final responseBody = json.decode(response.body);
      expect(responseBody['id'], isNotNull);
      expect(responseBody['status'], anyOf('pending', 'submitted'));
      expect(responseBody['submittedAt'], isNotNull);
    });

    test('should reject feedback without required fields', () async {
      // Arrange - Missing required userId field
      final invalidFeedback = {
        'content': 'Missing userId',
        'type': 'general'
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(invalidFeedback),
      );

      // Assert
      expect(response.statusCode, 400);

      final responseBody = json.decode(response.body);
      expect(responseBody['error'], anyOf('VALIDATION_ERROR', 'BAD_REQUEST'));
    });

    test('should reject feedback with content exceeding 1000 characters', () async {
      // Arrange - Create content that exceeds 1000 characters
      final longContent = 'A' * 1001;
      final invalidFeedback = {
        'userId': 'test_user_123',
        'content': longContent,
        'type': 'general',
        'deviceInfo': {
          'deviceModel': 'Test Device',
          'operatingSystem': 'Test OS',
          'osVersion': '1.0.0',
          'appVersion': '1.0.0'
        },
        'appVersion': '1.0.0'
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(invalidFeedback),
      );

      // Assert
      expect(response.statusCode, 400);
    });

    test('should reject unauthorized requests', () async {
      // Arrange
      final feedback = {
        'userId': 'test_user_123',
        'content': 'Test feedback',
        'type': 'general',
        'deviceInfo': {
          'deviceModel': 'Test Device',
          'operatingSystem': 'Test OS',
          'osVersion': '1.0.0',
          'appVersion': '1.0.0'
        },
        'appVersion': '1.0.0'
      };

      // Act - No authorization header
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(feedback),
      );

      // Assert
      expect(response.statusCode, 401);
    });

    test('should accept feedback with screenshot URL', () async {
      // Arrange
      final feedbackWithScreenshot = {
        'userId': 'test_user_123',
        'content': 'Found a bug in the timer',
        'type': 'bugReport',
        'screenshotUrl': 'https://example.com/screenshot.jpg',
        'deviceInfo': {
          'deviceModel': 'Test Device',
          'operatingSystem': 'Test OS',
          'osVersion': '1.0.0',
          'appVersion': '1.0.0'
        },
        'appVersion': '1.0.0'
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
        body: json.encode(feedbackWithScreenshot),
      );

      // Assert
      expect(response.statusCode, 201);
    });

    test('should validate feedback type enum values', () async {
      // Arrange - Invalid feedback type
      final invalidFeedback = {
        'userId': 'test_user_123',
        'content': 'Test feedback',
        'type': 'invalid_type', // Not in enum: bugReport, featureRequest, general, uiUx
        'deviceInfo': {
          'deviceModel': 'Test Device',
          'operatingSystem': 'Test OS',
          'osVersion': '1.0.0',
          'appVersion': '1.0.0'
        },
        'appVersion': '1.0.0'
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(invalidFeedback),
      );

      // Assert
      expect(response.statusCode, 400);
    });
  });
}