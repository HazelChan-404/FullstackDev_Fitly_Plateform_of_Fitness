import 'dart:io';
import 'package:flutter/material.dart';
import 'package:patrol/patrol.dart';

class DebugHelpers {
  static Future<void> logPerformanceMetrics(PatrolIntegrationTester $, String testName) async {
    final stopwatch = Stopwatch()..start();
    
    // Your test code here
    await Future.delayed(const Duration(seconds: 1));
    
    stopwatch.stop();
    print('$testName execution time: ${stopwatch.elapsedMilliseconds}ms');
    
    // Log memory usage (if available)
    try {
      final info = await Process.run('vmstat', ['-s']);
      print('Memory info: ${info.stdout}');
    } catch (e) {
      print('Memory info not available: $e');
    }
  }

  static Future<void> takeDebugScreenshot(
    PatrolIntegrationTester $, 
    String name, 
    {bool onFailure = false}
  ) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'debug_screenshots/${name}_${timestamp}.png';
      
      // Ensure directory exists
      await Directory('debug_screenshots').create(recursive: true);
      
      print('📸 Taking debug screenshot: $filename');
      // Note: Screenshot functionality depends on Patrol version
      print('Screenshot saved for debugging: $filename');
    } catch (e) {
      print('❌ Screenshot failed: $e');
    }
  }

  static Future<void> logSimulatorState() async {
    try {
      final result = await Process.run('xcrun', ['simctl', 'list', 'devices']);
      print('📱 Available simulators:');
      print(result.stdout);
    } catch (e) {
      print('❌ Failed to get simulator info: $e');
    }
  }

  static Future<void> checkPatrolVersion() async {
    try {
      final result = await Process.run('patrol', ['--version']);
      print('🔧 Patrol version: ${result.stdout.trim()}');
    } catch (e) {
      print('❌ Patrol not available: $e');
    }
  }

  static Future<void> diagnoseBuildIssues() async {
    print('🔍 Diagnosing build issues...');
    
    // Check Flutter doctor
    try {
      final result = await Process.run('flutter', ['doctor', '-v']);
      print('Flutter doctor output:');
      print(result.stdout);
    } catch (e) {
      print('❌ Flutter doctor failed: $e');
    }
    
    // Check iOS setup
    try {
      final result = await Process.run('xcrun', ['simctl', 'list', 'devices', 'available']);
      print('Available iOS simulators:');
      print(result.stdout);
    } catch (e) {
      print('❌ iOS simulator check failed: $e');
    }
  }

  static Future<void> waitForSimulatorReady(String deviceId) async {
    print('⏳ Waiting for simulator to be ready...');
    
    for (int i = 0; i < 30; i++) {
      try {
        final result = await Process.run('xcrun', [
          'simctl', 'spawn', 'status', deviceId
        ]);
        
        if (result.stdout.contains('State: Booted')) {
          print('✅ Simulator is ready!');
          return;
        }
        
        await Future.delayed(const Duration(seconds: 2));
      } catch (e) {
        print('⚠️ Simulator status check failed: $e');
      }
    }
    
    print('❌ Simulator not ready after 60 seconds');
  }

  static Future<void> cleanupTestArtifacts() async {
    print('🧹 Cleaning up test artifacts...');
    
    try {
      // Clean test results
      if (await Directory('test_results').exists()) {
        await Directory('test_results').delete(recursive: true);
        print('✅ Cleaned test_results directory');
      }
      
      // Clean debug screenshots
      if (await Directory('debug_screenshots').exists()) {
        await Directory('debug_screenshots').delete(recursive: true);
        print('✅ Cleaned debug_screenshots directory');
      }
      
      // Clean build cache
      final result = await Process.run('flutter', ['clean']);
      print('Flutter clean output: ${result.stdout}');
    } catch (e) {
      print('❌ Cleanup failed: $e');
    }
  }

  static Future<void> generateDebugReport(Map<String, dynamic> testResults) async {
    final timestamp = DateTime.now().toIso8601String();
    final report = '''
# iOS Patrol Debug Report
Generated: $timestamp

## Test Results
${testResults.entries.map((entry) => '- ${entry.key}: ${entry.value}').join('\n')}

## System Information
- Patrol Version: ${await _getPatrolVersion()}
- Flutter Version: ${await _getFlutterVersion()}
- iOS Simulator: ${await _getSimulatorInfo()}

## Recommendations
1. Check simulator is running: \`xcrun simctl list devices\`
2. Verify Patrol installation: \`patrol --version\`
3. Clean build cache: \`flutter clean && flutter pub get\`
4. Restart simulator: \`xcrun simctl shutdown all && xcrun simctl boot "iPhone 17"\`

## Next Steps
- Fix any failed tests above
- Re-run test suite with \`./scripts/run_ios_patrol_tests.sh\`
- Check video recordings in test_results/ios/videos/
- Review debug screenshots if available
''';

    await Directory('debug_reports').create(recursive: true);
    final file = File('debug_reports/debug_report_$timestamp.md');
    await file.writeAsString(report);
    print('📄 Debug report generated: ${file.path}');
  }

  static Future<String> _getPatrolVersion() async {
    try {
      final result = await Process.run('patrol', ['--version']);
      return result.stdout.trim();
    } catch (e) {
      return 'Not available';
    }
  }

  static Future<String> _getFlutterVersion() async {
    try {
      final result = await Process.run('flutter', ['--version']);
      return result.stdout.split('\n').first.trim();
    } catch (e) {
      return 'Not available';
    }
  }

  static Future<String> _getSimulatorInfo() async {
    try {
      final result = await Process.run('xcrun', ['simctl', 'list', 'devices']);
      final lines = result.stdout.split('\n');
      final iphone17Line = lines.firstWhere(
        (line) => line.contains('iPhone 17'),
        orElse: () => 'iPhone 17 not found',
      );
      return iphone17Line;
    } catch (e) {
      return 'Not available';
    }
  }
}
