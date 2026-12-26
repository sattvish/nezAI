import unittest

from nez_core.providers import MockAIProvider


class TestMockAIProvider(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self) -> None:
        self.provider = MockAIProvider()

    async def test_generate_returns_response(self) -> None:
        response = await self.provider.generate("Hello Nez")

        self.assertEqual(
            response,
            "Mock AI response: I received your message: Hello Nez",
        )

    async def test_generate_rejects_empty_message(self) -> None:
        with self.assertRaises(ValueError):
            await self.provider.generate("")

    async def test_generate_rejects_whitespace_message(self) -> None:
        with self.assertRaises(ValueError):
            await self.provider.generate("   ")


if __name__ == "__main__":
    unittest.main()