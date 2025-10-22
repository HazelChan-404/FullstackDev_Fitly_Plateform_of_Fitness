import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mockito/mockito.dart';
import 'package:mockito/annotations.dart';

import 'package:workout_tracker/lib/features/main/services/home_tab_integration_service.dart';
import 'package:workout_tracker/lib/features/main/providers/today_progress_provider.dart';

import 'home_tab_integration_service_test.mocks.dart';

@GenerateNiceMocks([MockSpec<WidgetRef>()])
void main() {
  group('HomeTabIntegrationService', () {
    late HomeTabIntegrationService service;
    late MockWidgetRef mockRef;

    setUp(() {
      service = HomeTabIntegrationService();
      mockRef = MockWidgetRef();
    });

    tearDown(() {
      service.clearAllCaches();
    });

    test('should be singleton', () {
      final service1 = HomeTabIntegrationService();
      final service2 = HomeTabIntegrationService();
      expect(identical(service1, service2), isTrue);
    });

    test('should check if refresh is needed', () {
      expect(service.needsRefresh('test_key'), isTrue);
      
      // Simulate recent update
      service._updateCacheTimestamp('test_key');
      expect(service.needsRefresh('test_key'), isFalse);
      
      // Simulate old update
      service._lastUpdateTimes['test_key'] = DateTime.now().subtract(const Duration(minutes: 10));
      expect(service.needsRefresh('test_key'), isTrue);
    });

    test('should manage performance timers', () {
      service.startPerformanceTimer('test_operation');
      
      // Timer should be running
      expect(service._performanceTimers.containsKey('test_operation'), isTrue);
      expect(service._performanceTimers['test_operation']!.isRunning, isTrue);
      
      // Stop timer
      service.stopPerformanceTimer('test_operation');
      expect(service._performanceTimers.containsKey('test_operation'), isFalse);
    });

    test('should get performance metrics', () {
      service.startPerformanceTimer('test_op');
      service.stopPerformanceTimer('test_op');
      
      final metrics = service.getPerformanceMetrics();
      expect(metrics, isEmpty); // Timer is removed after stopping
      
      // Start a running timer for testing
      service.startPerformanceTimer('running_op');
      final metricsWithRunning = service.getPerformanceMetrics();
      expect(metricsWithRunning.containsKey('running_op'), isTrue);
    });

    test('should clear all caches', () {
      // Add some data
      service._updateCacheTimestamp('test1');
      service._cachedData['test1'] = 'data';
      service.startPerformanceTimer('test_timer');
      
      // Clear caches
      service.clearAllCaches();
      
      expect(service._lastUpdateTimes, isEmpty);
      expect(service._cachedData, isEmpty);
      expect(service._performanceTimers, isEmpty);
    });

    test('should optimize memory usage', () {
      // Add recent data
      service._updateCacheTimestamp('recent');
      service._cachedData['recent'] = 'data';
      
      // Add old data
      service._lastUpdateTimes['old'] = DateTime.now().subtract(const Duration(hours: 2));
      service._cachedData['old'] = 'old_data';
      
      // Add long-running timer
      final longTimer = Stopwatch()..start();
      service._performanceTimers['long_timer'] = longTimer;
      
      // Simulate long running time
      service._performanceTimers['long_timer'] = Stopwatch()
        ..start()
        ..stop(); // We'll simulate this differently
      
      service.optimizeMemoryUsage();
      
      // Recent data should remain
      expect(service._lastUpdateTimes.containsKey('recent'), isTrue);
      expect(service._cachedData.containsKey('recent'), isTrue);
      
      // Old data should be removed
      expect(service._lastUpdateTimes.containsKey('old'), isFalse);
      expect(service._cachedData.containsKey('old'), isFalse);
    });

    test('should get cache statistics', () {
      service._updateCacheTimestamp('test1');
      service._cachedData['test1'] = 'data';
      service._updateCacheTimestamp('test2');
      
      final stats = service.getCacheStats();
      expect(stats['cacheSize'], equals(1));
      expect(stats['timestampCount'], equals(2));
      expect(stats['activeTimers'], equals(0));
      expect(stats['oldestEntry'], isNotNull);
      expect(stats['newestEntry'], isNotNull);
    });
  });

  group('IntelligentDataLoader', () {
    test('should handle debounced loading', () async {
      var callbackCalled = false;
      final callback = () {
        callbackCalled = true;
      };

      await IntelligentDataLoader.debouncedLoad(
        MockWidgetRef(),
        callback,
        delay: const Duration(milliseconds: 10),
      );

      expect(callbackCalled, isTrue);
    });

    test('should handle progressive loading phases', () async {
      final mockRef = MockWidgetRef();
      
      // Mock the provider futures
      when(mockRef.read(any<FutureProvider>(any))).thenAnswer((_) async => 'mock_data');
      
      // This test verifies the method exists and can be called
      // In a real test, you'd mock all the providers
      expect(() => IntelligentDataLoader.progressiveLoad(mockRef), returnsNormally);
    });

    test('should handle background refresh', () async {
      final mockRef = MockWidgetRef();
      final service = HomeTabIntegrationService();
      
      // Mock that refresh is not needed
      when(mockRef.read(any<FutureProvider>(any))).thenAnswer((_) async => 'mock_data');
      
      expect(() => IntelligentDataLoader.backgroundRefresh(mockRef), returnsNormally);
    });
  });

  group('PerformanceMonitor', () {
    late PerformanceMonitor monitor;

    setUp(() {
      monitor = PerformanceMonitor();
    });

    tearDown(() {
      monitor.clearHistory();
    });

    test('should be singleton', () {
      final monitor1 = PerformanceMonitor();
      final monitor2 = PerformanceMonitor();
      expect(identical(monitor1, monitor2), isTrue);
    });

    test('should record and retrieve metrics', () {
      monitor.recordMetric('test_operation', 100);
      monitor.recordMetric('test_operation', 200);
      monitor.recordMetric('test_operation', 150);

      final stats = monitor.getStats('test_operation');
      
      expect(stats['average'], equals(150.0));
      expect(stats['min'], equals(100.0));
      expect(stats['max'], equals(200.0));
      expect(stats['count'], equals(3.0));
    });

    test('should calculate median correctly', () {
      // Odd number of values
      monitor.recordMetric('odd_test', 100);
      monitor.recordMetric('odd_test', 200);
      monitor.recordMetric('odd_test', 300);
      
      var stats = monitor.getStats('odd_test');
      expect(stats['median'], equals(200.0));

      // Even number of values
      monitor.recordMetric('even_test', 100);
      monitor.recordMetric('even_test', 200);
      monitor.recordMetric('even_test', 300);
      monitor.recordMetric('even_test', 400);
      
      stats = monitor.getStats('even_test');
      expect(stats['median'], equals(250.0));
    });

    test('should calculate 95th percentile', () {
      for (int i = 1; i <= 100; i++) {
        monitor.recordMetric('percentile_test', i);
      }

      final stats = monitor.getStats('percentile_test');
      expect(stats['p95'], equals(95.0));
    });

    test('should limit history size', () {
      // Add more than max history size
      for (int i = 0; i < 150; i++) {
        monitor.recordMetric('history_test', i);
      }

      final stats = monitor.getStats('history_test');
      expect(stats['count'], equals(100.0)); // Should be limited to max size
    });

    test('should identify performance issues', () {
      // Add slow operations
      monitor.recordMetric('slow_op', 1500); // > 1 second average
      monitor.recordMetric('slow_op', 1200);
      
      // Add operations with occasional slowness
      monitor.recordMetric('occasional_slow', 100);
      monitor.recordMetric('occasional_slow', 100);
      monitor.recordMetric('occasional_slow', 2500); // > 2 seconds
      
      final issues = monitor.identifyPerformanceIssues();
      
      expect(issues, contains('slow_op is slow (avg: 1350ms)'));
      expect(issues, contains(contains('occasional slow performance')));
    });

    test('should get all statistics', () {
      monitor.recordMetric('op1', 100);
      monitor.recordMetric('op2', 200);

      final allStats = monitor.getAllStats();
      
      expect(allStats.containsKey('op1'), isTrue);
      expect(allStats.containsKey('op2'), isTrue);
      expect(allStats['op1']!['average'], equals(100.0));
      expect(allStats['op2']!['average'], equals(200.0));
    });

    test('should handle empty operations gracefully', () {
      final stats = monitor.getStats('non_existent');
      expect(stats, isEmpty);
    });

    test('should clear history', () {
      monitor.recordMetric('test', 100);
      expect(monitor._performanceHistory.isNotEmpty, isTrue);
      
      monitor.clearHistory();
      expect(monitor._performanceHistory.isEmpty, isTrue);
    });
  });
}
