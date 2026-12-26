
import logging

from nez_core.config import AppConfig


def configure_logging(config: AppConfig) -> None:
    """Configure application-wide logging."""

    logging.basicConfig(
        level=getattr(logging, config.log_level),
        format=(
            "%(asctime)s | "
            "%(levelname)s | "
            "%(name)s | "
            "%(message)s"
        ),
        datefmt="%Y-%m-%d %H:%M:%S",
        force=True,
    )


def get_logger(name: str) -> logging.Logger:
    """Return a named logger for a Nez component."""

    return logging.getLogger(name)
