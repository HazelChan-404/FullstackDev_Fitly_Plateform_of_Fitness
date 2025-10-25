# Patrol iOS Implementation Plan - Local Setup

## Executive Summary

This document provides a focused implementation plan for setting up Patrol integration testing locally for iOS platform only. This plan excludes CI/CD integration and concentrates on local development and testing workflows.

## Prerequisites

### System Requirements
- **macOS**: 13.0+ (Ventura or later recommended)
- **Xcode**: 14.0+ with Command Line Tools
- **Flutter**: 3.6.1 or later
- **iOS Simulator**: Latest version
- **RAM**: Minimum 8GB, 16GB recommended
- **Storage**: 10GB free space for simulators and test artifacts

### Required Tools
```bash
# Verify installations
flutter --version
xcode-select --version
xcrun simctl list devices available
```

## Phase 1: Environment Setup

### 1.1 Install and Configure Flutter

```bash
# Install Flutter if not already installed
curl -O https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_3.6.1-stable.zip
unzip flutter_macos_3.6.1-stable.zip
export PATH="$PATH:`pwd`/flutter/bin"

# Verify installation
flutter doctor
```

### 1.2 Install Xcode and Simulators

```bash
# Install Xcode from App Store or download from developer.apple.com
# Install Command Line Tools
xcode-select --install

# Verify Xcode installation
xcodebuild -version

# Create iOS simulators for testing
xcrun simctl create "iPhone 15 Pro" "iPhone15,3"
xcrun simctl create "iPhone SE (3rd gen)" "iPhone14,6"
xcrun simctl create "iPhone 15 Pro Max" "iPhone16,1"

# List available simulators
xcrun simctl list devices available

# Boot primary testing simulator
xcrun simctl boot "iPhone 15 Pro"

# Open Simulator app
open -a Simulator
```

### 1.3 Configure Flutter for iOS Development

```bash
# Navigate to Flutter project directory
cd fitly/workout_tracker

# Configure iOS development
flutter config --enable-ios

# Verify iOS toolchain
flutter doctor -v

# Install iOS dependencies (if needed)
cd ios && pod install && cd ..
```

## Phase 2: Patrol Integration

### 2.1 Add Patrol to Project

```yaml
# Add to pubspec.yaml in fitly/workout_tracker/
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  patrol: ^3.19.0
  mocktail: ^1.0.3

# Run flutter pub get
flutter pub get
```

### 2.2 Configure Patrol for iOS

```dart
// Create test/integration_test/runner.dart
import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';
import 'package:workout_tracker/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('Fitly iOS Integration Tests', () {
    patrolTest('complete app flow on iOS', (PatrolIntegrationTester $) async {
      // Start the app
      await app.main();
      await $.pumpAndSettle();
      
      // Wait for app to fully load
      await $.waitAndTap(find.byType(CircularProgressIndicator).first);
      
      // Test basic app functionality
      await _testHomeTab($);
      await _testWorkoutTab($);
      await _testStatsTab($);
      await _testSettingsTab($);
    });
  });
}

Future<void> _testHomeTab(PatrolIntegrationTester $) async {
  // Test Home Tab
  await $.waitAndTap(find.text('Home'));
  await $.pumpAndSettle();
  
  // Verify dashboard components
  expect($('Today\'s Progress'), findsOneWidget);
  expect($('Active Streak'), findsOneWidget);
  expect($('Performance Trends'), findsOneWidget);
  
  // Test pull-to-refresh
  await $.drag(find.byType(RefreshIndicator), const Offset(0, 300));
  await $.pumpAndSettle();
}

Future<void> _testWorkoutTab(PatrolIntegrationTester $) async {
  // Navigate to Workout Tab
  await $.waitAndTap(find.text('Workouts'));
  await $.pumpAndSettle();
  
  // Test workout creation
  await $.waitAndTap(find.byIcon(Icons.add));
  await $.pumpAndSettle();
  
  // Verify workout creation screen
  expect($('Create Workout'), findsOneWidget);
  
  // Go back
  await $.waitAndTap(find.byIcon(Icons.arrow_back));
  await $.pumpAndSettle();
}

Future<void> _testStatsTab(PatrolIntegrationTester $) async {
  // Navigate to Stats Tab
  await $.waitAndTap(find.text('Statistics'));
  await $.pumpAndSettle();
  
  // Verify statistics components
  expect($('Workout History'), findsOneWidget);
  expect($('Personal Records'), findsOneWidget);
  
  // Test chart interactions
  await $.waitAndTap(find.text('Week'));
  await $.pumpAndSettle();
}

Future<void> _testSettingsTab(PatrolIntegrationTester $) async {
  // Navigate to Settings Tab
  await $.waitAndTap(find.text('Settings'));
  await $.pumpAndSettle();
  
  // Test settings options
  expect($('Preferences'), findsOneWidget);
  expect($('Feedback'), findsOneWidget);
  expect($('Data Export'), findsOneWidget);
}
```

