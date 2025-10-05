import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:workout_tracker/services/api_client_service.dart';
import 'package:workout_tracker/services/network_connectivity_service.dart';
import 'package:workout_tracker/services/offline_request_queue.dart';
import 'package:workout_tracker/services/auth_service.dart';

/// API Integration Service
///
/// Central service that integrates all API clients and provides unified access
/// Handles authentication, request routing, and response processing
class ApiIntegrationService {
  final ApiClientService _apiClient;
  final NetworkConnectivityService _connectivityService;
  final OfflineRequestQueue _offlineQueue;
  final AuthService _authService;

  final StreamController<ApiIntegrationEvent> _eventController =
      StreamController<ApiIntegrationEvent>.broadcast();

  // Request/response middleware
  final List<RequestMiddleware> _requestMiddleware = [];
  final List<ResponseMiddleware> _responseMiddleware = [];

  // Performance monitoring
  final Map<String, List<RequestMetrics>> _metricsHistory = {};
  final Map<String, double> _averageResponseTimes = {};
  Timer? _metricsCleanupTimer;

  ApiIntegrationService({
    required ApiClientService apiClient,
    required NetworkConnectivityService connectivityService,
    required OfflineRequestQueue offlineQueue,
    required AuthService authService,
  }) : _apiClient = apiClient,
       _connectivityService = connectivityService,
       _offlineQueue = offlineQueue,
       _authService = authService {
    _initializeIntegration();
    _setupMiddleware();
    _startMetricsCollection();
  }

  /// Initialize the integration service
  void _initializeIntegration() {
    // Listen to connectivity events
    _connectivityService.eventStream.listen((event) {
      _handleConnectivityEvent(event);
    });

    // Listen to offline queue events
    _offlineQueue.statusStream.listen((status) {
      _handleQueueEvent(status);
    });

    // Listen to auth state changes
    _authService.authStateChanges.listen((user) {
      _handleAuthEvent(user);
    });

    if (kDebugMode) {
      print('API Integration Service initialized');
    }
  }

  /// Setup default middleware
  void _setupMiddleware() {
    // Add authentication middleware
    addRequestMiddleware(AuthMiddleware(_authService));

    // Add request logging middleware
    if (kDebugMode) {
      addRequestMiddleware(LoggingMiddleware());
      addResponseMiddleware(LoggingResponseMiddleware());
    }

    // Add error handling middleware
    addResponseMiddleware(ErrorHandlingMiddleware());

    // Add performance tracking middleware
    addRequestMiddleware(PerformanceTrackingMiddleware());
    addResponseMiddleware(PerformanceTrackingResponseMiddleware());
  }

  /// Start metrics collection and cleanup
  void _startMetricsCollection() {
    _metricsCleanupTimer = Timer.periodic(const Duration(hours: 1), (_) {
      _cleanupOldMetrics();
    });
  }

  /// Make integrated API request
  Future<T> makeRequest<T>({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
    String? authToken,
    bool requireAuth = false,
    bool fallbackToOffline = true,
    int? timeoutSeconds,
    T Function(dynamic data)? responseParser,
  }) async {
    final startTime = DateTime.now();
    final requestId = _generateRequestId();

    try {
      // Check authentication requirements
      if (requireAuth) {
        final user = _authService.currentUser;
        if (user == null) {
          throw ApiException.authRequired();
        }
        authToken ??= await user.getIdToken();
      }

      // Apply request middleware
      var processedData = data;
      var processedHeaders = headers ?? {};

      for (final middleware in _requestMiddleware) {
        final result = await middleware.process(
          method: method,
          endpoint: endpoint,
          data: processedData,
          headers: processedHeaders,
          authToken: authToken,
          requestId: requestId,
        );
        processedData = result.data;
        processedHeaders = result.headers;
        authToken = result.authToken;
      }

      // Execute request with offline fallback
      final response = await _executeRequestWithFallback<T>(
        method: method,
        endpoint: endpoint,
        data: processedData,
        headers: processedHeaders,
        authToken: authToken,
        fallbackToOffline: fallbackToOffline,
        timeoutSeconds: timeoutSeconds,
        responseParser: responseParser,
      );

      // Apply response middleware
      var processedResponse = response;
      for (final middleware in _responseMiddleware) {
        processedResponse = await middleware.process(
          response: processedResponse,
          requestId: requestId,
        );
      }

      // Record metrics
      final endTime = DateTime.now();
      _recordRequestMetrics(
        endpoint: endpoint,
        method: method,
        startTime: startTime,
        endTime: endTime,
        success: true,
      );

      // Emit success event
      _eventController.add(ApiIntegrationEvent(
        type: ApiIntegrationEventType.requestCompleted,
        requestId: requestId,
        endpoint: endpoint,
        method: method,
        success: true,
        timestamp: DateTime.now(),
      ));

      return processedResponse;
    } catch (e) {
      // Record error metrics
      final endTime = DateTime.now();
      _recordRequestMetrics(
        endpoint: endpoint,
        method: method,
        startTime: startTime,
        endTime: endTime,
        success: false,
      );

      // Emit error event
      _eventController.add(ApiIntegrationEvent(
        type: ApiIntegrationEventType.requestFailed,
        requestId: requestId,
        endpoint: endpoint,
        method: method,
        success: false,
        error: e.toString(),
        timestamp: DateTime.now(),
      ));

      rethrow;
    }
  }

