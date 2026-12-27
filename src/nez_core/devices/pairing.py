
"""Mutual, transcript-verified device pairing.

This module authenticates device identities and records bilateral approval.
It does not provide network transport or encrypt traffic.
"""

import base64
import binascii
import hashlib
import json
import os
import tempfile
import threading

from dataclasses import dataclass
from datetime import datetime, timedelta, timezone
from pathlib import Path
from uuid import UUID, uuid4

from nez_core.devices.identity import DeviceIdentity
from nez_core.devices.keys import DeviceKeyStore
from nez_core.devices.storage import resolve_device_data_directory


class PairingError(Exception):
    """Raised when device pairing cannot be completed safely."""


def _utc_now() -> datetime:
    return datetime.now(timezone.utc)


def _timestamp(value: str) -> datetime:
    try:
        parsed = datetime.fromisoformat(
            value.replace("Z", "+00:00")
        )
    except (ValueError, AttributeError) as exc:
        raise PairingError("Invalid pairing timestamp.") from exc

    if parsed.tzinfo is None:
        raise PairingError(
            "Pairing timestamps must include a timezone."
        )

    return parsed.astimezone(timezone.utc)


def _canonical(data: dict) -> bytes:
    return json.dumps(
        data,
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=True,
    ).encode("utf-8")


def _enc(value: bytes) -> str:
    return base64.b64encode(value).decode("ascii")


def _dec(value: str) -> bytes:
    try:
        return base64.b64decode(value, validate=True)
    except (ValueError, TypeError, binascii.Error) as exc:
        raise PairingError("Invalid encoded pairing data.") from exc


def _uuid(value: str, label: str) -> None:
    try:
        UUID(value)
    except (ValueError, TypeError, AttributeError) as exc:
        raise PairingError(f"Invalid {label}.") from exc


def calculate_fingerprint(public_key: bytes) -> str:
    if len(public_key) != 32:
        raise PairingError(
            "Invalid Ed25519 public key length."
        )

    return hashlib.sha256(public_key).hexdigest()


def _verification_code(digest: str) -> str:
    value = hashlib.sha256(
        bytes.fromhex(digest) + b"Nez pairing SAS v1"
    ).digest()

    number = int.from_bytes(value[:8], "big") % 1_000_000
    return f"{number:06d}"


@dataclass(frozen=True, slots=True)
class PairingOffer:
    device_id: str
    device_name: str
    platform: str
    public_key: str
    fingerprint: str
    nonce: str
    issued_at: str
    signature: str

    def signed_payload(self) -> dict[str, str]:
        return {
            key: getattr(self, key)
            for key in (
                "device_id",
                "device_name",
                "platform",
                "public_key",
                "fingerprint",
                "nonce",
                "issued_at",
            )
        }

    def to_dict(self) -> dict[str, str]:
        return {
            **self.signed_payload(),
            "signature": self.signature,
        }

    @classmethod
    def from_dict(cls, data: dict) -> "PairingOffer":
        try:
            return cls(
                **{
                    key: data[key]
                    for key in (
                        "device_id",
                        "device_name",
                        "platform",
                        "public_key",
                        "fingerprint",
                        "nonce",
                        "issued_at",
                        "signature",
                    )
                }
            )
        except (KeyError, TypeError) as exc:
            raise PairingError(
                "Malformed pairing offer."
            ) from exc


@dataclass(frozen=True, slots=True)
class PairingChallenge:
    session_id: str
    challenger_device_id: str
    challenger_device_name: str
    challenger_platform: str
    challenger_public_key: str
    challenger_fingerprint: str
    target_device_id: str
    offer_digest: str
    challenge: str
    issued_at: str
    signature: str

    def signed_payload(self) -> dict[str, str]:
        return {
            key: getattr(self, key)
            for key in (
                "session_id",
                "challenger_device_id",
                "challenger_device_name",
                "challenger_platform",
                "challenger_public_key",
                "challenger_fingerprint",
                "target_device_id",
                "offer_digest",
                "challenge",
                "issued_at",
            )
        }

    def to_dict(self) -> dict[str, str]:
        return {
            **self.signed_payload(),
            "signature": self.signature,
        }

    @classmethod
    def from_dict(cls, data: dict) -> "PairingChallenge":
        try:
            return cls(
                **{
                    key: data[key]
                    for key in (
                        "session_id",
                        "challenger_device_id",
                        "challenger_device_name",
                        "challenger_platform",
                        "challenger_public_key",
                        "challenger_fingerprint",
                        "target_device_id",
                        "offer_digest",
                        "challenge",
                        "issued_at",
                        "signature",
                    )
                }
            )
        except (KeyError, TypeError) as exc:
            raise PairingError(
                "Malformed pairing challenge."
            ) from exc


