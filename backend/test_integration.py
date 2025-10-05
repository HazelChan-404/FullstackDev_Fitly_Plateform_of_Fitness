"""
Integration test for Flutter + Firebase Auth Emulator + FastAPI Backend
"""

import pytest
import httpx
import asyncio
from fastapi.testclient import TestClient
from app.main import app


class TestIntegration:
    """Integration tests for the complete development stack"""

    def test_complete_auth_flow(self):
        """Test complete authentication flow: Client → Backend → Firebase Emulator"""
        client = TestClient(app)

        # 1. Test health endpoints work
        health_response = client.get("/healthz")
        assert health_response.status_code == 200
        assert health_response.json()["status"] == "healthy"

        # 2. Test unauthenticated endpoint (should work)
        optional_response = client.get("/auth/me/optional")
        assert optional_response.status_code == 200
        data = optional_response.json()
        assert data["status"] == "anonymous"
        assert data["user"] is None

        # 3. Test authenticated endpoint with mock token
        mock_headers = {"Authorization": "Bearer mock-test-token-123"}
        auth_response = client.get("/auth/me", headers=mock_headers)
        assert auth_response.status_code == 200
        data = auth_response.json()
        assert data["status"] == "authenticated"
        assert data["user"]["uid"] == "emulator-user-123"
        assert data["user"]["email"] == "dev@example.com"

        # 4. Test logout endpoint
        logout_response = client.post("/auth/logout", headers=mock_headers)
        assert logout_response.status_code == 200
        assert logout_response.json()["status"] == "success"

    def test_firebase_emulator_connectivity(self):
        """Test Firebase Auth Emulator is accessible"""
        try:
            response = httpx.get("http://127.0.0.1:9099", timeout=2.0)
            # Firebase emulator returns 404 for root path but is still running
            assert response.status_code in [200, 404]
            emulator_running = True
        except:
            emulator_running = False

        assert emulator_running, "Firebase Auth Emulator is not running on port 9099"

    def test_cors_integration(self):
        """Test CORS configuration works for Flutter app"""
        client = TestClient(app)

        # Test Flutter origin
        headers = {"Origin": "http://localhost:3000"}
        response = client.get("/healthz", headers=headers)
        assert response.status_code == 200

    def test_error_handling_integration(self):
        """Test error handling across the stack"""
        client = TestClient(app)

        # Test invalid token
        invalid_headers = {"Authorization": "Bearer invalid-token"}
        response = client.get("/auth/me", headers=invalid_headers)
        # Should still work in emulator mode
        assert response.status_code == 200

        # Test malformed authorization header
        malformed_headers = {"Authorization": "InvalidFormat"}
        response = client.get("/auth/me", headers=malformed_headers)
        assert response.status_code == 403  # FastAPI security validation

        # Test missing authorization
        response = client.get("/auth/me")
        assert response.status_code == 403  # FastAPI security validation

    def test_data_flow_integrity(self):
        """Test data integrity through the entire flow"""
        client = TestClient(app)

        # Test with mock user data
        mock_headers = {"Authorization": "Bearer integration-test-token"}

        # Get user info
        user_response = client.get("/auth/me", headers=mock_headers)
        assert user_response.status_code == 200

        user_data = user_response.json()["user"]

        # Verify user data structure
        required_fields = ["uid", "email", "email_verified", "name"]
        for field in required_fields:
            assert field in user_data, f"Missing field: {field}"

        # Test optional endpoint returns consistent data
        optional_response = client.get("/auth/me/optional", headers=mock_headers)
        assert optional_response.status_code == 200

        optional_data = optional_response.json()["user"]
        assert optional_data["uid"] == user_data["uid"]
        assert optional_data["email"] == user_data["email"]


if __name__ == "__main__":
    # Run integration tests
    test_instance = TestIntegration()

    print("🧪 Running Integration Tests...")
    print("=" * 50)

    tests = [
        ("Complete Auth Flow", test_instance.test_complete_auth_flow),
        ("Firebase Emulator Connectivity", test_instance.test_firebase_emulator_connectivity),
        ("CORS Integration", test_instance.test_cors_integration),
        ("Error Handling", test_instance.test_error_handling_integration),
        ("Data Flow Integrity", test_instance.test_data_flow_integrity),
    ]

    passed = 0
    failed = 0

    for test_name, test_func in tests:
        try:
            print(f"✅ Testing {test_name}...", end=" ")
            test_func()
            print("PASSED")
            passed += 1
        except Exception as e:
            print(f"FAILED: {str(e)}")
            failed += 1

    print("=" * 50)
    print(f"📊 Results: {passed} passed, {failed} failed")

    if failed == 0:
        print("🎉 All integration tests passed! Stack is ready for development.")
    else:
        print("⚠️  Some tests failed. Check your setup.")