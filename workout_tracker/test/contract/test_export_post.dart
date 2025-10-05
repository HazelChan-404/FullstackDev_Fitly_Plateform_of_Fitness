import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

/// Contract test for POST /export/workouts endpoint
///
/// This test validates that the data export endpoint
/// conforms to the OpenAPI specification in contracts/data-export-api.yaml
///
/// Note: This test is expected to FAIL until the API is implemented
void main() {
  group('POST /export/workouts Contract Test', () {
    const baseUrl = 'https://api.workouttracker.com/v1';
    const endpoint = '$baseUrl/export/workouts';

    test('should export workout data in JSON format', () async {
      // Arrange
      final exportRequest = {
        'userId': 'test_user_123',
        'format': 'json',
        'dateRange': {
          'startDate': '2023-01-01',
          'endDate': '2023-12-31'
        },
        'includeNotes': true,
        'includeStats': true
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
        body: json.encode(exportRequest),
      );

      // Assert - This should pass when API is implemented
      expect(response.statusCode, 200);

      final responseBody = json.decode(response.body);
      expect(responseBody['exportId'], isNotNull);
      expect(responseBody['format'], equals('json'));
      expect(responseBody['downloadUrl'], isNotNull);
      expect(responseBody['expiresAt'], isNotNull);
      expect(responseBody['size'], isA<int>());
    });

    test('should export workout data in CSV format', () async {
      // Arrange
      final exportRequest = {
        'userId': 'test_user_123',
        'format': 'csv',
        'dateRange': {
          'startDate': '2023-06-01',
          'endDate': '2023-06-30'
        },
        'includeNotes': false,
        'includeStats': true
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
        body: json.encode(exportRequest),
      );

      // Assert
      expect(response.statusCode, 200);

      final responseBody = json.decode(response.body);
      expect(responseBody['format'], equals('csv'));
      expect(responseBody['downloadUrl'], isNotNull);
    });

    test('should export workout data in PDF format', () async {
      // Arrange
      final exportRequest = {
        'userId': 'test_user_123',
        'format': 'pdf',
        'dateRange': {
          'startDate': '2023-01-01',
          'endDate': '2023-03-31'
        },
        'includeNotes': true,
        'includeStats': false
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
        body: json.encode(exportRequest),
      );

      // Assert
      expect(response.statusCode, 200);

      final responseBody = json.decode(response.body);
      expect(responseBody['format'], equals('pdf'));
      expect(responseBody['downloadUrl'], isNotNull);
    });

    test('should reject requests without required fields', () async {
      // Arrange - Missing userId field
      final invalidRequest = {
        'format': 'json',
        'dateRange': {
          'startDate': '2023-01-01',
          'endDate': '2023-12-31'
        }
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(invalidRequest),
      );

      // Assert
      expect(response.statusCode, 400);

      final responseBody = json.decode(response.body);
      expect(responseBody['error'], anyOf('VALIDATION_ERROR', 'BAD_REQUEST'));
    });

    test('should reject invalid format values', () async {
      // Arrange
      final invalidRequest = {
        'userId': 'test_user_123',
        'format': 'xml', // Not supported: json, csv, pdf only
        'dateRange': {
          'startDate': '2023-01-01',
          'endDate': '2023-12-31'
        }
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(invalidRequest),
      );

      // Assert
      expect(response.statusCode, 400);
    });

    test('should reject invalid date range', () async {
      // Arrange - Start date after end date
      final invalidRequest = {
        'userId': 'test_user_123',
        'format': 'json',
        'dateRange': {
          'startDate': '2023-12-31',
          'endDate': '2023-01-01'
        }
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(invalidRequest),
      );

      // Assert
      expect(response.statusCode, 400);
    });

    test('should reject unauthorized requests', () async {
      // Arrange
      final exportRequest = {
        'userId': 'test_user_123',
        'format': 'json',
        'dateRange': {
          'startDate': '2023-01-01',
          'endDate': '2023-12-31'
        }
      };

      // Act - No authorization header
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(exportRequest),
      );

      // Assert
      expect(response.statusCode, 401);
    });

    test('should return valid ISO 8601 date-time for expiresAt', () async {
      // Arrange
      final exportRequest = {
        'userId': 'test_user_123',
        'format': 'json',
        'dateRange': {
          'startDate': '2023-01-01',
          'endDate': '2023-12-31'
        }
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer test_token'
        },
        body: json.encode(exportRequest),
      );

      // Assert
      expect(response.statusCode, 200);

      final responseBody = json.decode(response.body);
      expect(
        () => DateTime.parse(responseBody['expiresAt']),
        returnsNormally,
      );
    });

    test('should validate date format in date range', () async {
      // Arrange - Invalid date format
      final invalidRequest = {
        'userId': 'test_user_123',
        'format': 'json',
        'dateRange': {
          'startDate': '01/01/2023', // Should be YYYY-MM-DD
          'endDate': '2023-12-31'
        }
      };

      // Act
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(invalidRequest),
      );

      // Assert
      expect(response.statusCode, 400);
    });
  });
}