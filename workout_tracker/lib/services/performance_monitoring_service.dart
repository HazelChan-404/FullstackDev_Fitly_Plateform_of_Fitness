import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Performance Monitoring Service
///
/// Monitors app performance, memory usage, and analytics
/// Provides insights into app health and user experience metrics
class PerformanceMonitoringService {
  final StreamController<PerformanceEvent> _eventController =
      StreamController<PerformanceEvent>.broadcast();

  Timer? _monitoringTimer;
  Timer? _memoryCleanupTimer;
  Timer? _analyticsReportingTimer;

  PerformanceMetrics _currentMetrics = PerformanceMetrics();
  final List<PerformanceSnapshot> _snapshots = [];
  final Map<String, OperationMetrics> _operationMetrics = {};

  bool _isMonitoring = false;
  DateTime? _startTime;

  // Performance thresholds
  static const Duration _monitoringInterval = Duration(seconds: 30);
  static const Duration _memoryCleanupInterval = Duration(minutes: 5);
  static const Duration _analyticsReportingInterval = Duration(hours: 1);
  static const int _maxSnapshots = 100; // Keep last 100 snapshots
  static const int _memoryWarningThresholdMB = 150;
  static const int _memoryCriticalThresholdMB = 200;

  PerformanceMonitoringService() {
    _initializeMonitoring();
  }

  /// Initialize performance monitoring
  void _initializeMonitoring() {
    _startTime = DateTime.now();
    _startMonitoring();
    _scheduleMemoryCleanup();
    _scheduleAnalyticsReporting();

    if (kDebugMode) {
      print('Performance Monitoring Service initialized');
    }
  }

  /// Start performance monitoring
  void startMonitoring() {
    if (_isMonitoring) return;

    _isMonitoring = true;
    _monitoringTimer = Timer.periodic(_monitoringInterval, (_) {
      _collectMetrics();
    });

    _eventController.add(PerformanceEvent(
      type: PerformanceEventType.monitoringStarted,
      timestamp: DateTime.now(),
    ));

    if (kDebugMode) {
      print('Performance monitoring started');
    }
  }

  /// Stop performance monitoring
  void stopMonitoring() {
    if (!_isMonitoring) return;

    _isMonitoring = false;
    _monitoringTimer?.cancel();

    _eventController.add(PerformanceEvent(
      type: PerformanceEventType.monitoringStopped,
      timestamp: DateTime.now(),
    ));

    if (kDebugMode) {
      print('Performance monitoring stopped');
    }
  }

  /// Start monitoring
  void _startMonitoring() {
    startMonitoring();
  }

  /// Schedule periodic memory cleanup
  void _scheduleMemoryCleanup() {
    _memoryCleanupTimer = Timer.periodic(_memoryCleanupInterval, (_) {
      _performMemoryCleanup();
    });
  }

  /// Schedule analytics reporting
  void _scheduleAnalyticsReporting() {
    _analyticsReportingTimer = Timer.periodic(_analyticsReportingInterval, (_) {
      _reportAnalytics();
    });
  }

  /// Collect current performance metrics
  Future<void> _collectMetrics() async {
    try {
      final snapshot = await _createPerformanceSnapshot();
      _snapshots.add(snapshot);

      // Keep only recent snapshots
      if (_snapshots.length > _maxSnapshots) {
        _snapshots.removeAt(0);
      }

      // Update current metrics
      _updateCurrentMetrics(snapshot);

      // Check for performance warnings
      _checkPerformanceWarnings(snapshot);

      _eventController.add(PerformanceEvent(
        type: PerformanceEventType.metricsCollected,
        timestamp: DateTime.now(),
        data: snapshot.toJson(),
      ));
    } catch (e) {
      if (kDebugMode) {
        print('Error collecting performance metrics: $e');
      }
    }
  }

  /// Create performance snapshot
  Future<PerformanceSnapshot> _createPerformanceSnapshot() async {
    final memoryInfo = await _getMemoryInfo();
    final cpuInfo = await _getCpuInfo();
    final deviceInfo = await _getDeviceInfo();

    return PerformanceSnapshot(
      timestamp: DateTime.now(),
      memoryUsage: memoryInfo,
      cpuUsage: cpuInfo,
      deviceInfo: deviceInfo,
      appUptime: _startTime != null
          ? DateTime.now().difference(_startTime!)
          : Duration.zero,
    );
  }

