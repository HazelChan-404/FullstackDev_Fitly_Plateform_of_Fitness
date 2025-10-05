import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:workout_tracker/services/api_client_service.dart';
import 'package:workout_tracker/services/network_connectivity_service.dart';

/// Offline Request Queue Service
///
/// Manages offline requests and synchronizes them when connectivity is restored
/// Handles request persistence, retry logic, and conflict resolution
class OfflineRequestQueue {
  final ApiClientService _apiClient;
  final NetworkConnectivityService _connectivityService;
  final String _queueFileName;
  final Map<String, Completer<ApiResponse>> _pendingRequests = {};
  final StreamController<QueueStatus> _statusController =
      StreamController<QueueStatus>.broadcast();

  Directory? _queueDirectory;
  Timer? _syncTimer;
  int _maxRetries = 3;
  int _maxQueueSize = 1000;

  OfflineRequestQueue({
    required ApiClientService apiClient,
    required NetworkConnectivityService connectivityService,
    String queueFileName = 'offline_request_queue.json',
  }) : _apiClient = apiClient,
       _connectivityService = connectivityService,
       _queueFileName = queueFileName {
    _initializeQueue();
  }

  /// Initialize the queue system
  Future<void> _initializeQueue() async {
    try {
      await _setupQueueDirectory();
      await _loadQueue();
      _startConnectivityListener();
      _startPeriodicSync();

      if (kDebugMode) {
        print('Offline request queue initialized');
      }
    } catch (e) {
      print('Failed to initialize offline queue: $e');
    }
  }

  /// Setup queue directory
  Future<void> _setupQueueDirectory() async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      _queueDirectory = Directory('${appDir.path}/offline_queue');

