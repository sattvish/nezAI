from typing import Any

import httpx


class OllamaProviderError(Exception):
    """Base exception for Ollama provider errors."""


class OllamaUnavailableError(OllamaProviderError):
    """Raised when the Ollama service cannot be reached."""


class OllamaTimeoutError(OllamaProviderError):
    """Raised when Ollama takes too long to respond."""


class OllamaResponseError(OllamaProviderError):
    """Raised when Ollama returns an invalid response."""


class OllamaProvider:
    """AI provider that communicates with a local Ollama server."""

    def __init__(
        self,
        model: str,
        base_url: str = "http://127.0.0.1:11434",
        timeout: float = 120.0,
        client: httpx.AsyncClient | None = None,
        system_prompt: str | None = None,
        thinking: bool = False,
    ) -> None:

        if not model.strip():
            raise ValueError("Model name cannot be empty.")

        if timeout <= 0:
            raise ValueError("Timeout must be greater than zero.")

        if not base_url.strip():
            raise ValueError("Base URL cannot be empty.")

        self.model = model
        self.base_url = base_url.rstrip("/")
        self.timeout = timeout
        self._client = client
        self.system_prompt = system_prompt
        self.thinking = thinking

    async def generate(self, message: str) -> str:
        """Generate a response using the configured Ollama model."""

        if not message.strip():
            raise ValueError("Message cannot be empty.")

        messages = []

        if self.system_prompt:
            messages.append({
                "role": "system",
                "content": self.system_prompt,
            })

        messages.append({
            "role": "user",
            "content": message,
        })

        payload = {
            "model": self.model,
            "messages": messages,
            "stream": False,
            "think": self.thinking,
        }

        try:
            if self._client is not None:
                response = await self._client.post(
                    f"{self.base_url}/api/chat",
                    json=payload,
                )
            else:
                async with httpx.AsyncClient(
                    timeout=self.timeout
                ) as client:
                    response = await client.post(
                        f"{self.base_url}/api/chat",
                        json=payload,
                    )

        except httpx.ConnectError as exc:
            raise OllamaUnavailableError(
                "Could not connect to the Ollama service."
            ) from exc

        except httpx.TimeoutException as exc:
            raise OllamaTimeoutError(
                "Ollama request timed out."
            ) from exc

        except httpx.RequestError as exc:
            raise OllamaProviderError(
                f"Ollama request failed: {exc}"
            ) from exc

        try:
            response.raise_for_status()
        except httpx.HTTPStatusError as exc:
            raise OllamaProviderError(
                f"Ollama returned HTTP {exc.response.status_code}."
            ) from exc

        try:
            data: Any = response.json()
        except ValueError as exc:
            raise OllamaResponseError(
                "Ollama returned invalid JSON."
            ) from exc

        if not isinstance(data, dict):
            raise OllamaResponseError(
                "Ollama returned an unexpected response format."
            )

        response_message = data.get("message")

        if not isinstance(response_message, dict):
            raise OllamaResponseError(
                "Ollama response is missing the message object."
            )

        content = response_message.get("content")

        if not isinstance(content, str) or not content.strip():
            raise OllamaResponseError(
                "Ollama returned an empty or invalid response."
            )

        return content.strip()