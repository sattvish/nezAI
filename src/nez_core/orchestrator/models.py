
from dataclasses import dataclass, field
from uuid import uuid4


@dataclass(frozen=True, slots=True)
class AIRequest:
    """Represents a request submitted to the Nez AI engine."""

    message: str
    request_id: str = field(
        default_factory=lambda: str(uuid4())
    )

    def __post_init__(self) -> None:
        if not self.message.strip():
            raise ValueError("Request message cannot be empty.")


@dataclass(frozen=True, slots=True)
class AIResponse:
    """Represents a response returned by the Nez AI engine."""

    request_id: str
    content: str
    success: bool = True
