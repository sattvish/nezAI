
from collections.abc import AsyncIterator


class MockAIProvider:
    """Simulated AI provider for development and testing."""

    async def generate(self, message: str) -> str:
        """Generate a simulated AI response."""

        if not message.strip():
            raise ValueError("Message cannot be empty.")

        return f"Mock AI response: I received your message: {message}"

    async def generate_stream(
        self,
        message: str,
    ) -> AsyncIterator[str]:
        """Yield a simulated response in incremental chunks."""

        if not message.strip():
            raise ValueError("Message cannot be empty.")

        response = (
            f"Mock AI response: I received your message: {message}"
        )

        chunk_size = 8

        for index in range(0, len(response), chunk_size):
            yield response[index:index + chunk_size]