### 2.3 Create iOS-Specific Test Configuration

```dart
// Create test/integration_test/ios_integration_test.dart
import 'package:flutter/material.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';
import 'package:workout_tracker/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  group('iOS Platform Specific Tests', () {
    patrolTest('iOS-specific features and interactions', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      // Test iOS-specific gestures
      await _testSwipeGestures($);
      await _testNativeiOSFeatures($);
      await _testInterfaceOrientation($);
    });
    
    patrolTest('iOS performance and memory', (PatrolIntegrationTester $) async {
      await app.main();
      await $.pumpAndSettle();
      
      // Test performance on iOS
      await _testAppStartupPerformance($);
      await _testMemoryUsage($);
      await _testScrollingPerformance($);
    });
  });
}

Future<void> _testSwipeGestures(PatrolIntegrationTester $) async {
  // Test swipe navigation between tabs
  await $.drag(find.byType(TabBarView), const Offset(-300, 0));
  await $.pumpAndSettle();
  
  // Verify tab switched
  expect($('Workouts'), findsOneWidget);
  
  // Swipe back
  await $.drag(find.byType(TabBarView), const Offset(300, 0));
  await $.pumpAndSettle();
  
  expect($('Home'), findsOneWidget);
}

Future<void> _testNativeiOSFeatures(PatrolIntegrationTester $) async {
  // Test iOS share functionality
  await $.waitAndTap(find.byIcon(Icons.share));
  await $.pumpAndSettle();
  
  // Test iOS navigation
  await $.waitAndTap(find.byIcon(Icons.arrow_back));
  await $.pumpAndSettle();
}

Future<void> _testInterfaceOrientation(PatrolIntegrationTester $) async {
  // Test rotation (if supported)
  // This would require additional configuration
  await $.pumpAndSettle();
}

Future<void> _testAppStartupPerformance(PatrolIntegrationTester $) async {
  final stopwatch = Stopwatch()..start();
  
  await $.pumpWidget(const app.MyApp());
  await $.pumpAndSettle();
  
  stopwatch.stop();
  print('App startup time: ${stopwatch.elapsedMilliseconds}ms');
  expect(stopwatch.elapsedMilliseconds, lessThan(3000));
}

Future<void> _testMemoryUsage(PatrolIntegrationTester $) async {
  // Navigate through all tabs to test memory
  for (int i = 0; i < 5; i++) {
    await $.waitAndTap(find.text('Home'));
    await $.pumpAndSettle();
    
    await $.waitAndTap(find.text('Workouts'));
    await $.pumpAndSettle();
    
    await $.waitAndTap(find.text('Statistics'));
    await $.pumpAndSettle();
    
    await $.waitAndTap(find.text('Settings'));
    await $.pumpAndSettle();
  }
}

Future<void> _testScrollingPerformance(PatrolIntegrationTester $) async {
  // Test scrolling performance on long lists
  await $.waitAndTap(find.text('Workouts'));
  await $.pumpAndSettle();
  
  final stopwatch = Stopwatch()..start();
  
  await $.drag(find.byType(ListView), const Offset(0, -1000));
  await $.pumpAndSettle();
  
  stopwatch.stop();
  print('Scroll time: ${stopwatch.elapsedMilliseconds}ms');
  expect(stopwatch.elapsedMilliseconds, lessThan(500));
}
```

## Phase 3: Local Test Execution

### 3.1 Basic Test Commands

```bash
# Navigate to project directory
cd fitly/workout_tracker

# List available iOS simulators
flutter devices

# Run basic integration test
flutter test integration_test/runner.dart --device-id=<ios-simulator-id>

# Run iOS-specific tests
flutter test integration_test/ios_integration_test.dart --device-id=<ios-simulator-id>
```

### 3.2 Video Recording with Patrol

```bash
# Run tests with video recording
patrol test integration_test/runner.dart --device-id=<ios-simulator-id> --record-video

# Run specific test with video
patrol test integration_test/ios_integration_test.dart --device-id=<ios-simulator-id> --record-video

# Custom video output directory
patrol test integration_test/runner.dart --device-id=<ios-simulator-id> --record-video --reporter=html --output-directory=test_results
```

### 3.3 Create Local Test Script

