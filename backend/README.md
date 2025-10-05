# Workout Tracker Backend API

FastAPI backend for the Workout Tracker mobile application with Firebase authentication.

## 🚀 Quick Start

### Prerequisites
- Python 3.8+
- pip or pipenv
- Firebase Auth Emulator running (see below)

### Installation

1. **Clone and navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

3. **Set up environment variables:**
   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

4. **Start Firebase Auth Emulator:**
   ```bash
   # From project root
   cd firebase
   firebase emulators:start --only auth
   ```

5. **Start the FastAPI server:**
   ```bash
   # From backend directory
   python -m app.main
   # Or with uvicorn directly:
   uvicorn app.main:app --reload --port 8000
   ```

## 📚 API Documentation

Once running, visit:
- **Swagger UI**: http://localhost:8000/docs
- **ReDoc**: http://localhost:8000/redoc
- **Health Check**: http://localhost:8000/healthz

## 🔗 Available Endpoints

### Health & Info
- `GET /` - API info
- `GET /healthz` - Health check
- `GET /test-auth` - Test Firebase Auth connectivity

### Authentication
- `GET /auth/me` - Get current authenticated user
- `GET /auth/me/optional` - Get user info (optional auth)
- `POST /auth/logout` - Logout endpoint

## 🔐 Authentication

The API uses Firebase Authentication with two modes:

### Development Mode (Emulator)
- Uses Firebase Auth Emulator on `http://127.0.0.1:9099`
- Accepts unsigned tokens for development
- Perfect for local development and testing

### Production Mode
- Validates proper Firebase JWT tokens
- Uses RS256 algorithm with Firebase public keys
- Secure and production-ready

## 🛠️ Configuration

Environment variables in `.env`:

```env
# Backend Configuration
API_BASE_URL=http://localhost:8000
DEBUG=True

# Firebase Configuration
FIREBASE_PROJECT_ID=demo-no-project
FIREBASE_AUTH_EMULATOR_URL=http://127.0.0.1:9099

# CORS Configuration
ALLOWED_ORIGINS=http://localhost:3000,http://127.0.0.1:3000
```

## 📝 Usage Examples

### Testing Auth Endpoints

1. **Without authentication:**
   ```bash
   curl http://localhost:8000/auth/me/optional
   ```

2. **With mock token (emulator mode):**
   ```bash
   curl -H "Authorization: Bearer mock-token-123" http://localhost:8000/auth/me
   ```

### Health Check
```bash
curl http://localhost:8000/healthz
```

## 🔧 Development

### Running Tests
```bash
# From backend directory
python -m pytest
```

### Code Style
```bash
# Using black (install with: pip install black)
black app/
```

## 📁 Project Structure

```
backend/
├── app/
│   ├── main.py              # FastAPI application
│   ├── auth/
│   │   └── firebase_auth.py # Firebase auth utilities
│   ├── models/
│   │   └── workout.py      # Data models
│   └── api/
│       └── auth.py         # Auth routes
├── tests/                  # Test files
├── requirements.txt        # Python dependencies
├── .env.example           # Environment template
└── README.md              # This file
```

## 🔗 Related Services

- **Firebase Auth Emulator**: http://127.0.0.1:4000/auth
- **Flutter App**: Running on iOS simulator or Android device
- **Development Process**: See `../IMPLEMENTATION_ROADMAP.md`

## 🚨 Important Notes

- **Development Only**: Currently configured for development with Firebase Auth Emulator
- **CORS**: Configured for localhost development only
- **Authentication**: Uses mock tokens in emulator mode - replace with proper Firebase setup for production
- **Database**: Not yet implemented - coming in Phase 2

## 🎯 Next Steps

1. Implement proper database models (SQLite/PostgreSQL)
2. Add workout tracking APIs
3. Implement data synchronization
4. Add comprehensive testing
5. Set up production deployment