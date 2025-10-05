"""
Test suite for Firebase authentication utilities
"""

import pytest
import asyncio
from unittest.mock import Mock, patch
from fastapi import HTTPException, status
from app.auth.firebase_auth import verify_firebase_token, get_current_user, get_optional_user


class TestFirebaseAuth:
    """Test cases for Firebase authentication utilities"""

    def test_verify_firebase_token_dev_mode(self):
        """Test token verification in development mode with emulator"""
        with patch('app.auth.firebase_auth.FIREBASE_AUTH_EMULATOR_URL', 'http://127.0.0.1:9099'):
            result = verify_firebase_token("any-token")

            assert result["uid"] == "emulator-user-123"
            assert result["email"] == "dev@example.com"
            assert result["email_verified"] is True
            assert result["name"] == "Development User"

    def test_verify_firebase_token_production_valid(self):
        """Test token verification in production mode with valid token"""
        with patch('app.auth.firebase_auth.FIREBASE_AUTH_EMULATOR_URL', None), \
             patch('app.auth.firebase_auth.jwt.decode') as mock_decode:

            # Mock successful JWT decoding
            mock_decode.return_value = {
                "sub": "user123",
                "email": "user@example.com",
                "email_verified": True,
                "name": "Test User"
            }

            result = verify_firebase_token("valid-token")

            assert result["uid"] == "user123"
            assert result["email"] == "user@example.com"
            mock_decode.assert_called_once()

    def test_verify_firebase_token_production_invalid(self):
        """Test token verification in production mode with invalid token"""
        with patch('app.auth.firebase_auth.FIREBASE_AUTH_EMULATOR_URL', None), \
             patch('app.auth.firebase_auth.jwt.decode') as mock_decode:

            # Mock JWT decoding failure
            mock_decode.side_effect = Exception("Invalid token")

            with pytest.raises(HTTPException) as exc_info:
                verify_firebase_token("invalid-token")

            assert exc_info.value.status_code == status.HTTP_401_UNAUTHORIZED

    def test_get_current_user_valid_token(self):
        """Test getting current user with valid token"""
        with patch('app.auth.firebase_auth.verify_firebase_token') as mock_verify:
            mock_verify.return_value = {
                "uid": "user123",
                "email": "user@example.com"
            }

            result = get_current_user("Bearer valid-token")

            assert result["uid"] == "user123"
            assert result["email"] == "user@example.com"

    def test_get_current_user_invalid_token_format(self):
        """Test getting current user with invalid token format"""
        with pytest.raises(HTTPException) as exc_info:
            get_current_user("InvalidFormat")

        assert exc_info.value.status_code == status.HTTP_401_UNAUTHORIZED

    def test_get_current_user_verification_failure(self):
        """Test getting current user with token verification failure"""
        with patch('app.auth.firebase_auth.verify_firebase_token') as mock_verify:
            mock_verify.side_effect = HTTPException(
                status_code=status.HTTP_401_UNAUTHORIZED,
                detail="Invalid token"
            )

            with pytest.raises(HTTPException) as exc_info:
                get_current_user("Bearer invalid-token")

            assert exc_info.value.status_code == status.HTTP_401_UNAUTHORIZED

    def test_get_optional_user_valid_token(self):
        """Test getting optional current user with valid token"""
        with patch('app.auth.firebase_auth.verify_firebase_token') as mock_verify:
            mock_verify.return_value = {
                "uid": "user123",
                "email": "user@example.com"
            }

            # Create mock credentials
            mock_credentials = Mock()
            mock_credentials.credentials = "valid-token"

            import asyncio
            result = asyncio.run(get_optional_user(mock_credentials))

            assert result["uid"] == "user123"
            assert result["email"] == "user@example.com"

    def test_get_optional_user_no_credentials(self):
        """Test getting optional current user with no credentials"""
        result = asyncio.run(get_optional_user(None))
        assert result is None

    def test_get_optional_user_invalid_token(self):
        """Test getting optional current user with invalid token"""
        with patch('app.auth.firebase_auth.verify_firebase_token') as mock_verify:
            mock_verify.side_effect = Exception("Invalid token")

            # Create mock credentials
            mock_credentials = Mock()
            mock_credentials.credentials = "invalid-token"

            result = asyncio.run(get_optional_user(mock_credentials))
            assert result is None