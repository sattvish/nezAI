
"""Device identity, registry, security and cross-device contracts."""

from nez_core.devices.contracts import (
    ApprovalDecision,
    ApprovalStatus,
    CapabilityRisk,
    DeviceCapability,
    DeviceTaskRequest,
    PermissionGrant,
    PermissionRequest,
)
from nez_core.devices.identity import (
    DeviceIdentity,
    DeviceIdentityStore,
    DeviceIdentityStoreError,
)
from nez_core.devices.keys import DeviceKeyStore, DeviceKeyStoreError
from nez_core.devices.pairing import (
    PairingChallenge,
    PairingError,
    PairingOffer,
    PairingResponse,
    PairingService,
    TrustedDevice,
    TrustedDeviceStore,
    calculate_fingerprint,
)
from nez_core.devices.registry import (
    DeviceRecord,
    DeviceRegistry,
    DeviceRegistryError,
)

__all__ = [
    "ApprovalDecision",
    "ApprovalStatus",
    "CapabilityRisk",
    "DeviceCapability",
    "DeviceIdentity",
    "DeviceIdentityStore",
    "DeviceIdentityStoreError",
    "DeviceKeyStore",
    "DeviceKeyStoreError",
    "DeviceRecord",
    "DeviceRegistry",
    "DeviceRegistryError",
    "DeviceTaskRequest",
    "PairingChallenge",
    "PairingError",
    "PairingOffer",
    "PairingResponse",
    "PairingService",
    "PermissionGrant",
    "PermissionRequest",
    "TrustedDevice",
    "TrustedDeviceStore",
    "calculate_fingerprint",
]
