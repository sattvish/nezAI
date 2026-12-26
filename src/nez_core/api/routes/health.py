"""Health-check endpoint."""

from typing import Literal

from fastapi import APIRouter, Depends

from nez_core.api.dependencies import get_nez_application
from nez_core.api.schemas.health import HealthResponse
from nez_core.app import NezApplication

router = APIRouter(tags=["Health"])


@router.get("/health", response_model=HealthResponse)
async def health_check(
    application: NezApplication = Depends(get_nez_application),
) -> HealthResponse:
    """Return the API process and application configuration status."""
    return HealthResponse(
        status="ok",
        app_name=application.config.app_name,
        environment=application.config.environment,
        ai_provider=application.config.ai_provider,
    )