@dataclass(frozen=True, slots=True)
class PairingResponse:
    session_id: str
    initiator_device_id: str
    transcript_digest: str
    approved: bool
    signature: str

    def signed_payload(self) -> dict:
        return {
            "session_id": self.session_id,
            "initiator_device_id": self.initiator_device_id,
            "transcript_digest": self.transcript_digest,
            "approved": self.approved,
        }


@dataclass(frozen=True, slots=True)
class PairingReceipt:
    session_id: str
    responder_device_id: str
    transcript_digest: str
    approved: bool
    signature: str

    def signed_payload(self) -> dict:
        return {
            "session_id": self.session_id,
            "responder_device_id": self.responder_device_id,
            "transcript_digest": self.transcript_digest,
            "approved": self.approved,
        }


@dataclass(frozen=True, slots=True)
class TrustedDevice:
    device_id: str
    device_name: str
    platform: str
    public_key: str
    fingerprint: str
    paired_at: str

    def __post_init__(self) -> None:
        _uuid(self.device_id, "trusted device ID")

        if not self.device_name.strip() or not self.platform.strip():
            raise PairingError(
                "Trusted device metadata cannot be empty."
            )

        if calculate_fingerprint(
            _dec(self.public_key)
        ) != self.fingerprint:
            raise PairingError(
                "Trusted device fingerprint does not match its key."
            )

        _timestamp(self.paired_at)

    def to_dict(self) -> dict[str, str]:
        return {
            "device_id": self.device_id,
            "device_name": self.device_name,
            "platform": self.platform,
            "public_key": self.public_key,
            "fingerprint": self.fingerprint,
            "paired_at": self.paired_at,
        }

    @classmethod
    def from_dict(cls, data: dict) -> "TrustedDevice":
        try:
            return cls(**data)
        except (KeyError, TypeError) as exc:
            raise PairingError(
                "Malformed trusted-device record."
            ) from exc


class TrustedDeviceStore:
    """Atomic JSON persistence for trusted public identities."""

    SCHEMA_VERSION = 1
    FILE_NAME = "trusted_devices.json"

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

    def list_devices(self) -> tuple[TrustedDevice, ...]:
        with self._lock:
            return tuple(
                sorted(
                    self._load().values(),
                    key=lambda item: item.device_name.casefold(),
                )
            )

    def get_device(self, device_id: str) -> TrustedDevice | None:
        with self._lock:
            return self._load().get(device_id)

    def add_device(self, device: TrustedDevice) -> None:
        with self._lock:
            records = self._load()
            existing = records.get(device.device_id)

            if existing and existing.public_key != device.public_key:
                raise PairingError(
                    "This device ID is already trusted with a different key."
                )

            records[device.device_id] = device
            self._save(records)

    def remove_device(self, device_id: str) -> bool:
        with self._lock:
            records = self._load()

            if device_id not in records:
                return False

            del records[device_id]
            self._save(records)
            return True

    def _load(self) -> dict[str, TrustedDevice]:
        if not self.file_path.exists():
            return {}

        try:
            data = json.loads(
                self.file_path.read_text(encoding="utf-8")
            )

            if (
                data.get("schema_version") != self.SCHEMA_VERSION
                or not isinstance(data.get("devices"), list)
            ):
                raise PairingError(
                    "Unsupported or malformed trusted-device storage."
                )

            records: dict[str, TrustedDevice] = {}

            for item in data["devices"]:
                record = TrustedDevice.from_dict(item)

                if record.device_id in records:
                    raise PairingError(
                        "Duplicate trusted device ID."
                    )

                records[record.device_id] = record

            return records

        except PairingError:
            raise
        except (
            OSError,
            json.JSONDecodeError,
            TypeError,
            ValueError,
        ) as exc:
            raise PairingError(
                "Could not read trusted-device storage."
            ) from exc

    def _save(self, records: dict[str, TrustedDevice]) -> None:
        payload = {
            "schema_version": self.SCHEMA_VERSION,
            "devices": [
                item.to_dict()
                for item in sorted(
                    records.values(),
                    key=lambda item: item.device_id,
                )
            ],
        }

        temp_path = None

        try:
            self.file_path.parent.mkdir(
                parents=True,
                exist_ok=True,
            )

            with tempfile.NamedTemporaryFile(
                "w",
                encoding="utf-8",
                dir=self.file_path.parent,
                prefix=".trusted_devices_",
                suffix=".tmp",
                delete=False,
            ) as stream:
                temp_path = stream.name
                json.dump(payload, stream, indent=2)
                stream.write("\n")
                stream.flush()
                os.fsync(stream.fileno())

            os.replace(temp_path, self.file_path)
            temp_path = None

            if os.name != "nt":
                self.file_path.chmod(0o600)

        except OSError as exc:
            raise PairingError(
                "Could not save trusted-device storage."
            ) from exc

        finally:
            if temp_path:
                try:
                    os.unlink(temp_path)
                except OSError:
                    pass


