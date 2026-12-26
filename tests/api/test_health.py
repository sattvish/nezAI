"""Tests for the health-check endpoint."""

import unittest

from fastapi.testclient import TestClient

from nez_core.api.main import create_api_app
from nez_core.app import NezApplication
from nez_core.config import AppConfig
from nez_core.orchestrator.engine import OrchestratorEngine
from nez_core.providers import MockAIProvider


class HealthEndpointTests(unittest.TestCase):
    def setUp(self) -> None:
        application = NezApplication(
            config=AppConfig(ai_provider="mock"),
            engine=OrchestratorEngine(provider=MockAIProvider()),
        )

        api = create_api_app(application=application)
        self.client = TestClient(api)

    def test_health_endpoint_returns_ok(self) -> None:
        response = self.client.get("/health")

        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            response.json(),
            {
                "status": "ok",
                "app_name": "Nez",
                "environment": "development",
                "ai_provider": "mock",
            },
        )