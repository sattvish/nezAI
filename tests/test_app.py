
import unittest
from unittest.mock import patch

from nez_core.app import create_app, main
from nez_core.config import AppConfig
from nez_core.providers import MockAIProvider, OllamaProvider


class TestNezApp(unittest.TestCase):

    @patch("nez_core.app.get_logger")
    @patch("nez_core.app.configure_logging")
    @patch("nez_core.app.AppConfig.from_environment")
    def test_create_app_uses_ollama(
        self,
        mock_config,
        mock_logging,
        mock_logger,
    ):
        config = AppConfig(ai_provider="ollama")
        mock_config.return_value = config

        app = create_app()

        self.assertIsInstance(
            app.engine.provider,
            OllamaProvider,
        )
        self.assertEqual(app.config.ai_provider, "ollama")

    @patch("nez_core.app.get_logger")
    @patch("nez_core.app.configure_logging")
    @patch("nez_core.app.AppConfig.from_environment")
    def test_create_app_uses_mock(
        self,
        mock_config,
        mock_logging,
        mock_logger,
    ):
        config = AppConfig(ai_provider="mock")
        mock_config.return_value = config

        app = create_app()

        self.assertIsInstance(
            app.engine.provider,
            MockAIProvider,
        )

    @patch("nez_core.app.get_logger")
    @patch("nez_core.app.configure_logging")
    @patch("nez_core.app.AppConfig.from_environment")
    def test_create_app_logs_initialization(
        self,
        mock_config,
        mock_logging,
        mock_logger,
    ):
        config = AppConfig(ai_provider="ollama")
        mock_config.return_value = config

        create_app()

        mock_logging.assert_called_once_with(config)

        mock_logger.return_value.info.assert_any_call(
            "%s application initialized",
            config.app_name,
        )

    @patch("nez_core.app.create_app")
    @patch("nez_core.app.get_logger")
    def test_main_initializes_application(
        self,
        mock_logger,
        mock_create_app,
    ):
        main()

        mock_create_app.assert_called_once()

        mock_logger.return_value.info.assert_called_once_with(
            "Nez AI engine is ready."
        )


if __name__ == "__main__":
    unittest.main()
