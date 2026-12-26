"""Health-check response schema."""

from typing import Literal

from pydantic import BaseModel


class HealthResponse(BaseModel):
    """Describes the API's readiness and application configuration."""

    status: Literal["ok"]
    app_name: str
    environment: str
    ai_provider: str