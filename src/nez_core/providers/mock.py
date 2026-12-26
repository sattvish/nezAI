
class MockAIProvider:
    """Simulated AI provider for development and testing."""

    async def generate(self, message: str) -> str:
        """Generate a simulated AI response."""

        if not message.strip():
            raise ValueError("Message cannot be empty.")

        return f"Mock AI response: I received your message: {message}"
