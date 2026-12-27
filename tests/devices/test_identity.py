import json
import tempfile
import unittest
from pathlib import Path

from nez_core.devices.identity import (
    DeviceIdentityStore,
    DeviceIdentityStoreError,
)


class DeviceIdentityStoreTests(unittest.TestCase):
    def setUp(self) -> None:
        self.temporary_directory = tempfile.TemporaryDirectory()
        self.directory = Path(self.temporary_directory.name)

    def tearDown(self) -> None:
        self.temporary_directory.cleanup()

    def test_creates_identity_on_first_use(self) -> None:
        store = DeviceIdentityStore(
            storage_directory=self.directory,
            device_name="Nez Windows",
            device_platform="windows",
        )

        identity = store.load_or_create()

        self.assertTrue(identity.device_id)
        self.assertEqual(identity.device_name, "Nez Windows")
        self.assertEqual(identity.platform, "windows")
        self.assertTrue(store.file_path.exists())

    def test_identity_persists_between_store_instances(self) -> None:
        first_store = DeviceIdentityStore(
            storage_directory=self.directory,
            device_name="Nez Windows",
            device_platform="windows",
        )

        first_identity = first_store.load_or_create()

        second_store = DeviceIdentityStore(
            storage_directory=self.directory,
            device_name="Different Name",
            device_platform="different-platform",
        )

        second_identity = second_store.load_or_create()

        self.assertEqual(first_identity, second_identity)

    def test_identity_file_contains_expected_schema(self) -> None:
        store = DeviceIdentityStore(storage_directory=self.directory)

        store.load_or_create()

        with store.file_path.open("r", encoding="utf-8") as file:
            data = json.load(file)

        self.assertEqual(data["schema_version"], 1)
        self.assertIn("device_id", data["identity"])
        self.assertIn("device_name", data["identity"])
        self.assertIn("platform", data["identity"])
        self.assertIn("created_at", data["identity"])

    def test_corrupt_identity_file_raises_error(self) -> None:
        store = DeviceIdentityStore(storage_directory=self.directory)
        self.directory.mkdir(parents=True, exist_ok=True)
        store.file_path.write_text("{invalid json", encoding="utf-8")

        with self.assertRaises(DeviceIdentityStoreError):
            store.load_or_create()

    def test_unsupported_schema_raises_error(self) -> None:
        store = DeviceIdentityStore(storage_directory=self.directory)
        self.directory.mkdir(parents=True, exist_ok=True)

        store.file_path.write_text(
            json.dumps({"schema_version": 999, "identity": {}}),
            encoding="utf-8",
        )

        with self.assertRaises(DeviceIdentityStoreError):
            store.load_or_create()


if __name__ == "__main__":
    unittest.main()