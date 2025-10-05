"""
Firebase Authentication utilities for FastAPI
"""

from fastapi import Depends, HTTPException, status, Header
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from decouple import config
import httpx
import json
from typing import Optional, Dict, Any

security = HTTPBearer()

# Configuration
FIREBASE_PROJECT_ID = config("FIREBASE_PROJECT_ID", default="demo-no-project")
FIREBASE_AUTH_EMULATOR_URL = config("FIREBASE_AUTH_EMULATOR_URL", default="http://127.0.0.1:9099")


class FirebaseAuthError(Exception):
    """Custom exception for Firebase Auth errors"""
    pass


async def get_firebase_public_keys() -> Dict[str, Any]:
    """
    Get Firebase public keys for token verification.
    In emulator mode, we'll accept unsigned tokens for development.
    """
    if FIREBASE_AUTH_EMULATOR_URL:
        # In emulator mode, return empty keys (accepts unsigned tokens)
        return {}

    # In production, fetch from Firebase
    url = f"https://www.googleapis.com/robot/v1/metadata/x509/securetoken@system.gserviceaccount.com"
    async with httpx.AsyncClient() as client:
        response = await client.get(url)
        response.raise_for_status()
        return response.json()


async def verify_firebase_token(token: str) -> Dict[str, Any]:
    """
    Verify Firebase ID token
    For emulator: accepts any valid-looking token (development only)
    For production: proper JWT verification
    """
    if FIREBASE_AUTH_EMULATOR_URL:
        # Development mode with emulator - accept tokens for testing
        try:
            # Simple token validation for emulator
            if not token or len(token) < 10:
                raise FirebaseAuthError("Invalid token format")

            # In emulator mode, return a mock user payload
            return {
                "uid": "emulator-user-123",
                "email": "dev@example.com",
                "email_verified": True,
                "name": "Development User",
                "iat": 1234567890,
                "exp": 1234567890 + 3600,
                "aud": FIREBASE_PROJECT_ID,
                "iss": f"https://securetoken.google.com/{FIREBASE_PROJECT_ID}",
            }
        except Exception as e:
            raise FirebaseAuthError(f"Token verification failed: {str(e)}")

    else:
        # Production mode - implement proper JWT verification
        # This is a simplified version - in production you'd want proper JWT validation
        try:
            # TODO: Implement proper JWT verification with RS256
            # For now, this is a placeholder
            raise FirebaseAuthError("Production auth not implemented yet")
        except Exception as e:
            raise FirebaseAuthError(f"Token verification failed: {str(e)}")


async def get_current_user(credentials: HTTPAuthorizationCredentials = Depends(security)) -> Dict[str, Any]:
    """
    FastAPI dependency to get current authenticated user
    """
    try:
        token = credentials.credentials
        user_data = await verify_firebase_token(token)
        return user_data
    except FirebaseAuthError as e:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(e),
            headers={"WWW-Authenticate": "Bearer"},
        )
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Authentication failed",
            headers={"WWW-Authenticate": "Bearer"},
        )


# Optional dependency that doesn't raise exceptions
async def get_optional_user(authorization: Optional[str] = Header(None)) -> Optional[Dict[str, Any]]:
    """
    Optional user authentication - doesn't raise exceptions
    """
    if not authorization:
        return None

    try:
        # Extract token from "Bearer <token>" format
        if not authorization.startswith("Bearer "):
            return None

        token = authorization.split(" ")[1]
        return await verify_firebase_token(token)
    except:
        return None