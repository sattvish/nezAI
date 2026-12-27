import tempfile
import unittest
from pathlib import Path

from nez_core.devices.registry import (
    DeviceRecord,
    DeviceRegistry,
    DeviceRegistryError,
)


class DeviceRegistryTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temporary_directory = tempfile.TemporaryDirectory()
        self.directory = Path(self.temporary_directory.name)
        self.registry = DeviceRegistry(self.directory)

        self.record = DeviceRecord(
            device_id="b3d2f3f4-1f80-4c8a-8b9d-1b8a1b2c3d4e",
            device_name="Nez Android",
            platform="android",
            capabilities=("image.search", "image.transfer"),
            paired_at="2026-12-27T10:00:00+00:00",
        )

    def tearDown(self) -> None:
        self.temporary_directory.cleanup()

    def test_registry_starts_empty(self) -> None:
        self.assertEqual(self.registry.list_devices(), ())

    def test_register_and_retrieve_device(self) -> None:
        self.registry.register_device(self.record)

        retrieved = self.registry.get_device(self.record.device_id)

        self.assertEqual(retrieved, self.record)

    def test_registered_device_persists_between_instances(self) -> None:
        self.registry.register_device(self.record)

        second_registry = DeviceRegistry(self.directory)

        self.assertEqual(
            second_registry.get_device(self.record.device_id),
            self.record,
        )

    def test_list_devices_returns_registered_devices(self) -> None:
        self.registry.register_device(self.record)

        devices = self.registry.list_devices()

        self.assertEqual(len(devices), 1)
        self.assertEqual(devices[0].device_name, "Nez Android")

    def test_registering_existing_device_updates_record(self) -> None:
        self.registry.register_device(self.record)

        updated = DeviceRecord(
            device_id=self.record.device_id,
            device_name="Updated Android",
            platform="android",
            capabilities=("image.search",),
            paired_at=self.record.paired_at,
        )

        self.registry.register_device(updated)

        self.assertEqual(
            self.registry.get_device(self.record.device_id),
            updated,
        )
        self.assertEqual(len(self.registry.list_devices()), 1)

    def test_remove_device(self) -> None:
        self.registry.register_device(self.record)

        removed = self.registry.remove_device(self.record.device_id)

        self.assertTrue(removed)
        self.assertIsNone(
            self.registry.get_device(self.record.device_id)
        )

    def test_remove_unknown_device_returns_false(self) -> None:
        self.assertFalse(
            self.registry.remove_device(self.record.device_id)
        )

    def test_update_last_seen(self) -> None:
        self.registry.register_device(self.record)

        updated = self.registry.update_last_seen(self.record.device_id)

        self.assertTrue(updated)

        retrieved = self.registry.get_device(self.record.device_id)

        self.assertIsNotNone(retrieved)
        self.assertIsNotNone(retrieved.last_seen_at)

    def test_update_last_seen_for_unknown_device_returns_false(self) -> None:
        self.assertFalse(
            self.registry.update_last_seen(self.record.device_id)
        )

    def test_corrupt_registry_raises_error(self) -> None:
        self.directory.mkdir(parents=True, exist_ok=True)
        self.registry.file_path.write_text(
            "{invalid json",
            encoding="utf-8",
        )

        with self.assertRaises(DeviceRegistryError):
            self.registry.list_devices()

    def test_duplicate_device_ids_in_registry_raise_error(self) -> None:
        self.directory.mkdir(parents=True, exist_ok=True)

        record = self.record.to_dict()

        self.registry.file_path.write_text(
            __import__("json").dumps(
                {
                    "schema_version": 1,
                    "devices": [record, record],
                }
            ),
            encoding="utf-8",
        )

        with self.assertRaises(DeviceRegistryError):
            self.registry.list_devices()


if __name__ == "__main__":
    unittest.main()