  /// Execute request with offline fallback
  Future<T> _executeRequestWithFallback<T>({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
    String? authToken,
    required bool fallbackToOffline,
    int? timeoutSeconds,
    T Function(dynamic data)? responseParser,
  }) async {
    if (_connectivityService.isConnected) {
      try {
        return await _apiClient.makeRequest<T>(
          method: method,
          endpoint: endpoint,
          data: data,
          headers: headers,
          authToken: authToken,
          timeoutSeconds: timeoutSeconds,
          responseParser: responseParser,
        );
      } catch (e) {
        if (fallbackToOffline && _isOfflineEligibleError(e)) {
          return await _queueForOfflineExecution<T>(
            method: method,
            endpoint: endpoint,
            data: data,
            headers: headers,
            authToken: authToken,
            responseParser: responseParser,
          );
        }
        rethrow;
      }
    } else if (fallbackToOffline) {
      return await _queueForOfflineExecution<T>(
        method: method,
        endpoint: endpoint,
        data: data,
        headers: headers,
        authToken: authToken,
        responseParser: responseParser,
      );
    } else {
      throw ApiException.noConnection();
    }
  }

  /// Queue request for offline execution
  Future<T> _queueForOfflineExecution<T>({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
    String? authToken,
    T Function(dynamic data)? responseParser,
  }) async {
    // This is a simplified implementation
    // In practice, you'd need more sophisticated offline queuing with response parsing
    final response = await _offlineQueue.executeOrQueue(
      method: method,
      endpoint: endpoint,
      data: data,
      headers: headers,
      authToken: authToken,
    );

    if (response.success && responseParser != null) {
      return responseParser(response.data);
    } else if (!response.success) {
      throw ApiException(
        message: response.error ?? 'Offline request failed',
        statusCode: response.statusCode,
        isNetworkError: response.isNetworkError,
      );
    }

    throw ApiException.unknownError();
  }

  /// Check if error is eligible for offline queuing
  bool _isOfflineEligibleError(dynamic error) {
    if (error is ApiException) {
      return error.isNetworkError ||
             error.statusCode == 408 || // Request timeout
             error.statusCode == 502 || // Bad gateway
             error.statusCode == 503 || // Service unavailable
             error.statusCode == 504;   // Gateway timeout
    }
    return false;
  }

  /// Add request middleware
  void addRequestMiddleware(RequestMiddleware middleware) {
    _requestMiddleware.add(middleware);
  }

  /// Add response middleware
  void addResponseMiddleware(ResponseMiddleware middleware) {
    _responseMiddleware.add(middleware);
  }