@dataclass(slots=True)
class _IncomingSession:
    offer: PairingOffer
    challenge: PairingChallenge
    transcript_digest: str
    verification_code: str
    expires_at: datetime


@dataclass(slots=True)
class _OutgoingSession:
    offer: PairingOffer
    challenge: PairingChallenge
    transcript_digest: str
    verification_code: str
    expires_at: datetime
    response: PairingResponse | None = None


class PairingService:
    OFFER_MAX_AGE = timedelta(minutes=5)
    SESSION_LIFETIME = timedelta(minutes=2)

    def __init__(
        self,
        identity: DeviceIdentity,
        key_store: DeviceKeyStore,
        trusted_store: TrustedDeviceStore,
    ) -> None:
        self.identity = identity
        self.key_store = key_store
        self.trusted_store = trusted_store

        self._incoming: dict[str, _IncomingSession] = {}
        self._outgoing: dict[str, _OutgoingSession] = {}
        self._lock = threading.RLock()

    def create_offer(self) -> PairingOffer:
        """Create a signed offer for another device."""

        public_key = self.key_store.public_key_bytes()

        payload = {
            "device_id": self.identity.device_id,
            "device_name": self.identity.device_name,
            "platform": self.identity.platform,
            "public_key": _enc(public_key),
            "fingerprint": calculate_fingerprint(public_key),
            "nonce": _enc(os.urandom(32)),
            "issued_at": _utc_now().isoformat(),
        }

        return PairingOffer(
            **payload,
            signature=_enc(
                self.key_store.sign(_canonical(payload))
            ),
        )

    def _validate_offer(self, offer: PairingOffer) -> None:
        _uuid(offer.device_id, "offered device ID")

        if offer.device_id == self.identity.device_id:
            raise PairingError(
                "Cannot pair a device with itself."
            )

        if not offer.device_name.strip() or not offer.platform.strip():
            raise PairingError(
                "Pairing offer metadata cannot be empty."
            )

        age = _utc_now() - _timestamp(offer.issued_at)

        if (
            age > self.OFFER_MAX_AGE
            or age < -timedelta(seconds=30)
        ):
            raise PairingError(
                "Pairing offer is expired or from the future."
            )

        public_key = _dec(offer.public_key)
        nonce = _dec(offer.nonce)

        if (
            len(nonce) != 32
            or calculate_fingerprint(public_key) != offer.fingerprint
        ):
            raise PairingError(
                "Pairing offer key, fingerprint or nonce is invalid."
            )

        if not DeviceKeyStore.verify(
            public_key,
            _canonical(offer.signed_payload()),
            _dec(offer.signature),
        ):
            raise PairingError(
                "Pairing offer signature is invalid."
            )

        existing = self.trusted_store.get_device(offer.device_id)

        if existing:
            if existing.public_key != offer.public_key:
                raise PairingError(
                    "Device identity key changed. "
                    "Revoke the previous trust record first."
                )

            raise PairingError(
                "This device is already trusted."
            )

    def inspect_offer(
        self,
        offer: PairingOffer,
    ) -> PairingChallenge:
        """Validate an offer and create a signed challenge."""

        self._validate_offer(offer)

        now = _utc_now()
        public_key = self.key_store.public_key_bytes()

        unsigned = {
            "session_id": str(uuid4()),
            "challenger_device_id": self.identity.device_id,
            "challenger_device_name": self.identity.device_name,
            "challenger_platform": self.identity.platform,
            "challenger_public_key": _enc(public_key),
            "challenger_fingerprint": calculate_fingerprint(public_key),
            "target_device_id": offer.device_id,
            "offer_digest": hashlib.sha256(
                _canonical(offer.to_dict())
            ).hexdigest(),
            "challenge": _enc(os.urandom(32)),
            "issued_at": now.isoformat(),
        }

        challenge = PairingChallenge(
            **unsigned,
            signature=_enc(
                self.key_store.sign(_canonical(unsigned))
            ),
        )

        transcript = hashlib.sha256(
            _canonical(
                {
                    "offer": offer.to_dict(),
                    "challenge": challenge.signed_payload(),
                }
            )
        ).hexdigest()

        with self._lock:
            self._incoming[challenge.session_id] = _IncomingSession(
                offer=offer,
                challenge=challenge,
                transcript_digest=transcript,
                verification_code=_verification_code(transcript),
                expires_at=now + self.SESSION_LIFETIME,
            )

        return challenge

    def accept_challenge(
        self,
        offer: PairingOffer,
        challenge: PairingChallenge,
    ) -> str:
        """Authenticate the responder and return the shared six-digit code."""

        # The offer must belong to this initiating device.
        if offer.device_id != self.identity.device_id:
            raise PairingError(
                "The pairing offer does not belong to this device."
            )

        _uuid(challenge.session_id, "pairing session ID")

        if (
            challenge.target_device_id != self.identity.device_id
            or challenge.challenger_device_id == self.identity.device_id
        ):
            raise PairingError(
                "Pairing challenge targets the wrong device."
            )

        offer_digest = hashlib.sha256(
            _canonical(offer.to_dict())
        ).hexdigest()

        if offer_digest != challenge.offer_digest:
            raise PairingError(
                "Pairing challenge does not bind to this offer."
            )

        challenge_time = _timestamp(challenge.issued_at)
        now = _utc_now()

        if (
            challenge_time - now > timedelta(seconds=30)
            or now - challenge_time > self.SESSION_LIFETIME
        ):
            raise PairingError(
                "Pairing challenge has expired or is from the future."
            )

        responder_key = _dec(challenge.challenger_public_key)

        if (
            calculate_fingerprint(responder_key)
            != challenge.challenger_fingerprint
        ):
            raise PairingError(
                "Responder fingerprint does not match its public key."
            )

        if len(_dec(challenge.challenge)) != 32:
            raise PairingError(
                "Invalid challenge nonce."
            )

        _uuid(
            challenge.challenger_device_id,
            "challenger device ID",
        )

        if not DeviceKeyStore.verify(
            responder_key,
            _canonical(challenge.signed_payload()),
            _dec(challenge.signature),
        ):
            raise PairingError(
                "Pairing challenge signature is invalid."
            )

        transcript = hashlib.sha256(
            _canonical(
                {
                    "offer": offer.to_dict(),
                    "challenge": challenge.signed_payload(),
                }
            )
        ).hexdigest()

        code = _verification_code(transcript)

        with self._lock:
            self._outgoing[challenge.session_id] = _OutgoingSession(
                offer=offer,
                challenge=challenge,
                transcript_digest=transcript,
                verification_code=code,
                expires_at=now + self.SESSION_LIFETIME,
            )

        return code

    def get_verification_code(self, session_id: str) -> str:
        """Return the receiver's local verification code."""

        with self._lock:
            session = self._incoming.get(session_id)

            if (
                session is None
                or _utc_now() > session.expires_at
            ):
                raise PairingError(
                    "Pairing session does not exist or has expired."
                )

            return session.verification_code

    def respond_to_challenge(
        self,
        challenge: PairingChallenge,
        *,
        confirmed_code: str,
        approved: bool,
    ) -> PairingResponse:
        """Sign the initiator's explicit approval."""

        with self._lock:
            session = self._outgoing.get(challenge.session_id)

            if (
                session is None
                or _utc_now() > session.expires_at
            ):
                raise PairingError(
                    "Outgoing pairing session does not exist or has expired."
                )

            if challenge != session.challenge:
                raise PairingError(
                    "Challenge differs from the authenticated challenge."
                )

            if not approved:
                del self._outgoing[challenge.session_id]
                raise PairingError(
                    "Pairing was not approved on the initiating device."
                )

            if confirmed_code != session.verification_code:
                raise PairingError(
                    "Verification code does not match."
                )

            payload = {
                "session_id": challenge.session_id,
                "initiator_device_id": self.identity.device_id,
                "transcript_digest": session.transcript_digest,
                "approved": True,
            }

            response = PairingResponse(
                **payload,
                signature=_enc(
                    self.key_store.sign(_canonical(payload))
                ),
            )

            session.response = response
            return response

    def complete_pairing(
        self,
        response: PairingResponse,
        *,
        confirmed_code: str,
        approved: bool,
    ) -> PairingReceipt:
        """Verify initiator approval, record trust, and return a signed receipt."""

        with self._lock:
            session = self._incoming.get(response.session_id)

            if (
                session is None
                or _utc_now() > session.expires_at
            ):
                raise PairingError(
                    "Incoming pairing session does not exist or has expired."
                )

            if not approved:
                del self._incoming[response.session_id]
                raise PairingError(
                    "Pairing was not approved on the receiving device."
                )

            if confirmed_code != session.verification_code:
                raise PairingError(
                    "Verification code does not match."
                )

            if (
                response.initiator_device_id != session.offer.device_id
                or response.transcript_digest != session.transcript_digest
                or not response.approved
            ):
                raise PairingError(
                    "Pairing response does not match the approved session."
                )

            if not DeviceKeyStore.verify(
                _dec(session.offer.public_key),
                _canonical(response.signed_payload()),
                _dec(response.signature),
            ):
                raise PairingError(
                    "Initiator approval signature is invalid."
                )

            trusted_device = TrustedDevice(
                device_id=session.offer.device_id,
                device_name=session.offer.device_name,
                platform=session.offer.platform,
                public_key=session.offer.public_key,
                fingerprint=session.offer.fingerprint,
                paired_at=_utc_now().isoformat(),
            )

            self.trusted_store.add_device(trusted_device)

            receipt_payload = {
                "session_id": response.session_id,
                "responder_device_id": self.identity.device_id,
                "transcript_digest": session.transcript_digest,
                "approved": True,
            }

            receipt = PairingReceipt(
                **receipt_payload,
                signature=_enc(
                    self.key_store.sign(
                        _canonical(receipt_payload)
                    )
                ),
            )

            del self._incoming[response.session_id]
            return receipt

    def finalize_pairing(
        self,
        receipt: PairingReceipt,
        *,
        confirmed_code: str,
        approved: bool,
    ) -> TrustedDevice:
        """Verify the receiver's signed approval and trust it locally."""

        with self._lock:
            session = self._outgoing.get(receipt.session_id)

            if (
                session is None
                or session.response is None
                or _utc_now() > session.expires_at
            ):
                raise PairingError(
                    "Outgoing pairing session does not exist or has expired."
                )

            if not approved:
                del self._outgoing[receipt.session_id]
                raise PairingError(
                    "Pairing was not approved on the initiating device."
                )

            if confirmed_code != session.verification_code:
                raise PairingError(
                    "Verification code does not match."
                )

            if (
                receipt.responder_device_id
                != session.challenge.challenger_device_id
                or receipt.transcript_digest != session.transcript_digest
                or not receipt.approved
            ):
                raise PairingError(
                    "Pairing receipt does not match the approved session."
                )

            responder_key = _dec(
                session.challenge.challenger_public_key
            )

            if not DeviceKeyStore.verify(
                responder_key,
                _canonical(receipt.signed_payload()),
                _dec(receipt.signature),
            ):
                raise PairingError(
                    "Responder receipt signature is invalid."
                )

            trusted_device = TrustedDevice(
                device_id=session.challenge.challenger_device_id,
                device_name=session.challenge.challenger_device_name,
                platform=session.challenge.challenger_platform,
                public_key=session.challenge.challenger_public_key,
                fingerprint=session.challenge.challenger_fingerprint,
                paired_at=_utc_now().isoformat(),
            )

            self.trusted_store.add_device(trusted_device)
            del self._outgoing[receipt.session_id]

            return trusted_device
