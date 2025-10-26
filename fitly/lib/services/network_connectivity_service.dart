import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Network Connectivity Service
///
/// Monitors network connectivity status and provides real-time updates
/// Handles offline/online state changes and connection quality assessment
class NetworkConnectivityService {
  final StreamController<ConnectivityStatus> _statusController =
      StreamController<ConnectivityStatus>.broadcast();

  final StreamController<ConnectionQuality> _qualityController =
      StreamController<ConnectionQuality>.broadcast();

  final StreamController<NetworkEvent> _eventController =
      StreamController<NetworkEvent>.broadcast();

  ConnectivityStatus _currentStatus = ConnectivityStatus.unknown;
  ConnectionQuality _currentQuality = ConnectionQuality.unknown;
  DateTime? _lastConnectedTime;
  DateTime? _lastDisconnectedTime;
  Timer? _periodicCheckTimer;
  Timer? _connectionTestTimer;

  // Connectivity check configuration
  static const Duration _checkInterval = Duration(seconds: 5);
  static const Duration _connectionTestInterval = Duration(seconds: 30);
  static const Duration _connectionTimeout = Duration(seconds: 10);
  static const String _testUrl = 'https://www.google.com';

  NetworkConnectivityService() {
    _initializeConnectivityMonitoring();
  }

  /// Initialize connectivity monitoring
  void _initializeConnectivityMonitoring() {
    // Start periodic connectivity checks
    _periodicCheckTimer = Timer.periodic(_checkInterval, (_) {
      _checkConnectivity();
    });

    // Start connection quality tests
    _connectionTestTimer = Timer.periodic(_connectionTestInterval, (_) {
      _testConnectionQuality();
    });

    // Initial connectivity check
    _checkConnectivity();
  }

  /// Current connectivity status
  ConnectivityStatus get currentStatus => _currentStatus;

  /// Current connection quality
  ConnectionQuality get currentQuality => _currentQuality;

  /// Last time the device was connected
  DateTime? get lastConnectedTime => _lastConnectedTime;

  /// Last time the device was disconnected
  DateTime? get lastDisconnectedTime => _lastDisconnectedTime;

  /// Whether device is currently connected
  bool get isConnected => _currentStatus == ConnectivityStatus.connected;

  /// Whether device is currently offline
  bool get isOffline => _currentStatus == ConnectivityStatus.disconnected;

  /// Duration since last connection change
  Duration? get timeSinceLastChange {
    final lastChange = _lastConnectedTime ?? _lastDisconnectedTime;
    return lastChange != null ? DateTime.now().difference(lastChange) : null;
  }

  /// Stream of connectivity status changes
  Stream<ConnectivityStatus> get statusStream => _statusController.stream;

  /// Stream of connection quality updates
  Stream<ConnectionQuality> get qualityStream => _qualityController.stream;

  /// Stream of network events
  Stream<NetworkEvent> get eventStream => _eventController.stream;

