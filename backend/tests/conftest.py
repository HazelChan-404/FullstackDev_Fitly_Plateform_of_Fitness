"""
Pytest configuration and shared fixtures
"""

import pytest
import os
from fastapi.testclient import TestClient
from app.main import app
from decouple import config

# Override configuration for testing
os.environ["DEBUG"] = "True"
os.environ["FIREBASE_PROJECT_ID"] = "test-project"
os.environ["FIREBASE_AUTH_EMULATOR_URL"] = "http://127.0.0.1:9099"
os.environ["ALLOWED_ORIGINS"] = "http://localhost:3000"

@pytest.fixture(scope="session")
def client():
    """Test client for FastAPI app"""
    return TestClient(app)

@pytest.fixture
def mock_firebase_token():
    """Mock Firebase token for testing"""
    return "mock-test-token-123"

@pytest.fixture
def valid_auth_headers(mock_firebase_token):
    """Valid authorization headers"""
    return {"Authorization": f"Bearer {mock_firebase_token}"}

@pytest.fixture
def invalid_auth_headers():
    """Invalid authorization headers"""
    return {"Authorization": "Bearer invalid-token"}

@pytest.fixture
def sample_workout_data():
    """Sample workout data for testing"""
    return {
        "id": "test-workout-123",
        "name": "Test Workout",
        "description": "A test workout for unit tests",
        "start_time": "2023-10-05T10:00:00",
        "end_time": "2023-10-05T11:00:00",
        "exercises": []
    }