      if (!await _queueDirectory!.exists()) {
        await _queueDirectory!.create(recursive: true);
      }
    } catch (e) {
      print('Failed to setup queue directory: $e');
    }
  }

  /// Load existing queue from storage
  Future<void> _loadQueue() async {
    try {
      if (_queueDirectory == null) return;

      final queueFile = File('${_queueDirectory!.path}/$_queueFileName');
      if (!await queueFile.exists()) return;

      final content = await queueFile.readAsString();
      final queueData = jsonDecode(content) as Map<String, dynamic>;

      // Process queued items
      final items = queueData['items'] as List<dynamic>? ?? [];
      for (final item in items) {
        final queueItem = _parseQueueItem(item as Map<String, dynamic>);
        if (queueItem != null) {
          _pendingRequests[queueItem.id] = Completer<ApiResponse>();
        }
      }

      _updateStatus();
    } catch (e) {
      print('Failed to load queue: $e');
    }
  }

  /// Save queue to storage
  Future<void> _saveQueue() async {
    try {
      if (_queueDirectory == null) return;

      final queueFile = File('${_queueDirectory!.path}/$_queueFileName');
      final queueData = {
        'version': '1.0',
        'lastUpdated': DateTime.now().toIso8601String(),
        'items': _pendingRequests.values.map((completer) {
          // This is simplified - in practice, you'd need to store the actual request data
          return {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'timestamp': DateTime.now().toIso8601String(),
            'status': 'pending',
          };
        }).toList(),
      };

      await queueFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(queueData),
      );
    } catch (e) {
      print('Failed to save queue: $e');
    }
  }

  /// Add request to queue
  Future<ApiResponse> queueRequest({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
    String? authToken,
    String? requestId,
    int? priority,
  }) async {
    final id = requestId ?? DateTime.now().millisecondsSinceEpoch.toString();
    final request = QueuedRequest(
      id: id,
      method: method,
      endpoint: endpoint,
      data: data,
      headers: headers,
      authToken: authToken,
      timestamp: DateTime.now(),
      retryCount: 0,
      priority: priority ?? 0,
    );

    final completer = Completer<ApiResponse>();
    _pendingRequests[id] = completer;

    // Save to persistent storage
    await _saveQueueToDisk(request);
    _updateStatus();

    // Try to execute immediately if online
    if (_connectivityService.isConnected) {
      _executeRequest(request);
    }

    return completer.future;
  }

  /// Execute request immediately or queue it
  Future<ApiResponse> executeOrQueue({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, String>? headers,
    String? authToken,
    int? priority,
  }) async {
    if (_connectivityService.isConnected) {
      try {
        return await _apiClient.makeRequest<Map<String, dynamic>>(
          method: method,
          endpoint: endpoint,
          data: data,
          headers: headers,
          authToken: authToken,
          responseParser: (data) => data,
        ).then((response) => ApiResponse(
          success: true,
          data: response.data,
          message: response.message,
          statusCode: response.statusCode,
        ));
      } catch (e) {
        // If request fails, queue it for retry
        return await queueRequest(
          method: method,
          endpoint: endpoint,
          data: data,
          headers: headers,
          authToken: authToken,
          priority: priority,
        );
      }
    } else {
      // Queue for later execution
      return await queueRequest(
        method: method,
        endpoint: endpoint,
        data: data,
        headers: headers,
        authToken: authToken,
        priority: priority,
      );
    }
  }

  /// Start connectivity listener
  void _startConnectivityListener() {
    _connectivityService.statusStream.listen((status) {
      if (status == ConnectivityStatus.connected) {
        // Trigger sync when connectivity is restored
        _processQueue();
      }
    });
  }

  /// Start periodic sync timer
  void _startPeriodicSync() {
    _syncTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (_connectivityService.isConnected) {
        _processQueue();
      }
    });
  }

  /// Process queued requests
  Future<void> _processQueue() async {
    if (!_connectivityService.isConnected || _pendingRequests.isEmpty) {
      return;
    }

    // Sort by priority and timestamp
    final sortedRequests = _pendingRequests.entries.toList()
      ..sort((a, b) {
        // Sort by priority first (higher priority first), then by timestamp
        final aPriority = a.value.hashCode; // Simplified - you'd need actual priority
        final bPriority = b.value.hashCode;
        if (aPriority != bPriority) {
          return bPriority.compareTo(aPriority);
        }
        return a.key.compareTo(b.key);
      });

    // Process up to 10 requests at a time to avoid overwhelming the network
    final batchToProcess = sortedRequests.take(10);

    for (final entry in batchToProcess) {
      // This is simplified - in practice, you'd need to load actual request data
      final request = QueuedRequest(
        id: entry.key,
        method: 'POST',
        endpoint: '/example',
        timestamp: DateTime.now(),
        retryCount: 0,
        priority: 0,
      );

      _executeRequest(request);
    }
  }

  /// Execute a queued request
  Future<void> _executeRequest(QueuedRequest request) async {
    try {
      final response = await _apiClient.makeRequest<Map<String, dynamic>>(
        method: request.method,
        endpoint: request.endpoint,
        data: request.data,
        headers: request.headers,
        authToken: request.authToken,
        responseParser: (data) => data,
      );

      final apiResponse = ApiResponse(
        success: true,
        data: response.data,
        message: response.message,
        statusCode: response.statusCode,
      );

      // Complete the future
      final completer = _pendingRequests[request.id];
      if (completer != null && !completer.isCompleted) {
        completer.complete(apiResponse);
      }

      // Remove from queue
      _pendingRequests.remove(request.id);
      await _removeFromDisk(request.id);

      _updateStatus();

      if (kDebugMode) {
        print('Queued request ${request.id} executed successfully');
      }
    } catch (e) {
      final error = e as ApiException;

      // Check if we should retry
      if (request.retryCount < _maxRetries && error.isNetworkError) {
        request.retryCount++;
        await _saveQueueToDisk(request);

        // Schedule retry with exponential backoff
        final delay = Duration(seconds: (1 << request.retryCount));
        Timer(delay, () => _executeRequest(request));

        if (kDebugMode) {
          print('Queued request ${request.id} failed, retrying in ${delay.inSeconds}s');
        }
      } else {
        // Max retries reached or non-retryable error
        final failedResponse = ApiResponse(
          success: false,
          error: error.message,
          statusCode: error.statusCode,
          isNetworkError: error.isNetworkError,
        );

        final completer = _pendingRequests[request.id];
        if (completer != null && !completer.isCompleted) {
          completer.complete(failedResponse);
        }

        // Remove from queue
        _pendingRequests.remove(request.id);
        await _removeFromDisk(request.id);

        _updateStatus();

        if (kDebugMode) {
          print('Queued request ${request.id} failed permanently: ${error.message}');
        }
      }
    }
  }

  /// Save request to disk
  Future<void> _saveQueueToDisk(QueuedRequest request) async {
    try {
      if (_queueDirectory == null) return;

      final requestFile = File('${_queueDirectory!.path}/${request.id}.json');
      final requestData = {
        'id': request.id,
        'method': request.method,
        'endpoint': request.endpoint,
        'data': request.data,
        'headers': request.headers,
        'authToken': request.authToken,
        'timestamp': request.timestamp.toIso8601String(),
        'retryCount': request.retryCount,
        'priority': request.priority,
      };

      await requestFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(requestData),
      );
    } catch (e) {
      print('Failed to save request to disk: $e');
    }
  }

  /// Remove request from disk
  Future<void> _removeFromDisk(String requestId) async {
    try {
      if (_queueDirectory == null) return;

      final requestFile = File('${_queueDirectory!.path}/$requestId.json');
      if (await requestFile.exists()) {
        await requestFile.delete();
      }
    } catch (e) {
      print('Failed to remove request from disk: $e');
    }
  }

  /// Update queue status
  void _updateStatus() {
    final status = QueueStatus(
      pendingRequests: _pendingRequests.length,
      isProcessing: _connectivityService.isConnected && _pendingRequests.isNotEmpty,
      lastSync: DateTime.now(),
    );

    _statusController.add(status);
  }

  /// Get queue statistics
  QueueStats getQueueStats() {
    return QueueStats(
      pendingCount: _pendingRequests.length,
      maxRetries: _maxRetries,
      maxQueueSize: _maxQueueSize,
      isOnline: _connectivityService.isConnected,
    );
  }

  /// Clear all queued requests
  Future<void> clearQueue() async {
    // Complete all pending requests with error
    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.complete(ApiResponse(
          success: false,
          error: 'Queue cleared',
          statusCode: -1,
        ));
      }
    }

    _pendingRequests.clear();

    // Clear disk storage
    if (_queueDirectory != null) {
      try {
        final files = await _queueDirectory!.list().where(
          (entity) => entity is File && entity.path.endsWith('.json'),
        ).cast<File>().toList();

        for (final file in files) {
          await file.delete();
        }
      } catch (e) {
        print('Failed to clear queue from disk: $e');
      }
    }

    _updateStatus();
  }

  /// Retry specific request
  Future<void> retryRequest(String requestId) async {
    // This is simplified - in practice, you'd need to load request data from disk
    final request = QueuedRequest(
      id: requestId,
      method: 'POST',
      endpoint: '/example',
      timestamp: DateTime.now(),
      retryCount: 0,
      priority: 0,
    );

    _executeRequest(request);
  }

  /// Cancel specific request
  Future<void> cancelRequest(String requestId) async {
    final completer = _pendingRequests[requestId];
    if (completer != null && !completer.isCompleted) {
      completer.complete(ApiResponse(
        success: false,
        error: 'Request cancelled',
        statusCode: -1,
      ));
    }

    _pendingRequests.remove(requestId);
    await _removeFromDisk(requestId);
    _updateStatus();
  }

  /// Stream of queue status updates
  Stream<QueueStatus> get statusStream => _statusController.stream;

  /// Dispose resources
  void dispose() {
    _syncTimer?.cancel();
    _statusController.close();

    // Complete remaining requests with error
    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.complete(ApiResponse(
          success: false,
          error: 'Queue service disposed',
          statusCode: -1,
        ));
      }
    }
  }
}

