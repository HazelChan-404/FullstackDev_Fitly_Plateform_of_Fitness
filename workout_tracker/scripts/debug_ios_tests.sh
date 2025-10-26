#!/bin/bash

# iOS Patrol Integration Test Debug Script
# This script helps diagnose and troubleshoot iOS integration test issues

set -e

PROJECT_DIR="."
RESULTS_DIR="debug_reports"

echo "🔍 Starting iOS Patrol Test Diagnostics..."

# Navigate to project directory
if [ ! -d "$PROJECT_DIR" ]; then
    echo "❌ Project directory not found: $PROJECT_DIR"
    exit 1
fi

cd "$PROJECT_DIR"

# Create debug reports directory
mkdir -p "$RESULTS_DIR"

echo "📋 Diagnostic Checklist:"
echo "   - Checking Flutter environment"
echo "   - Verifying iOS simulator status" 
echo "   - Validating Patrol installation"
echo "   - Testing basic connectivity"
echo "   - Generating debug report"

# Function to run diagnostic checks
run_diagnostic() {
    local check_name="$1"
    local command="$2"
    
    echo "🔧 Running $check_name..."
    if eval "$command" > "$RESULTS_DIR/${check_name// /_}.log" 2>&1; then
        echo "✅ $check_name: PASSED"
        return 0
    else
        echo "❌ $check_name: FAILED"
        return 1
    fi
}

# Run diagnostics
echo ""
echo "📱 Flutter Environment Check..."
run_diagnostic "Flutter Version" "flutter --version"
run_diagnostic "Flutter Doctor" "flutter doctor -v"

echo ""
echo "🍎 iOS Simulator Check..."
run_diagnostic "Available Simulators" "xcrun simctl list devices available"
run_diagnostic "iPhone 17 Status" "xcrun simctl list devices | grep 'iPhone 17'"

echo ""
echo "🔧 Patrol Installation Check..."
run_diagnostic "Patrol Version" "dart run patrol --version 2>/dev/null || patrol --version 2>/dev/null || echo 'Patrol not found'"
run_diagnostic "Patrol Dependencies" "flutter pub deps | grep patrol || echo 'Patrol not in dependencies'"

echo ""
echo "🏗️ Build System Check..."
run_diagnostic "Flutter Clean" "flutter clean"
run_diagnostic "Flutter Pub Get" "flutter pub get"
run_diagnostic "Build Check" "flutter build ios --debug --simulator"

echo ""
echo "🧪 Test Execution Check..."
run_diagnostic "Test Discovery" "flutter test --dry-run integration_test/"

# Get iPhone 17 device ID
IPHONE17_ID=$(xcrun simctl list devices | grep "iPhone 17" | grep -o "[A-F0-9\-]*" | head -1)

if [ -n "$IPHONE17_ID" ]; then
    echo "📱 Found iPhone 17 Simulator: $IPHONE17_ID"
    
    # Boot iPhone 17 if not running
    echo "🚀 Ensuring iPhone 17 is ready..."
    xcrun simctl boot "$IPHONE17_ID" 2>/dev/null || true
    open -a Simulator
    
    # Wait for simulator
    sleep 5
    
    # Test basic connection
    echo "🔗 Testing simulator connection..."
    if xcrun simctl spawn "$IPHONE17_ID" launchctl list > /dev/null 2>&1; then
        echo "✅ iPhone 17 simulator connection: GOOD"
    else
        echo "❌ iPhone 17 simulator connection: FAILED"
    fi
else
    echo "❌ iPhone 17 simulator not found"
    echo "💡 Suggestion: Create iPhone 17 simulator with:"
    echo "   xcrun simctl create 'iPhone 17' 'iPhone17,1'"
fi

echo ""
echo "🧹 Cleanup and Maintenance..."
run_diagnostic "Cleanup Build Cache" "flutter clean && rm -rf ios/build"

echo ""
echo "📊 Generating Comprehensive Debug Report..."

# Create comprehensive debug report
cat > "$RESULTS_DIR/comprehensive_debug_report.md" << EOF
# iOS Patrol Integration Test Debug Report
Generated: $(date)

## Environment Information
- **Operating System**: $(uname -s) $(uname -r)
- **Shell**: $SHELL
- **Current Directory**: $(pwd)

## Flutter Environment
$(flutter --version 2>/dev/null || echo "Flutter not available")

## Flutter Doctor Status
$(flutter doctor -v 2>/dev/null || echo "Flutter doctor failed")

## iOS Simulator Status
$(xcrun simctl list devices available 2>/dev/null || echo "Simulator info unavailable")

