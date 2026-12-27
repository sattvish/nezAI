"""Persistent registry of trusted Nez devices."""

import json
import os
import tempfile
import threading
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from uuid import UUID

from nez_core.devices.storage import resolve_device_data_directory


class DeviceRegistryError(Exception):
    """Raised when the device registry cannot be read or saved."""


@dataclass(frozen=True, slots=True)
class DeviceRecord:
    """A device record stored after a successful pairing operation."""

    device_id: str
    device_name: str
    platform: str
    capabilities: tuple[str, ...]
    paired_at: str
    last_seen_at: str | None = None

    def __post_init__(self) -> None:
        try:
            UUID(self.device_id)
        except ValueError as exc:
            raise ValueError("Device ID must be a valid UUID.") from exc

        if not self.device_name.strip():
            raise ValueError("Device name cannot be empty.")

        if not self.platform.strip():
            raise ValueError("Device platform cannot be empty.")

        if not self.paired_at.strip():
            raise ValueError("Pairing timestamp cannot be empty.")

        if any(not capability.strip() for capability in self.capabilities):
            raise ValueError("Capabilities cannot contain empty values.")

        if len(set(self.capabilities)) != len(self.capabilities):
            raise ValueError("Capabilities cannot contain duplicates.")

    def to_dict(self) -> dict:
        return {
            "device_id": self.device_id,
            "device_name": self.device_name,
            "platform": self.platform,
            "capabilities": list(self.capabilities),
            "paired_at": self.paired_at,
            "last_seen_at": self.last_seen_at,
        }

    @classmethod
    def from_dict(cls, data: dict) -> "DeviceRecord":
        capabilities = data.get("capabilities", [])

        if not isinstance(capabilities, list):
            raise ValueError("Device capabilities must be a list.")

        return cls(
            device_id=data["device_id"],
            device_name=data["device_name"],
            platform=data["platform"],
            capabilities=tuple(capabilities),
            paired_at=data["paired_at"],
            last_seen_at=data.get("last_seen_at"),
        )


class DeviceRegistry:
    """Stores and manages devices trusted by this Nez installation."""

    SCHEMA_VERSION = 1
    FILE_NAME = "paired_devices.json"

    def __init__(
        self,
        storage_directory: Path | str | None = None,
    ) -> None:
        directory = (
            Path(storage_directory)
            if storage_directory is not None
            else resolve_device_data_directory()
        )

        self.file_path = directory / self.FILE_NAME
        self._lock = threading.RLock()

    def list_devices(self) -> tuple[DeviceRecord, ...]:
        """Return all registered devices."""

        with self._lock:
            records = self._load()
            return tuple(
                sorted(records.values(), key=lambda item: item.device_name.lower())
            )

    def get_device(self, device_id: str) -> DeviceRecord | None:
        """Return one registered device by ID."""

        with self._lock:
            return self._load().get(device_id)

    def register_device(self, record: DeviceRecord) -> None:
        """Insert or update a device record."""

        with self._lock:
            records = self._load()
            records[record.device_id] = record
            self._save(records)

    def remove_device(self, device_id: str) -> bool:
        """Remove a device. Return false if it was not registered."""

        with self._lock:
            records = self._load()

            if device_id not in records:
                return False

            del records[device_id]
            self._save(records)

            return True

    def update_last_seen(self, device_id: str) -> bool:
        """Update the last-seen timestamp of a registered device."""

        with self._lock:
            records = self._load()
            record = records.get(device_id)

            if record is None:
                return False

            records[device_id] = DeviceRecord(
                device_id=record.device_id,
                device_name=record.device_name,
                platform=record.platform,
                capabilities=record.capabilities,
                paired_at=record.paired_at,
                last_seen_at=datetime.now(timezone.utc).isoformat(),
            )

            self._save(records)

            return True

    def _load(self) -> dict[str, DeviceRecord]:
        if not self.file_path.exists():
            return {}

        try:
            with self.file_path.open("r", encoding="utf-8") as file:
                data = json.load(file)

            if data.get("schema_version") != self.SCHEMA_VERSION:
                raise DeviceRegistryError(
                    "Unsupported device registry file version."
                )

            devices = data.get("devices")

            if not isinstance(devices, list):
                raise DeviceRegistryError(
                    "Device registry file has an invalid structure."
                )

            records: dict[str, DeviceRecord] = {}

            for item in devices:
                record = DeviceRecord.from_dict(item)

                if record.device_id in records:
                    raise DeviceRegistryError(
                        "Device registry contains duplicate device IDs."
                    )

                records[record.device_id] = record

            return records

        except DeviceRegistryError:
            raise

        except (OSError, json.JSONDecodeError, KeyError, TypeError, ValueError) as exc:
            raise DeviceRegistryError(
                "Could not read the device registry."
            ) from exc

    def _save(self, records: dict[str, DeviceRecord]) -> None:
        payload = {
            "schema_version": self.SCHEMA_VERSION,
            "devices": [
                record.to_dict()
                for record in sorted(
                    records.values(),
                    key=lambda item: item.device_id,
                )
            ],
        }

        temporary_path: str | None = None

        try:
            self.file_path.parent.mkdir(parents=True, exist_ok=True)

            with tempfile.NamedTemporaryFile(
                mode="w",
                encoding="utf-8",
                dir=self.file_path.parent,
                prefix=".paired_devices_",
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
            raise DeviceRegistryError(
                "Could not save the device registry."
            ) from exc

        finally:
            if temporary_path is not None:
                try:
                    os.unlink(temporary_path)
                except OSError:
                    pass