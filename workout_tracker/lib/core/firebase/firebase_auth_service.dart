import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:workout_tracker/core/firebase/firebase_config.dart';

/// Enhanced Firebase Authentication service
class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseConfig.auth;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Stream controllers for auth state changes
  final StreamController<User?> _authStateController =
      StreamController<User?>.broadcast();

  /// Stream of auth state changes
  Stream<User?> get authStateChanges =>
      _authStateController.stream;

  /// Current user
  User? get currentUser => _auth.currentUser;

  /// Auth state changes stream
  Stream<User?> get firebaseAuthStateChanges => _auth.authStateChanges();

  /// Initialize auth service and listen to auth state changes
  void initialize() {
    // Listen to Firebase auth state changes
    _auth.authStateChanges().listen((User? user) {
      debugPrint('🔐 Auth state changed: ${user?.uid ?? "null"}');
      _authStateController.add(user);
    });
  }

  /// Sign in with Google
  Future<AuthResult> signInWithGoogle() async {
    try {
      debugPrint('🔐 Starting Google sign-in process...');

      // Check if Google Sign-In is available
      if (!_googleSignIn.isSignedIn()) {
        debugPrint('🔐 Checking Google Sign-In availability...');

        // Attempt silent sign-in first
        final GoogleSignInAccount? googleUser = await _googleSignIn.signInSilently();
        if (googleUser != null) {
          debugPrint('🔐 Silent sign-in successful');
          return await _handleGoogleSignIn(googleUser);
        }
      }

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        debugPrint('🔐 Google sign-in cancelled by user');
        return AuthResult.cancelled('Sign-in cancelled');
      }

      debugPrint('🔐 Google sign-in successful, proceeding with Firebase...');
      return await _handleGoogleSignIn(googleUser);

    } on FirebaseAuthException catch (e) {
      debugPrint('🔐 Firebase Auth error: ${e.code} - ${e.message}');
      return _handleFirebaseAuthException(e);
    } on GoogleSignInException catch (e) {
      debugPrint('🔐 Google Sign-In error: ${e.error?.code} - ${e.error?.message}');
      return AuthResult.error('Google Sign-In failed: ${e.error?.message ?? e.message}');
    } catch (e) {
      debugPrint('🔐 Unexpected error during Google sign-in: $e');
      return AuthResult.error('Unexpected error: $e');
    }
  }

  /// Handle Google Sign-In result
  Future<AuthResult> _handleGoogleSignIn(GoogleSignInAccount googleUser) async {
    try {
      // Get the auth details from the sign in
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      final User? user = userCredential.user;
      if (user != null) {
        debugPrint('🔐 Firebase sign-in successful: ${user.email}');

        // Update user profile if needed
        await _updateUserProfile(user, googleUser);

        return AuthResult.success(user);
      } else {
        return AuthResult.error('Failed to get user after sign-in');
      }
    } catch (e) {
      debugPrint('🔐 Error handling Google sign-in: $e');
      return AuthResult.error('Failed to process Google sign-in: $e');
    }
  }

  /// Update user profile with Google account information
  Future<void> _updateUserProfile(User user, GoogleSignInAccount googleUser) async {
    try {
      // Check if profile needs updating
      bool needsUpdate = false;

      if (user.displayName?.isEmpty ?? true) {
        needsUpdate = true;
      }

      if (user.photoURL?.isEmpty ?? true) {
        needsUpdate = true;
      }

      if (needsUpdate) {
        await user.updateProfile(
          displayName: googleUser.displayName ?? user.email?.split('@')[0],
          photoURL: googleUser.photoUrl,
        );
        debugPrint('🔐 User profile updated');
      }
    } catch (e) {
      debugPrint('⚠️ Failed to update user profile: $e');
    }
  }

  /// Sign in anonymously
  Future<AuthResult> signInAnonymously() async {
    try {
      debugPrint('🔐 Starting anonymous sign-in...');

      final UserCredential userCredential = await _auth.signInAnonymously();
      final User? user = userCredential.user;

      if (user != null) {
        debugPrint('🔐 Anonymous sign-in successful: ${user.uid}');
        return AuthResult.success(user);
      } else {
        return AuthResult.error('Failed to create anonymous user');
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('🔐 Anonymous sign-in error: ${e.code} - ${e.message}');
      return _handleFirebaseAuthException(e);
    } catch (e) {
      debugPrint('🔐 Unexpected error during anonymous sign-in: $e');
      return AuthResult.error('Unexpected error: $e');
    }
  }

  /// Sign out current user
  Future<AuthResult> signOut() async {
    try {
      debugPrint('🔐 Signing out...');

      // Sign out from Google if applicable
      if (_googleSignIn.currentUser != null) {
        await _googleSignIn.signOut();
      }

      // Sign out from Firebase
      await _auth.signOut();

      debugPrint('🔐 Sign-out successful');
      return AuthResult.success(null);
    } catch (e) {
      debugPrint('🔐 Error during sign-out: $e');
      return AuthResult.error('Failed to sign out: $e');
    }
  }

  /// Delete current user account
  Future<AuthResult> deleteAccount() async {
    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        return AuthResult.error('No user is currently signed in');
      }

      debugPrint('🔐 Deleting user account: ${user.uid}');

      // Delete user from Firebase
      await user.delete();

      // Sign out from Google if applicable
      if (_googleSignIn.currentUser != null) {
        await _googleSignIn.signOut();
      }

      debugPrint('🔐 Account deleted successfully');
      return AuthResult.success(null);
    } on FirebaseAuthException catch (e) {
      debugPrint('🔐 Account deletion error: ${e.code} - ${e.message}');
      return _handleFirebaseAuthException(e);
    } catch (e) {
      debugPrint('🔐 Unexpected error during account deletion: $e');
      return AuthResult.error('Unexpected error: $e');
    }
  }

  /// Reload current user
  Future<void> reloadUser() async {
    try {
      await _auth.currentUser?.reload();
      debugPrint('🔐 User profile reloaded');
    } catch (e) {
      debugPrint('⚠️ Failed to reload user: $e');
    }
  }

  /// Handle Firebase Auth exceptions
  AuthResult _handleFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return AuthResult.error('User not found. Please sign up first.');
      case 'wrong-password':
        return AuthResult.error('Invalid password. Please try again.');
      case 'email-already-in-use':
        return AuthResult.error('Email is already in use. Please use a different email.');
      case 'weak-password':
        return AuthResult.error('Password is too weak. Please choose a stronger password.');
      case 'invalid-email':
        return AuthResult.error('Invalid email address. Please check and try again.');
      case 'user-disabled':
        return AuthResult.error('This account has been disabled. Please contact support.');
      case 'too-many-requests':
        return AuthResult.error('Too many failed attempts. Please try again later.');
      case 'operation-not-allowed':
        return AuthResult.error('This operation is not enabled. Please contact support.');
      case 'network-request-failed':
        return AuthResult.error('Network error. Please check your connection and try again.');
      default:
        return AuthResult.error('Authentication error: ${e.message ?? "Unknown error"}');
    }
  }

  /// Dispose resources
  void dispose() {
    _authStateController.close();
  }
}

/// Authentication result wrapper
class AuthResult {
  final bool success;
  final User? user;
  final String? error;
  final bool cancelled;

  const AuthResult._({
    required this.success,
    this.user,
    this.error,
    this.cancelled = false,
  });

  /// Success result
  factory AuthResult.success(User? user) => AuthResult._(
    success: true,
    user: user,
  );

  /// Error result
  factory AuthResult.error(String error) => AuthResult._(
    success: false,
    error: error,
  );

  /// Cancelled result
  factory AuthResult.cancelled(String message) => AuthResult._(
    success: false,
    error: message,
    cancelled: true,
  );

  @override
  String toString() {
    if (success) {
      return 'AuthResult.success(user: ${user?.uid})';
    } else if (cancelled) {
      return 'AuthResult.cancelled(message: $error)';
    } else {
      return 'AuthResult.error(error: $error)';
    }
  }
}