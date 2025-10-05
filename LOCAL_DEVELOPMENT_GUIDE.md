# 🚀 Local Development Guide

Complete guide for running and testing the Fitness App development stack locally.

## 📋 Overview

This guide covers the complete local development environment:
- **Flutter App** (iOS Simulator)
- **Firebase Auth Emulator** (Authentication)
- **FastAPI Backend** (REST API)
- **Integration Testing** (End-to-end validation)

## 🛠️ Prerequisites

- **Xcode** (latest version) - for iOS Simulator
- **Flutter SDK** (3.16+)
- **Python 3.8+** with pip
- **Node.js & npm** - for Firebase CLI
- **Git** - for version control

## 🚦 Quick Start

### 1. Start Firebase Auth Emulator
```bash
# From project root
cd firebase
firebase emulators:start --only auth
```

**Expected Output:**
```
✅ emulators: Started all emulators
i  emulator: Emulator UI running at http://127.0.0.1:4000
i  auth: Emulator started at http://127.0.0.1:9099
```

### 2. Start FastAPI Backend
```bash
# Open new terminal
cd backend
python -m app.main
```

**Expected Output:**
```
Starting Workout Tracker API on http://localhost:8000
Firebase Auth Emulator: http://127.0.0.1:9099
Debug mode: True
INFO: Uvicorn running on http://0.0.0.0:8000
```

### 3. Start Flutter App
```bash
# Open new terminal
cd workout_tracker
flutter run
```

**Expected Output:**
```
Launching lib/main.dart on iPhone 16 Pro in debug mode...
Running Xcode build...
Successfully installed and running.
```

## 🔧 Detailed Setup

### Firebase Auth Emulator Setup

1. **Install Firebase CLI** (if not already installed):
```bash
npm install -g firebase-tools
```

2. **Navigate to Firebase directory**:
```bash
cd firebase
```

3. **Start the emulator**:
```bash
firebase emulators:start --only auth
```

4. **Verify it's running**:
- **Emulator UI**: http://127.0.0.1:4000
- **Auth Endpoint**: http://127.0.0.1:9099
- **Authentication Test**: Use mock tokens like "test-token-123"

### FastAPI Backend Setup

1. **Navigate to backend directory**:
```bash
cd backend
```

2. **Install dependencies**:
```bash
pip install -r requirements.txt
```

3. **Start the server**:
```bash
python -m app.main
```

4. **Verify it's running**:
- **API Root**: http://localhost:8000
- **Health Check**: http://localhost:8000/healthz
- **API Docs**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc

### Flutter App Setup

1. **Navigate to Flutter directory**:
```bash
cd workout_tracker
```

2. **Check Flutter setup**:
```bash
flutter doctor
```

3. **Start iOS Simulator** (if not running):
```bash
open -a Simulator
```

4. **Run the app**:
```bash
flutter run
```

## 🧪 Manual Testing Guide

### 1. Backend API Testing

#### Health Check
```bash
curl http://localhost:8000/healthz
```
**Expected Response:**
```json
{
  "status": "healthy",
  "version": "1.0.0",
  "debug": true,
  "firebase_project": "demo-no-project"
}
```

#### Authentication (Optional)
```bash
curl http://localhost:8000/auth/me/optional
```
**Expected Response:**
```json
{
  "user": null,
  "status": "anonymous"
}
```

#### Authentication (With Mock Token)
```bash
curl -H "Authorization: Bearer mock-test-token" http://localhost:8000/auth/me
```
**Expected Response:**
```json
{
  "user": {
    "uid": "emulator-user-123",
    "email": "dev@example.com",
    "email_verified": true,
    "name": "Development User"
  },
  "status": "authenticated"
}
```

### 2. Firebase Auth Emulator Testing

#### Check Emulator Status
```bash
curl http://127.0.0.1:9099
```
*Should return 404 (expected behavior - emulator is running)*

#### Access Emulator UI
Open browser to: http://127.0.0.1:4000

### 3. Flutter App Testing

#### In-App Testing
1. **Launch the app** on iOS Simulator
2. **Navigate** through different screens
3. **Test authentication** (if implemented)
4. **Verify API calls** to backend

#### Network Testing
1. **Open Flutter app**
2. **Monitor network requests** (using Flutter DevTools)
3. **Verify API calls** reach `http://localhost:8000`
4. **Check authentication headers** are properly sent

