"""Dependencies shared by API routes."""

from fastapi import Request

from nez_core.app import NezApplication


def get_nez_application(request: Request) -> NezApplication:
    """Return the Nez application attached to the FastAPI instance."""
    return request.app.state.nez_application