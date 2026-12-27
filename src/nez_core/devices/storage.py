"""Shared storage-path utilities for Nez device data."""

import os
import platform
from pathlib import Path


def resolve_device_data_directory() -> Path:
    """Return the per-user directory used to store Nez device data."""

    override = os.getenv("NEZ_DEVICE_DATA_DIR", "").strip()

    if override:
        return Path(override).expanduser().resolve()

    system = platform.system()

    if system == "Windows":
        base = os.getenv("LOCALAPPDATA")

        if base:
            return Path(base) / "Nez" / "devices"

        return Path.home() / "AppData" / "Local" / "Nez" / "devices"

    if system == "Darwin":
        return (
            Path.home()
            / "Library"
            / "Application Support"
            / "Nez"
            / "devices"
        )

    base = os.getenv("XDG_DATA_HOME", "").strip()

    if base:
        return Path(base).expanduser() / "nez" / "devices"

    return Path.home() / ".local" / "share" / "nez" / "devices"