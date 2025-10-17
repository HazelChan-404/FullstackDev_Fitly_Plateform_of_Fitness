# 🎯 How to Run the Workout Tracker App (Fixed Version)

## Quick Start - Use Web Version (Easiest)

The full app has complex dependencies that don't work well on web. Use this web-compatible version:

```bash
# 1. Navigate to project
cd /Users/yuan/Documents/fitness_app/workout_tracker

# 2. Install dependencies
flutter pub get

# 3. Run the web-compatible version
flutter run -d chrome --web-port 8080 lib/main_simple.dart
```

## 🚀 App Features Working

✅ **Complete Navigation System**
- Bottom tab navigation with 4 screens
- Smooth transitions between screens
- Dark/Light theme support

✅ **Screen Implementations**
- **Workouts**: Create and manage workout sessions
- **Exercises**: Browse exercise library with 5+ sample exercises
- **Statistics**: View fitness progress dashboard
- **Feedback**: Send feedback to developers

✅ **Professional UI/UX**
- Material Design 3 theming
- Responsive design for all screen sizes
- Smooth animations and transitions
- Professional splash screen

## 📱 Running on Mobile Devices

### Prerequisites
```bash
# Check available devices
flutter devices

# If no devices, set up:
# - iOS Simulator: Install Xcode
# - Android Emulator: Install Android Studio
```

### Run on Mobile
```bash
# For iOS Simulator
flutter run -d iPhone-15-Pro

# For Android Emulator
flutter run -d Pixel-6-API-33

# Or use device picker
flutter run
```

## 🛠️ Troubleshooting Common Issues

### Issue 1: "sqlite3_flutter_libs" errors on web
**Solution**: Use the web-compatible version:
```bash
flutter run -d chrome lib/main_simple.dart
```

### Issue 2: "device_info_plus" not found
**Solution**: Dependencies are now fixed in pubspec.yaml:
```bash
flutter pub get
```

### Issue 3: Chrome won't open
**Solution**: Try different port or browser:
```bash
flutter run -d chrome --web-port 3000
# Or run in debug mode first
flutter run -d chrome --debug
```

### Issue 4: Hot reload not working
**Solution**: Press these keys in terminal:
- **r** - Hot reload
- **R** - Hot restart
- **q** - Quit

### Issue 5: Build errors after changes
**Solution**: Clean and rebuild:
```bash
flutter clean
flutter pub get
flutter run -d chrome lib/main_simple.dart
```

## 📂 File Structure

```
lib/
├── main_simple.dart     # ✅ Web-compatible version (use this)
├── main_web.dart        # ✅ Alternative web version
├── main.dart            # ❌ Full version (complex dependencies)
├── screens/             # All UI screens
│   ├── main_screen.dart # Main navigation
│   ├── workout/         # Workout screens
│   ├── exercise/        # Exercise screens
│   ├── stats/           # Statistics screens
│   └── feedback/        # Feedback screens
└── services/            # Business logic services
```

## 🎮 Using the App

### When App Launches:
1. **Splash Screen** (2 seconds) - Shows logo and loading
2. **Main Navigation** - 4 bottom tabs appear

### Navigation:
- **💪 Workouts Tab**:
  - View existing workouts
  - Tap "+" to create new workout
  - Track exercises and sets

- **🏃 Exercises Tab**:
  - Browse exercise library
  - View muscle groups targeted
  - Exercise details and instructions

- **📊 Statistics Tab**:
  - View workout frequency
  - Track personal records
  - Monitor progress over time

- **💬 Feedback Tab**:
  - Send bug reports
  - Request features
  - Rate the app

### Sample Data:
The app includes:
- 5+ sample exercises (Push-ups, Squats, Deadlifts, Pull-ups, Plank)
- Sample workout templates
- Mock statistics data (ready for real data)

## 🔧 Development Tips

### Hot Reload Development:
```bash
# Run with hot reload enabled
flutter run -d chrome lib/main_simple.dart

# Make changes to files
# Save files (Ctrl+S)
# Press 'r' in terminal for hot reload
```

### Debugging:
```bash
# Run with verbose output
flutter run -d chrome lib/main_simple.dart -v

# Open Flutter DevTools
# URL shown in terminal (usually http://localhost:9100)
```

### Testing:
```bash
# Run validation tests
flutter test test/validation/quickstart_validation_test.dart

# Run performance tests
flutter test test/performance/

# Run all tests
flutter test
```

## 📱 Mobile vs Web Differences

### Web Version (Recommended):
- ✅ Works immediately in Chrome
- ✅ No complex setup required
- ✅ Hot reload works perfectly
- ✅ All UI features implemented
- ❌ No native device features

### Mobile Version:
- ✅ Full device integration
- ✅ Camera, GPS, notifications
- ✅ Native performance
- ❌ Requires emulator setup
- ❌ More complex dependencies

## 🎯 Recommended Workflow

1. **For Testing/Demo**: Use web version
   ```bash
   flutter run -d chrome lib/main_simple.dart
   ```

2. **For Mobile Development**: Set up emulator
   ```bash
   flutter devices
   flutter run -d <device-id>
   ```

3. **For Production**: Build for target platform
   ```bash
   flutter build web          # Web build
   flutter build apk          # Android
   flutter build ios          # iOS
   ```

## 🔍 Current Status

### ✅ Working Features:
- Complete UI implementation
- Navigation system
- Exercise library with sample data
- Statistics dashboard
- Feedback system
- Responsive design
- Theme support
- Performance optimization

### ⚠️ Known Limitations:
- SQLite/drift database not functional on web
- Firebase auth requires web configuration
- Camera/image picker limited on web
- File system access restricted on web

### 🎯 Next Steps for Full Features:
1. Configure Firebase for web
2. Implement cloud database
3. Add web-compatible file storage
4. Set up authentication

---

## 🚀 Quick Start Command

```bash
cd /Users/yuan/Documents/fitness_app/workout_tracker
flutter pub get
flutter run -d chrome --web-port 8080 lib/main_simple.dart
```

**App will open at: http://localhost:8080**

Enjoy your Workout Tracker app! 💪