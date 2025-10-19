#!/bin/bash

# iOS Simulator Build & Run Script
# This script cleans, builds, and runs the app on iOS simulator

set -e  # Exit on error

echo "🧹 Cleaning build artifacts..."
flutter clean

echo ""
echo "🗑️  Deleting old database to force fresh seed..."
# Find iPhone 16 Pro device ID
DEVICE_ID=$(xcrun simctl list devices | grep "iPhone 16 Pro" | grep -v "unavailable" | head -1 | grep -o '[A-F0-9-]\{36\}')

if [ -n "$DEVICE_ID" ]; then
    # Find and delete the database file
    DB_PATH=$(find ~/Library/Developer/CoreSimulator/Devices/$DEVICE_ID/data/Containers/Data/Application -name "workout_tracker.sqlite*" 2>/dev/null)

    if [ -n "$DB_PATH" ]; then
        echo "Found database files:"
        echo "$DB_PATH" | while read file; do
            echo "  Deleting: $file"
            rm -f "$file"
        done
        echo "✅ Database deleted successfully"
    else
        echo "ℹ️  No existing database found (will be created fresh)"
    fi
else
    echo "⚠️  iPhone 16 Pro simulator not found, skipping database deletion"
fi

echo ""
echo "📦 Getting Flutter dependencies..."
flutter pub get

echo ""
echo "📱 Available iPhone Simulators:"
xcrun simctl list devices | grep "iPhone"

echo ""
echo "🚀 Building and running on iPhone 16 Pro simulator..."
echo ""

# Boot simulator if not already running
xcrun simctl boot "iPhone 16 Pro" 2>/dev/null || echo "Simulator already booted or starting..."

# Open Simulator app
open -a Simulator

# Wait a moment for simulator to be ready
sleep 2

# Run the app
flutter run -d "iPhone 16 Pro"
