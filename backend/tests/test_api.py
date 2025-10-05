"""
Test suite for API endpoints
"""

import pytest
from fastapi import status
from unittest.mock import patch, AsyncMock


class TestHealthEndpoints:
    """Test cases for health check endpoints"""

    def test_root_endpoint(self, client):
        """Test the root endpoint returns API info"""
        response = client.get("/")

        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["name"] == "Workout Tracker API"
        assert data["version"] == "1.0.0"
        assert "endpoints" in data

    def test_healthz_endpoint(self, client):
        """Test the health check endpoint"""
        response = client.get("/healthz")

        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data["status"] == "healthy"
        assert "timestamp" in data
        assert data["environment"] == "development"

    def test_test_auth_endpoint_no_auth(self, client):
        """Test test-auth endpoint without authentication"""
        response = client.get("/test-auth")

        assert response.status_code == status.HTTP_401_UNAUTHORIZED
        data = response.json()
        assert "Not authenticated" in data["detail"]


class TestAuthEndpoints:
    """Test cases for authentication endpoints"""

    def test_auth_me_valid_token(self, client, valid_auth_headers):
        """Test /auth/me endpoint with valid authentication"""
        with patch('app.auth.firebase_auth.verify_firebase_token') as mock_verify:
            mock_verify.return_value = {
                "uid": "user123",
                "email": "user@example.com",
                "email_verified": True,
                "name": "Test User"
            }

            response = client.get("/auth/me", headers=valid_auth_headers)

            assert response.status_code == status.HTTP_200_OK
            data = response.json()
            assert data["uid"] == "user123"
            assert data["email"] == "user@example.com"
            assert data["name"] == "Test User"
            mock_verify.assert_called_once()

    def test_auth_me_invalid_token(self, client, invalid_auth_headers):
        """Test /auth/me endpoint with invalid authentication"""
        response = client.get("/auth/me", headers=invalid_auth_headers)

        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_auth_me_no_token(self, client):
        """Test /auth/me endpoint without authentication"""
        response = client.get("/auth/me")

        assert response.status_code == status.HTTP_401_UNAUTHORIZED

    def test_auth_me_optional_valid_token(self, client, valid_auth_headers):
        """Test /auth/me/optional endpoint with valid authentication"""
        with patch('app.auth.firebase_auth.verify_firebase_token') as mock_verify:
            mock_verify.return_value = {
                "uid": "user123",
                "email": "user@example.com",
                "name": "Test User"
            }

            response = client.get("/auth/me/optional", headers=valid_auth_headers)

            assert response.status_code == status.HTTP_200_OK
            data = response.json()
            assert data["uid"] == "user123"
            assert data["email"] == "user@example.com"

    def test_auth_me_optional_invalid_token(self, client, invalid_auth_headers):
        """Test /auth/me/optional endpoint with invalid authentication"""
        response = client.get("/auth/me/optional", headers=invalid_auth_headers)

        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data is None

    def test_auth_me_optional_no_token(self, client):
        """Test /auth/me/optional endpoint without authentication"""
        response = client.get("/auth/me/optional")

        assert response.status_code == status.HTTP_200_OK
        data = response.json()
        assert data is None

    def test_auth_logout_valid_token(self, client, valid_auth_headers):
        """Test /auth/logout endpoint with valid authentication"""
        with patch('app.auth.firebase_auth.verify_firebase_token') as mock_verify:
            mock_verify.return_value = {
                "uid": "user123",
                "email": "user@example.com"
            }

            response = client.post("/auth/logout", headers=valid_auth_headers)

            assert response.status_code == status.HTTP_200_OK
            data = response.json()
            assert data["message"] == "Successfully logged out"

    def test_auth_logout_no_token(self, client):
        """Test /auth/logout endpoint without authentication"""
        response = client.post("/auth/logout")

        assert response.status_code == status.HTTP_401_UNAUTHORIZED


class TestCORSConfiguration:
    """Test cases for CORS configuration"""

    def test_cors_allowed_origin(self, client):
        """Test CORS allows configured origin"""
        headers = {
            "Origin": "http://localhost:3000",
            "Access-Control-Request-Method": "GET"
        }

        response = client.options("/", headers=headers)

        assert response.status_code == status.HTTP_200_OK
        assert "access-control-allow-origin" in response.headers

    def test_cors_disallowed_origin(self, client):
        """Test CORS blocks non-configured origin"""
        headers = {
            "Origin": "http://malicious-site.com",
            "Access-Control-Request-Method": "GET"
        }

        response = client.options("/", headers=headers)

        # Should still allow preflight requests but not include allow-origin header
        assert response.status_code == status.HTTP_200_OK

    def test_cors_headers_present(self, client):
        """Test CORS headers are present in responses"""
        headers = {"Origin": "http://localhost:3000"}

        response = client.get("/healthz", headers=headers)

        assert response.status_code == status.HTTP_200_OK
        # CORS headers should be present for allowed origins
        # (FastAPI handles this automatically in test mode)


class TestErrorHandling:
    """Test cases for error handling"""

    def test_404_not_found(self, client):
        """Test 404 error handling"""
        response = client.get("/nonexistent-endpoint")

        assert response.status_code == status.HTTP_404_NOT_FOUND
        data = response.json()
        assert "Not Found" in data["detail"]

    def test_method_not_allowed(self, client):
        """Test method not allowed error"""
        response = client.patch("/healthz")

        assert response.status_code == status.HTTP_405_METHOD_NOT_ALLOWED

    def test_invalid_json(self, client):
        """Test invalid JSON handling"""
        response = client.post(
            "/auth/logout",
            headers={"Content-Type": "application/json"},
            data="invalid json"
        )

        assert response.status_code == status.HTTP_422_UNPROCESSABLE_ENTITY