  /// Get performance metrics
  PerformanceMetrics getPerformanceMetrics() {
    final totalRequests = _metricsHistory.values
        .fold(0, (sum, list) => sum + list.length);

    final successfulRequests = _metricsHistory.values
        .fold(0, (sum, list) => sum + list.where((m) => m.success).length);

    final averageResponseTime = _averageResponseTimes.values
        .fold(0.0, (sum, time) => sum + time) /
        (_averageResponseTimes.isEmpty ? 1 : _averageResponseTimes.length);

    return PerformanceMetrics(
      totalRequests: totalRequests,
      successfulRequests: successfulRequests,
      averageResponseTime: Duration(milliseconds: averageResponseTime.round()),
      endpoints: _metricsHistory.keys.toList(),
      lastUpdated: DateTime.now(),
    );
  }

  /// Get metrics for specific endpoint
  List<RequestMetrics> getEndpointMetrics(String endpoint) {
    return _metricsHistory[endpoint] ?? [];
  }

  /// Record request metrics
  void _recordRequestMetrics({
    required String endpoint,
    required String method,
    required DateTime startTime,
    required DateTime endTime,
    required bool success,
  }) {
    final duration = endTime.difference(startTime);
    final metrics = RequestMetrics(
      endpoint: endpoint,
      method: method,
      startTime: startTime,
      endTime: endTime,
      duration: duration,
      success: success,
    );

    _metricsHistory.putIfAbsent(endpoint, () => []).add(metrics);

    // Update average response time
    final endpointMetrics = _metricsHistory[endpoint]!;
    final averageTime = endpointMetrics
        .map((m) => m.duration.inMilliseconds.toDouble())
        .reduce((a, b) => a + b) / endpointMetrics.length;
    _averageResponseTimes[endpoint] = averageTime;
  }

  /// Clean up old metrics (older than 24 hours)
  void _cleanupOldMetrics() {
    final cutoff = DateTime.now().subtract(const Duration(days: 1));

    for (final entry in _metricsHistory.entries) {
      entry.value.removeWhere((metrics) => metrics.startTime.isBefore(cutoff));
    }

    _metricsHistory.removeWhere((key, value) => value.isEmpty);
    _averageResponseTimes.removeWhere((key, value) => !_metricsHistory.containsKey(key));
  }

  /// Handle connectivity events
  void _handleConnectivityEvent(NetworkEvent event) {
    _eventController.add(ApiIntegrationEvent(
      type: ApiIntegrationEventType.connectivityChanged,
      timestamp: DateTime.now(),
      data: {
        'status': event.currentStatus.toString(),
        'quality': event.currentQuality.toString(),
      },
    ));
  }

  /// Handle queue events
  void _handleQueueEvent(QueueStatus status) {
    _eventController.add(ApiIntegrationEvent(
      type: ApiIntegrationEventType.queueStatusChanged,
      timestamp: DateTime.now(),
      data: {
        'pendingRequests': status.pendingRequests,
        'isProcessing': status.isProcessing,
      },
    ));
  }

  /// Handle auth events
  void _handleAuthEvent(dynamic user) {
    _eventController.add(ApiIntegrationEvent(
      type: ApiIntegrationEventType.authStateChanged,
      timestamp: DateTime.now(),
      data: {
        'isAuthenticated': user != null,
      },
    ));
  }

  /// Generate unique request ID
  String _generateRequestId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${_nextRequestId++}';
  }
  static int _nextRequestId = 1;

  /// Stream of integration events
  Stream<ApiIntegrationEvent> get eventStream => _eventController.stream;

  /// Dispose resources
  void dispose() {
    _metricsCleanupTimer?.cancel();
    _eventController.close();
  }
}

/// Request middleware interface
abstract class RequestMiddleware {
  Future<MiddlewareResult> process({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    required Map<String, String> headers,
    String? authToken,
    required String requestId,
  });
}

/// Response middleware interface
abstract class ResponseMiddleware {
  Future<dynamic> process({
    required dynamic response,
    required String requestId,
  });
}

/// Middleware result
class MiddlewareResult {
  final Map<String, dynamic>? data;
  final Map<String, String> headers;
  final String? authToken;

  MiddlewareResult({
    this.data,
    required this.headers,
    this.authToken,
  });
}

/// Authentication middleware
class AuthMiddleware extends RequestMiddleware {
  final AuthService _authService;

  AuthMiddleware(this._authService);

