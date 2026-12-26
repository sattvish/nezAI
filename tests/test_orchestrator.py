import unittest

from nez_core.orchestrator.engine import OrchestratorEngine
from nez_core.orchestrator.models import AIRequest
from nez_core.providers import MockAIProvider


class TestOrchestratorEngine(unittest.IsolatedAsyncioTestCase):

    async def asyncSetUp(self):
        self.provider = MockAIProvider()
        self.engine = OrchestratorEngine(provider=self.provider)

    async def test_process_returns_ai_response(self):
        request = AIRequest(message="Hello Nez")

        response = await self.engine.process(request)

        self.assertEqual(response.request_id, request.request_id)
        self.assertEqual(
            response.content,
            "Mock AI response: I received your message: Hello Nez",
        )
        self.assertTrue(response.success)

    async def test_engine_uses_default_mock_provider(self):
        engine = OrchestratorEngine()

        response = await engine.process(
            AIRequest(message="Test default provider")
        )

        self.assertIn("Test default provider", response.content)

    async def test_process_rejects_invalid_request(self):
        with self.assertRaises(TypeError):
            await self.engine.process("Hello Nez")

    async def test_process_rejects_empty_provider_response(self):
        class EmptyProvider:
            async def generate(self, message):
                return ""

        engine = OrchestratorEngine(provider=EmptyProvider())

        with self.assertRaises(ValueError):
            await engine.process(AIRequest(message="Hello Nez"))

    async def test_process_rejects_non_string_provider_response(self):
        class InvalidProvider:
            async def generate(self, message):
                return None

        engine = OrchestratorEngine(provider=InvalidProvider())

        with self.assertRaises(ValueError):
            await engine.process(AIRequest(message="Hello Nez"))


if __name__ == "__main__":
    unittest.main()