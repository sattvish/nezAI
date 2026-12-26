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