/// Patrol configuration for iOS integration tests
/// 
/// This file contains centralized configuration for Patrol testing
/// including timeouts, device settings, and test behavior options.

class PatrolConfig {
  // Test timeouts
  static const Duration defaultTimeout = Duration(seconds: 30);
  static const Duration longTimeout = Duration(seconds: 60);
  static const Duration shortTimeout = Duration(seconds: 10);
  static const Duration pumpAndSettleTimeout = Duration(seconds: 5);
  
  // Animation and wait durations
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration pageLoadWait = Duration(seconds: 2);
  static const Duration networkWait = Duration(seconds: 3);
  static const Duration uiUpdateWait = Duration(milliseconds: 500);
  
  // Video recording settings
  static const bool enableVideoRecording = true;
  static const String videoOutputDirectory = 'test_results/videos';
  static const String screenshotOutputDirectory = 'test_screenshots';
  static const int maxVideoFilesToKeep = 10;
  static const int maxScreenshotsToKeep = 20;
  
  // iOS Simulator preferences
  static const List<String> preferredSimulators = [
    'iPhone 15 Pro',
    'iPhone 15',
    'iPhone 14 Pro',
    'iPhone 14',
    'iPhone 13 Pro',
  ];
  
  // Test behavior settings
  static const bool enableDebugLogging = true;
  static const bool takeScreenshotsOnFailure = true;
  static const bool enablePerformanceMonitoring = true;
  static const bool recordVideoOnFailure = true;
  
  // Performance thresholds
  static const int maxAppStartupTimeMs = 3000;
  static const int maxScrollTimeMs = 500;
  static const int maxNavigationTimeMs = 1000;
  
  // UI element wait strategies
  static const int maxWaitAttempts = 10;
  static const Duration waitBetweenAttempts = Duration(milliseconds: 500);
  
  // Memory and performance
  static const int maxMemoryUsageMB = 200;
  static const int performanceTestIterations = 5;
  
  // Network settings (if applicable)
  static const Duration networkTimeout = Duration(seconds: 10);
  static const int maxNetworkRetries = 3;
  
  // Accessibility settings
  static const bool enableAccessibilityTesting = false; // Set to true for accessibility tests
  
  // Test data settings
  static const bool useTestDataCleanup = true;
  static const bool resetSimulatorBetweenTests = false; // Set to true for isolation
  
  // Reporting settings
  static const bool generateHtmlReports = true;
  static const bool generateJsonReports = true;
  static const String reportOutputDirectory = 'test_results';

  // Helper methods for dynamic configuration
  static Duration getTimeoutForOperation(String operation) {
    switch (operation.toLowerCase()) {
      case 'app_startup':
        return longTimeout;
      case 'navigation':
        return defaultTimeout;
      case 'network':
        return networkTimeout;
      case 'ui_interaction':
        return shortTimeout;
      default:
        return defaultTimeout;
    }
  }

  static bool shouldRecordVideo(String testName) {
    return enableVideoRecording && 
           (testName.contains('integration') || 
            testName.contains('flow') || 
            testName.contains('complete'));
  }

  static bool shouldTakeScreenshot(String testName) {
    return takeScreenshotsOnFailure || 
           testName.contains('ui') || 
           testName.contains('visual');
  }

  static Map<String, dynamic> getPerformanceThresholds() {
    return {
      'appStartupTimeMs': maxAppStartupTimeMs,
      'scrollTimeMs': maxScrollTimeMs,
      'navigationTimeMs': maxNavigationTimeMs,
      'memoryUsageMB': maxMemoryUsageMB,
    };
  }

  static List<String> getTestExecutionOrder() {
    return [
      'app_startup',
      'navigation',
      'ui_interaction',
      'data_persistence',
      'performance',
      'accessibility',
    ];
  }

  static Map<String, String> getEnvironmentVariables() {
    return {
      'PATROL_TIMEOUT': defaultTimeout.inMilliseconds.toString(),
      'PATROL_VIDEO_RECORDING': enableVideoRecording.toString(),
      'PATROL_DEBUG_LOGGING': enableDebugLogging.toString(),
      'PATROL_PERFORMANCE_MONITORING': enablePerformanceMonitoring.toString(),
    };
  }

  // Configuration validation
  static bool validateConfiguration() {
    try {
      // Validate timeout values
      if (defaultTimeout.inSeconds <= 0) return false;
      if (longTimeout.inSeconds <= defaultTimeout.inSeconds) return false;
      if (shortTimeout.inSeconds >= defaultTimeout.inSeconds) return false;
      
      // Validate performance thresholds
      if (maxAppStartupTimeMs <= 0) return false;
      if (maxScrollTimeMs <= 0) return false;
      if (maxNavigationTimeMs <= 0) return false;
      
      // Validate directory paths
      if (videoOutputDirectory.isEmpty) return false;
      if (screenshotOutputDirectory.isEmpty) return false;
      
      return true;
    } catch (e) {
      return false;
    }
  }

  // Configuration for specific test types
  static Map<String, dynamic> getTestTypeConfig(String testType) {
    switch (testType.toLowerCase()) {
      case 'smoke':
        return {
          'timeout': shortTimeout,
          'recordVideo': false,
          'takeScreenshots': false,
          'enablePerformanceMonitoring': false,
        };
      case 'integration':
        return {
          'timeout': defaultTimeout,
          'recordVideo': true,
          'takeScreenshots': true,
          'enablePerformanceMonitoring': true,
        };
      case 'performance':
        return {
          'timeout': longTimeout,
          'recordVideo': true,
          'takeScreenshots': false,
          'enablePerformanceMonitoring': true,
          'iterations': performanceTestIterations,
        };
      case 'regression':
        return {
          'timeout': defaultTimeout,
          'recordVideo': true,
          'takeScreenshots': true,
          'enablePerformanceMonitoring': false,
        };
      default:
        return {
          'timeout': defaultTimeout,
          'recordVideo': enableVideoRecording,
          'takeScreenshots': takeScreenshotsOnFailure,
          'enablePerformanceMonitoring': enablePerformanceMonitoring,
        };
    }
  }
}

/// Extension methods for common Patrol operations
extension PatrolConfigExtensions on PatrolConfig {
  static void logConfig() {
    if (!PatrolConfig.enableDebugLogging) return;
    
    print('=== Patrol Configuration ===');
    print('Default Timeout: ${PatrolConfig.defaultTimeout}');
    print('Video Recording: ${PatrolConfig.enableVideoRecording}');
    print('Debug Logging: ${PatrolConfig.enableDebugLogging}');
    print('Performance Monitoring: ${PatrolConfig.enablePerformanceMonitoring}');
    print('Preferred Simulators: ${PatrolConfig.preferredSimulators}');
    print('===========================');
  }
}
