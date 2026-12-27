
import asyncio
from dataclasses import dataclass

from nez_core.config import AppConfig
from nez_core.devices import (
    DeviceIdentity,
    DeviceIdentityStore,
    DeviceRegistry,
)
from nez_core.logging_config import configure_logging, get_logger
from nez_core.orchestrator.engine import OrchestratorEngine
from nez_core.orchestrator.models import AIRequest
from nez_core.providers import MockAIProvider, OllamaProvider


@dataclass(slots=True)
class NezApplication:
    """Initialized Nez application and its shared services."""

    config: AppConfig
    engine: OrchestratorEngine
    device_identity_store: DeviceIdentityStore | None = None
    device_registry: DeviceRegistry | None = None
    device_identity: DeviceIdentity | None = None


def create_app() -> NezApplication:
    """Initialize Nez and its configured services."""

    config = AppConfig.from_environment()
    configure_logging(config)

    logger = get_logger("nez")

    if config.ai_provider == "ollama":
        provider = OllamaProvider(
            model=config.ollama_model,
            base_url=config.ollama_base_url,
            timeout=config.ollama_timeout,
            system_prompt=config.system_prompt,
            thinking=config.ollama_thinking,
        )
    elif config.ai_provider == "mock":
        provider = MockAIProvider()
    else:
        raise ValueError(
            f"Unsupported AI provider: {config.ai_provider}"
        )

    engine = OrchestratorEngine(provider=provider)

    device_identity_store = DeviceIdentityStore()
    device_identity = device_identity_store.load_or_create()

    device_registry = DeviceRegistry(
        storage_directory=device_identity_store.storage_directory,
    )

    logger.info("%s application initialized", config.app_name)
    logger.info("Environment: %s", config.environment)
    logger.info("AI provider: %s", config.ai_provider)

    if config.ai_provider == "ollama":
        logger.info("AI model: %s", config.ollama_model)

    logger.info(
        "Nez device initialized: %s (%s)",
        device_identity.device_name,
        device_identity.device_id,
    )

    return NezApplication(
        config=config,
        engine=engine,
        device_identity_store=device_identity_store,
        device_registry=device_registry,
        device_identity=device_identity,
    )


async def process_message(
    app: NezApplication,
    message: str,
) -> str:
    """Process a user message through the Nez application."""

    request = AIRequest(message=message)
    response = await app.engine.process(request)

    return response.content


def main() -> None:
    """Initialize the Nez application."""

    create_app()

    logger = get_logger("nez")
    logger.info("Nez AI engine is ready.")


if __name__ == "__main__":
    main()
