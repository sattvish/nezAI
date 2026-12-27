
"""Ed25519 device identity keys stored in the operating-system credential vault."""

import base64
import binascii
import platform
import threading

import keyring
from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric.ed25519 import (
    Ed25519PrivateKey,
    Ed25519PublicKey,
)


class DeviceKeyStoreError(Exception):
    """Raised when a device signing key cannot be accessed safely."""


class DeviceKeyStore:
    """Load or create an Ed25519 key in an approved OS credential vault.

    Injected backends are intended for tests only and require the explicit
    ``allow_injected_backend=True`` opt-in.
    """

    SERVICE_NAME = "Nez.DeviceIdentity.Ed25519"

    def __init__(
        self,
        device_id: str,
        credential_backend=None,
        *,
        allow_injected_backend: bool = False,
    ) -> None:
        if credential_backend is not None and not allow_injected_backend:
            raise DeviceKeyStoreError(
                "Injected credential backends are disabled outside explicit test use."
            )

        self.device_id = device_id
        self._injected_backend = credential_backend is not None
        self._backend = (
            credential_backend
            if credential_backend is not None
            else keyring.get_keyring()
        )
        self._private_key: Ed25519PrivateKey | None = None
        self._lock = threading.RLock()

    def _validate_backend(self) -> None:
        if self._injected_backend:
            if not self._backend or getattr(self._backend, "priority", 0) <= 0:
                raise DeviceKeyStoreError(
                    "The injected credential backend is unavailable."
                )
            return

        if platform.system() == "Windows":
            try:
                from keyring.backends.Windows import WinVaultKeyring
            except ImportError as exc:
                raise DeviceKeyStoreError(
                    "Windows Credential Manager support is unavailable."
                ) from exc

            if not isinstance(self._backend, WinVaultKeyring):
                raise DeviceKeyStoreError(
                    "Nez requires Windows Credential Manager. "
                    "The selected keyring backend is not trusted."
                )
        else:
            raise DeviceKeyStoreError(
                "Secure device-key storage is currently supported only "
                "through Windows Credential Manager."
            )

        try:
            if self._backend.priority <= 0:
                raise DeviceKeyStoreError(
                    "The OS credential vault is unavailable."
                )
        except AttributeError as exc:
            raise DeviceKeyStoreError(
                "The credential vault backend is invalid."
            ) from exc

    def load_or_create(self) -> Ed25519PrivateKey:
        """Load the existing key or create one in the credential vault."""

        with self._lock:
            if self._private_key is not None:
                return self._private_key

            self._validate_backend()

            try:
                encoded = self._backend.get_password(
                    self.SERVICE_NAME,
                    self.device_id,
                )

                if encoded is None:
                    private_key = Ed25519PrivateKey.generate()
                    encoded = self._encode_private_key(private_key)

                    self._backend.set_password(
                        self.SERVICE_NAME,
                        self.device_id,
                        encoded,
                    )

                    stored = self._backend.get_password(
                        self.SERVICE_NAME,
                        self.device_id,
                    )

                    if stored != encoded:
                        raise DeviceKeyStoreError(
                            "The credential vault did not retain the device key."
                        )

                self._private_key = self._decode_private_key(encoded)
                return self._private_key

            except DeviceKeyStoreError:
                raise
            except Exception as exc:
                raise DeviceKeyStoreError(
                    "Could not access the device signing key "
                    "in the OS credential vault."
                ) from exc

    @staticmethod
    def _encode_private_key(
        private_key: Ed25519PrivateKey,
    ) -> str:
        raw = private_key.private_bytes(
            encoding=serialization.Encoding.Raw,
            format=serialization.PrivateFormat.Raw,
            encryption_algorithm=serialization.NoEncryption(),
        )
        return base64.b64encode(raw).decode("ascii")

    @staticmethod
    def _decode_private_key(
        encoded: str,
    ) -> Ed25519PrivateKey:
        try:
            raw = base64.b64decode(encoded, validate=True)
            return Ed25519PrivateKey.from_private_bytes(raw)
        except (ValueError, TypeError, binascii.Error) as exc:
            raise DeviceKeyStoreError(
                "The stored device signing key is invalid."
            ) from exc

    def public_key_bytes(self) -> bytes:
        """Return the raw Ed25519 public key."""

        return self.load_or_create().public_key().public_bytes(
            encoding=serialization.Encoding.Raw,
            format=serialization.PublicFormat.Raw,
        )

    def sign(self, message: bytes) -> bytes:
        """Sign a message with this device's private key."""

        return self.load_or_create().sign(message)

    @staticmethod
    def verify(
        public_key_bytes: bytes,
        message: bytes,
        signature: bytes,
    ) -> bool:
        """Verify an Ed25519 signature."""

        try:
            public_key = Ed25519PublicKey.from_public_bytes(
                public_key_bytes
            )
            public_key.verify(signature, message)
            return True
        except (InvalidSignature, ValueError, TypeError):
            return False
