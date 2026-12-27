"""Persistent identity for a Nez installation."""

import json
import os
import platform
import socket
import tempfile
import threading
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from uuid import UUID, uuid4

from nez_core.devices.storage import resolve_device_data_directory


class DeviceIdentityStoreError(Exception):
    """Raised when device identity cannot be loaded or saved."""


@dataclass(frozen=True, slots=True)
class DeviceIdentity:
    """Identifies one installation of Nez."""

    device_id: str
    device_name: str
    platform: str
    created_at: str

    def __post_init__(self) -> None:
        try:
            UUID(self.device_id)
        except ValueError as exc:
            raise ValueError("Device ID must be a valid UUID.") from exc

        if not self.device_name.strip():
            raise ValueError("Device name cannot be empty.")

        if not self.platform.strip():
            raise ValueError("Device platform cannot be empty.")

        if not self.created_at.strip():
            raise ValueError("Device creation timestamp cannot be empty.")

    def to_dict(self) -> dict[str, str]:
        return {
            "device_id": self.device_id,
            "device_name": self.device_name,
            "platform": self.platform,
            "created_at": self.created_at,
        }

    @classmethod
    def from_dict(cls, data: dict) -> "DeviceIdentity":
        return cls(
            device_id=data["device_id"],
            device_name=data["device_name"],
            platform=data["platform"],
            created_at=data["created_at"],
        )


class DeviceIdentityStore:
    """Loads or creates the persistent identity of this Nez installation."""

    SCHEMA_VERSION = 1
    FILE_NAME = "device_identity.json"

    def __init__(
        self,
        storage_directory: Path | str | None = None,
        device_name: str | None = None,
        device_platform: str | None = None,
    ) -> None:
        self.storage_directory = (
            Path(storage_directory)
            if storage_directory is not None
            else resolve_device_data_directory()
        )

        self.file_path = self.storage_directory / self.FILE_NAME
        self.device_name = (
            device_name or socket.gethostname() or "Nez Device"
        )
        self.device_platform = device_platform or platform.system().lower()
        self._lock = threading.RLock()

    def load_or_create(self) -> DeviceIdentity:
        """Return the existing identity or create it on first use."""

        with self._lock:
            if self.file_path.exists():
                return self._load()

            identity = DeviceIdentity(
                device_id=str(uuid4()),
                device_name=self.device_name,
                platform=self.device_platform,
                created_at=datetime.now(timezone.utc).isoformat(),
            )

            self._save(identity)

            return identity

    def _load(self) -> DeviceIdentity:
        try:
            with self.file_path.open("r", encoding="utf-8") as file:
                data = json.load(file)

            if data.get("schema_version") != self.SCHEMA_VERSION:
                raise DeviceIdentityStoreError(
                    "Unsupported device identity file version."
                )

            identity_data = data.get("identity")

            if not isinstance(identity_data, dict):
                raise DeviceIdentityStoreError(
                    "Device identity file has an invalid structure."
                )

            return DeviceIdentity.from_dict(identity_data)

        except DeviceIdentityStoreError:
            raise

        except (OSError, json.JSONDecodeError, KeyError, TypeError, ValueError) as exc:
            raise DeviceIdentityStoreError(
                "Could not read the existing device identity."
            ) from exc

    def _save(self, identity: DeviceIdentity) -> None:
        payload = {
            "schema_version": self.SCHEMA_VERSION,
            "identity": identity.to_dict(),
        }

        self._atomic_write(payload)

    def _atomic_write(self, payload: dict) -> None:
        temporary_path: str | None = None

        try:
            self.storage_directory.mkdir(parents=True, exist_ok=True)

            with tempfile.NamedTemporaryFile(
                mode="w",
                encoding="utf-8",
                dir=self.storage_directory,
                prefix=".device_identity_",
                suffix=".tmp",
                delete=False,
            ) as file:
                temporary_path = file.name

                json.dump(payload, file, indent=2)
                file.write("\n")
                file.flush()
                os.fsync(file.fileno())

            os.replace(temporary_path, self.file_path)
            temporary_path = None

            if os.name != "nt":
                self.file_path.chmod(0o600)

        except OSError as exc:
            raise DeviceIdentityStoreError(
                "Could not save the device identity."
            ) from exc

        finally:
            if temporary_path is not None:
                try:
                    os.unlink(temporary_path)
                except OSError:
                    pass