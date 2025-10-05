"""
Test suite for main FastAPI application
"""

import pytest
import os
from fastapi import FastAPI
from app.main import app


class TestMainApplication:
    """Test cases for the main FastAPI application"""

    def test_app_instance(self):
        """Test that app is a FastAPI instance"""
        assert isinstance(app, FastAPI)
        assert app.title == "Workout Tracker API"
        assert app.version == "1.0.0"

    def test_app_metadata(self):
        """Test application metadata"""
        assert app.description == "Backend API for Workout Tracker mobile app"
        assert app.docs_url == "/docs"
        assert app.redoc_url == "/redoc"

    def test_cors_middleware_configured(self):
        """Test CORS middleware is properly configured"""
        cors_found = False
        for middleware in app.user_middleware:
            if "CORSMiddleware" in str(middleware.cls):
                cors_found = True
                break
        assert cors_found, "CORS middleware not found"

    def test_environment_variables_loaded(self):
        """Test environment variables are properly loaded"""
        # Test that environment variables are set
        assert os.getenv("DEBUG") == "True"
        assert os.getenv("FIREBASE_PROJECT_ID") == "test-project"
        assert os.getenv("FIREBASE_AUTH_EMULATOR_URL") == "http://127.0.0.1:9099"
        assert os.getenv("ALLOWED_ORIGINS") == "http://localhost:3000"

    def test_router_inclusion(self):
        """Test that routers are properly included"""
        routes = [route.path for route in app.routes]

        # Check that auth routes are included
        assert "/auth/me" in routes
        assert "/auth/me/optional" in routes
        assert "/auth/logout" in routes

        # Check that health routes are included
        assert "/healthz" in routes
        assert "/test-auth" in routes

    def test_openapi_schema(self):
        """Test OpenAPI schema generation"""
        from fastapi.testclient import TestClient
        client = TestClient(app)

        response = client.get("/openapi.json")
        assert response.status_code == 200

        schema = response.json()
        assert "openapi" in schema
        assert "info" in schema
        assert schema["info"]["title"] == "Workout Tracker API"
        assert schema["info"]["version"] == "1.0.0"

    def test_docs_endpoint(self):
        """Test Swagger docs endpoint"""
        from fastapi.testclient import TestClient
        client = TestClient(app)

        response = client.get("/docs")
        assert response.status_code == 200
        assert "text/html" in response.headers["content-type"]

    def test_redoc_endpoint(self):
        """Test ReDoc endpoint"""
        from fastapi.testclient import TestClient
        client = TestClient(app)

        response = client.get("/redoc")
        assert response.status_code == 200
        assert "text/html" in response.headers["content-type"]

    def test_app_startup(self):
        """Test application startup events"""
        # Test that the app can start without errors
        from fastapi.testclient import TestClient
        client = TestClient(app)

        # Simple request to test app startup
        response = client.get("/")
        assert response.status_code == 200

    def test_error_responses_format(self):
        """Test that error responses have consistent format"""
        from fastapi.testclient import TestClient
        client = TestClient(app)

        # Test 404 error format
        response = client.get("/nonexistent")
        assert response.status_code == 404
        assert "detail" in response.json()

        # Test validation error format
        response = client.get("/auth/me", headers={"Authorization": "invalid"})
        assert response.status_code == 422
        assert "detail" in response.json()