  /// Get memory information
  Future<MemoryInfo> _getMemoryInfo() async {
    try {
      if (Platform.isIOS) {
        final info = await ProcessInfo.currentRss;
        return MemoryInfo(
          usedMemoryMB: (info / (1024 * 1024)).round(),
          totalMemoryMB: null, // iOS doesn't provide total memory
          percentage: null,
        );
      } else if (Platform.isAndroid) {
        // Simplified - in practice, you'd use platform-specific methods
        return MemoryInfo(
          usedMemoryMB: 50, // Placeholder
          totalMemoryMB: 4096, // Placeholder
          percentage: 1.2,
        );
      } else {
        return MemoryInfo(
          usedMemoryMB: 30,
          totalMemoryMB: 8192,
          percentage: 0.4,
        );
      }
    } catch (e) {
      return MemoryInfo(
        usedMemoryMB: 0,
        totalMemoryMB: 0,
        percentage: 0.0,
      );
    }
  }

  /// Get CPU information
  Future<CpuInfo> _getCpuInfo() async {
    try {
      // Simplified CPU usage calculation
      return CpuInfo(
        usagePercentage: 15.0, // Placeholder
        coreCount: Platform.numberOfProcessors,
        temperature: null, // Would need platform-specific implementation
      );
    } catch (e) {
      return CpuInfo(
        usagePercentage: 0.0,
        coreCount: Platform.numberOfProcessors,
        temperature: null,
      );
    }
  }

  /// Get device information
  Future<DeviceInfo> _getDeviceInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final deviceInfo = DeviceInfoPlugin();

      String model = 'Unknown';
      String system = 'Unknown';
      String version = 'Unknown';

