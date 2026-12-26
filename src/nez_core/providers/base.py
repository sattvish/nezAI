
from typing import Protocol


class AIProvider(Protocol):
    """Common interface for all Nez AI model providers."""

    async def generate(self, message: str) -> str:
        """Generate a response from an AI model."""
        ...
