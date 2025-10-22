import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/today_progress_provider.dart';
import '../providers/workout_streak_provider.dart';
import '../providers/performance_trends_provider.dart';
import '../providers/training_breakdown_provider.dart';
import '../providers/smart_recommendations_provider.dart';
import '../providers/user_type_provider.dart';
import '../providers/recent_achievements_provider.dart';

/// Service that manages integration and optimization of all home tab providers
class HomeTabIntegrationService {
  static final HomeTabIntegrationService _instance = HomeTabIntegrationService._internal();
  factory HomeTabIntegrationService() => _instance;
  HomeTabIntegrationService._internal();

  // Cache management
  final Map<String, DateTime> _lastUpdateTimes = {};
  final Map<String, dynamic> _cachedData = {};
  static const Duration _cacheTimeout = Duration(minutes: 5);

  // Performance monitoring
  final Map<String, Stopwatch> _performanceTimers = {};

  /// Preloads all home tab data for optimal performance
  Future<void> preloadAllData(WidgetRef ref) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      // Load all providers in parallel for better performance
      final futures = [
        ref.read(todayProgressProvider.future),
        ref.read(workoutStreakProvider.future),
        ref.read(performanceTrendsProvider.future),
        ref.read(trainingBreakdownProvider.future),
        ref.read(smartRecommendationsProvider.future),
        ref.read(userTypeProvider.future),
        ref.read(recentAchievementsProvider.future),
      ];

      await Future.wait(futures);
      
      _updateCacheTimestamp('all_data');
      
      if (kDebugMode) {
        debugPrint('✅ Home tab data preloaded in ${stopwatch.elapsedMilliseconds}ms');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error preloading home tab data: $e');
      }
    } finally {
      stopwatch.stop();
    }
  }

  /// Refreshes all data with intelligent caching
  Future<void> refreshAllData(WidgetRef ref, {bool forceRefresh = false}) async {
    final stopwatch = Stopwatch()..start();
    
    try {
      // Invalidate all providers
      ref.invalidate(todayProgressProvider);
      ref.invalidate(workoutStreakProvider);
      ref.invalidate(performanceTrendsProvider);
      ref.invalidate(trainingBreakdownProvider);
      ref.invalidate(smartRecommendationsProvider);
      ref.invalidate(recentAchievementsProvider);
      
      // User type provider has its own caching logic
      if (forceRefresh) {
        ref.invalidate(userTypeProvider);
      }

      // Preload fresh data
      await preloadAllData(ref);
      
      if (kDebugMode) {
        debugPrint('🔄 Home tab data refreshed in ${stopwatch.elapsedMilliseconds}ms');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error refreshing home tab data: $e');
      }
    } finally {
      stopwatch.stop();
    }
  }

  /// Checks if data needs refresh based on cache timing
  bool needsRefresh(String dataKey) {
    final lastUpdate = _lastUpdateTimes[dataKey];
    if (lastUpdate == null) return true;
    
    return DateTime.now().difference(lastUpdate) > _cacheTimeout;
  }

  /// Updates cache timestamp for specific data
  void _updateCacheTimestamp(String dataKey) {
    _lastUpdateTimes[dataKey] = DateTime.now();
  }

  /// Starts performance monitoring for a specific operation
  void startPerformanceTimer(String operation) {
    _performanceTimers[operation] = Stopwatch()..start();
  }

  /// Stops performance monitoring and logs the result
  void stopPerformanceTimer(String operation) {
    final stopwatch = _performanceTimers[operation];
    if (stopwatch != null && stopwatch.isRunning) {
      stopwatch.stop();
      
      if (kDebugMode) {
        debugPrint('⏱️ $operation took ${stopwatch.elapsedMilliseconds}ms');
      }
      
      _performanceTimers.remove(operation);
    }
  }

  /// Gets performance metrics for debugging
  Map<String, int> getPerformanceMetrics() {
    return Map.fromEntries(
      _performanceTimers.entries.map((entry) => 
        MapEntry(entry.key, entry.value.elapsedMilliseconds)
      )
    );
  }

  /// Clears all caches and resets performance timers
  void clearAllCaches() {
    _lastUpdateTimes.clear();
    _cachedData.clear();
    _performanceTimers.clear();
    
    if (kDebugMode) {
      debugPrint('🧹 All home tab caches cleared');
    }
  }

  /// Optimizes memory usage by cleaning up old data
  void optimizeMemoryUsage() {
    final now = DateTime.now();
    final cutoffTime = now.subtract(const Duration(hours: 1));
    
    // Remove old cache entries
    _lastUpdateTimes.removeWhere((key, timestamp) => timestamp.isBefore(cutoffTime));
    _cachedData.removeWhere((key, value) => _lastUpdateTimes[key] == null);
    
    // Clean up performance timers that have been running too long
    _performanceTimers.removeWhere((key, stopwatch) => 
      stopwatch.elapsedMilliseconds > 30000 // 30 seconds
    );
    
    if (kDebugMode) {
      debugPrint('🔧 Memory optimization completed');
    }
  }

  /// Gets cache statistics for debugging
  Map<String, dynamic> getCacheStats() {
    return {
      'cacheSize': _cachedData.length,
      'timestampCount': _lastUpdateTimes.length,
      'activeTimers': _performanceTimers.length,
      'oldestEntry': _lastUpdateTimes.values.isNotEmpty 
          ? _lastUpdateTimes.values.reduce((a, b) => a.isBefore(b) ? a : b).toIso8601String()
          : null,
      'newestEntry': _lastUpdateTimes.values.isNotEmpty 
          ? _lastUpdateTimes.values.reduce((a, b) => a.isAfter(b) ? a : b).toIso8601String()
          : null,
    };
  }
}

