
from collections.abc import AsyncIterator
from typing import Protocol


class AIProvider(Protocol):
    """Common interface for all Nez AI model providers."""

    async def generate(self, message: str) -> str:
        """Generate a complete response from an AI model."""
        ...

    def generate_stream(self, message: str) -> AsyncIterator[str]:
        """Generate a response incrementally from an AI model."""
        ...
