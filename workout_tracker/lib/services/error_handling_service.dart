import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/services/network_connectivity_service.dart';
import 'package:workout_tracker/services/offline_request_queue.dart';

/// Error Handling Service
///
/// Centralized error handling with retry strategies and fallback mechanisms
/// Provides intelligent error recovery and user-friendly error messages
class ErrorHandlingService {
  final NetworkConnectivityService _connectivityService;
  final OfflineRequestQueue _offlineQueue;

  final StreamController<ErrorEvent> _errorController =
      StreamController<ErrorEvent>.broadcast();

  final Map<String, ErrorRetryConfig> _retryConfigurations = {};
  final Map<String, int> _retryAttempts = {};

  ErrorHandlingService({
    required NetworkConnectivityService connectivityService,
    required OfflineRequestQueue offlineQueue,
  }) : _connectivityService = connectivityService,
       _offlineQueue = offlineQueue {
    _initializeDefaultConfigurations();
  }

  /// Initialize default retry configurations
  void _initializeDefaultConfigurations() {
    // Network-related errors - more aggressive retry
    _retryConfigurations['network_timeout'] = ErrorRetryConfig(
      maxRetries: 3,
      initialDelay: const Duration(seconds: 1),
      backoffMultiplier: 2.0,
      maxDelay: const Duration(seconds: 30),
    );

    _retryConfigurations['connection_refused'] = ErrorRetryConfig(
      maxRetries: 2,
      initialDelay: const Duration(seconds: 2),
      backoffMultiplier: 2.0,
      maxDelay: const Duration(seconds: 10),
    );

    _retryConfigurations['no_internet'] = ErrorRetryConfig(
      maxRetries: 5,
      initialDelay: const Duration(seconds: 5),
      backoffMultiplier: 1.5,
      maxDelay: const Duration(minutes: 1),
    );

    // Server errors - conservative retry
    _retryConfigurations['server_error'] = ErrorRetryConfig(
      maxRetries: 2,
      initialDelay: const Duration(seconds: 2),
      backoffMultiplier: 2.0,
      maxDelay: const Duration(seconds: 15),
    );

    _retryConfigurations['rate_limit'] = ErrorRetryConfig(
      maxRetries: 3,
      initialDelay: const Duration(seconds: 10),
      backoffMultiplier: 3.0,
      maxDelay: const Duration(minutes: 2),
    );

    // Client errors - minimal retry
    _retryConfigurations['client_error'] = ErrorRetryConfig(
      maxRetries: 1,
      initialDelay: const Duration(milliseconds: 500),
      backoffMultiplier: 1.0,
      maxDelay: const Duration(seconds: 1),
    );

    // Authentication errors - no retry, requires user action
    _retryConfigurations['auth_error'] = ErrorRetryConfig(
      maxRetries: 0,
      initialDelay: Duration.zero,
      backoffMultiplier: 1.0,
      maxDelay: Duration.zero,
    );
  }

  /// Handle error with retry logic
  Future<T> handleError<T>({
    required String operationId,
    required Future<T> Function() operation,
    ErrorRetryConfig? customConfig,
    Function(dynamic error)? onError,
    Function(int attempt, int maxRetries)? onRetry,
  }) async {
    final config = customConfig ?? _getDefaultConfig(operationId);
    final retryKey = '${operationId}_${DateTime.now().millisecondsSinceEpoch}';

    int attempt = 0;
    dynamic lastError;

    while (attempt <= config.maxRetries) {
      try {
        final result = await operation();

        // Reset retry attempts on success
        _retryAttempts.remove(retryKey);

        return result;
      } catch (e) {
        lastError = e;
        attempt++;

        _errorController.add(ErrorEvent(
          type: _getErrorType(e),
          operationId: operationId,
          error: e,
          attempt: attempt,
          maxRetries: config.maxRetries,
          timestamp: DateTime.now(),
        ));

        // Call error callback if provided
        onError?.call(e);

        // Check if we should retry
        if (attempt <= config.maxRetries && _shouldRetry(e, config)) {
          final delay = _calculateDelay(attempt, config);

          onRetry?.call(attempt, config.maxRetries);

          if (kDebugMode) {
            print('Retrying operation $operationId (attempt $attempt/${config.maxRetries}) after ${delay.inSeconds}s');
          }

          await Future.delayed(delay);
        } else {
          break;
        }
      }
    }

    // All retries exhausted, handle final error
    return await _handleFinalError<T>(lastError, operationId);
  }

  /// Execute operation with circuit breaker pattern
  Future<T> executeWithCircuitBreaker<T>({
    required String circuitId,
    required Future<T> Function() operation,
    Duration timeout = const Duration(seconds: 30),
    int failureThreshold = 5,
    Duration recoveryTimeout = const Duration(minutes: 1),
  }) async {
    final circuitBreaker = CircuitBreaker(
      id: circuitId,
      failureThreshold: failureThreshold,
      recoveryTimeout: recoveryTimeout,
    );

    return await circuitBreaker.execute(operation);
  }