  /// Check current connectivity status
  Future<void> _checkConnectivity() async {
    try {
      final newStatus = await _getCurrentConnectivityStatus();

      if (newStatus != _currentStatus) {
        final previousStatus = _currentStatus;
        _currentStatus = newStatus;

        // Update timestamps
        if (newStatus == ConnectivityStatus.connected) {
          _lastConnectedTime = DateTime.now();
        } else if (newStatus == ConnectivityStatus.disconnected) {
          _lastDisconnectedTime = DateTime.now();
        }

        // Emit status change
        _statusController.add(newStatus);

        // Emit network event
        _eventController.add(NetworkEvent(
          type: NetworkEventType.statusChange,
          previousStatus: previousStatus,
          currentStatus: newStatus,
          timestamp: DateTime.now(),
        ));

        if (kDebugMode) {
          print('Connectivity status changed: $previousStatus → $newStatus');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error checking connectivity: $e');
      }
    }
  }

  /// Get current connectivity status using platform-specific methods
  Future<ConnectivityStatus> _getCurrentConnectivityStatus() async {
    try {
      if (Platform.isIOS || Platform.isAndroid) {
        // For mobile platforms, we'll use a simple connectivity test
        final isConnected = await _performConnectivityTest();
        return isConnected ? ConnectivityStatus.connected : ConnectivityStatus.disconnected;
      } else {
        // For other platforms, use basic socket connection test
        final isConnected = await _performConnectivityTest();
        return isConnected ? ConnectivityStatus.connected : ConnectivityStatus.disconnected;
      }
    } catch (e) {
      return ConnectivityStatus.unknown;
    }
  }

  /// Perform basic connectivity test
  Future<bool> _performConnectivityTest() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Test connection quality
  Future<void> _testConnectionQuality() async {
    if (!isConnected) {
      _updateQuality(ConnectionQuality.disconnected);
      return;
    }

    try {
      final startTime = DateTime.now();
      final success = await _performConnectivityTest();
      final endTime = DateTime.now();
      final latency = endTime.difference(startTime);

      if (!success) {
        _updateQuality(ConnectionQuality.poor);
        return;
      }

      // Determine quality based on latency
      if (latency.inMilliseconds < 200) {
        _updateQuality(ConnectionQuality.excellent);
      } else if (latency.inMilliseconds < 500) {
        _updateQuality(ConnectionQuality.good);
      } else if (latency.inMilliseconds < 1000) {
        _updateQuality(ConnectionQuality.fair);
      } else {
        _updateQuality(ConnectionQuality.poor);
      }
    } catch (e) {
      _updateQuality(ConnectionQuality.poor);
    }
  }

  /// Update connection quality
  void _updateQuality(ConnectionQuality newQuality) {
    if (newQuality != _currentQuality) {
      final previousQuality = _currentQuality;
      _currentQuality = newQuality;

      // Emit quality change
      _qualityController.add(newQuality);

      // Emit network event
      _eventController.add(NetworkEvent(
        type: NetworkEventType.qualityChange,
        previousQuality: previousQuality,
        currentQuality: newQuality,
        timestamp: DateTime.now(),
      ));

      if (kDebugMode) {
        print('Connection quality changed: $previousQuality → $newQuality');
      }
    }
  }

  /// Test if a specific URL is reachable
  Future<bool> isUrlReachable(String url) async {
    try {
      final uri = Uri.parse(url);
      final request = await HttpClient()
          .getUrl(uri)
          .timeout(_connectionTimeout);

      final response = await request.close()
          .timeout(_connectionTimeout);

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Measure connection latency to a specific host
  Future<Duration?> measureLatency(String host) async {
    try {
      final startTime = DateTime.now();
      final result = await InternetAddress.lookup(host)
          .timeout(const Duration(seconds: 5));
      final endTime = DateTime.now();

      if (result.isNotEmpty) {
        return endTime.difference(startTime);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get detailed network information
  Future<NetworkInfo> getNetworkInfo() async {
    return NetworkInfo(
      status: _currentStatus,
      quality: _currentQuality,
      lastConnectedTime: _lastConnectedTime,
      lastDisconnectedTime: _lastDisconnectedTime,
      timeSinceLastChange: timeSinceLastChange,
      isConnected: isConnected,
      isOffline: isOffline,
    );
  }

  /// Force immediate connectivity check
  Future<void> checkNow() async {
    await _checkConnectivity();
    await _testConnectionQuality();
  }

  /// Reset monitoring state
  void reset() {
    _currentStatus = ConnectivityStatus.unknown;
    _currentQuality = ConnectionQuality.unknown;
    _lastConnectedTime = null;
    _lastDisconnectedTime = null;
  }

  /// Dispose resources
  void dispose() {
    _periodicCheckTimer?.cancel();
    _connectionTestTimer?.cancel();
    _statusController.close();
    _qualityController.close();
    _eventController.close();
  }
}

/// Connectivity status enum
enum ConnectivityStatus {
  connected,
  disconnected,
  unknown,
}

/// Connection quality enum
enum ConnectionQuality {
  excellent,
  good,
  fair,
  poor,
  disconnected,
  unknown,
}

/// Network event type enum
enum NetworkEventType {
  statusChange,
  qualityChange,
  connected,
  disconnected,
}

/// Network event
class NetworkEvent {
  final NetworkEventType type;
  final ConnectivityStatus? previousStatus;
  final ConnectivityStatus? currentStatus;
  final ConnectionQuality? previousQuality;
  final ConnectionQuality? currentQuality;
  final DateTime timestamp;

  NetworkEvent({
    required this.type,
    this.previousStatus,
    this.currentStatus,
    this.previousQuality,
    this.currentQuality,
    required this.timestamp,
  });
}

/// Network information snapshot
class NetworkInfo {
  final ConnectivityStatus status;
  final ConnectionQuality quality;
  final DateTime? lastConnectedTime;
  final DateTime? lastDisconnectedTime;
  final Duration? timeSinceLastChange;
  final bool isConnected;
  final bool isOffline;

  NetworkInfo({
    required this.status,
    required this.quality,
    this.lastConnectedTime,
    this.lastDisconnectedTime,
    this.timeSinceLastChange,
    required this.isConnected,
    required this.isOffline,
  });
}

/// Provider for NetworkConnectivityService
final networkConnectivityServiceProvider = Provider<NetworkConnectivityService>((ref) {
  final service = NetworkConnectivityService();

  // Dispose when provider is disposed
  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

/// Provider for current connectivity status
final connectivityStatusProvider = StreamProvider<ConnectivityStatus>((ref) {
  final service = ref.watch(networkConnectivityServiceProvider);
  return service.statusStream;
});

/// Provider for current connection quality
final connectionQualityProvider = StreamProvider<ConnectionQuality>((ref) {
  final service = ref.watch(networkConnectivityServiceProvider);
  return service.qualityStream;
});

/// Provider for network events
final networkEventsProvider = StreamProvider<NetworkEvent>((ref) {
  final service = ref.watch(networkConnectivityServiceProvider);
  return service.eventStream;
});

/// Provider for detailed network information
final networkInfoProvider = FutureProvider<NetworkInfo>((ref) async {
  final service = ref.watch(networkConnectivityServiceProvider);
  return await service.getNetworkInfo();
});

/// Provider for connectivity state (simplified)
final isConnectedProvider = Provider<bool>((ref) {
  final status = ref.watch(connectivityStatusProvider);
  return status.maybeWhen(
    data: (status) => status == ConnectivityStatus.connected,
    orElse: () => false,
  );
});

/// Connectivity utility functions
class ConnectivityUtils {
  /// Check if current connection quality is suitable for operations
  static bool isQualitySuitableForOperation(
    ConnectionQuality quality, {
    required OperationType operation,
  }) {
    switch (operation) {
      case OperationType.lightweight:
        return quality != ConnectionQuality.disconnected;
      case OperationType.standard:
        return quality.index <= ConnectionQuality.fair.index;
      case OperationType.heavy:
        return quality.index <= ConnectionQuality.good.index;
      case OperationType.critical:
        return quality.index <= ConnectionQuality.excellent.index;
    }
  }

  /// Get human-readable status description
  static String getStatusDescription(ConnectivityStatus status) {
    switch (status) {
      case ConnectivityStatus.connected:
        return 'Connected to internet';
      case ConnectivityStatus.disconnected:
        return 'No internet connection';
      case ConnectivityStatus.unknown:
        return 'Connection status unknown';
    }
  }

  /// Get human-readable quality description
  static String getQualityDescription(ConnectionQuality quality) {
    switch (quality) {
      case ConnectionQuality.excellent:
        return 'Excellent connection';
      case ConnectionQuality.good:
        return 'Good connection';
      case ConnectionQuality.fair:
        return 'Fair connection';
      case ConnectionQuality.poor:
        return 'Poor connection';
      case ConnectionQuality.disconnected:
        return 'No connection';
      case ConnectionQuality.unknown:
        return 'Connection quality unknown';
    }
  }

  /// Get status color for UI
  static int getStatusColor(ConnectivityStatus status) {
    switch (status) {
      case ConnectivityStatus.connected:
        return 0xFF4CAF50; // Green
      case ConnectivityStatus.disconnected:
        return 0xFFF44336; // Red
      case ConnectivityStatus.unknown:
        return 0xFF9E9E9E; // Grey
    }
  }

  /// Get quality color for UI
  static int getQualityColor(ConnectionQuality quality) {
    switch (quality) {
      case ConnectionQuality.excellent:
        return 0xFF4CAF50; // Green
      case ConnectionQuality.good:
        return 0xFF8BC34A; // Light Green
      case ConnectionQuality.fair:
        return 0xFFFF9800; // Orange
      case ConnectionQuality.poor:
        return 0xFFFF5722; // Deep Orange
      case ConnectionQuality.disconnected:
        return 0xFFF44336; // Red
      case ConnectionQuality.unknown:
        return 0xFF9E9E9E; // Grey
    }
  }
}

/// Operation types for connectivity requirements
enum OperationType {
  lightweight,
  standard,
  heavy,
  critical,
}