"""FastAPI application entry point."""

from fastapi import FastAPI

from nez_core.api.routes import chat, health
from nez_core.app import NezApplication, create_app


def create_api_app(
    application: NezApplication | None = None,
) -> FastAPI:
    """Create the Nez HTTP API application.

    An existing NezApplication can be supplied for testing.
    Otherwise, the standard application is initialized.
    """
    nez_application = application or create_app()

    api = FastAPI(
        title="Nez API",
        description="Local HTTP API for the Nez AI assistant.",
        version="0.1.0",
    )

    api.state.nez_application = nez_application

    api.include_router(health.router)
    api.include_router(chat.router)

    return api


app = create_api_app()