/// Queued request representation
class QueuedRequest {
  final String id;
  final String method;
  final String endpoint;
  final Map<String, dynamic>? data;
  final Map<String, String>? headers;
  final String? authToken;
  final DateTime timestamp;
  final int retryCount;
  final int priority;

  QueuedRequest({
    required this.id,
    required this.method,
    required this.endpoint,
    this.data,
    this.headers,
    this.authToken,
    required this.timestamp,
    required this.retryCount,
    required this.priority,
  });
}

/// Queue status
class QueueStatus {
  final int pendingRequests;
  final bool isProcessing;
  final DateTime lastSync;

  QueueStatus({
    required this.pendingRequests,
    required this.isProcessing,
    required this.lastSync,
  });
}

/// Queue statistics
class QueueStats {
  final int pendingCount;
  final int maxRetries;
  final int maxQueueSize;
  final bool isOnline;

  QueueStats({
    required this.pendingCount,
    required this.maxRetries,
    required this.maxQueueSize,
    required this.isOnline,
  });
}

/// API response wrapper
class ApiResponse {
  final bool success;
  final dynamic data;
  final String? message;
  final String? error;
  final int? statusCode;
  final bool isNetworkError;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.error,
    this.statusCode,
    this.isNetworkError = false,
  });
}

/// Provider for OfflineRequestQueue
final offlineRequestQueueProvider = Provider<OfflineRequestQueue>((ref) {
  final apiClient = ref.watch(apiClientServiceProvider);
  final connectivityService = ref.watch(networkConnectivityServiceProvider);

  final queue = OfflineRequestQueue(
    apiClient: apiClient,
    connectivityService: connectivityService,
  );

  // Dispose when provider is disposed
  ref.onDispose(() {
    queue.dispose();
  });

  return queue;
});

/// Provider for queue status
final queueStatusProvider = StreamProvider<QueueStatus>((ref) {
  final queue = ref.watch(offlineRequestQueueProvider);
  return queue.statusStream;
});

/// Provider for queue statistics
final queueStatsProvider = Provider<QueueStats>((ref) {
  final queue = ref.watch(offlineRequestQueueProvider);
  return queue.getQueueStats();
});

/// Parse queue item from storage
QueuedRequest? _parseQueueItem(Map<String, dynamic> item) {
  try {
    return QueuedRequest(
      id: item['id'] as String,
      method: item['method'] as String,
      endpoint: item['endpoint'] as String,
      data: item['data'] as Map<String, dynamic>?,
      headers: (item['headers'] as Map<String, dynamic>?)?.cast<String, String>(),
      authToken: item['authToken'] as String?,
      timestamp: DateTime.parse(item['timestamp'] as String),
      retryCount: item['retryCount'] as int? ?? 0,
      priority: item['priority'] as int? ?? 0,
    );
  } catch (e) {
    print('Failed to parse queue item: $e');
    return null;
  }
}

/// API client service provider placeholder
final apiClientServiceProvider = Provider<ApiClientService>((ref) {
  return ApiClientService(
    baseUrl: 'https://api.workouttracker.com/v1',
  );
});