      if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo();
        model = iosInfo.model;
        system = 'iOS';
        version = iosInfo.systemVersion;
      } else if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo();
        model = androidInfo.model;
        system = 'Android';
        version = androidInfo.version.release;
      }

      return DeviceInfo(
        model: model,
        system: system,
        systemVersion: version,
        appVersion: packageInfo.version,
        buildNumber: packageInfo.buildNumber,
      );
    } catch (e) {
      return DeviceInfo(
        model: 'Unknown',
        system: 'Unknown',
        systemVersion: 'Unknown',
        appVersion: 'Unknown',
        buildNumber: 'Unknown',
      );
    }
  }

  /// Update current metrics
  void _updateCurrentMetrics(PerformanceSnapshot snapshot) {
    _currentMetrics = PerformanceMetrics(
      averageMemoryUsage: _calculateAverageMemoryUsage(),
      peakMemoryUsage: _calculatePeakMemoryUsage(),
      averageCpuUsage: _calculateAverageCpuUsage(),
      totalSnapshots: _snapshots.length,
      uptime: snapshot.appUptime,
      lastUpdated: DateTime.now(),
    );
  }

  /// Calculate average memory usage
  double _calculateAverageMemoryUsage() {
    if (_snapshots.isEmpty) return 0.0;

    final totalMemory = _snapshots
        .map((s) => s.memoryUsage.usedMemoryMB.toDouble())
        .reduce((a, b) => a + b);

    return totalMemory / _snapshots.length;
  }

  /// Calculate peak memory usage
  int _calculatePeakMemoryUsage() {
    if (_snapshots.isEmpty) return 0;

    return _snapshots
        .map((s) => s.memoryUsage.usedMemoryMB)
        .reduce((a, b) => a > b ? a : b);
  }

  /// Calculate average CPU usage
  double _calculateAverageCpuUsage() {
    if (_snapshots.isEmpty) return 0.0;

    final totalCpu = _snapshots
        .map((s) => s.cpuUsage.usagePercentage)
        .reduce((a, b) => a + b);

    return totalCpu / _snapshots.length;
  }

  /// Check for performance warnings
  void _checkPerformanceWarnings(PerformanceSnapshot snapshot) {
    // Memory warnings
    if (snapshot.memoryUsage.usedMemoryMB > _memoryCriticalThresholdMB) {
      _eventController.add(PerformanceEvent(
        type: PerformanceEventType.memoryCritical,
        timestamp: DateTime.now(),
        data: {
          'memoryUsage': snapshot.memoryUsage.usedMemoryMB,
          'threshold': _memoryCriticalThresholdMB,
        },
      ));

      _performEmergencyMemoryCleanup();
    } else if (snapshot.memoryUsage.usedMemoryMB > _memoryWarningThresholdMB) {
      _eventController.add(PerformanceEvent(
        type: PerformanceEventType.memoryWarning,
        timestamp: DateTime.now(),
        data: {
          'memoryUsage': snapshot.memoryUsage.usedMemoryMB,
          'threshold': _memoryWarningThresholdMB,
        },
      ));
    }

    // CPU warnings
    if (snapshot.cpuUsage.usagePercentage > 80.0) {
      _eventController.add(PerformanceEvent(
        type: PerformanceEventType.cpuHigh,
        timestamp: DateTime.now(),
        data: {
          'cpuUsage': snapshot.cpuUsage.usagePercentage,
        },
      ));
    }
  }

  /// Perform memory cleanup
  void _performMemoryCleanup() {
    // Clear old snapshots
    if (_snapshots.length > _maxSnapshots ~/ 2) {
      _snapshots.removeRange(0, _snapshots.length ~/ 2);
    }

    // Clear old operation metrics
    final cutoff = DateTime.now().subtract(const Duration(hours: 24));
    _operationMetrics.removeWhere((key, metrics) => metrics.lastUsed.isBefore(cutoff));

    // Trigger garbage collection in debug mode
    if (kDebugMode) {
      // Force garbage collection
    }
  }

  /// Perform emergency memory cleanup
  void _performEmergencyMemoryCleanup() {
    // Aggressive cleanup
    _snapshots.clear();
    _operationMetrics.clear();

    // Keep only essential data
    _currentMetrics = PerformanceMetrics(
      averageMemoryUsage: 0,
      peakMemoryUsage: 0,
      averageCpuUsage: 0,
      totalSnapshots: 0,
      uptime: _startTime != null
          ? DateTime.now().difference(_startTime!)
          : Duration.zero,
      lastUpdated: DateTime.now(),
    );

    if (kDebugMode) {
      print('Emergency memory cleanup performed');
    }
  }

  /// Track operation performance
  void trackOperation(String operationId, Duration duration, {bool success = true}) {
    final metrics = _operationMetrics.putIfAbsent(
      operationId,
      () => OperationMetrics(operationId: operationId),
    );

    metrics.addExecution(duration, success);

    _eventController.add(PerformanceEvent(
      type: PerformanceEventType.operationTracked,
      timestamp: DateTime.now(),
      data: {
        'operationId': operationId,
        'duration': duration.inMilliseconds,
        'success': success,
      },
    ));
  }

  /// Get operation metrics
  OperationMetrics? getOperationMetrics(String operationId) {
    return _operationMetrics[operationId];
  }

  /// Get all operation metrics
  Map<String, OperationMetrics> getAllOperationMetrics() {
    return Map.unmodifiable(_operationMetrics);
  }

  /// Report analytics
  Future<void> _reportAnalytics() async {
    if (_snapshots.isEmpty || _operationMetrics.isEmpty) return;

    try {
      final analyticsData = {
        'appVersion': (await _getDeviceInfo()).appVersion,
        'uptime': _startTime != null
            ? DateTime.now().difference(_startTime!).inSeconds
            : 0,
        'totalOperations': _operationMetrics.values
            .map((m) => m.totalExecutions)
            .fold(0, (a, b) => a + b),
        'averageMemoryUsage': _currentMetrics.averageMemoryUsage,
        'peakMemoryUsage': _currentMetrics.peakMemoryUsage,
        'averageCpuUsage': _currentMetrics.averageCpuUsage,
        'totalSnapshots': _currentMetrics.totalSnapshots,
        'timestamp': DateTime.now().toIso8601String(),
      };

      // In a real implementation, you would send this to your analytics service
      if (kDebugMode) {
        print('Analytics report: $analyticsData');
      }

      _eventController.add(PerformanceEvent(
        type: PerformanceEventType.analyticsReported,
        timestamp: DateTime.now(),
        data: analyticsData,
      ));
    } catch (e) {
      if (kDebugMode) {
        print('Error reporting analytics: $e');
      }
    }
  }

  /// Get current performance metrics
  PerformanceMetrics getCurrentMetrics() {
    return _currentMetrics;
  }

  /// Get recent snapshots
  List<PerformanceSnapshot> getRecentSnapshots({int limit = 10}) {
    return _snapshots.reversed.take(limit).toList();
  }

  /// Get performance summary
  PerformanceSummary getPerformanceSummary() {
    if (_snapshots.isEmpty) {
      return PerformanceSummary(
        healthScore: 100,
        status: PerformanceStatus.excellent,
        recommendations: [],
        timestamp: DateTime.now(),
      );
    }

    final latestSnapshot = _snapshots.last;
    int healthScore = 100;
    final List<String> recommendations = [];

    // Memory health
    if (latestSnapshot.memoryUsage.usedMemoryMB > _memoryCriticalThresholdMB) {
      healthScore -= 40;
      recommendations.add('Critical memory usage detected');
    } else if (latestSnapshot.memoryUsage.usedMemoryMB > _memoryWarningThresholdMB) {
      healthScore -= 20;
      recommendations.add('High memory usage detected');
    }

    // CPU health
    if (latestSnapshot.cpuUsage.usagePercentage > 80) {
      healthScore -= 30;
      recommendations.add('High CPU usage detected');
    } else if (latestSnapshot.cpuUsage.usagePercentage > 60) {
      healthScore -= 15;
      recommendations.add('Moderate CPU usage detected');
    }

    // Performance trend
    if (_snapshots.length > 5) {
      final recentSnapshots = _snapshots.takeLast(5).toList();
      final memoryTrend = _calculateTrend(
        recentSnapshots.map((s) => s.memoryUsage.usedMemoryMB.toDouble()).toList(),
      );

      if (memoryTrend > 5.0) {
        healthScore -= 10;
        recommendations.add('Memory usage is increasing');
      }
    }

    // Determine status
    PerformanceStatus status;
    if (healthScore >= 90) {
      status = PerformanceStatus.excellent;
    } else if (healthScore >= 70) {
      status = PerformanceStatus.good;
    } else if (healthScore >= 50) {
      status = PerformanceStatus.fair;
    } else if (healthScore >= 30) {
      status = PerformanceStatus.poor;
    } else {
      status = PerformanceStatus.critical;
    }

    return PerformanceSummary(
      healthScore: healthScore,
      status: status,
      recommendations: recommendations,
      timestamp: DateTime.now(),
    );
  }

  /// Calculate trend from list of values
  double _calculateTrend(List<double> values) {
    if (values.length < 2) return 0.0;

    final firstHalf = values.take(values.length ~/ 2).toList();
    final secondHalf = values.skip(values.length ~/ 2).toList();

    final firstAvg = firstHalf.reduce((a, b) => a + b) / firstHalf.length;
    final secondAvg = secondHalf.reduce((a, b) => a + b) / secondHalf.length;

    return secondAvg - firstAvg;
  }

  /// Stream of performance events
  Stream<PerformanceEvent> get eventStream => _eventController.stream;

  /// Dispose resources
  void dispose() {
    stopMonitoring();
    _monitoringTimer?.cancel();
    _memoryCleanupTimer?.cancel();
    _analyticsReportingTimer?.cancel();
    _eventController.close();
  }
}

