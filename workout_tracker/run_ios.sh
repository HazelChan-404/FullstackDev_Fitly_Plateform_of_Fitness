#!/bin/bash

# iOS Simulator Build & Run Script
# This script cleans, builds, and runs the app on iOS simulator

set -e  # Exit on error

echo "🧹 Cleaning build artifacts..."
flutter clean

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
