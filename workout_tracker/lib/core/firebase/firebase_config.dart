import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

/// Firebase configuration and initialization
class FirebaseConfig {
  static FirebaseApp? _app;
  static bool _isInitialized = false;

  /// Initialize Firebase for the current platform
  static Future<FirebaseApp> initialize() async {
    if (_isInitialized) {
      return _app!;
    }

    try {
      // Configure Firebase options based on platform
      final options = _getFirebaseOptions();

      // Initialize Firebase
      _app = await Firebase.initializeApp(
        options: options,
        name: 'workout-tracker',
      );

      // Configure auth settings
      await _configureAuthSettings();

      _isInitialized = true;

      debugPrint('✅ Firebase initialized successfully');
      return _app!;
    } catch (e) {
      debugPrint('❌ Failed to initialize Firebase: $e');
      rethrow;
    }
  }

  /// Get Firebase options for current platform
  static FirebaseOptions _getFirebaseOptions() {
    if (kIsWeb) {
      return _getWebOptions();
    } else if (Platform.isAndroid) {
      return _getAndroidOptions();
    } else if (Platform.isIOS) {
      return _getIOSOptions();
    } else {
      throw UnsupportedError('Platform not supported');
    }
  }

  /// Web Firebase configuration
  static FirebaseOptions _getWebOptions() {
    return const FirebaseOptions(
      apiKey: 'your-web-api-key',
      appId: 'your-web-app-id',
      messagingSenderId: 'your-sender-id',
      projectId: 'workout-tracker-12345',
      authDomain: 'workout-tracker-12345.firebaseapp.com',
      storageBucket: 'workout-tracker-12345.appspot.com',
      measurementId: 'your-measurement-id',
    );
  }

  /// Android Firebase configuration
  static FirebaseOptions _getAndroidOptions() {
    return const FirebaseOptions(
      apiKey: 'your-android-api-key',
      appId: 'your-android-app-id',
      messagingSenderId: 'your-sender-id',
      projectId: 'workout-tracker-12345',
      storageBucket: 'workout-tracker-12345.appspot.com',
      androidClientId: 'your-android-client-id',
    );
  }

  /// iOS Firebase configuration
  static FirebaseOptions _getIOSOptions() {
    return const FirebaseOptions(
      apiKey: 'your-ios-api-key',
      appId: 'your-ios-app-id',
      messagingSenderId: 'your-sender-id',
      projectId: 'workout-tracker-12345',
      storageBucket: 'workout-tracker-12345.appspot.com',
      iosClientId: 'your-ios-client-id',
      iosBundleId: 'com.example.workoutTracker',
    );
  }

  /// Configure Firebase Auth settings
  static Future<void> _configureAuthSettings() async {
    try {
      // Set auth language
      await FirebaseAuth.instance.setLanguageCode('en');

      // Configure persistence
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);

      debugPrint('✅ Firebase Auth settings configured');
    } catch (e) {
      debugPrint('⚠️ Failed to configure auth settings: $e');
    }
  }

  /// Get current Firebase app instance
  static FirebaseApp? get app => _app;

  /// Check if Firebase is initialized
  static bool get isInitialized => _isInitialized;

  /// Get current user
  static User? get currentUser => FirebaseAuth.instance.currentUser;

  /// Get auth instance
  static FirebaseAuth get auth => FirebaseAuth.instance;
}