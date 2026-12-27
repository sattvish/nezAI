
import json
import unittest

import httpx

from nez_core.providers.ollama import (
    OllamaProvider,
    OllamaProviderError,
    OllamaResponseError,
    OllamaTimeoutError,
    OllamaUnavailableError,
)


class TestOllamaProvider(unittest.IsolatedAsyncioTestCase):

    async def test_generate_returns_response(self):
        async def handler(request):
            return httpx.Response(
                200,
                json={
                    "message": {
                        "role": "assistant",
                        "content": "Hello from Nez",
                    }
                },
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            result = await provider.generate("Hello")
        finally:
            await client.aclose()

        self.assertEqual(result, "Hello from Nez")

    async def test_generate_rejects_empty_message(self):
        provider = OllamaProvider(model="test-model")

        with self.assertRaises(ValueError):
            await provider.generate("")

    async def test_generate_rejects_whitespace_message(self):
        provider = OllamaProvider(model="test-model")

        with self.assertRaises(ValueError):
            await provider.generate("   ")

    async def test_generate_rejects_invalid_response(self):
        async def handler(request):
            return httpx.Response(
                200,
                json={"unexpected": "response"},
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            with self.assertRaises(OllamaResponseError):
                await provider.generate("Hello")
        finally:
            await client.aclose()

    async def test_generate_handles_server_error(self):
        async def handler(request):
            return httpx.Response(
                500,
                json={"error": "Internal server error"},
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            with self.assertRaises(OllamaProviderError):
                await provider.generate("Hello")
        finally:
            await client.aclose()

    async def test_generate_handles_connection_error(self):
        async def handler(request):
            raise httpx.ConnectError("Connection refused")

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            with self.assertRaises(OllamaUnavailableError):
                await provider.generate("Hello")
        finally:
            await client.aclose()

    async def test_generate_handles_timeout(self):
        async def handler(request):
            raise httpx.ReadTimeout("Request timed out")

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            with self.assertRaises(OllamaTimeoutError):
                await provider.generate("Hello")
        finally:
            await client.aclose()

    async def test_provider_uses_configured_model_and_url(self):
        provider = OllamaProvider(
            model="qwen3.5:2b",
            base_url="http://localhost:11434/",
            timeout=60.0,
        )

        self.assertEqual(provider.model, "qwen3.5:2b")
        self.assertEqual(
            provider.base_url,
            "http://localhost:11434",
        )
        self.assertEqual(provider.timeout, 60.0)

    async def test_provider_rejects_invalid_timeout(self):
        with self.assertRaises(ValueError):
            OllamaProvider(
                model="test-model",
                timeout=0,
            )

    async def test_generate_sends_system_prompt(self):
        captured = {}

        async def handler(request):
            captured.update(json.loads(request.content))

            return httpx.Response(
                200,
                json={
                    "message": {
                        "role": "assistant",
                        "content": "Hello from Nez",
                    }
                },
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            system_prompt="You are Nez.",
            client=client,
        )

        try:
            await provider.generate("Hello")
        finally:
            await client.aclose()

        self.assertEqual(
            captured["messages"][0],
            {
                "role": "system",
                "content": "You are Nez.",
            },
        )
        self.assertEqual(
            captured["messages"][1],
            {
                "role": "user",
                "content": "Hello",
            },
        )

    async def test_generate_disables_thinking_by_default(self):
        captured = {}

        async def handler(request):
            captured.update(json.loads(request.content))

            return httpx.Response(
                200,
                json={
                    "message": {
                        "role": "assistant",
                        "content": "Hello",
                    }
                },
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            await provider.generate("Hello")
        finally:
            await client.aclose()

        self.assertFalse(captured["think"])

    async def test_generate_stream_sends_streaming_request(self):
        captured = {}

        async def handler(request):
            captured.update(json.loads(request.content))

            return httpx.Response(
                200,
                content=(
                    b'{"message":{"role":"assistant","content":"Hello"}}\n'
                    b'{"message":{"role":"assistant","content":" Nez"}}\n'
                    b'{"message":{"role":"assistant","content":""},"done":true}\n'
                ),
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            chunks = [
                chunk
                async for chunk in provider.generate_stream("Hello")
            ]
        finally:
            await client.aclose()

        self.assertEqual(chunks, ["Hello", " Nez"])
        self.assertTrue(captured["stream"])
        self.assertEqual(captured["model"], "test-model")

    async def test_generate_stream_preserves_chunk_whitespace(self):
        async def handler(request):
            return httpx.Response(
                200,
                content=(
                    b'{"message":{"role":"assistant","content":"Hello"}}\n'
                    b'{"message":{"role":"assistant","content":" "}}\n'
                    b'{"message":{"role":"assistant","content":"world"}}\n'
                ),
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            chunks = [
                chunk
                async for chunk in provider.generate_stream("Hello")
            ]
        finally:
            await client.aclose()

        self.assertEqual(chunks, ["Hello", " ", "world"])

    async def test_generate_stream_rejects_empty_message(self):
        provider = OllamaProvider(model="test-model")

        with self.assertRaises(ValueError):
            async for _ in provider.generate_stream(" "):
                pass

    async def test_generate_stream_rejects_invalid_json(self):
        async def handler(request):
            return httpx.Response(
                200,
                content=b"not-json\n",
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            with self.assertRaises(OllamaResponseError):
                async for _ in provider.generate_stream("Hello"):
                    pass
        finally:
            await client.aclose()

    async def test_generate_stream_rejects_empty_response(self):
        async def handler(request):
            return httpx.Response(
                200,
                content=(
                    b'{"message":{"role":"assistant","content":""},"done":true}\n'
                ),
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            with self.assertRaises(OllamaResponseError):
                async for _ in provider.generate_stream("Hello"):
                    pass
        finally:
            await client.aclose()

    async def test_generate_stream_handles_server_error(self):
        async def handler(request):
            return httpx.Response(
                500,
                json={"error": "Internal server error"},
            )

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            with self.assertRaises(OllamaProviderError):
                async for _ in provider.generate_stream("Hello"):
                    pass
        finally:
            await client.aclose()

    async def test_generate_stream_handles_connection_error(self):
        async def handler(request):
            raise httpx.ConnectError("Connection refused")

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            with self.assertRaises(OllamaUnavailableError):
                async for _ in provider.generate_stream("Hello"):
                    pass
        finally:
            await client.aclose()

    async def test_generate_stream_handles_timeout(self):
        async def handler(request):
            raise httpx.ReadTimeout("Request timed out")

        client = httpx.AsyncClient(
            transport=httpx.MockTransport(handler)
        )
        provider = OllamaProvider(
            model="test-model",
            client=client,
        )

        try:
            with self.assertRaises(OllamaTimeoutError):
                async for _ in provider.generate_stream("Hello"):
                    pass
        finally:
            await client.aclose()


if __name__ == "__main__":
    unittest.main()
