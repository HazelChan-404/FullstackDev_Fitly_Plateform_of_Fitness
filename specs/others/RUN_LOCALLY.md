# How to Run the Workout Tracker App Locally

## Prerequisites

### 1. Flutter SDK
Make sure you have Flutter installed on your system:
```bash
# Check Flutter installation
flutter doctor

# If not installed, download from https://flutter.dev/docs/get-started/install
```

### 2. Development Environment
Choose one of the following:
- **VS Code** with Flutter extension (recommended)
- **Android Studio** with Flutter plugin
- **IntelliJ IDEA** with Flutter plugin

## Quick Start

### Step 1: Install Dependencies
```bash
# Navigate to project directory
cd workout_tracker

# Install Flutter dependencies
flutter pub get
```

### Step 2: Run the App

#### Option A: Run in Chrome Browser (Easiest)
```bash
# Run in Chrome
flutter run -d chrome

# Or open in a specific browser
flutter run -d chrome --web-renderer canvaskit
```

#### Option B: Run on Mobile Device/Simulator
```bash
# List available devices
flutter devices

# Run on specific device (replace with your device ID)
flutter run -d <device-id>

# Examples:
flutter run -d iPhone-15-Pro     # iOS Simulator
flutter run -d Pixel-6-API-33    # Android Emulator
```

#### Option C: Run on Desktop (if supported)
```bash
# Run on macOS
flutter run -d macos

# Run on Windows
flutter run -d windows

# Run on Linux
flutter run -d linux
```

## App Navigation

Once the app is running, you'll see:

1. **Splash Screen** (2 seconds) - Shows the app logo and loading indicator
2. **Main Navigation** - Four bottom tabs:
   - 💪 **Workouts** - View and manage workout sessions
   - 🏃 **Exercises** - Browse exercise library
   - 📊 **Statistics** - View fitness statistics and charts
   - 💬 **Feedback** - Send feedback and bug reports

## Features Available

### 1. Workout Management
- Create new workouts
- Start active workout sessions
- Add exercises and sets
- Track workout duration
- View workout history

### 2. Exercise Library
- Browse exercise categories
- Search for specific exercises
- Filter by muscle groups and equipment
- View exercise details and instructions

### 3. Statistics Dashboard
- View workout frequency
- Track personal records
- Monitor progress over time
- Export data (JSON format)

### 4. Feedback System
- Send bug reports with screenshots
- Request new features
- Rate the app
- View feedback history

## Development Features

### Hot Reload
When running in debug mode, use these shortcuts:
- **r** - Hot reload (preserves app state)
- **R** - Hot restart (resets app state)
- **p** - Paint rendering bounds
- **o** - Toggle platform
- **q** - Quit debug session

### Debugging
- Use Flutter DevTools for debugging: http://localhost:9100
- View console output in your terminal
- Use browser developer tools for web builds

## Troubleshooting

### Common Issues

#### 1. "Unable to locate Android SDK"
```bash
# Install Android Studio
# Then configure Flutter to use the Android SDK
flutter config --android-sdk /path/to/your/android/sdk
```

#### 2. Xcode License Not Signed (macOS)
```bash
sudo xcodebuild -license
```

#### 3. CocoaPods Issues (macOS)
```bash
cd ios
pod install
cd ..
```

#### 4. Chrome Web Security Issues
If running in Chrome gives security errors:
```bash
flutter run -d chrome --web-port 8080
```

#### 5. Build Errors
```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

### Performance Issues

#### Slow Startup
- Run `flutter clean` to clear build cache
- Ensure all dependencies are properly installed
- Check available system resources

#### Memory Issues
- Close other applications
- Restart the development server
- Use device/emulator with sufficient memory

## Advanced Options

### Build for Production
```bash
# Build for web
flutter build web

# Build for Android
flutter build apk

# Build for iOS
flutter build ios
```

### Run Tests
```bash
# Run all tests
flutter test

# Run specific test files
flutter test test/validation/quickstart_validation_test.dart

# Run tests with coverage
flutter test --coverage
```

### Generate Code
```bash
# Generate database code
flutter packages pub run build_runner build

# Generate code and watch for changes
flutter packages pub run build_runner watch
```

## File Structure

```
workout_tracker/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── screens/                  # UI screens
│   │   ├── main_screen.dart      # Main navigation
│   │   ├── workout/              # Workout screens
│   │   ├── exercise/             # Exercise screens
│   │   ├── stats/                # Statistics screens
│   │   └── feedback/             # Feedback screens
│   ├── services/                 # Business logic
│   ├── providers/                # State management
│   ├── models/                   # Data models
│   └── database/                 # Database setup
├── test/                         # Test files
├── assets/                       # Static assets
├── quickstart.md                 # Validation scenarios
└── validation_report.md          # Test results
```

## Development Tips

1. **Use Hot Reload**: Make changes and save files to see instant updates
2. **Check Console**: Always watch the terminal for error messages
3. **Use DevTools**: Open Flutter DevTools for advanced debugging
4. **Test Different Screen Sizes**: Resize browser window to test responsive design
5. **Validate Changes**: Run validation tests after major changes

## Getting Help

- **Flutter Documentation**: https://flutter.dev/docs
- **Dart Documentation**: https://dart.dev/guides
- **Riverpod Documentation**: https://riverpod.dev/
- **GitHub Issues**: Report bugs in the project repository

---

**Happy coding!** 🚀

If you encounter any issues running the app, please check the troubleshooting section above or create an issue in the project repository.