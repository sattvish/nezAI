"""Chat request and response schemas."""

from pydantic import BaseModel, Field, field_validator


class ChatRequest(BaseModel):
    """Incoming chat message."""

    message: str = Field(
        min_length=1,
        max_length=10_000,
        description="The message sent to Nez.",
    )

    @field_validator("message")
    @classmethod
    def validate_message(cls, value: str) -> str:
        """Remove surrounding whitespace and reject empty messages."""
        value = value.strip()

        if not value:
            raise ValueError("Message cannot be empty.")

        return value


class ChatResponse(BaseModel):
    """AI response returned by Nez."""

    request_id: str
    content: str
    success: bool