## 🔍 Integration Testing

### Run Automated Integration Tests

1. **Backend Integration Tests**:
```bash
cd backend
python test_integration.py
```

2. **Full Stack Tests**:
```bash
cd backend
python test_flutter_integration.py
```

3. **Unit Tests**:
```bash
cd backend
python -m pytest tests/ -v
```

### Manual Integration Checklist

- [ ] Firebase Auth Emulator starts successfully
- [ ] FastAPI backend starts without errors
- [ ] Flutter app launches on iOS Simulator
- [ ] Backend health check responds correctly
- [ ] Optional authentication endpoint works
- [ ] Mock token authentication works
- [ ] CORS headers are properly configured
- [ ] API documentation is accessible

## 🛠️ Troubleshooting

### Common Issues

#### Firebase Auth Emulator Won't Start
```bash
# Clear Firebase cache
firebase emulators:start --only auth --clear-previous-data
```

#### Backend Fails to Start
```bash
# Check Python dependencies
pip install -r requirements.txt

# Check for port conflicts
lsof -i :8000
```

#### Flutter App Can't Connect to Backend
1. **Check if backend is running**: `curl http://localhost:8000/healthz`
2. **Verify network permissions** in iOS Simulator
3. **Check CORS configuration** in backend
4. **Ensure iOS Simulator has network access**

#### Permission Errors
```bash
# Fix Firebase CLI permissions
sudo npm cache clean --force
npm install -g firebase-tools

# Fix Python permissions
pip install --user -r requirements.txt
```

### Port Conflicts

**Check if ports are in use:**
```bash
lsof -i :8000  # FastAPI backend
lsof -i :9099  # Firebase Auth Emulator
lsof -i :4000  # Firebase Emulator UI
lsof -i :3000  # Flutter development
```

**Kill processes on ports:**
```bash
kill -9 <PID>
```

## 📊 Development Status

### Current Stack Components

| Component | Status | Port | Purpose |
|-----------|--------|------|---------|
| FastAPI Backend | ✅ Running | 8000 | REST API |
| Firebase Auth Emulator | ✅ Running | 9099 | Authentication |
| Firebase Emulator UI | ✅ Running | 4000 | Management |
| iOS Simulator | ✅ Running | - | Mobile Testing |
| Flutter App | ✅ Ready | - | Frontend |

### Available Endpoints

#### Health & Info
- `GET /` - API information
- `GET /healthz` - Health check
- `GET /docs` - Swagger UI
- `GET /redoc` - ReDoc documentation

#### Authentication
- `GET /auth/me` - Get current user (requires auth)
- `GET /auth/me/optional` - Get user info (optional auth)
- `POST /auth/logout` - Logout endpoint

## 🔄 Development Workflow

### 1. Daily Development
```bash
# Terminal 1: Firebase Emulator
cd firebase && firebase emulators:start --only auth

# Terminal 2: Backend
cd backend && python -m app.main

# Terminal 3: Flutter App
cd workout_tracker && flutter run
```

### 2. Testing Workflow
```bash
# Run unit tests
cd backend && python -m pytest tests/ -v

# Run integration tests
cd backend && python test_integration.py

# Run full stack tests
cd backend && python test_flutter_integration.py
```

### 3. Code Changes
1. **Backend changes**: Server auto-reloads with file changes
2. **Flutter changes**: Use `r` in terminal for hot reload
3. **Firebase changes**: Restart emulator if config changes

## 🚀 Next Steps

### Immediate Development
1. **Implement actual Firebase Auth** in Flutter app
2. **Add workout tracking APIs** in backend
3. **Create database models** (SQLite/PostgreSQL)
4. **Build user authentication flow** in Flutter

### Production Preparation
1. **Replace Firebase Emulator** with production Firebase
2. **Add proper error handling** and validation
3. **Implement security measures** (HTTPS, input validation)
4. **Set up CI/CD pipeline**
5. **Deploy to staging environment**

## 📚 Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [iOS Simulator Guide](https://help.apple.com/simulator/mac/current/)

## 🆘 Support

If you encounter issues:
1. Check this guide for common solutions
2. Review logs from each component
3. Run integration tests to identify issues
4. Consult the respective documentation links above

---

**Happy Coding! 🎉**