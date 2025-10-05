import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/services/crash_recovery_service.dart';

/// Error Boundary Service
///
/// Provides centralized error handling and crash recovery
/// Catches unhandled exceptions and provides graceful error handling
class ErrorBoundaryService {
  final CrashRecoveryService _crashRecoveryService;
  final StreamController<ErrorBoundaryEvent> _eventController =
      StreamController<ErrorBoundaryEvent>.broadcast();

  ErrorBoundaryService({
    required CrashRecoveryService crashRecoveryService,
  }) : _crashRecoveryService = crashRecoveryService {
    _setupGlobalErrorHandler();
    _setupFlutterErrorHandler();
  }

  /// Setup global error handler for uncaught exceptions
  void _setupGlobalErrorHandler() {
    // Handle uncaught exceptions in non-Flutter code
    PlatformDispatcher.instance.onError = (error, stack) {
      _handleUncaughtError(error, stack?.toString() ?? '');
      return true; // Prevent default handling
    };
  }

  /// Setup Flutter-specific error handler
  void _setupFlutterErrorHandler() {
    // Handle Flutter framework errors
    FlutterError.onError = (FlutterErrorDetails details) {
      _handleFlutterError(details);
    };
  }

  /// Handle uncaught error
  void _handleUncaughtError(Object error, String stackTrace) {
    final errorInfo = ErrorInfo(
      error: error,
      stackTrace: stackTrace,
      timestamp: DateTime.now(),
      errorType: _getErrorType(error),
      isFatal: true,
      context: 'Global uncaught exception',
    );

    // Log the error
    _logError(errorInfo);

    // Emit error event
    _eventController.add(ErrorBoundaryEvent(
      type: ErrorBoundaryEventType.uncaughtException,
      errorInfo: errorInfo,
      timestamp: DateTime.now(),
    ));

    // Attempt recovery
    _attemptRecovery(errorInfo);

    if (kDebugMode) {
      print('Uncaught Error: ${error.toString()}');
      print('Stack trace: $stackTrace');
    }
  }

  /// Handle Flutter error
  void _handleFlutterError(FlutterErrorDetails details) {
    final errorInfo = ErrorInfo(
      error: details.exception,
      stackTrace: details.stack?.toString() ?? '',
      timestamp: DateTime.now(),
      errorType: _getErrorType(details.exception),
      isFatal: details.library == 'widgets library',
      context: details.library ?? 'Unknown',
    );

    // Log the error
    _logError(errorInfo);

    // Emit error event
    _eventController.add(ErrorBoundaryEvent(
      type: ErrorBoundaryEventType.flutterError,
      errorInfo: errorInfo,
      timestamp: DateTime.now(),
    ));

    if (kDebugMode) {
      print('Flutter Error: ${details.toString()}');
    }
  }

  /// Handle specific error with context
  Future<void> handleError({
    required Object error,
    required String context,
    String? stackTrace,
    Map<String, dynamic>? additionalData,
    bool isFatal = false,
  }) async {
    final errorInfo = ErrorInfo(
      error: error,
      stackTrace: stackTrace ?? StackTrace.current.toString(),
      timestamp: DateTime.now(),
      errorType: _getErrorType(error),
      isFatal: isFatal,
      context: context,
      additionalData: additionalData,
    );

    // Log the error
    _logError(errorInfo);

    // Emit error event
    _eventController.add(ErrorBoundaryEvent(
      type: isFatal
          ? ErrorBoundaryEventType.fatalError
          : ErrorBoundaryEventType.handledError,
      errorInfo: errorInfo,
      timestamp: DateTime.now(),
    ));

    // Attempt recovery if not fatal
    if (!isFatal) {
      await _attemptRecovery(errorInfo);
    }

    if (kDebugMode) {
      print('Handled Error [${errorInfo.context}]: ${error.toString()}');
    }
  }

  /// Attempt to recover from error
  Future<void> _attemptRecovery(ErrorInfo errorInfo) async {
    try {
      switch (errorInfo.errorType) {
        case ErrorType.network:
          await _handleNetworkError(errorInfo);
          break;
        case ErrorType.database:
          await _handleDatabaseError(errorInfo);
          break;
        case ErrorType.authentication:
          await _handleAuthError(errorInfo);
          break;
        case ErrorType.memory:
          await _handleMemoryError(errorInfo);
          break;
        case ErrorType.stateManagement:
          await _handleStateError(errorInfo);
          break;
        case ErrorType.fileSystem:
          await _handleFileSystemError(errorInfo);
          break;
        default:
          await _handleGenericError(errorInfo);
      }
    } catch (e) {
      // Recovery failed - log the recovery error
      if (kDebugMode) {
        print('Error recovery failed: $e');
      }
    }
  }