/// Provider for the home tab integration service
final homeTabIntegrationServiceProvider = Provider<HomeTabIntegrationService>((ref) {
  return HomeTabIntegrationService();
});

/// Service that manages intelligent data loading strategies
class IntelligentDataLoader {
  static const Duration _preloadDelay = Duration(milliseconds: 100);
  static const Duration _debounceDelay = Duration(milliseconds: 300);

  /// Debounced data loading to prevent excessive API calls
  static Future<void> debouncedLoad(
    WidgetRef ref,
    VoidCallback loader, {
    Duration delay = _debounceDelay,
  }) async {
    await Future.delayed(delay);
    loader();
  }

  /// Progressive data loading for better perceived performance
  static Future<void> progressiveLoad(WidgetRef ref) async {
    final integrationService = HomeTabIntegrationService();
    
    // Load critical data first
    integrationService.startPerformanceTimer('critical_load');
    await ref.read(todayProgressProvider.future);
    await ref.read(workoutStreakProvider.future);
    integrationService.stopPerformanceTimer('critical_load');
    
    // Load secondary data with small delay for smooth experience
    await Future.delayed(_preloadDelay);
    integrationService.startPerformanceTimer('secondary_load');
    await ref.read(performanceTrendsProvider.future);
    await ref.read(recentAchievementsProvider.future);
    integrationService.stopPerformanceTimer('secondary_load');
    
    // Load analytics data last
    await Future.delayed(_preloadDelay);
    integrationService.startPerformanceTimer('analytics_load');
    await ref.read(trainingBreakdownProvider.future);
    await ref.read(smartRecommendationsProvider.future);
    await ref.read(userTypeProvider.future);
    integrationService.stopPerformanceTimer('analytics_load');
  }

  /// Background data refresh for keeping data fresh
  static Future<void> backgroundRefresh(WidgetRef ref) async {
    try {
      final integrationService = HomeTabIntegrationService();
      
      // Only refresh if data is stale
      if (integrationService.needsRefresh('background_data')) {
        await integrationService.refreshAllData(ref, forceRefresh: false);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Background refresh failed: $e');
      }
    }
  }
}

/// Service that monitors and optimizes app performance
class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();

  final Map<String, List<int>> _performanceHistory = {};
  static const int _maxHistorySize = 100;

  /// Records a performance metric
  void recordMetric(String operation, int durationMs) {
    _performanceHistory.putIfAbsent(operation, () => []);
    _performanceHistory[operation]!.add(durationMs);
    
    // Keep history size manageable
    if (_performanceHistory[operation]!.length > _maxHistorySize) {
      _performanceHistory[operation]!.removeAt(0);
    }
  }

  /// Gets performance statistics for an operation
  Map<String, double> getStats(String operation) {
    final durations = _performanceHistory[operation] ?? [];
    if (durations.isEmpty) return {};
    
    durations.sort();
    final count = durations.length;
    
    return {
      'average': durations.reduce((a, b) => a + b) / count,
      'median': count.isOdd 
          ? durations[count ~/ 2].toDouble()
          : (durations[count ~/ 2 - 1] + durations[count ~/ 2]) / 2.0,
      'min': durations.first.toDouble(),
      'max': durations.last.toDouble(),
      'p95': durations[(count * 0.95).floor()].toDouble(),
      'count': count.toDouble(),
    };
  }

  /// Gets all performance statistics
  Map<String, Map<String, double>> getAllStats() {
    return Map.fromEntries(
      _performanceHistory.keys.map((operation) => 
        MapEntry(operation, getStats(operation))
      )
    );
  }

  /// Clears performance history
  void clearHistory() {
    _performanceHistory.clear();
  }

  /// Identifies performance issues
  List<String> identifyPerformanceIssues() {
    final issues = <String>[];
    
    for (final operation in _performanceHistory.keys) {
      final stats = getStats(operation);
      final avg = stats['average'] ?? 0;
      
      if (avg > 1000) { // Operations taking more than 1 second
        issues.add('$operation is slow (avg: ${avg.toStringAsFixed(0)}ms)');
      }
      
      if (stats['p95'] != null && stats['p95']! > 2000) { // 95th percentile > 2 seconds
        issues.add('$operation has occasional slow performance (p95: ${stats['p95']!.toStringAsFixed(0)}ms)');
      }
    }
    
    return issues;
  }
}
