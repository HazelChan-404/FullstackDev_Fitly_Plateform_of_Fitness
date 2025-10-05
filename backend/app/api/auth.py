"""
Authentication API routes
"""

from fastapi import APIRouter, Depends
from app.auth.firebase_auth import get_current_user, get_optional_user
from typing import Dict, Any, Optional

router = APIRouter(prefix="/auth", tags=["authentication"])


@router.get("/me")
async def get_current_user_info(current_user: Dict[str, Any] = Depends(get_current_user)):
    """
    Get current authenticated user information
    """
    return {
        "user": current_user,
        "status": "authenticated",
    }


@router.get("/me/optional")
async def get_optional_user_info(current_user: Optional[Dict[str, Any]] = Depends(get_optional_user)):
    """
    Get user information (optional authentication)
    """
    if current_user:
        return {
            "user": current_user,
            "status": "authenticated",
        }
    else:
        return {
            "user": None,
            "status": "anonymous",
        }


@router.post("/logout")
async def logout(current_user: Dict[str, Any] = Depends(get_current_user)):
    """
    Logout endpoint (placeholder - Firebase auth tokens are managed client-side)
    """
    return {
        "message": "Successfully logged out",
        "status": "success",
    }