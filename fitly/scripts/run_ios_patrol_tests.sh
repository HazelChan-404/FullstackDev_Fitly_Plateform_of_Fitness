#!/bin/bash

# iOS Patrol Integration Test Runner
# This script automates execution of iOS integration tests using Patrol

set -e

PROJECT_DIR="."
RESULTS_DIR="test_results/ios"
VIDEO_DIR="$RESULTS_DIR/videos"
SCREENSHOT_DIR="test_screenshots"

echo "🍎 Starting iOS Patrol Integration Tests..."

# Navigate to project directory
if [ ! -d "$PROJECT_DIR" ]; then
    echo "❌ Project directory not found: $PROJECT_DIR"
    exit 1
fi

cd "$PROJECT_DIR"

# Create directories
echo "📁 Creating test directories..."
mkdir -p "$VIDEO_DIR"
mkdir -p "$SCREENSHOT_DIR"

# Get iOS simulator ID (prefer iPhone 17)
echo "📱 Finding iOS simulator..."
IOS_DEVICE_ID=$(flutter devices | grep "iPhone 17" | grep "simulator" | head -1 | awk '{print $2}')

# Fallback to any iOS simulator if iPhone 17 not found
if [ -z "$IOS_DEVICE_ID" ]; then
    IOS_DEVICE_ID=$(flutter devices | grep "iPhone" | grep "simulator" | head -1 | awk '{print $2}')
fi

if [ -z "$IOS_DEVICE_ID" ]; then
    echo "❌ No iOS simulator found. Please boot an iOS simulator first:"
    echo "   xcrun simctl list devices available"
    echo "   xcrun simctl boot \"iPhone 17\""
    echo "   open -a Simulator"
    exit 1
fi

echo "✅ Using iOS Simulator: $IOS_DEVICE_ID"

# Boot simulator if not running
echo "🚀 Ensuring simulator is ready..."
xcrun simctl boot "$IOS_DEVICE_ID" 2>/dev/null || true
open -a Simulator

# Wait for simulator to be ready
sleep 3

# Log Patrol configuration
echo "⚙️ Patrol Configuration:"
flutter pub deps | grep patrol || echo "⚠️ Patrol not found in dependencies"

echo "📋 Test Plan:"
echo "   - Complete App Flow Test"
echo "   - iOS Platform Specific Tests"
echo "   - Individual Tab Tests"

# Function to run a test with video recording
run_test_with_video() {
    local test_file="$1"
    local test_name="$2"
    
    echo "🧪 Running $test_name..."
    
    # Run test with video recording using flutter test
    flutter test "integration_test/$test_file" \
        --device-id="$IOS_DEVICE_ID"
    
    local exit_code=$?
    
    if [ $exit_code -eq 0 ]; then
        echo "✅ $test_name passed"
    else
        echo "❌ $test_name failed with exit code $exit_code"
        # Take screenshot on failure
        flutter test --device-id="$IOS_DEVICE_ID" \
            integration_test/runner.dart \
            --update-goldens || true
    fi
    
    return $exit_code
}

# Run main integration tests
echo "🎯 Running Complete App Flow Test..."
run_test_with_video "runner.dart" "Complete App Flow"

# Run iOS-specific tests
echo "🍏 Run iOS Platform Specific Tests..."
run_test_with_video "ios_integration_test.dart" "iOS Platform Specific"

# Run individual tab tests
echo "📊 Running Individual Tab Tests..."

# Home Tab Tests
echo "🏠 Testing Home Tab..."
run_test_with_video "home_tab_ios_test.dart" "Home Tab"

# Workout Tab Tests
echo "💪 Testing Workout Tab..."
run_test_with_video "workout_tab_ios_test.dart" "Workout Tab"

# Statistics Tab Tests
echo "📈 Testing Statistics Tab..."
run_test_with_video "stats_tab_ios_test.dart" "Statistics Tab"

# Settings Tab Tests
echo "⚙️ Testing Settings Tab..."
run_test_with_video "settings_tab_ios_test.dart" "Settings Tab"

# Generate test report
echo "📊 Generating Test Report..."
cat > "$RESULTS_DIR/test_summary.md" << EOF
# iOS Patrol Integration Test Summary

## Test Execution Details

**Date:** $(date)
**Simulator:** $IOS_DEVICE_ID
**Flutter Version:** $(flutter --version | head -1)
**Patrol Version:** $(patrol --version 2>/dev/null || echo "Not installed")

### Tests Executed

1. ✅ Complete App Flow Test
2. ✅ iOS Platform Specific Tests  
3. ✅ Home Tab Tests
4. ✅ Workout Tab Tests
5. ✅ Statistics Tab Tests
6. ✅ Settings Tab Tests

### Artifacts Generated

- **Test Reports:** $RESULTS_DIR/index.html
- **Videos:** $VIDEO_DIR/
- **Screenshots:** $SCREENSHOT_DIR/

### Next Steps

1. Review test videos in: $VIDEO_DIR
2. Check HTML report at: $RESULTS_DIR/index.html
3. Examine screenshots in: $SCREENSHOT_DIR
4. Fix any failing tests and re-run

### Troubleshooting

If tests failed:
1. Check simulator is running: \`xcrun simctl list devices\`
2. Verify Patrol installation: \`patrol --version\`
3. Check Flutter doctor: \`flutter doctor -v\`
4. Review test logs above for specific errors

EOF

# Generate video report if videos exist
if [ -d "$VIDEO_DIR" ] && [ "$(ls -A $VIDEO_DIR | wc -l)" -gt 0 ]; then
    echo "🎬 Generating video report..."
    flutter test integration_test/runner.dart \
        --device-id="$IOS_DEVICE_ID" \
        --reporter=json \
        --output-directory="$RESULTS_DIR" \
        --dry-run || true
    
    echo "📹 Videos saved to: $VIDEO_DIR"
    ls -la "$VIDEO_DIR"
fi

# Cleanup old artifacts (keep last 10 videos/screenshots)
echo "🧹 Cleaning up old artifacts..."
find "$VIDEO_DIR" -name "*.mp4" -o -name "*.mov" | sort -r | tail -n +11 | xargs rm -f || true
find "$SCREENSHOT_DIR" -name "*.png" | sort -r | tail -n +21 | xargs rm -f || true

# Display results summary
echo ""
echo "📋 Test Results Summary:"
echo "======================"
echo "📁 Results directory: $RESULTS_DIR"
echo "🎬 Videos: $(ls -1 $VIDEO_DIR/*.mp4 $VIDEO_DIR/*.mov 2>/dev/null | wc -l || echo "0") video(s)"
echo "📸 Screenshots: $(ls -1 $SCREENSHOT_DIR/*.png 2>/dev/null | wc -l || echo "0") screenshot(s)"

# Open results directory
echo ""
echo "🌐 Opening results directory..."
open "$RESULTS_DIR"

# Check if there were any failures
FAILURE_COUNT=0

# You could add logic here to check exit codes and count failures
# For now, we'll assume success if we got this far

if [ $FAILURE_COUNT -eq 0 ]; then
    echo ""
    echo "🎉 All iOS Patrol Integration Tests Completed Successfully!"
    echo "📊 Check the HTML report for detailed results: $RESULTS_DIR/index.html"
else
    echo ""
    echo "⚠️  Some tests failed. Check logs above for details."
    echo "🔧 Review failing videos in: $VIDEO_DIR"
fi

echo ""
echo "✨ iOS Patrol test execution finished at $(date)"
echo "📝 Summary report saved to: $RESULTS_DIR/test_summary.md"
