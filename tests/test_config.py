import unittest
from unittest.mock import patch

from nez_core.config import AppConfig, DEFAULT_SYSTEM_PROMPT


class TestAppConfig(unittest.TestCase):

    def test_default_configuration(self):
        with patch.dict("os.environ", {}, clear=True):
            config = AppConfig.from_environment()

        self.assertEqual(config.app_name, "Nez")
        self.assertEqual(config.environment, "development")
        self.assertEqual(config.log_level, "INFO")
        self.assertEqual(config.ai_provider, "ollama")
        self.assertEqual(config.ollama_model, "qwen3.5:2b")
        self.assertFalse(config.ollama_thinking)
        self.assertEqual(config.system_prompt, DEFAULT_SYSTEM_PROMPT)

    def test_default_system_prompt_identifies_sattvish_as_creator(self):
        self.assertIn("created by Sattvish", DEFAULT_SYSTEM_PROMPT)

    def test_custom_environment_configuration(self):
        env = {
            "NEZ_APP_NAME": "Nez AI",
            "NEZ_ENVIRONMENT": "production",
            "NEZ_LOG_LEVEL": "DEBUG",
            "NEZ_AI_PROVIDER": "mock",
            "NEZ_OLLAMA_MODEL": "custom-model",
            "NEZ_OLLAMA_TIMEOUT": "60",
            "NEZ_OLLAMA_THINKING": "true",
        }

        with patch.dict("os.environ", env, clear=True):
            config = AppConfig.from_environment()

        self.assertEqual(config.app_name, "Nez AI")
        self.assertEqual(config.environment, "production")
        self.assertEqual(config.log_level, "DEBUG")
        self.assertEqual(config.ai_provider, "mock")
        self.assertEqual(config.ollama_model, "custom-model")
        self.assertEqual(config.ollama_timeout, 60.0)
        self.assertTrue(config.ollama_thinking)

    def test_empty_app_name_raises_error(self):
        with patch.dict(
            "os.environ", {"NEZ_APP_NAME": " "}, clear=True
        ):
            with self.assertRaises(ValueError):
                AppConfig.from_environment()

    def test_invalid_log_level_raises_error(self):
        with patch.dict(
            "os.environ", {"NEZ_LOG_LEVEL": "INVALID"}, clear=True
        ):
            with self.assertRaises(ValueError):
                AppConfig.from_environment()

    def test_invalid_provider_raises_error(self):
        with patch.dict(
            "os.environ", {"NEZ_AI_PROVIDER": "unknown"}, clear=True
        ):
            with self.assertRaises(ValueError):
                AppConfig.from_environment()

    def test_empty_model_raises_error(self):
        with patch.dict(
            "os.environ", {"NEZ_OLLAMA_MODEL": " "}, clear=True
        ):
            with self.assertRaises(ValueError):
                AppConfig.from_environment()

    def test_invalid_timeout_raises_error(self):
        with patch.dict(
            "os.environ", {"NEZ_OLLAMA_TIMEOUT": "abc"}, clear=True
        ):
            with self.assertRaises(ValueError):
                AppConfig.from_environment()

    def test_non_positive_timeout_raises_error(self):
        with patch.dict(
            "os.environ", {"NEZ_OLLAMA_TIMEOUT": "0"}, clear=True
        ):
            with self.assertRaises(ValueError):
                AppConfig.from_environment()

    def test_invalid_thinking_setting_raises_error(self):
        with patch.dict(
            "os.environ",
            {"NEZ_OLLAMA_THINKING": "maybe"},
            clear=True,
        ):
            with self.assertRaises(ValueError):
                AppConfig.from_environment()


if __name__ == "__main__":
    unittest.main()