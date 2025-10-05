import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Contract test for GET /feedback/{id} endpoint
///
/// This test validates that the feedback status retrieval endpoint
/// conforms to the OpenAPI specification in contracts/feedback-api.yaml
///
/// Note: This test is expected to FAIL until the API is implemented
void main() {
  group('GET /feedback/{id} Contract Test', () {
    const baseUrl = 'https://api.workouttracker.com/v1';
    const feedbackId = 'feedback_test_123';

    test('should return feedback status for existing feedback', () async {
      // Arrange
      final endpoint = '$baseUrl/feedback/$feedbackId';

      // Act
      final response = await http.get(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
      );

      // Assert - This should pass when API is implemented
      expect(response.statusCode, 200);

      final responseBody = json.decode(response.body);
      expect(responseBody['id'], equals(feedbackId));
      expect(responseBody['status'], anyOf('pending', 'submitted', 'reviewed'));
      expect(responseBody['submittedAt'], isNotNull);
      expect(responseBody['reviewedAt'], isA<String?>());
    });

    test('should return 404 for non-existent feedback', () async {
      // Arrange
      final nonExistentId = 'feedback_nonexistent_123';
      final endpoint = '$baseUrl/feedback/$nonExistentId';

      // Act
      final response = await http.get(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
      );

      // Assert
      expect(response.statusCode, 404);

      final responseBody = json.decode(response.body);
      expect(responseBody['error'], anyOf('NOT_FOUND', 'NOT_FOUND_ERROR'));
    });

    test('should reject unauthorized requests', () async {
      // Arrange
      final endpoint = '$baseUrl/feedback/$feedbackId';

      // Act - No authorization header
      final response = await http.get(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
      );

      // Assert
      expect(response.statusCode, 401);
    });

    test('should return valid date-time formats', () async {
      // Arrange
      final endpoint = '$baseUrl/feedback/$feedbackId';

      // Act
      final response = await http.get(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
      );

      // Assert
      expect(response.statusCode, 200);

      final responseBody = json.decode(response.body);

      // Validate date-time format (ISO 8601)
      expect(
        () => DateTime.parse(responseBody['submittedAt']),
        returnsNormally,
      );

      // reviewedAt can be null
      if (responseBody['reviewedAt'] != null) {
        expect(
          () => DateTime.parse(responseBody['reviewedAt']),
          returnsNormally,
        );
      }
    });

    test('should validate feedback status enum values', () async {
      // Arrange
      final endpoint = '$baseUrl/feedback/$feedbackId';

      // Act
      final response = await http.get(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
      );

      // Assert
      expect(response.statusCode, 200);

      final responseBody = json.decode(response.body);
      expect(responseBody['status'], anyOf('pending', 'submitted', 'reviewed'));
    });

    test('should handle malformed feedback IDs gracefully', () async {
      // Arrange - Using special characters that might break URLs
      final malformedId = 'feedback/../123';
      final endpoint = '$baseUrl/feedback/$malformedId';

      // Act
      final response = await http.get(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
      );

      // Assert - Should return 404 or 400, not 500 (server error)
      expect(response.statusCode, anyOf(400, 404));
    });
  });
}