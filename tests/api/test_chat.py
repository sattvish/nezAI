"""Tests for the chat endpoint."""

import unittest

from fastapi.testclient import TestClient

from nez_core.api.main import create_api_app
from nez_core.app import NezApplication
from nez_core.config import AppConfig
from nez_core.orchestrator.engine import OrchestratorEngine
from nez_core.providers import MockAIProvider
from nez_core.providers.ollama import OllamaUnavailableError


class UnavailableProvider:
    """Test provider that simulates an unavailable Ollama service."""

    async def generate(self, message: str) -> str:
        raise OllamaUnavailableError("Ollama is unavailable.")


class ChatEndpointTests(unittest.TestCase):
    def setUp(self) -> None:
        application = NezApplication(
            config=AppConfig(ai_provider="mock"),
            engine=OrchestratorEngine(provider=MockAIProvider()),
        )

        api = create_api_app(application=application)
        self.client = TestClient(api)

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
        application = NezApplication(
            config=AppConfig(ai_provider="ollama"),
            engine=OrchestratorEngine(provider=UnavailableProvider()),
        )

        api = create_api_app(application=application)
        client = TestClient(api)

        response = client.post(
            "/api/v1/chat",
            json={"message": "Hello Nez"},
        )

        self.assertEqual(response.status_code, 503)
        self.assertEqual(
            response.json()["detail"],
            "The local AI provider is unavailable.",
        )