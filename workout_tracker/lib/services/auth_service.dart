import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:workout_tracker/database/app_database.dart';
import 'package:workout_tracker/core/firebase/firebase_auth_service.dart';
import 'package:workout_tracker/core/firebase/auth_error_handler.dart';
import 'package:drift/drift.dart' as drift;

/// Enhanced Authentication service for managing user login/logout
///
/// Handles Firebase Authentication and Google OAuth integration
/// Manages user data persistence and session state
class AuthService {
  final FirebaseAuthService _firebaseAuthService;
  final AppDatabase _database;

  // Stream controllers for authentication state
  final StreamController<User?> _authStateController = StreamController.broadcast();

  AuthService({
    required AppDatabase database,
    FirebaseAuthService? firebaseAuthService,
  })  : _firebaseAuthService = firebaseAuthService ?? FirebaseAuthService(),
        _database = database {
    // Listen to Firebase auth state changes
    _firebaseAuthService.authStateChanges.listen(_handleAuthStateChange);
  }

  /// Stream of authentication state changes
  Stream<User?> get authStateChanges => _authStateController.stream;

  /// Current authenticated user
  User? get currentUser => _firebaseAuthService.currentUser;

  /// Whether user is currently authenticated
  bool get isAuthenticated => currentUser != null;

  /// Handle Firebase auth state changes
  void _handleAuthStateChange(User? firebaseUser) {
    if (firebaseUser != null) {
      _authStateController.add(firebaseUser);
      _updateUserInDatabase(firebaseUser);
    } else {
      _authStateController.add(null);
    }
  }

  /// Update user data in local database
  Future<void> _updateUserInDatabase(User firebaseUser) async {
    try {
      final userCompanion = UsersTableCompanion(
        id: drift.Value(firebaseUser.uid),
        email: drift.Value(firebaseUser.email ?? ''),
        name: drift.Value(firebaseUser.displayName ?? ''),
        avatar: firebaseUser.photoURL != null
            ? drift.Value(firebaseUser.photoURL!)
            : const drift.Value.absent(),
        lastLogin: drift.Value(DateTime.now()),
        createdAt: drift.Value(DateTime.now()),
      );

      await _database.usersDao.upsertUser(userCompanion);

      // Ensure user preferences exist
      await _ensureUserPreferences(firebaseUser.uid);
    } catch (e) {
      // Log error but don't crash authentication
      print('Error updating user in database: $e');
    }
  }

  /// Ensure user preferences exist for the user
  Future<void> _ensureUserPreferences(String userId) async {
    final existingPreferences = await _database.userPreferencesDao
        .getUserPreferences(userId);

    if (existingPreferences == null) {
      // Create default preferences
      final preferencesCompanion = UserPreferencesTableCompanion(
        userId: userId,
        units: const drift.Value('metric'),
        defaultRestTime: const drift.Value(60),
        showInstructions: const drift.Value(true),
        playTimerSounds: const drift.Value(true),
        autoSaveInterval: const drift.Value(30),
        theme: const drift.Value('system'),
        notifications: const drift.Value('{}'),
      );

      await _database.userPreferencesDao.upsertPreferences(preferencesCompanion);
    }
  }

  /// Sign in with Google OAuth
  Future<AuthResult> signInWithGoogle() async {
    try {
      final result = await _firebaseAuthService.signInWithGoogle();

      if (result.success) {
        return AuthResult.success(
          user: result.user,
          message: 'Successfully signed in with Google',
        );
      } else if (result.cancelled) {
        return AuthResult.success(
          user: null,
          message: result.error ?? 'Google sign-in was cancelled',
        );
      } else {
        return AuthResult.failure(
          error: result.error ?? 'Unknown error',
          message: 'Failed to sign in with Google',
        );
      }
    } catch (e) {
      return AuthResult.failure(
        error: e.toString(),
        message: 'Failed to sign in with Google',
      );
    }
  }

  /// Sign out current user
  Future<AuthResult> signOut() async {
    try {
      final result = await _firebaseAuthService.signOut();

      if (result.success) {
        return AuthResult.success(
          user: null,
          message: 'Successfully signed out',
        );
      } else {
        return AuthResult.failure(
          error: result.error ?? 'Unknown error',
          message: 'Failed to sign out',
        );
      }
    } catch (e) {
      return AuthResult.failure(
        error: e.toString(),
        message: 'Failed to sign out',
      );
    }
  }

  /// Sign in anonymously (for testing)
  Future<AuthResult> signInAnonymously() async {
    try {
      final UserCredential userCredential =
          await _auth.signInAnonymously();

      return AuthResult.success(
        user: userCredential.user,
        message: 'Successfully signed in anonymously',
      );
    } catch (e) {
      return AuthResult.failure(
        error: e.toString(),
        message: 'Failed to sign in anonymously',
      );
    }
  }

  /// Get user with preferences from local database
  Future<UserWithPreferences?> getCurrentUserWithPreferences() async {
    if (currentUser == null) return null;

    return await _database.usersDao.getUserWithPreferences(currentUser!.uid);
  }

  /// Update user preferences
  Future<void> updateUserPreferences(
      String userId, UserPreferencesTableCompanion updates) async {
    await _database.userPreferencesDao.updatePreferences(userId, updates);
  }

  /// Get user preferences
  Future<UserPreference?> getUserPreferences(String userId) async {
    return await _database.userPreferencesDao.getUserPreferences(userId);
  }

  /// Update user profile information
  Future<AuthResult> updateUserProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    try {
      if (currentUser == null) {
        return AuthResult.failure(
          error: 'No authenticated user',
          message: 'Please sign in to update profile',
        );
      }

      await currentUser!.updateDisplayName(displayName);
      await currentUser!.updatePhotoURL(photoUrl);

      // Refresh user data
      await currentUser!.reload();

      return AuthResult.success(
        user: currentUser,
        message: 'Profile updated successfully',
      );
    } catch (e) {
      return AuthResult.failure(
        error: e.toString(),
        message: 'Failed to update profile',
      );
    }
  }

  /// Send password reset email
  Future<AuthResult> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);

      return AuthResult.success(
        user: null,
        message: 'Password reset email sent',
      );
    } catch (e) {
      return AuthResult.failure(
        error: e.toString(),
        message: 'Failed to send password reset email',
      );
    }
  }

  /// Delete user account and all associated data
  Future<AuthResult> deleteAccount() async {
    try {
      if (currentUser == null) {
        return AuthResult.failure(
          error: 'No authenticated user',
          message: 'Please sign in to delete account',
        );
      }

      // Delete user data from local database
      await _database.usersDao.deleteUser(currentUser!.uid);

      // Delete Firebase account
      await currentUser!.delete();

      return AuthResult.success(
        user: null,
        message: 'Account deleted successfully',
      );
    } catch (e) {
      return AuthResult.failure(
        error: e.toString(),
        message: 'Failed to delete account',
      );
    }
  }

  /// Dispose resources
  void dispose() {
    _authStateController.close();
  }
}

/// Authentication result wrapper
class AuthResult {
  final User? user;
  final String message;
  final String? error;
  final bool success;

  AuthResult._({
    this.user,
    required this.message,
    this.error,
    required this.success,
  });

  factory AuthResult.success({
    User? user,
    required String message,
  }) {
    return AuthResult._(
      user: user,
      message: message,
      success: true,
    );
  }

  factory AuthResult.failure({
    required String error,
    required String message,
  }) {
    return AuthResult._(
      user: null,
      message: message,
      error: error,
      success: false,
    );
  }

  @override
  String toString() {
    return 'AuthResult{success: $success, message: $message, error: $error}';
  }
}