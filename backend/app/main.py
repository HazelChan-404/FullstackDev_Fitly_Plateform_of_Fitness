"""
Workout Tracker Backend API
FastAPI application with Firebase authentication
"""

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from decouple import config
import httpx

# Import API routers
from app.api.auth import router as auth_router

app = FastAPI(
    title="Workout Tracker API",
    description="Backend API for Workout Tracker mobile app",
    version="1.0.0",
)

# Configure CORS
allowed_origins = config("ALLOWED_ORIGINS", default="http://localhost:3000").split(",")

app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Configuration
DEBUG = config("DEBUG", default=False, cast=bool)
FIREBASE_PROJECT_ID = config("FIREBASE_PROJECT_ID", default="demo-no-project")
FIREBASE_AUTH_EMULATOR_URL = config("FIREBASE_AUTH_EMULATOR_URL", default="http://127.0.0.1:9099")

# Include API routers
app.include_router(auth_router)


@app.get("/healthz")
async def health_check():
    """Health check endpoint for monitoring"""
    return {
        "status": "healthy",
        "version": "1.0.0",
        "debug": DEBUG,
        "firebase_project": FIREBASE_PROJECT_ID,
    }


@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "Workout Tracker API",
        "version": "1.0.0",
        "docs": "/docs",
        "health": "/healthz",
    }


@app.get("/test-auth")
async def test_auth_endpoint():
    """Test endpoint to verify Firebase Auth emulator connectivity"""
    try:
        async with httpx.AsyncClient() as client:
            response = await client.get(f"{FIREBASE_AUTH_EMULATOR_URL}/health", timeout=5.0)
            return {
                "auth_emulator_status": "connected" if response.status_code == 200 else "disconnected",
                "auth_emulator_url": FIREBASE_AUTH_EMULATOR_URL,
                "project_id": FIREBASE_PROJECT_ID,
            }
    except Exception as e:
        return {
            "auth_emulator_status": "error",
            "auth_emulator_url": FIREBASE_AUTH_EMULATOR_URL,
            "error": str(e),
        }


if __name__ == "__main__":
    import uvicorn

    print(f"Starting Workout Tracker API on http://localhost:8000")
    print(f"Firebase Auth Emulator: {FIREBASE_AUTH_EMULATOR_URL}")
    print(f"Debug mode: {DEBUG}")

    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=8000,
        reload=DEBUG,
        log_level="debug" if DEBUG else "info"
    )