
"""Chat endpoints, including incremental response streaming."""

import asyncio
import json
from collections.abc import AsyncIterator

from fastapi import APIRouter, Depends, HTTPException, status
from fastapi.responses import StreamingResponse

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


def _provider_http_exception(exc: Exception) -> HTTPException:
    """Convert provider failures into appropriate HTTP errors."""

    if isinstance(exc, OllamaUnavailableError):
        return HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="The local AI provider is unavailable.",
        )

    if isinstance(exc, OllamaTimeoutError):
        return HTTPException(
            status_code=status.HTTP_504_GATEWAY_TIMEOUT,
            detail="The AI provider took too long to respond.",
        )

    return HTTPException(
        status_code=status.HTTP_502_BAD_GATEWAY,
        detail="The AI provider returned an error.",
    )


def _sse_event(event: str, data: dict) -> str:
    """Serialize one Server-Sent Event."""

    return (
        f"event: {event}\n"
        f"data: {json.dumps(data, ensure_ascii=False)}\n\n"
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
        raise _provider_http_exception(exc) from exc

    except OllamaTimeoutError as exc:
        raise _provider_http_exception(exc) from exc

    except OllamaProviderError as exc:
        raise _provider_http_exception(exc) from exc

    return ChatResponse(
        request_id=response.request_id,
        content=response.content,
        success=response.success,
    )


@router.post("/chat/stream")
async def stream_message(
    payload: ChatRequest,
    application: NezApplication = Depends(get_nez_application),
) -> StreamingResponse:
    """Stream an AI response using Server-Sent Events."""

    request = AIRequest(message=payload.message)
    stream = application.engine.stream(request)

    # Obtain the first chunk before returning the HTTP response.
    # This allows immediate provider failures to use HTTP status codes.
    try:
        first_chunk = await anext(stream)

    except OllamaUnavailableError as exc:
        await stream.aclose()
        raise _provider_http_exception(exc) from exc

    except OllamaTimeoutError as exc:
        await stream.aclose()
        raise _provider_http_exception(exc) from exc

    except OllamaProviderError as exc:
        await stream.aclose()
        raise _provider_http_exception(exc) from exc

    except ValueError as exc:
        await stream.aclose()
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail="The AI provider returned an invalid response.",
        ) from exc

    except Exception:
        await stream.aclose()
        raise

    async def event_generator() -> AsyncIterator[str]:
        """Yield SSE events and release the provider stream."""

        try:
            yield _sse_event(
                "start",
                {"request_id": str(request.request_id)},
            )

            yield _sse_event(
                "token",
                {"content": first_chunk},
            )

            async for chunk in stream:
                yield _sse_event(
                    "token",
                    {"content": chunk},
                )

            yield _sse_event(
                "complete",
                {
                    "request_id": str(request.request_id),
                    "success": True,
                },
            )

        except asyncio.CancelledError:
            raise

        except Exception:
            # HTTP headers have already been sent. Report the failure
            # through SSE rather than attempting to change the status.
            yield _sse_event(
                "error",
                {
                    "message": "The AI response was interrupted.",
                },
            )

        finally:
            await stream.aclose()

    return StreamingResponse(
        event_generator(),
        media_type="text/event-stream",
        headers={
            "Cache-Control": "no-cache",
            "X-Accel-Buffering": "no",
            "Connection": "keep-alive",
        },
    )
