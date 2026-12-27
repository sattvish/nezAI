
import tempfile
import unittest

from dataclasses import replace
from pathlib import Path
from uuid import uuid4

from nez_core.devices.identity import DeviceIdentity
from nez_core.devices.keys import (
    DeviceKeyStore,
    DeviceKeyStoreError,
)
from nez_core.devices.pairing import (
    PairingError,
    PairingService,
    TrustedDeviceStore,
)


class FakeCredentialBackend:
    """In-memory credential backend for tests only."""

    priority = 1

    def __init__(self) -> None:
        self.values: dict[tuple[str, str], str] = {}

    def get_password(
        self,
        service: str,
        username: str,
    ) -> str | None:
        return self.values.get((service, username))

    def set_password(
        self,
        service: str,
        username: str,
        password: str,
    ) -> None:
        self.values[(service, username)] = password


class DevicePairingTests(unittest.TestCase):

    def setUp(self) -> None:
        self.temporary_directory = tempfile.TemporaryDirectory()
        self.root = Path(self.temporary_directory.name)

        self.identity_a = DeviceIdentity(
            device_id=str(uuid4()),
            device_name="Nez Windows",
            platform="windows",
            created_at="2026-12-27T10:00:00+00:00",
        )

        self.identity_b = DeviceIdentity(
            device_id=str(uuid4()),
            device_name="Nez Android",
            platform="android",
            created_at="2026-12-27T10:00:00+00:00",
        )

        self.backend_a = FakeCredentialBackend()
        self.backend_b = FakeCredentialBackend()

        self.keys_a = DeviceKeyStore(
            self.identity_a.device_id,
            credential_backend=self.backend_a,
            allow_injected_backend=True,
        )

        self.keys_b = DeviceKeyStore(
            self.identity_b.device_id,
            credential_backend=self.backend_b,
            allow_injected_backend=True,
        )

        self.store_a = TrustedDeviceStore(self.root / "a")
        self.store_b = TrustedDeviceStore(self.root / "b")

        self.service_a = PairingService(
            self.identity_a,
            self.keys_a,
            self.store_a,
        )

        self.service_b = PairingService(
            self.identity_b,
            self.keys_b,
            self.store_b,
        )

    def tearDown(self) -> None:
        self.temporary_directory.cleanup()

    def complete_pairing(self):
        offer = self.service_a.create_offer()

        challenge = self.service_b.inspect_offer(offer)

        code_a = self.service_a.accept_challenge(
            offer,
            challenge,
        )

        code_b = self.service_b.get_verification_code(
            challenge.session_id
        )

        self.assertEqual(code_a, code_b)

        response = self.service_a.respond_to_challenge(
            challenge,
            confirmed_code=code_a,
            approved=True,
        )

        receipt = self.service_b.complete_pairing(
            response,
            confirmed_code=code_b,
            approved=True,
        )

        trusted_a = self.service_a.finalize_pairing(
            receipt,
            confirmed_code=code_a,
            approved=True,
        )

        return (
            offer,
            challenge,
            response,
            receipt,
            trusted_a,
        )

    def test_bilateral_pairing_trusts_both_devices(self) -> None:
        offer, _, _, _, trusted_a = self.complete_pairing()

        self.assertEqual(
            trusted_a.device_id,
            self.identity_b.device_id,
        )

        self.assertEqual(
            self.store_a.get_device(self.identity_b.device_id),
            trusted_a,
        )

        trusted_b = self.store_b.get_device(
            self.identity_a.device_id
        )

        self.assertIsNotNone(trusted_b)
        self.assertEqual(
            trusted_b.fingerprint,
            offer.fingerprint,
        )

    def test_codes_match_and_are_six_digits(self) -> None:
        offer = self.service_a.create_offer()

        challenge = self.service_b.inspect_offer(offer)

        code_a = self.service_a.accept_challenge(
            offer,
            challenge,
        )

        code_b = self.service_b.get_verification_code(
            challenge.session_id
        )

        self.assertEqual(code_a, code_b)
        self.assertEqual(len(code_a), 6)

    def test_tampered_challenge_is_rejected(self) -> None:
        offer = self.service_a.create_offer()

        challenge = self.service_b.inspect_offer(offer)

        tampered = replace(
            challenge,
            challenger_device_name="Impersonated Device",
        )

        with self.assertRaises(PairingError):
            self.service_a.accept_challenge(
                offer,
                tampered,
            )

    def test_offer_must_belong_to_initiating_device(self) -> None:
        offer = self.service_a.create_offer()

        challenge = self.service_b.inspect_offer(offer)

        wrong_offer = replace(
            offer,
            device_id=str(uuid4()),
        )

        with self.assertRaises(PairingError):
            self.service_a.accept_challenge(
                wrong_offer,
                challenge,
            )

    def test_wrong_verification_code_is_rejected(self) -> None:
        offer = self.service_a.create_offer()

        challenge = self.service_b.inspect_offer(offer)

        self.service_a.accept_challenge(
            offer,
            challenge,
        )

        with self.assertRaises(PairingError):
            self.service_a.respond_to_challenge(
                challenge,
                confirmed_code="000000",
                approved=True,
            )

    def test_initiator_denial_is_rejected(self) -> None:
        offer = self.service_a.create_offer()

        challenge = self.service_b.inspect_offer(offer)

        code = self.service_a.accept_challenge(
            offer,
            challenge,
        )

        with self.assertRaises(PairingError):
            self.service_a.respond_to_challenge(
                challenge,
                confirmed_code=code,
                approved=False,
            )

        self.assertIsNone(
            self.store_b.get_device(self.identity_a.device_id)
        )

    def test_receiver_denial_is_rejected(self) -> None:
        offer = self.service_a.create_offer()

        challenge = self.service_b.inspect_offer(offer)

        code = self.service_a.accept_challenge(
            offer,
            challenge,
        )

        response = self.service_a.respond_to_challenge(
            challenge,
            confirmed_code=code,
            approved=True,
        )

        with self.assertRaises(PairingError):
            self.service_b.complete_pairing(
                response,
                confirmed_code=code,
                approved=False,
            )

        self.assertIsNone(
            self.store_b.get_device(self.identity_a.device_id)
        )

    def test_tampered_initiator_response_is_rejected(self) -> None:
        offer = self.service_a.create_offer()

        challenge = self.service_b.inspect_offer(offer)

        code = self.service_a.accept_challenge(
            offer,
            challenge,
        )

        response = self.service_a.respond_to_challenge(
            challenge,
            confirmed_code=code,
            approved=True,
        )

        tampered = replace(
            response,
            transcript_digest="0" * 64,
        )

        with self.assertRaises(PairingError):
            self.service_b.complete_pairing(
                tampered,
                confirmed_code=code,
                approved=True,
            )

    def test_tampered_receipt_is_rejected(self) -> None:
        offer = self.service_a.create_offer()

        challenge = self.service_b.inspect_offer(offer)

        code = self.service_a.accept_challenge(
            offer,
            challenge,
        )

        response = self.service_a.respond_to_challenge(
            challenge,
            confirmed_code=code,
            approved=True,
        )

        receipt = self.service_b.complete_pairing(
            response,
            confirmed_code=code,
            approved=True,
        )

        tampered = replace(
            receipt,
            signature="bad",
        )

        with self.assertRaises(PairingError):
            self.service_a.finalize_pairing(
                tampered,
                confirmed_code=code,
                approved=True,
            )

    def test_session_cannot_be_reused_after_completion(self) -> None:
        _, challenge, response, _, _ = self.complete_pairing()

        with self.assertRaises(PairingError):
            self.service_b.complete_pairing(
                response,
                confirmed_code="000000",
                approved=True,
            )

        with self.assertRaises(PairingError):
            self.service_a.get_verification_code(
                challenge.session_id
            )

    def test_trusted_devices_persist_and_can_be_revoked(self) -> None:
        self.complete_pairing()

        restarted_store = TrustedDeviceStore(
            self.root / "a"
        )

        self.assertIsNotNone(
            restarted_store.get_device(
                self.identity_b.device_id
            )
        )

        self.assertTrue(
            restarted_store.remove_device(
                self.identity_b.device_id
            )
        )

        self.assertIsNone(
            restarted_store.get_device(
                self.identity_b.device_id
            )
        )

    def test_injected_backend_requires_explicit_opt_in(self) -> None:
        with self.assertRaises(DeviceKeyStoreError):
            DeviceKeyStore(
                self.identity_a.device_id,
                credential_backend=FakeCredentialBackend(),
            )

    def test_unavailable_injected_backend_is_rejected(self) -> None:
        class DeadBackend:
            priority = 0

        store = DeviceKeyStore(
            self.identity_a.device_id,
            credential_backend=DeadBackend(),
            allow_injected_backend=True,
        )

        with self.assertRaises(DeviceKeyStoreError):
            store.load_or_create()

    def test_key_persists_in_credential_backend(self) -> None:
        first_key = self.keys_a.public_key_bytes()

        second_store = DeviceKeyStore(
            self.identity_a.device_id,
            credential_backend=self.backend_a,
            allow_injected_backend=True,
        )

        second_key = second_store.public_key_bytes()

        self.assertEqual(first_key, second_key)

    def test_existing_device_id_with_changed_key_is_rejected(self) -> None:
        self.complete_pairing()

        other_backend = FakeCredentialBackend()

        other_key = DeviceKeyStore(
            self.identity_a.device_id,
            credential_backend=other_backend,
            allow_injected_backend=True,
        )

        impostor_service = PairingService(
            self.identity_a,
            other_key,
            TrustedDeviceStore(self.root / "impostor"),
        )

        with self.assertRaises(PairingError):
            self.service_b.inspect_offer(
                impostor_service.create_offer()
            )


if __name__ == "__main__":
    unittest.main()
