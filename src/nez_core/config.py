import os
from dataclasses import dataclass


DEFAULT_SYSTEM_PROMPT = (
    "You are Nez, a local AI assistant created by Sattvish. "
    "You help with daily tasks, learning, problem-solving, "
    "planning, and software development. "
    "Be clear, practical, honest, and conversational. "
    "Do not claim to have performed actions you have not performed. "
    "If you are uncertain, say so."
)


@dataclass(frozen=True, slots=True)
class AppConfig:
    """Central configuration for the Nez application."""

    app_name: str = "Nez"
    environment: str = "development"
    log_level: str = "INFO"

    ai_provider: str = "ollama"
    ollama_model: str = "qwen3.5:2b"
    ollama_base_url: str = "http://127.0.0.1:11434"
    ollama_timeout: float = 120.0
    ollama_thinking: bool = False

    system_prompt: str = DEFAULT_SYSTEM_PROMPT

    @classmethod
    def from_environment(cls) -> "AppConfig":
        """Create application configuration from environment variables."""

        app_name = os.getenv("NEZ_APP_NAME", "Nez").strip()
        environment = os.getenv(
            "NEZ_ENVIRONMENT", "development"
        ).strip().lower()
        log_level = os.getenv("NEZ_LOG_LEVEL", "INFO").strip().upper()

        ai_provider = os.getenv(
            "NEZ_AI_PROVIDER", "ollama"
        ).strip().lower()

        ollama_model = os.getenv(
            "NEZ_OLLAMA_MODEL", "qwen3.5:2b"
        ).strip()

        ollama_base_url = os.getenv(
            "NEZ_OLLAMA_BASE_URL",
            "http://127.0.0.1:11434",
        ).strip().rstrip("/")

        timeout_value = os.getenv("NEZ_OLLAMA_TIMEOUT", "120")

        thinking_value = os.getenv(
            "NEZ_OLLAMA_THINKING", "false"
        ).strip().lower()

        system_prompt = os.getenv(
            "NEZ_SYSTEM_PROMPT", DEFAULT_SYSTEM_PROMPT
        ).strip()

        if not app_name:
            raise ValueError("NEZ_APP_NAME cannot be empty.")

        if not environment:
            raise ValueError("NEZ_ENVIRONMENT cannot be empty.")

        valid_log_levels = {
            "DEBUG", "INFO", "WARNING", "ERROR", "CRITICAL"
        }

        if log_level not in valid_log_levels:
            raise ValueError(f"Invalid log level: {log_level}")

        if ai_provider not in {"ollama", "mock"}:
            raise ValueError(
                "NEZ_AI_PROVIDER must be either 'ollama' or 'mock'."
            )

        if not ollama_model:
            raise ValueError("NEZ_OLLAMA_MODEL cannot be empty.")

        if not ollama_base_url:
            raise ValueError("NEZ_OLLAMA_BASE_URL cannot be empty.")

        try:
            ollama_timeout = float(timeout_value)
        except ValueError as exc:
            raise ValueError(
                "NEZ_OLLAMA_TIMEOUT must be a number."
            ) from exc

        if ollama_timeout <= 0:
            raise ValueError(
                "NEZ_OLLAMA_TIMEOUT must be greater than zero."
            )

        if thinking_value not in {"true", "false"}:
            raise ValueError(
                "NEZ_OLLAMA_THINKING must be true or false."
            )

        if not system_prompt:
            raise ValueError("NEZ_SYSTEM_PROMPT cannot be empty.")

        return cls(
            app_name=app_name,
            environment=environment,
            log_level=log_level,
            ai_provider=ai_provider,
            ollama_model=ollama_model,
            ollama_base_url=ollama_base_url,
            ollama_timeout=ollama_timeout,
            ollama_thinking=thinking_value == "true",
            system_prompt=system_prompt,
        )