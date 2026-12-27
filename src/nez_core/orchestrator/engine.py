
from collections.abc import AsyncIterator

from nez_core.orchestrator.models import AIRequest, AIResponse
from nez_core.providers import AIProvider, MockAIProvider


class OrchestratorEngine:
    """Coordinates requests between Nez and an AI provider."""

    def __init__(self, provider: AIProvider | None = None) -> None:
        self.provider = provider if provider is not None else MockAIProvider()

    async def process(self, request: AIRequest) -> AIResponse:
        """Process a request through the configured AI provider."""

        if not isinstance(request, AIRequest):
            raise TypeError("request must be an AIRequest instance.")

        response_content = await self.provider.generate(request.message)

        if not isinstance(response_content, str):
            raise ValueError("AI provider must return a string.")

        if not response_content.strip():
            raise ValueError("AI provider returned an empty response.")

        return AIResponse(
            request_id=request.request_id,
            content=response_content.strip(),
            success=True,
        )

    async def stream(self, request: AIRequest) -> AsyncIterator[str]:
        """Stream response chunks from the configured AI provider."""

        if not isinstance(request, AIRequest):
            raise TypeError("request must be an AIRequest instance.")

        received_content = False

        async for chunk in self.provider.generate_stream(request.message):
            if not isinstance(chunk, str):
                raise ValueError(
                    "AI provider must return string chunks."
                )

            if not chunk:
                continue

            received_content = True
            yield chunk

        if not received_content:
            raise ValueError(
                "AI provider returned an empty streaming response."
            )
