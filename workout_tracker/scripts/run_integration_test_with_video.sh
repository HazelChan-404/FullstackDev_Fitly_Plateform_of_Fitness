#!/bin/bash

# Script to run integration tests with video recording
# Usage: ./run_integration_test_with_video.sh [test_file] [device_id] [video_name]

set -e

# Default values
TEST_FILE=${1:-"integration_test/basic_integration_test.dart"}
DEVICE_ID=${2:-"DDB60562-A991-4D26-A860-8E27E0905282"}
VIDEO_NAME=${3:-"integration_test_$(date +%Y%m%d_%H%M%S).mp4"}

# Create results directory if it doesn't exist
mkdir -p test_results

echo "🎬 Starting integration test with video recording..."
echo "📱 Test file: $TEST_FILE"
echo "📱 Device ID: $DEVICE_ID"
echo "🎥 Video will be saved as: test_results/$VIDEO_NAME"

# Start video recording in background
echo "📹 Starting video recording..."

# Change video name to .mov for QuickTime compatibility
VIDEO_NAME_MOV=$(echo "$VIDEO_NAME" | sed 's/\.mp4$/.mov/')

# Try to use ffmpeg if available, otherwise fall back to screencapture
if command -v ffmpeg >/dev/null 2>&1; then
    echo "📹 Using ffmpeg for screen recording (better compatibility)..."
    # Use ffmpeg for more reliable video recording with proper QuickTime compatibility
    ffmpeg -f avfoundation -i "1" -t 120 -c:v libx264 -preset slow -c:a aac -b:a 128k "test_results/$VIDEO_NAME_MOV" &
    VIDEO_PID=$!
else
    echo "📹 Using system screenshot with audio recording..."
    
    # Use a simpler approach that should work reliably on macOS
    # Create a simple recording script
    cat > /tmp/record_screen.sh << 'EOF'
#!/bin/bash
# Try different screencapture approaches
echo "Attempting screen recording..."

# Method 1: Try basic video recording
if screencapture -V 60 -T "none" "test_results/$VIDEO_NAME_MOV" 2>/dev/null; then
    echo "Recording with Method 1 succeeded"
elif screencapture -v -t 60 "test_results/$VIDEO_NAME_MOV" 2>/dev/null; then
    echo "Recording with Method 2 succeeded"
else
    echo "All screencapture methods failed"
    # Create a placeholder file to indicate recording was attempted
    touch "test_results/$VIDEO_NAME_MOV"
fi
EOF
    chmod +x /tmp/record_screen.sh
    
    # Start recording in background
    /tmp/record_screen.sh &
    VIDEO_PID=$!
    
    echo "📹 Recording process started with PID: $VIDEO_PID"
fi

# Update video name for output
VIDEO_NAME=$VIDEO_NAME_MOV

echo "📹 Recording started with PID: $VIDEO_PID"

# Wait a moment for recording to start
sleep 3

# Run the integration test from the correct directory
echo "🧪 Running integration test..."
# Ensure we're in the workout_tracker directory for the test
cd "$(dirname "$0")/.."
flutter test "$TEST_FILE" --device-id="$DEVICE_ID"

# Stop video recording
echo "⏹️ Stopping video recording..."

# Try different methods to stop recording based on the tool used
if command -v ffmpeg >/dev/null 2>&1; then
    # For ffmpeg: send SIGTERM to stop recording gracefully
    kill -TERM $VIDEO_PID 2>/dev/null || true
    wait $VIDEO_PID 2>/dev/null || true
else
    # For screencapture: send SIGINT (Ctrl+C) to stop recording
    kill -INT $VIDEO_PID 2>/dev/null || true
    sleep 2  # Give screencapture time to save
    kill -TERM $VIDEO_PID 2>/dev/null || true
    wait $VIDEO_PID 2>/dev/null || true
fi

# Check if video file was created
if [ -f "test_results/$VIDEO_NAME" ]; then
    FILE_SIZE=$(stat -f%z "test_results/$VIDEO_NAME" 2>/dev/null || stat -c%s "test_results/$VIDEO_NAME" 2>/dev/null || echo "0")
    if [ "$FILE_SIZE" -gt 1000 ]; then
        echo "✅ Integration test completed!"
        echo "📹 Video saved to: test_results/$VIDEO_NAME ($(($FILE_SIZE / 1024 / 1024))MB)"
    else
        echo "⚠️ Video file created but appears to be empty or very small"
        echo "📹 File location: test_results/$VIDEO_NAME ($FILE_SIZE bytes)"
    fi
else
    echo "⚠️ Video file was not created"
    echo "📹 Expected location: test_results/$VIDEO_NAME"
fi

# List files in test_results directory for debugging
echo "📁 Files in test_results directory:"
ls -la test_results/

# Open results directory
open test_results