/// Performance snapshot
class PerformanceSnapshot {
  final DateTime timestamp;
  final MemoryInfo memoryUsage;
  final CpuInfo cpuUsage;
  final DeviceInfo deviceInfo;
  final Duration appUptime;

  PerformanceSnapshot({
    required this.timestamp,
    required this.memoryUsage,
    required this.cpuUsage,
    required this.deviceInfo,
    required this.appUptime,
  });

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'memoryUsage': {
        'usedMB': memoryUsage.usedMemoryMB,
        'totalMB': memoryUsage.totalMemoryMB,
        'percentage': memoryUsage.percentage,
      },
      'cpuUsage': {
        'percentage': cpuUsage.usagePercentage,
        'cores': cpuUsage.coreCount,
        'temperature': cpuUsage.temperature,
      },
      'appUptimeSeconds': appUptime.inSeconds,
    };
  }
}

/// Memory information
class MemoryInfo {
  final int usedMemoryMB;
  final int? totalMemoryMB;
  final double? percentage;

  MemoryInfo({
    required this.usedMemoryMB,
    this.totalMemoryMB,
    this.percentage,
  });
}

/// CPU information
class CpuInfo {
  final double usagePercentage;
  final int coreCount;
  final double? temperature;

  CpuInfo({
    required this.usagePercentage,
    required this.coreCount,
    this.temperature,
  });
}

