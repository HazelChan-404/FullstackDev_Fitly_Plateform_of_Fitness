import 'package:flutter_test/flutter_test.dart';
import 'package:workout_tracker/models/user.dart';

void main() {
  group('User Model Tests', () {
    test('User should create with required fields', () {
      // Arrange
      const userId = 'test-user-id';
      const email = 'test@example.com';
      const displayName = 'Test User';

      // Act
      final user = User(
        id: userId,
        email: email,
        displayName: displayName,
      );

      // Assert
      expect(user.id, equals(userId));
      expect(user.email, equals(email));
      expect(user.displayName, equals(displayName));
      expect(user.createdAt, isNotNull);
      expect(user.updatedAt, isNotNull);
      expect(user.isActive, isTrue);
      expect(user.isEmailVerified, isFalse);
    });

    test('User should create with optional fields', () {
      // Arrange
      const userId = 'test-user-id';
      const email = 'test@example.com';
      const displayName = 'Test User';
      const photoUrl = 'https://example.com/photo.jpg';
      final createdAt = DateTime.now().subtract(const Duration(days: 1));
      final updatedAt = DateTime.now();

      // Act
      final user = User(
        id: userId,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        createdAt: createdAt,
        updatedAt: updatedAt,
        isActive: false,
        isEmailVerified: true,
      );

      // Assert
      expect(user.photoUrl, equals(photoUrl));
      expect(user.createdAt, equals(createdAt));
      expect(user.updatedAt, equals(updatedAt));
      expect(user.isActive, isFalse);
      expect(user.isEmailVerified, isTrue);
    });

    test('User should copy with updated values', () {
      // Arrange
      final originalUser = User(
        id: 'test-user-id',
        email: 'test@example.com',
        displayName: 'Test User',
      );

      // Act
      final updatedUser = originalUser.copyWith(
        displayName: 'Updated User',
        isEmailVerified: true,
      );

      // Assert
      expect(updatedUser.id, equals(originalUser.id));
      expect(updatedUser.email, equals(originalUser.email));
      expect(updatedUser.displayName, equals('Updated User'));
      expect(updatedUser.isEmailVerified, isTrue);
      expect(updatedUser.updatedAt.isAfter(originalUser.updatedAt), isTrue);
    });

    test('User should serialize to JSON correctly', () {
      // Arrange
      final user = User(
        id: 'test-user-id',
        email: 'test@example.com',
        displayName: 'Test User',
        photoUrl: 'https://example.com/photo.jpg',
        isActive: true,
        isEmailVerified: false,
      );

      // Act
      final json = user.toJson();

      // Assert
      expect(json['id'], equals('test-user-id'));
      expect(json['email'], equals('test@example.com'));
      expect(json['displayName'], equals('Test User'));
      expect(json['photoUrl'], equals('https://example.com/photo.jpg'));
      expect(json['isActive'], isTrue);
      expect(json['isEmailVerified'], isFalse);
      expect(json['createdAt'], isA<String>());
      expect(json['updatedAt'], isA<String>());
    });

    test('User should deserialize from JSON correctly', () {
      // Arrange
      final json = {
        'id': 'test-user-id',
        'email': 'test@example.com',
        'displayName': 'Test User',
        'photoUrl': 'https://example.com/photo.jpg',
        'isActive': true,
        'isEmailVerified': false,
        'createdAt': '2023-01-01T00:00:00.000Z',
        'updatedAt': '2023-01-01T00:00:00.000Z',
      };

      // Act
      final user = User.fromJson(json);

      // Assert
      expect(user.id, equals('test-user-id'));
      expect(user.email, equals('test@example.com'));
      expect(user.displayName, equals('Test User'));
      expect(user.photoUrl, equals('https://example.com/photo.jpg'));
      expect(user.isActive, isTrue);
      expect(user.isEmailVerified, isFalse);
    });

    test('User should handle partial JSON data', () {
      // Arrange
      final json = {
        'id': 'test-user-id',
        'email': 'test@example.com',
        'displayName': 'Test User',
      };

      // Act
      final user = User.fromJson(json);

      // Assert
      expect(user.id, equals('test-user-id'));
      expect(user.email, equals('test@example.com'));
      expect(user.displayName, equals('Test User'));
      expect(user.photoUrl, isNull);
      expect(user.isActive, isTrue); // Default value
      expect(user.isEmailVerified, isFalse); // Default value
    });

    test('User should validate email format', () {
      // Test valid emails
      expect(User.isValidEmail('test@example.com'), isTrue);
      expect(User.isValidEmail('user.name+tag@domain.co.uk'), isTrue);
      expect(User.isValidEmail('user123@test-domain.com'), isTrue);

      // Test invalid emails
      expect(User.isValidEmail('invalid-email'), isFalse);
      expect(User.isValidEmail('@domain.com'), isFalse);
      expect(User.isValidEmail('user@'), isFalse);
      expect(User.isValidEmail('user..name@domain.com'), isFalse);
      expect(User.isValidEmail(''), isFalse);
      expect(User.isValidEmail(null), isFalse);
    });

    test('User should validate display name', () {
      // Test valid display names
      expect(User.isValidDisplayName('John Doe'), isTrue);
      expect(User.isValidDisplayName('Alice'), isTrue);
      expect(User.isValidDisplayName('Bob Smith Jr.'), isTrue);

      // Test invalid display names
      expect(User.isValidDisplayName(''), isFalse);
      expect(User.isValidDisplayName(null), isFalse);
      expect(User.isValidDisplayName('a' * 51), isFalse); // Too long
    });

    test('User should support equality comparison', () {
      // Arrange
      final user1 = User(
        id: 'test-user-id',
        email: 'test@example.com',
        displayName: 'Test User',
      );

      final user2 = User(
        id: 'test-user-id',
        email: 'test@example.com',
        displayName: 'Test User',
      );

      final user3 = User(
        id: 'different-user-id',
        email: 'test@example.com',
        displayName: 'Test User',
      );

      // Assert
      expect(user1, equals(user2));
      expect(user1, isNot(equals(user3)));
    });

    test('User should have correct toString representation', () {
      // Arrange
      final user = User(
        id: 'test-user-id',
        email: 'test@example.com',
        displayName: 'Test User',
      );

      // Act
      final stringRepresentation = user.toString();

      // Assert
      expect(stringRepresentation, contains('User'));
      expect(stringRepresentation, contains('test-user-id'));
      expect(stringRepresentation, contains('test@example.com'));
      expect(stringRepresentation, contains('Test User'));
    });

    test('User should handle null values gracefully', () {
      // Arrange & Act
      final user = User(
        id: 'test-user-id',
        email: 'test@example.com',
        displayName: null,
      );

      // Assert
      expect(user.displayName, isNull);
      expect(user.photoUrl, isNull);
      expect(user.isActive, isTrue); // Default value
      expect(user.isEmailVerified, isFalse); // Default value
    });

    group('User Validation Tests', () {
      test('should validate user creation with invalid data', () {
        // Test with invalid email
        expect(
          () => User(
            id: 'test-id',
            email: 'invalid-email',
            displayName: 'Test User',
          ),
          throwsA(isA<ArgumentError>()),
        );

        // Test with empty display name
        expect(
          () => User(
            id: 'test-id',
            email: 'test@example.com',
            displayName: '',
          ),
          throwsA(isA<ArgumentError>()),
        );

        // Test with null ID
        expect(
          () => User(
            id: '',
            email: 'test@example.com',
            displayName: 'Test User',
          ),
          throwsA(isA<ArgumentError>()),
        );
      });

      test('should trim display name whitespace', () {
        // Arrange
        final user = User(
          id: 'test-user-id',
          email: 'test@example.com',
          displayName: '  Test User  ',
        );

        // Assert
        expect(user.displayName, equals('Test User'));
      });
    });
  });
}