  /// Get default retry configuration for operation
  ErrorRetryConfig _getDefaultConfig(String operationId) {
    // Extract error type from operation ID or use default
    for (final key in _retryConfigurations.keys) {
      if (operationId.toLowerCase().contains(key)) {
        return _retryConfigurations[key]!;
      }
    }

    // Default conservative configuration
    return ErrorRetryConfig(
      maxRetries: 2,
      initialDelay: const Duration(seconds: 1),
      backoffMultiplier: 2.0,
      maxDelay: const Duration(seconds: 10),
    );
  }

  /// Determine if error should be retried
  bool _shouldRetry(dynamic error, ErrorRetryConfig config) {
    if (config.maxRetries == 0) return false;

    // Network-related errors
    if (error is SocketException) return true;
    if (error is TimeoutException) return true;
    if (error is HttpException) return true;

    // Check for specific HTTP status codes
    if (error.toString().contains('408')) return true; // Request timeout
    if (error.toString().contains('429')) return true; // Rate limit
    if (error.toString().contains('500')) return true; // Internal server error
    if (error.toString().contains('502')) return true; // Bad gateway
    if (error.toString().contains('503')) return true; // Service unavailable
    if (error.toString().contains('504')) return true; // Gateway timeout

    // Don't retry client errors (4xx) except for specific cases
    if (error.toString().contains('400')) return false; // Bad request
    if (error.toString().contains('401')) return false; // Unauthorized
    if (error.toString().contains('403')) return false; // Forbidden
    if (error.toString().contains('404')) return false; // Not found
    if (error.toString().contains('405')) return false; // Method not allowed
    if (error.toString().contains('409')) return false; // Conflict
    if (error.toString().contains('422')) return false; // Unprocessable entity

    return true;
  }

  /// Calculate retry delay with exponential backoff
  Duration _calculateDelay(int attempt, ErrorRetryConfig config) {
    final delay = config.initialDelay *
        (config.backoffMultiplier ^ (attempt - 1));

    return Duration(
      milliseconds: delay.inMilliseconds.clamp(
        config.initialDelay.inMilliseconds,
        config.maxDelay.inMilliseconds,
      ),
    );
  }

  /// Handle final error when all retries are exhausted
  Future<T> _handleFinalError<T>(dynamic error, String operationId) async {
    _errorController.add(ErrorEvent(
      type: ErrorEventType.finalFailure,
      operationId: operationId,
      error: error,
      attempt: -1,
      maxRetries: 0,
      timestamp: DateTime.now(),
    ));

    // Check if offline fallback is available
    if (_connectivityService.isOffline && _hasOfflineFallback(operationId)) {
      return await _executeOfflineFallback<T>(operationId);
    }

    // Re-throw the error
    throw _wrapError(error, operationId);
  }

  /// Check if operation has offline fallback
  bool _hasOfflineFallback(String operationId) {
    return operationId.contains('workout') ||
           operationId.contains('feedback') ||
           operationId.contains('export');
  }

  /// Execute offline fallback
  Future<T> _executeOfflineFallback<T>(String operationId) async {
    if (kDebugMode) {
      print('Executing offline fallback for $operationId');
    }

    // This is a simplified implementation
    // In practice, you'd have specific fallback logic per operation type
    throw OfflineFallbackException(
      'Offline fallback not implemented for $operationId',
    );
  }

  /// Wrap error with additional context
  dynamic _wrapError(dynamic error, String operationId) {
    if (error is Exception) {
      return WrappedException(
        originalError: error,
        operationId: operationId,
        timestamp: DateTime.now(),
      );
    }

    return WrappedException(
      originalError: Exception(error.toString()),
      operationId: operationId,
      timestamp: DateTime.now(),
    );
  }

  /// Get error type from error
  ErrorEventType _getErrorType(dynamic error) {
    if (error is SocketException) {
      return ErrorEventType.networkError;
    }

    if (error is TimeoutException) {
      return ErrorEventType.timeoutError;
    }

    if (error.toString().contains('401') || error.toString().contains('403')) {
      return ErrorEventType.authError;
    }

    if (error.toString().startsWith('5')) {
      return ErrorEventType.serverError;
    }

    if (error.toString().startsWith('4')) {
      return ErrorEventType.clientError;
    }

    return ErrorEventType.unknownError;
  }

  /// Get user-friendly error message
  String getErrorMessage(dynamic error) {
    if (error is SocketException) {
      return 'Network connection error. Please check your internet connection.';
    }

    if (error is TimeoutException) {
      return 'Request timed out. Please try again.';
    }

    if (error.toString().contains('401')) {
      return 'Authentication required. Please log in again.';
    }

    if (error.toString().contains('403')) {
      return 'You don\'t have permission to perform this action.';
    }

    if (error.toString().contains('404')) {
      return 'The requested resource was not found.';
    }

    if (error.toString().contains('429')) {
      return 'Too many requests. Please try again later.';
    }

    if (error.toString().contains('500')) {
      return 'Server error. Please try again later.';
    }

    if (error.toString().contains('503')) {
      return 'Service temporarily unavailable. Please try again later.';
    }

    if (error is OfflineFallbackException) {
      return 'No internet connection. This action will be synced when you\'re back online.';
    }

    return error.toString();
  }