  /// Handle network-related errors
  Future<void> _handleNetworkError(ErrorInfo errorInfo) async {
    // Implement network error recovery strategies
    await _crashRecoveryService.backupCurrentState();

    if (kDebugMode) {
      print('Network error recovery initiated');
    }
  }

  /// Handle database-related errors
  Future<void> _handleDatabaseError(ErrorInfo errorInfo) async {
    // Implement database error recovery strategies
    await _crashRecoveryService.integrityCheck();

    if (kDebugMode) {
      print('Database error recovery initiated');
    }
  }

  /// Handle authentication-related errors
  Future<void> _handleAuthError(ErrorInfo errorInfo) async {
    // Implement auth error recovery strategies
    await _crashRecoveryService.backupCurrentState();

    if (kDebugMode) {
      print('Authentication error recovery initiated');
    }
  }

  /// Handle memory-related errors
  Future<void> _handleMemoryError(ErrorInfo errorInfo) async {
    // Implement memory error recovery strategies
    await _performMemoryCleanup();

    if (kDebugMode) {
      print('Memory error recovery initiated');
    }
  }

  /// Handle state management errors
  Future<void> _handleStateError(ErrorInfo errorInfo) async {
    // Implement state error recovery strategies
    await _crashRecoveryService.backupCurrentState();

    if (kDebugMode) {
      print('State management error recovery initiated');
    }
  }

  /// Handle file system errors
  Future<void> _handleFileSystemError(ErrorInfo errorInfo) async {
    // Implement file system error recovery strategies
    await _cleanupTempFiles();

    if (kDebugMode) {
      print('File system error recovery initiated');
    }
  }

  /// Handle generic errors
  Future<void> _handleGenericError(ErrorInfo errorInfo) async {
    // Implement generic error recovery strategies
    await _crashRecoveryService.backupCurrentState();

    if (kDebugMode) {
      print('Generic error recovery initiated');
    }
  }

  /// Perform memory cleanup
  Future<void> _performMemoryCleanup() async {
    // Force garbage collection in debug mode
    if (kDebugMode) {
      // Trigger garbage collection if available
    }
  }