## Patrol Installation
$(dart run patrol --version 2>/dev/null || patrol --version 2>/dev/null || echo "Patrol not available")

## Dependencies Check
$(flutter pub deps | grep -A5 patrol 2>/dev/null || echo "Patrol dependencies not found")

## Build System
- **Last Build Status**: $(ls -la ios/build/ 2>/dev/null | wc -l || echo "No build directory")
- **Build Artifacts**: $(find . -name "*.app" -o -name "*.ipa" 2>/dev/null | wc -l)

## Common Issues and Solutions

### Issue 1: Simulator not found
**Solution**: 
\`\`\`bash
xcrun simctl list devices available
xcrun simctl create "iPhone 17" "iPhone17,1"
xcrun simctl boot "iPhone 17"
open -a Simulator
\`\`\`

### Issue 2: Patrol command not found
**Solution**:
\`\`\`bash
flutter pub global activate patrol
export PATH="\$PATH:\$HOME/.pub-cache/bin"
\`\`\`

### Issue 3: Build fails on iOS
**Solution**:
\`\`\`bash
flutter clean
cd ios && pod install && cd ..
flutter pub get
flutter build ios --debug --simulator
\`\`\`

### Issue 4: Test hangs on pumpAndSettle
**Solution**:
\`\`\`dart
await \$.pumpAndSettle(const Duration(seconds: 5));
// or
await \$.pump(const Duration(milliseconds: 500));
\`\`\`

### Issue 5: Video recording fails
**Solution**:
\`\`\`bash
# Check disk space
df -h
# Verify simulator permissions
xcrun simctl list devices | grep iPhone 17
\`\`\`

## Quick Fix Commands

### Reset Everything
\`\`\`bash
flutter clean
xcrun simctl shutdown all
xcrun simctl erase all
flutter pub get
cd ios && pod install && cd ..
\`\`\`

### Start Fresh
\`\`\`bash
# Kill all simulators
xcrun simctl shutdown all

# Start iPhone 17
xcrun simctl boot "iPhone 17"
open -a Simulator

# Wait and test
sleep 10
flutter test integration_test/runner.dart --device-id=\$IPHONE17_ID
\`\`\`

## Performance Recommendations

1. **Use specific simulator**: Always target iPhone 17 for consistency
2. **Clean builds regularly**: \`flutter clean\` before major changes
3. **Monitor disk space**: Test artifacts can accumulate quickly
4. **Restart simulators**: Fresh simulator state prevents memory leaks
5. **Check dependencies**: Keep Patrol and Flutter versions compatible

## Next Steps

1. Review all diagnostic logs in: $RESULTS_DIR/
2. Fix any FAILED checks above
3. Run recommended commands for specific issues
4. Test with: \`./scripts/run_ios_patrol_tests.sh\`
5. Monitor debug outputs for ongoing issues

## Support Resources

- **Patrol Documentation**: https://patrol.leancode.co/
- **Flutter Testing**: https://docs.flutter.dev/testing
- **iOS Simulator**: \`xcrun simctl help\`
- **Flutter Issues**: https://github.com/flutter/flutter/issues

EOF

echo "✅ Debug report generated: $RESULTS_DIR/comprehensive_debug_report.md"

echo ""
echo "📋 Diagnostic Summary:"
echo "======================"
FAILED_CHECKS=0

# Count failed checks from log files
for log_file in "$RESULTS_DIR"/*.log; do
    if [ -f "$log_file" ]; then
        if ! grep -q "PASSED" "$log_file" 2>/dev/null; then
            FAILED_CHECKS=$((FAILED_CHECKS + 1))
            check_name=$(basename "$log_file" .log | sed 's/_/ /g')
            echo "❌ $check_name"
        else
            check_name=$(basename "$log_file" .log | sed 's/_/ /g')
            echo "✅ $check_name"
        fi
    fi
done

echo ""
if [ $FAILED_CHECKS -eq 0 ]; then
    echo "🎉 All diagnostics passed! iOS Patrol testing environment is healthy."
else
    echo "⚠️ $FAILED_CHECKS diagnostic(s) failed. Review logs above for details."
fi

echo ""
echo "📄 All diagnostic logs saved to: $RESULTS_DIR/"
echo "📖 View comprehensive report: $RESULTS_DIR/comprehensive_debug_report.md"

# Open debug report for review
echo "🌐 Opening debug report..."
open "$RESULTS_DIR/comprehensive_debug_report.md"

echo ""
echo "✨ iOS Patrol test diagnostics completed at $(date)"
