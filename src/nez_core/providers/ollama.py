
from typing import Any, AsyncIterator
import json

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

    def _build_payload(self, message: str, stream: bool) -> dict:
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

        return {
            "model": self.model,
            "messages": messages,
            "stream": stream,
            "think": self.thinking,
        }

    async def generate(self, message: str) -> str:
        """Generate a complete response using Ollama."""

        if not message.strip():
            raise ValueError("Message cannot be empty.")

        payload = self._build_payload(message, stream=False)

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

    async def generate_stream(
        self,
        message: str,
    ) -> AsyncIterator[str]:
        """Yield response text chunks as Ollama generates them."""

        if not message.strip():
            raise ValueError("Message cannot be empty.")

        payload = self._build_payload(message, stream=True)
        url = f"{self.base_url}/api/chat"

        try:
            if self._client is not None:
                async with self._client.stream(
                    "POST",
                    url,
                    json=payload,
                ) as response:
                    async for chunk in self._read_stream(response):
                        yield chunk
            else:
                async with httpx.AsyncClient(
                    timeout=self.timeout
                ) as client:
                    async with client.stream(
                        "POST",
                        url,
                        json=payload,
                    ) as response:
                        async for chunk in self._read_stream(response):
                            yield chunk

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

        except httpx.HTTPStatusError as exc:
            raise OllamaProviderError(
                f"Ollama returned HTTP {exc.response.status_code}."
            ) from exc

    async def _read_stream(
        self,
        response: httpx.Response,
    ) -> AsyncIterator[str]:
        """Parse Ollama's newline-delimited JSON response."""

        response.raise_for_status()

        received_content = False

        async for line in response.aiter_lines():
            if not line.strip():
                continue

            try:
                data: Any = json.loads(line)
            except json.JSONDecodeError as exc:
                raise OllamaResponseError(
                    "Ollama returned invalid streaming JSON."
                ) from exc

            if not isinstance(data, dict):
                raise OllamaResponseError(
                    "Ollama returned an unexpected streaming response."
                )

            if isinstance(data.get("error"), str):
                raise OllamaProviderError(data["error"])

            response_message = data.get("message")

            if not isinstance(response_message, dict):
                raise OllamaResponseError(
                    "Ollama stream is missing the message object."
                )

            content = response_message.get("content")

            if not isinstance(content, str):
                raise OllamaResponseError(
                    "Ollama stream contains invalid message content."
                )

            if content:
                received_content = True
                yield content

        if not received_content:
            raise OllamaResponseError(
                "Ollama returned an empty or invalid response."
            )