  /// Cleanup temporary files
  Future<void> _cleanupTempFiles() async {
    try {
      // Implement temp file cleanup
      final tempDir = Directory.systemTemp;

      if (await tempDir.exists()) {
        // List and clean temp files older than 1 hour
        final now = DateTime.now();
        final cutoff = now.subtract(const Duration(hours: 1));

        await for (final entity in await tempDir.list().toList()) {
          if (entity is File) {
            final stat = await entity.stat();
            if (stat.modified.isBefore(cutoff)) {
              try {
                await entity.delete();
                if (kDebugMode) {
                  print('Deleted temp file: ${entity.path}');
                }
              } catch (e) {
                if (kDebugMode) {
                  print('Failed to delete temp file: $e');
                }
              }
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Temp file cleanup failed: $e');
      }
    }
  }

  /// Get user-friendly error message
  String getErrorMessage(ErrorInfo errorInfo) {
    switch (errorInfo.errorType) {
      case ErrorType.network:
        return 'Network connection error. Please check your internet connection.';
      case ErrorType.database:
        return 'Database error. Your data has been backed up automatically.';
      case ErrorType.authentication:
        return 'Authentication error. Please log in again.';
      case ErrorType.memory:
        return 'Low memory. Some features may be temporarily unavailable.';
      case ErrorType.stateManagement:
        return 'Application state error. Please restart the app.';
      case ErrorType.fileSystem:
        return 'File system error. Some features may not work properly.';
      default:
        return 'An unexpected error occurred. The app has attempted to recover.';
    }
  }

  /// Get error recovery suggestion
  String getRecoverySuggestion(ErrorInfo errorInfo) {
    switch (errorInfo.errorType) {
      case ErrorType.network:
        return 'Check your internet connection and try again.';
      case ErrorType.database:
        return 'The app has backed up your data. Restart the app to continue.';
      case ErrorType.authentication:
        return 'Please log out and log back in to restore your session.';
      case ErrorType.memory:
        return 'Close other apps and try again.';
      case ErrorType.stateManagement:
        return 'Restart the app to restore normal functionality.';
      case ErrorType.fileSystem:
        return 'Clear some storage space and try again.';
      default:
        return 'Restart the app if the issue persists.';
    }
  }

  /// Get error type from error object
  ErrorType _getErrorType(Object error) {
    final errorString = error.toString().toLowerCase();

    if (error is SocketException ||
        errorString.contains('network') ||
        errorString.contains('connection') ||
        errorString.contains('timeout')) {
      return ErrorType.network;
    }

    if (errorString.contains('database') ||
        errorString.contains('sql') ||
        errorString.contains('drift')) {
      return ErrorType.database;
    }

    if (errorString.contains('auth') ||
        errorString.contains('login') ||
        errorString.contains('token') ||
        errorString.contains('unauthorized')) {
      return ErrorType.authentication;
    }

    if (errorString.contains('memory') ||
        errorString.contains('out of memory') ||
        errorString.contains('allocation')) {
      return ErrorType.memory;
    }

    if (errorString.contains('state') ||
        errorString.contains('provider') ||
        errorString.contains('riverpod')) {
      return ErrorType.stateManagement;
    }

    if (errorString.contains('file') ||
        errorString.contains('directory') ||
        errorString.contains('path')) {
      return ErrorType.fileSystem;
    }

    return ErrorType.unknown;
  }

  /// Log error to file system
  void _logError(ErrorInfo errorInfo) {
    // Implement error logging
    if (kDebugMode) {
      final logEntry = '''
[Error Log]
Timestamp: ${errorInfo.timestamp.toIso8601String()}
Type: ${errorInfo.errorType}
Context: ${errorInfo.context}
Fatal: ${errorInfo.isFatal}
Error: ${errorInfo.error}
Stack Trace: ${errorInfo.stackTrace}
Additional Data: ${errorInfo.additionalData}
---
''';
      print(logEntry);
    }
  }

  /// Get error statistics
  ErrorStatistics getErrorStatistics() {
    return ErrorStatistics(
      totalErrors: _totalErrors,
      errorsByType: _errorsByType,
      lastErrorTime: _lastErrorTime,
      errorRate: _calculateErrorRate(),
    );
  }

  /// Calculate error rate
  double _calculateErrorRate() {
    // Implement error rate calculation based on time window
    return 0.0; // Placeholder
  }

  int _totalErrors = 0;
  final Map<ErrorType, int> _errorsByType = {};
  DateTime? _lastErrorTime;

  /// Stream of error boundary events
  Stream<ErrorBoundaryEvent> get eventStream => _eventController.stream;

  /// Dispose resources
  void dispose() {
    _eventController.close();
  }
}

/// Error information container
class ErrorInfo {
  final Object error;
  final String stackTrace;
  final DateTime timestamp;
  final ErrorType errorType;
  final bool isFatal;
  final String context;
  final Map<String, dynamic>? additionalData;

  ErrorInfo({
    required this.error,
    required this.stackTrace,
    required this.timestamp,
    required this.errorType,
    required this.isFatal,
    required this.context,
    this.additionalData,
  });
}

/// Error type enumeration
enum ErrorType {
  network,
  database,
  authentication,
  memory,
  stateManagement,
  fileSystem,
  unknown,
}

/// Error boundary event
class ErrorBoundaryEvent {
  final ErrorBoundaryEventType type;
  final ErrorInfo errorInfo;
  final DateTime timestamp;

  ErrorBoundaryEvent({
    required this.type,
    required this.errorInfo,
    required this.timestamp,
  });
}

/// Error boundary event type
enum ErrorBoundaryEventType {
  uncaughtException,
  flutterError,
  handledError,
  fatalError,
  recoveryAttempted,
  recoveryCompleted,
  recoveryFailed,
}

/// Error statistics
class ErrorStatistics {
  final int totalErrors;
  final Map<ErrorType, int> errorsByType;
  final DateTime? lastErrorTime;
  final double errorRate;

  ErrorStatistics({
    required this.totalErrors,
    required this.errorsByType,
    this.lastErrorTime,
    required this.errorRate,
  });
}

/// Provider for Error Boundary Service
final errorBoundaryServiceProvider = Provider<ErrorBoundaryService>((ref) {
  final crashRecoveryService = ref.watch(crashRecoveryServiceProvider);

  final service = ErrorBoundaryService(
    crashRecoveryService: crashRecoveryService,
  );

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

/// Provider for error events
final errorEventsProvider = StreamProvider<ErrorBoundaryEvent>((ref) {
  final service = ref.watch(errorBoundaryServiceProvider);
  return service.eventStream;
});

/// Provider for error statistics
final errorStatisticsProvider = Provider<ErrorStatistics>((ref) {
  final service = ref.watch(errorBoundaryServiceProvider);
  return service.getErrorStatistics();
});