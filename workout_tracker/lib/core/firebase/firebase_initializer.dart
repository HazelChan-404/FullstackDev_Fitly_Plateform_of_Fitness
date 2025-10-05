import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_config.dart';
import 'firebase_auth_service.dart';

/// Firebase initialization and management service
class FirebaseInitializer {
  static final FirebaseInitializer _instance = FirebaseInitializer._internal();
  factory FirebaseInitializer() => _instance;
  FirebaseInitializer._internal();

  bool _isInitialized = false;
  final FirebaseAuthService _authService = FirebaseAuthService();

  /// Initialize Firebase and all related services
  Future<bool> initialize() async {
    if (_isInitialized) {
      debugPrint('🔥 Firebase already initialized');
      return true;
    }

    try {
      debugPrint('🔥 Initializing Firebase...');

      // Initialize Firebase core
      await FirebaseConfig.initialize();

      // Initialize auth service
      _authService.initialize();

      _isInitialized = true;
      debugPrint('✅ Firebase initialization completed successfully');

      return true;
    } catch (e) {
      debugPrint('❌ Firebase initialization failed: $e');
      return false;
    }
  }

  /// Get auth service instance
  FirebaseAuthService get authService => _authService;

  /// Check if Firebase is initialized
  bool get isInitialized => _isInitialized;

  /// Dispose resources
  void dispose() {
    _authService.dispose();
    debugPrint('🔥 Firebase resources disposed');
  }
}

/// Firebase initialization provider
class FirebaseProvider {
  static final FirebaseProvider _instance = FirebaseProvider._internal();
  factory FirebaseProvider() => _instance;
  FirebaseProvider._internal();

  final FirebaseInitializer _initializer = FirebaseInitializer();

  /// Initialize Firebase
  Future<bool> initialize() async {
    return await _initializer.initialize();
  }

  /// Get auth service
  FirebaseAuthService get auth => _initializer.authService;

  /// Check if initialized
  bool get isInitialized => _initializer.isInitialized;

  /// Dispose
  void dispose() {
    _initializer.dispose();
  }
}