  @override
  Future<MiddlewareResult> process({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    required Map<String, String> headers,
    String? authToken,
    required String requestId,
  }) async {
    if (authToken == null) {
      final user = _authService.currentUser;
      if (user != null) {
        authToken = await user.getIdToken();
      }
    }

    return MiddlewareResult(
      data: data,
      headers: headers,
      authToken: authToken,
    );
  }
}

/// Logging middleware
class LoggingMiddleware extends RequestMiddleware {
  @override
  Future<MiddlewareResult> process({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    required Map<String, String> headers,
    String? authToken,
    required String requestId,
  }) async {
    print('🔄 [$requestId] $method $endpoint');
    if (data != null) {
      print('📤 [$requestId] Request data: ${jsonEncode(data)}');
    }

    return MiddlewareResult(
      data: data,
      headers: headers,
      authToken: authToken,
    );
  }
}

/// Logging response middleware
class LoggingResponseMiddleware extends ResponseMiddleware {
  @override
  Future<dynamic> process({
    required dynamic response,
    required String requestId,
  }) async {
    print('✅ [$requestId] Response received');
    return response;
  }
}

/// Error handling middleware
class ErrorHandlingResponseMiddleware extends ResponseMiddleware {
  @override
  Future<dynamic> process({
    required dynamic response,
    required String requestId,
  }) async {
    if (response is ApiException) {
      print('❌ [$requestId] API Error: ${response.message}');
    }
    return response;
  }
}

/// Performance tracking middleware
class PerformanceTrackingMiddleware extends RequestMiddleware {
  @override
  Future<MiddlewareResult> process({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    required Map<String, String> headers,
    String? authToken,
    required String requestId,
  }) async {
    return MiddlewareResult(
      data: data,
      headers: headers,
      authToken: authToken,
    );
  }
}

/// Performance tracking response middleware
class PerformanceTrackingResponseMiddleware extends ResponseMiddleware {
  @override
  Future<dynamic> process({
    required dynamic response,
    required String requestId,
  }) async {
    return response;
  }
}

/// Request metrics
class RequestMetrics {
  final String endpoint;
  final String method;
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;
  final bool success;

  RequestMetrics({
    required this.endpoint,
    required this.method,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.success,
  });
}

/// Performance metrics summary
class PerformanceMetrics {
  final int totalRequests;
  final int successfulRequests;
  final Duration averageResponseTime;
  final List<String> endpoints;
  final DateTime lastUpdated;

  PerformanceMetrics({
    required this.totalRequests,
    required this.successfulRequests,
    required this.averageResponseTime,
    required this.endpoints,
    required this.lastUpdated,
  });

  double get successRate =>
      totalRequests > 0 ? successfulRequests / totalRequests : 0.0;
}

/// API integration event
class ApiIntegrationEvent {
  final ApiIntegrationEventType type;
  final String? requestId;
  final String? endpoint;
  final String? method;
  final bool success;
  final String? error;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  ApiIntegrationEvent({
    required this.type,
    this.requestId,
    this.endpoint,
    this.method,
    this.success = true,
    this.error,
    required this.timestamp,
    this.data,
  });
}

/// API integration event type
enum ApiIntegrationEventType {
  requestCompleted,
  requestFailed,
  connectivityChanged,
  queueStatusChanged,
  authStateChanged,
}

/// Provider for API Integration Service
final apiIntegrationServiceProvider = Provider<ApiIntegrationService>((ref) {
  final apiClient = ref.watch(apiClientServiceProvider);
  final connectivityService = ref.watch(networkConnectivityServiceProvider);
  final offlineQueue = ref.watch(offlineRequestQueueProvider);
  final authService = ref.watch(authServiceProvider);

  final service = ApiIntegrationService(
    apiClient: apiClient,
    connectivityService: connectivityService,
    offlineQueue: offlineQueue,
    authService: authService,
  );

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

/// Provider for integration events
final apiIntegrationEventsProvider = StreamProvider<ApiIntegrationEvent>((ref) {
  final service = ref.watch(apiIntegrationServiceProvider);
  return service.eventStream;
});

/// Provider for performance metrics
final performanceMetricsProvider = Provider<PerformanceMetrics>((ref) {
  final service = ref.watch(apiIntegrationServiceProvider);
  return service.getPerformanceMetrics();
});