"""Chat endpoint."""

from fastapi import APIRouter, Depends, HTTPException, status

from nez_core.api.dependencies import get_nez_application
from nez_core.api.schemas.chat import ChatRequest, ChatResponse
from nez_core.app import NezApplication
from nez_core.orchestrator.models import AIRequest
from nez_core.providers.ollama import (
    OllamaProviderError,
    OllamaTimeoutError,
    OllamaUnavailableError,
)

router = APIRouter(
    prefix="/api/v1",
    tags=["Chat"],
)


@router.post(
    "/chat",
    response_model=ChatResponse,
)
async def send_message(
    payload: ChatRequest,
    application: NezApplication = Depends(get_nez_application),
) -> ChatResponse:
    """Send a message through the existing Nez orchestration engine."""
    request = AIRequest(message=payload.message)

    try:
        response = await application.engine.process(request)

    except OllamaUnavailableError as exc:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="The local AI provider is unavailable.",
        ) from exc

    except OllamaTimeoutError as exc:
        raise HTTPException(
            status_code=status.HTTP_504_GATEWAY_TIMEOUT,
            detail="The AI provider took too long to respond.",
        ) from exc

    except OllamaProviderError as exc:
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="The AI provider returned an error.",
        ) from exc

    return ChatResponse(
        request_id=response.request_id,
        content=response.content,
        success=response.success,
    )