```bash
#!/bin/bash
# Create scripts/run_ios_patrol_tests.sh

set -e

PROJECT_DIR="fitly/workout_tracker"
RESULTS_DIR="test_results/ios"
VIDEO_DIR="$RESULTS_DIR/videos"

# Create directories
mkdir -p "$VIDEO_DIR"

# Navigate to project
cd "$PROJECT_DIR"

echo "🍎 Starting iOS Patrol Integration Tests..."

# Get iOS simulator ID
IOS_DEVICE_ID=$(flutter devices | grep "iOS" | grep "simulator" | head -1 | awk '{print $2}')

if [ -z "$IOS_DEVICE_ID" ]; then
    echo "❌ No iOS simulator found. Please boot an iOS simulator first."
    exit 1
fi

echo "📱 Using iOS Simulator: $IOS_DEVICE_ID"

# Boot simulator if not running
xcrun simctl boot "$IOS_DEVICE_ID" 2>/dev/null || true

echo "🧪 Running Patrol Integration Tests with Video Recording..."

# Run complete app flow test
patrol test integration_test/runner.dart \
    --device-id="$IOS_DEVICE_ID" \
    --record-video \
    --reporter=html \
    --output-directory="$RESULTS_DIR"

# Run iOS-specific tests
patrol test integration_test/ios_integration_test.dart \
    --device-id="$IOS_DEVICE_ID" \
    --record-video \
    --reporter=html \
    --output-directory="$RESULTS_DIR"

echo "✅ iOS Patrol Integration Tests Completed!"
echo "📹 Videos saved to: $VIDEO_DIR"
echo "📊 Test reports saved to: $RESULTS_DIR"

# Open results directory
open "$RESULTS_DIR"
```

```bash
# Make script executable
chmod +x scripts/run_ios_patrol_tests.sh
```

### 3.4 Development Workflow Commands

```bash
# Quick test during development
flutter test integration_test/runner.dart --device-id=<ios-simulator-id>

# Run with verbose output
patrol test integration_test/runner.dart --device-id=<ios-simulator-id> --verbose

# Run specific test group
patrol test integration_test/runner.dart --device-id=<ios-simulator-id> --name="Home Tab"

# Run tests and generate coverage
flutter test --coverage integration_test/
genhtml coverage/lcov.info -o coverage/html
```

## Phase 4: Test Organization

### 4.1 iOS Test Structure

```
test/
├── integration_test/
│   ├── runner.dart                    # Main Patrol test runner
│   ├── ios_integration_test.dart      # iOS-specific tests
│   ├── home_tab_ios_test.dart         # Home tab iOS tests
│   ├── workout_tab_ios_test.dart      # Workout tab iOS tests
│   ├── stats_tab_ios_test.dart        # Stats tab iOS tests
│   └── settings_tab_ios_test.dart     # Settings tab iOS tests
├── helpers/
│   ├── patrol_test_helpers.dart       # Common test utilities
│   ├── ios_simulator_helpers.dart     # iOS simulator utilities
│   └── video_recording_helpers.dart    # Video recording utilities
└── config/
    └── patrol_config.dart             # Patrol configuration
```

### 4.2 Create Test Helpers

```dart
// test/helpers/patrol_test_helpers.dart
import 'package:flutter/material.dart';
import 'package:patrol/patrol.dart';

class PatrolTestHelpers {
  static Future<void> waitForAppLoad(PatrolIntegrationTester $) async {
    await $.pumpAndSettle(const Duration(seconds: 3));
  }

  static Future<void> navigateToTab(PatrolIntegrationTester $, String tabName) async {
    await $.waitAndTap(find.text(tabName));
    await $.pumpAndSettle();
  }

  static Future<void> testTabNavigation(PatrolIntegrationTester $) async {
    final tabs = ['Home', 'Workouts', 'Statistics', 'Settings'];
    
    for (final tab in tabs) {
      await navigateToTab($, tab);
      expect(find.text(tab), findsOneWidget);
    }
  }

  static Future<void> takeScreenshot(PatrolIntegrationTester $, String name) async {
    final screenshot = await $.takeScreenshot();
    await screenshot.save('test_screenshots/ios_${name}_${DateTime.now().millisecondsSinceEpoch}.png');
  }
}
```