  /// Get error recovery suggestion
  String getErrorRecoverySuggestion(dynamic error) {
    if (error is SocketException || error is TimeoutException) {
      return 'Check your internet connection and try again.';
    }

    if (error.toString().contains('401')) {
      return 'Please log out and log back in.';
    }

    if (error.toString().contains('429')) {
      return 'Wait a few minutes before trying again.';
    }

    if (error.toString().contains('5')) {
      return 'Try again in a few minutes. If the problem persists, contact support.';
    }

    return 'Try again or contact support if the problem continues.';
  }

  /// Stream of error events
  Stream<ErrorEvent> get errorStream => _errorController.stream;

  /// Dispose resources
  void dispose() {
    _errorController.close();
  }
}

/// Error retry configuration
class ErrorRetryConfig {
  final int maxRetries;
  final Duration initialDelay;
  final double backoffMultiplier;
  final Duration maxDelay;

  ErrorRetryConfig({
    required this.maxRetries,
    required this.initialDelay,
    required this.backoffMultiplier,
    required this.maxDelay,
  });
}

/// Error event
class ErrorEvent {
  final ErrorEventType type;
  final String operationId;
  final dynamic error;
  final int attempt;
  final int maxRetries;
  final DateTime timestamp;

  ErrorEvent({
    required this.type,
    required this.operationId,
    required this.error,
    required this.attempt,
    required this.maxRetries,
    required this.timestamp,
  });

  bool get isRetryable => attempt <= maxRetries && maxRetries > 0;
  bool get isFinalFailure => attempt == -1 || attempt > maxRetries;
}

/// Error event type
enum ErrorEventType {
  networkError,
  timeoutError,
  authError,
  serverError,
  clientError,
  unknownError,
  finalFailure,
}

/// Wrapped exception with context
class WrappedException implements Exception {
  final Exception originalError;
  final String operationId;
  final DateTime timestamp;

  WrappedException({
    required this.originalError,
    required this.operationId,
    required this.timestamp,
  });

  @override
  String toString() {
    return '${originalError.toString()} (Operation: $operationId, Time: $timestamp)';
  }
}

/// Offline fallback exception
class OfflineFallbackException implements Exception {
  final String message;

  OfflineFallbackException(this.message);

  @override
  String toString() => message;
}

/// Circuit breaker for fault tolerance
class CircuitBreaker {
  final String id;
  final int failureThreshold;
  final Duration recoveryTimeout;

  CircuitBreakerState _state = CircuitBreakerState.closed;
  int _failureCount = 0;
  DateTime? _lastFailureTime;
  Timer? _recoveryTimer;

  CircuitBreaker({
    required this.id,
    required this.failureThreshold,
    required this.recoveryTimeout,
  });

  Future<T> execute<T>(Future<T> Function() operation) async {
    if (_state == CircuitBreakerState.open) {
      if (_shouldAttemptReset()) {
        _state = CircuitBreakerState.halfOpen;
      } else {
        throw CircuitBreakerOpenException('Circuit breaker $id is open');
      }
    }

    try {
      final result = await operation();
      _onSuccess();
      return result;
    } catch (e) {
      _onFailure();
      rethrow;
    }
  }

  void _onSuccess() {
    _failureCount = 0;
    _state = CircuitBreakerState.closed;
    _recoveryTimer?.cancel();
  }

  void _onFailure() {
    _failureCount++;
    _lastFailureTime = DateTime.now();

    if (_failureCount >= failureThreshold) {
      _state = CircuitBreakerState.open;
      _scheduleRecovery();
    }
  }

  bool _shouldAttemptReset() {
    if (_lastFailureTime == null) return false;

    return DateTime.now().difference(_lastFailureTime!) >= recoveryTimeout;
  }

  void _scheduleRecovery() {
    _recoveryTimer?.cancel();
    _recoveryTimer = Timer(recoveryTimeout, () {
      _state = CircuitBreakerState.halfOpen;
    });
  }

  CircuitBreakerState get state => _state;
  int get failureCount => _failureCount;
}

/// Circuit breaker state
enum CircuitBreakerState {
  closed,
  open,
  halfOpen,
}

/// Circuit breaker open exception
class CircuitBreakerOpenException implements Exception {
  final String message;

  CircuitBreakerOpenException(this.message);

  @override
  String toString() => message;
}

/// Provider for Error Handling Service
final errorHandlingServiceProvider = Provider<ErrorHandlingService>((ref) {
  final connectivityService = ref.watch(networkConnectivityServiceProvider);
  final offlineQueue = ref.watch(offlineRequestQueueProvider);

  final service = ErrorHandlingService(
    connectivityService: connectivityService,
    offlineQueue: offlineQueue,
  );

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

/// Provider for error events
final errorEventsProvider = StreamProvider<ErrorEvent>((ref) {
  final service = ref.watch(errorHandlingServiceProvider);
  return service.errorStream;
});