/// Device information
class DeviceInfo {
  final String model;
  final String system;
  final String systemVersion;
  final String appVersion;
  final String buildNumber;

  DeviceInfo({
    required this.model,
    required this.system,
    required this.systemVersion,
    required this.appVersion,
    required this.buildNumber,
  });
}

/// Performance metrics
class PerformanceMetrics {
  final double averageMemoryUsage;
  final int peakMemoryUsage;
  final double averageCpuUsage;
  final int totalSnapshots;
  final Duration uptime;
  final DateTime lastUpdated;

  PerformanceMetrics({
    this.averageMemoryUsage = 0.0,
    this.peakMemoryUsage = 0,
    this.averageCpuUsage = 0.0,
    this.totalSnapshots = 0,
    this.uptime = Duration.zero,
    required this.lastUpdated,
  });
}

/// Operation metrics
class OperationMetrics {
  final String operationId;
  final List<Duration> executions = [];
  final List<bool> successRates = [];
  int totalExecutions = 0;
  int successfulExecutions = 0;
  DateTime lastUsed = DateTime.now();

  OperationMetrics({required this.operationId});

  void addExecution(Duration duration, bool success) {
    executions.add(duration);
    successRates.add(success);
    totalExecutions++;
    if (success) successfulExecutions++;
    lastUsed = DateTime.now();

    // Keep only recent executions (last 100)
    if (executions.length > 100) {
      executions.removeAt(0);
      successRates.removeAt(0);
    }
  }

  Duration get averageExecutionTime {
    if (executions.isEmpty) return Duration.zero;

    final totalMs = executions
        .map((d) => d.inMilliseconds)
        .reduce((a, b) => a + b);

    return Duration(milliseconds: totalMs ~/ executions.length);
  }

  double get successRate {
    if (totalExecutions == 0) return 0.0;
    return successfulExecutions / totalExecutions;
  }
}

/// Performance summary
class PerformanceSummary {
  final int healthScore;
  final PerformanceStatus status;
  final List<String> recommendations;
  final DateTime timestamp;

  PerformanceSummary({
    required this.healthScore,
    required this.status,
    required this.recommendations,
    required this.timestamp,
  });
}

/// Performance status
enum PerformanceStatus {
  excellent,
  good,
  fair,
  poor,
  critical,
}

/// Performance event
class PerformanceEvent {
  final PerformanceEventType type;
  final DateTime timestamp;
  final Map<String, dynamic>? data;

  PerformanceEvent({
    required this.type,
    required this.timestamp,
    this.data,
  });
}

/// Performance event type
enum PerformanceEventType {
  monitoringStarted,
  monitoringStopped,
  metricsCollected,
  memoryWarning,
  memoryCritical,
  cpuHigh,
  operationTracked,
  analyticsReported,
}

/// Provider for Performance Monitoring Service
final performanceMonitoringServiceProvider =
    Provider<PerformanceMonitoringService>((ref) {
  final service = PerformanceMonitoringService();

  ref.onDispose(() {
    service.dispose();
  });

  return service;
});

/// Provider for current performance metrics
final performanceMetricsProvider = Provider<PerformanceMetrics>((ref) {
  final service = ref.watch(performanceMonitoringServiceProvider);
  return service.getCurrentMetrics();
});

/// Provider for performance summary
final performanceSummaryProvider = Provider<PerformanceSummary>((ref) {
  final service = ref.watch(performanceMonitoringServiceProvider);
  return service.getPerformanceSummary();
});

/// Provider for performance events
final performanceEventsProvider = StreamProvider<PerformanceEvent>((ref) {
  final service = ref.watch(performanceMonitoringServiceProvider);
  return service.eventStream;
});