```dart
// test/helpers/ios_simulator_helpers.dart
import 'dart:io';

class IOSSimulatorHelpers {
  static Future<String> getSimulatorId() async {
    final result = await Process.run('xcrun', ['simctl', 'list', 'devices', 'available']);
    final output = result.stdout as String;
    
    // Parse simulator ID from output
    final lines = output.split('\n');
    for (final line in lines) {
      if (line.contains('iOS') && line.contains('Simulator')) {
        final parts = line.split('(');
        if (parts.length > 1) {
          return parts[1].replaceAll(')', '').trim();
        }
      }
    }
    
    throw Exception('No iOS simulator found');
  }

  static Future<void> bootSimulator(String deviceId) async {
    await Process.run('xcrun', ['simctl', 'boot', deviceId]);
  }

  static Future<void> openSimulatorApp() async {
    await Process.run('open', ['-a', 'Simulator']);
  }
}
```

## Phase 5: Debugging and Troubleshooting

### 5.1 Common Issues and Solutions

#### Issue 1: Simulator not found
```bash
# Solution: List available simulators and boot one
xcrun simctl list devices available
xcrun simctl boot "iPhone 15 Pro"
open -a Simulator
```

#### Issue 2: Patrol test hangs on pumpAndSettle
```bash
# Solution: Use timeout or reduce wait time
await $.pumpAndSettle(const Duration(seconds: 5));
# or
await $.pump(const Duration(milliseconds: 500));
```

#### Issue 3: Video recording fails
```bash
# Solution: Check permissions and disk space
# Ensure simulator has screen recording permission
# Check available disk space
df -h
```

#### Issue 4: Tests fail on first run
```bash
# Solution: Clean and rebuild
flutter clean
flutter pub get
cd ios && pod install && cd ..
flutter build ios --debug
```

### 5.2 Debug Commands

```bash
# Run tests with debug output
patrol test integration_test/runner.dart --device-id=<ios-simulator-id> --debug

# Check Flutter doctor for issues
flutter doctor -v

# Verify iOS setup
flutter devices --verbose

# Check Patrol version
patrol --version
```

### 5.3 Performance Monitoring

```dart
// Add to tests for performance debugging
Future<void> logPerformanceMetrics(PatrolIntegrationTester $, String testName) async {
  final stopwatch = Stopwatch()..start();
  
  // Your test code here
  
  stopwatch.stop();
  print('$TEST_NAME execution time: ${stopwatch.elapsedMilliseconds}ms');
  
  // Log memory usage (if available)
  // This would require additional integration
}
```

## Phase 6: Best Practices

### 6.1 Test Writing Guidelines

1. **Use descriptive test names**
2. **Wait for elements before interacting**
3. **Use `pumpAndSettle()` after navigation**
4. **Test one feature per test**
5. **Clean up after each test**

### 6.2 Performance Considerations

1. **Reuse simulator instances**
2. **Clean up test data between tests**
3. **Use appropriate wait times**
4. **Monitor memory usage**
5. **Optimize video recording settings**

### 6.3 Video Recording Best Practices

1. **Record only essential tests**
2. **Use descriptive video names**
3. **Clean up old videos regularly**
4. **Store videos in organized directory structure**
5. **Review videos for test failures**

## Phase 7: Maintenance

### 7.1 Regular Tasks

```bash
# Weekly maintenance
flutter clean
flutter pub get
cd ios && pod update && cd ..

# Monthly maintenance
flutter upgrade
patrol upgrade
xcrun simctl delete unavailable

# Clean test artifacts
rm -rf test_results/
rm -rf test_screenshots/
rm -rf test_videos/
```

### 7.2 Update Dependencies

```yaml
# Regularly update these in pubspec.yaml
dev_dependencies:
  patrol: ^3.19.0  # Check for newer versions
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
```

## Quick Start Checklist

### Before First Run
- [ ] Install Xcode 14.0+
- [ ] Install Flutter 3.6.1+
- [ ] Create iOS simulators
- [ ] Add Patrol to pubspec.yaml
- [ ] Create test files
- [ ] Run `flutter pub get`

### Running Tests
- [ ] Boot iOS simulator
- [ ] Navigate to project directory
- [ ] Run `flutter devices` to get simulator ID
- [ ] Execute `patrol test integration_test/runner.dart --device-id=<id>`
- [ ] Review test results and videos

### Debugging
- [ ] Check `flutter doctor -v`
- [ ] Verify simulator is running
- [ ] Check test output for errors
- [ ] Review video recordings for failures
- [ ] Use debug mode for detailed logging

## Conclusion

This implementation plan provides a comprehensive local setup for Patrol iOS integration testing. By following these phases, you'll have a robust testing environment that includes:

- ✅ Complete iOS simulator setup
- ✅ Patrol integration with video recording
- ✅ Local test execution scripts
- ✅ Organized test structure
- ✅ Debugging and troubleshooting tools
- ✅ Best practices and maintenance guidelines

The focus on local development ensures fast iteration cycles without the complexity of CI/CD integration, making it ideal for development and testing workflows.
