
"""Tests for the chat endpoints."""

import json
import unittest

from fastapi.testclient import TestClient

from nez_core.api.main import create_api_app
from nez_core.app import NezApplication
from nez_core.config import AppConfig
from nez_core.orchestrator.engine import OrchestratorEngine
from nez_core.providers import MockAIProvider
from nez_core.providers.ollama import (
    OllamaProviderError,
    OllamaTimeoutError,
    OllamaUnavailableError,
)


class UnavailableProvider:
    """Provider that simulates an unavailable Ollama service."""

    async def generate(self, message: str) -> str:
        raise OllamaUnavailableError("Ollama is unavailable.")

    async def generate_stream(self, message: str):
        raise OllamaUnavailableError("Ollama is unavailable.")
        yield ""


class TimeoutProvider:
    """Provider that simulates an Ollama timeout."""

    async def generate(self, message: str) -> str:
        raise OllamaTimeoutError("Ollama timed out.")

    async def generate_stream(self, message: str):
        raise OllamaTimeoutError("Ollama timed out.")
        yield ""


class InterruptedStreamProvider:
    """Provider that fails after producing an initial chunk."""

    async def generate(self, message: str) -> str:
        return "Complete response"

    async def generate_stream(self, message: str):
        yield "Initial "
        raise OllamaProviderError("Simulated stream failure.")


class ChatEndpointTests(unittest.TestCase):

    def setUp(self) -> None:
        application = NezApplication(
            config=AppConfig(ai_provider="mock"),
            engine=OrchestratorEngine(provider=MockAIProvider()),
        )

        api = create_api_app(application=application)
        self.client = TestClient(api)

    def _create_client(self, provider) -> TestClient:
        application = NezApplication(
            config=AppConfig(ai_provider="ollama"),
            engine=OrchestratorEngine(provider=provider),
        )

        return TestClient(create_api_app(application=application))

    def _parse_sse_events(self, response_text: str):
        """Parse the SSE frames returned by the test client."""

        events = []

        for frame in response_text.split("\n\n"):
            if not frame.strip():
                continue

            event_name = None
            event_data = None

            for line in frame.splitlines():
                if line.startswith("event: "):
                    event_name = line[7:]

                elif line.startswith("data: "):
                    event_data = json.loads(line[6:])

            if event_name and event_data is not None:
                events.append((event_name, event_data))

        return events

    def test_chat_endpoint_returns_ai_response(self) -> None:
        response = self.client.post(
            "/api/v1/chat",
            json={"message": "Hello Nez"},
        )

        self.assertEqual(response.status_code, 200)

        data = response.json()

        self.assertTrue(data["success"])
        self.assertIsInstance(data["request_id"], str)
        self.assertTrue(data["request_id"])
        self.assertEqual(
            data["content"],
            "Mock AI response: I received your message: Hello Nez",
        )

    def test_chat_endpoint_rejects_empty_message(self) -> None:
        response = self.client.post(
            "/api/v1/chat",
            json={"message": ""},
        )

        self.assertEqual(response.status_code, 422)

    def test_chat_endpoint_rejects_whitespace_message(self) -> None:
        response = self.client.post(
            "/api/v1/chat",
            json={"message": "   "},
        )

        self.assertEqual(response.status_code, 422)

    def test_chat_endpoint_rejects_missing_message(self) -> None:
        response = self.client.post(
            "/api/v1/chat",
            json={},
        )

        self.assertEqual(response.status_code, 422)

    def test_chat_endpoint_handles_unavailable_provider(self) -> None:
        client = self._create_client(UnavailableProvider())

        response = client.post(
            "/api/v1/chat",
            json={"message": "Hello Nez"},
        )

        self.assertEqual(response.status_code, 503)
        self.assertEqual(
            response.json()["detail"],
            "The local AI provider is unavailable.",
        )

    def test_stream_endpoint_returns_sse_response(self) -> None:
        response = self.client.post(
            "/api/v1/chat/stream",
            json={"message": "Hello Nez"},
        )

        self.assertEqual(response.status_code, 200)
        self.assertIn(
            "text/event-stream",
            response.headers["content-type"],
        )

        events = self._parse_sse_events(response.text)

        event_names = [name for name, _ in events]

        self.assertEqual(
            event_names,
            [
                "start",
                "token",
                "token",
                "token",
                "token",
                "token",
                "token",
                "token",
                "complete",
            ],
        )

        self.assertTrue(events[0][1]["request_id"])

        content = "".join(
            data["content"]
            for name, data in events
            if name == "token"
        )

        self.assertEqual(
            content,
            "Mock AI response: I received your message: Hello Nez",
        )

        self.assertTrue(events[-1][1]["success"])

    def test_stream_endpoint_rejects_empty_message(self) -> None:
        response = self.client.post(
            "/api/v1/chat/stream",
            json={"message": ""},
        )

        self.assertEqual(response.status_code, 422)

    def test_stream_endpoint_handles_unavailable_provider(self) -> None:
        client = self._create_client(UnavailableProvider())

        response = client.post(
            "/api/v1/chat/stream",
            json={"message": "Hello Nez"},
        )

        self.assertEqual(response.status_code, 503)
        self.assertEqual(
            response.json()["detail"],
            "The local AI provider is unavailable.",
        )

    def test_stream_endpoint_handles_timeout(self) -> None:
        client = self._create_client(TimeoutProvider())

        response = client.post(
            "/api/v1/chat/stream",
            json={"message": "Hello Nez"},
        )

        self.assertEqual(response.status_code, 504)

    def test_stream_endpoint_reports_errors_after_start(self) -> None:
        client = self._create_client(InterruptedStreamProvider())

        response = client.post(
            "/api/v1/chat/stream",
            json={"message": "Hello Nez"},
        )

        self.assertEqual(response.status_code, 200)

        events = self._parse_sse_events(response.text)
        event_names = [name for name, _ in events]

        self.assertEqual(
            event_names,
            ["start", "token", "error"],
        )

        self.assertEqual(
            events[1][1]["content"],
            "Initial ",
        )

        self.assertEqual(
            events[2][1]["message"],
            "The AI response was interrupted.",
        )


if __name__ == "__main__":
    unittest.main()
