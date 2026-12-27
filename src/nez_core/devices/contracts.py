
"""Shared contracts for device capabilities, permissions and tasks."""

import json
import re
from dataclasses import dataclass
from datetime import datetime
from enum import StrEnum
from typing import Any, Mapping
from uuid import UUID, uuid4


_CAPABILITY_PATTERN = re.compile(
    r"^[a-z][a-z0-9]*(?:\.[a-z][a-z0-9_]*)+$"
)


class CapabilityRisk(StrEnum):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"


class ApprovalStatus(StrEnum):
    APPROVED = "approved"
    DENIED = "denied"


def _validate_uuid(value: str, field_name: str) -> None:
    try:
        UUID(value)
    except (ValueError, TypeError, AttributeError) as exc:
        raise ValueError(f"{field_name} must be a valid UUID.") from exc


def _validate_capability_id(value: str) -> None:
    if not _CAPABILITY_PATTERN.fullmatch(value):
        raise ValueError(
            "Capability ID must use a namespaced format, "
            "such as 'image.search'."
        )


def _validate_timestamp(value: str, field_name: str) -> datetime:
    if not isinstance(value, str) or not value.strip():
        raise ValueError(f"{field_name} cannot be empty.")

    try:
        parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
    except ValueError as exc:
        raise ValueError(
            f"{field_name} must be a valid ISO 8601 timestamp."
        ) from exc

    if parsed.tzinfo is None:
        raise ValueError(f"{field_name} must include a timezone.")

    return parsed


@dataclass(frozen=True, slots=True)
class DeviceCapability:
    """Describes one capability exposed by a device."""

    capability_id: str
    version: str
    display_name: str
    description: str
    permission_scope: str
    risk_level: CapabilityRisk
    requires_approval: bool = True

    def __post_init__(self) -> None:
        _validate_capability_id(self.capability_id)

        if not self.version.strip():
            raise ValueError("Capability version cannot be empty.")

        if not self.display_name.strip():
            raise ValueError("Capability display name cannot be empty.")

        if not self.description.strip():
            raise ValueError("Capability description cannot be empty.")

        if not self.permission_scope.strip():
            raise ValueError("Permission scope cannot be empty.")

        if not isinstance(self.risk_level, CapabilityRisk):
            raise ValueError("Invalid capability risk level.")

        if not isinstance(self.requires_approval, bool):
            raise ValueError("requires_approval must be a boolean.")

    def to_dict(self) -> dict[str, Any]:
        return {
            "capability_id": self.capability_id,
            "version": self.version,
            "display_name": self.display_name,
            "description": self.description,
            "permission_scope": self.permission_scope,
            "risk_level": self.risk_level.value,
            "requires_approval": self.requires_approval,
        }

    @classmethod
    def from_dict(cls, data: Mapping[str, Any]) -> "DeviceCapability":
        return cls(
            capability_id=data["capability_id"],
            version=data["version"],
            display_name=data["display_name"],
            description=data["description"],
            permission_scope=data["permission_scope"],
            risk_level=CapabilityRisk(data["risk_level"]),
            requires_approval=data.get("requires_approval", True),
        )


@dataclass(frozen=True, slots=True)
class PermissionRequest:
    """Requests permission from a target device."""

    request_id: str
    requesting_device_id: str
    target_device_id: str
    capability_id: str
    permission_scope: str
    reason: str
    requested_at: str
    expires_at: str

    def __post_init__(self) -> None:
        _validate_uuid(self.request_id, "Request ID")
        _validate_uuid(self.requesting_device_id, "Requesting device ID")
        _validate_uuid(self.target_device_id, "Target device ID")
        _validate_capability_id(self.capability_id)

        if self.requesting_device_id == self.target_device_id:
            raise ValueError("A device cannot request permission from itself.")

        if not self.permission_scope.strip():
            raise ValueError("Permission scope cannot be empty.")

        if not self.reason.strip():
            raise ValueError("Permission request reason cannot be empty.")

        requested = _validate_timestamp(
            self.requested_at,
            "Requested timestamp",
        )
        expires = _validate_timestamp(
            self.expires_at,
            "Expiry timestamp",
        )

        if expires <= requested:
            raise ValueError("Permission request must expire after creation.")

    @classmethod
    def create(
        cls,
        requesting_device_id: str,
        target_device_id: str,
        capability_id: str,
        permission_scope: str,
        reason: str,
        requested_at: str,
        expires_at: str,
    ) -> "PermissionRequest":
        return cls(
            request_id=str(uuid4()),
            requesting_device_id=requesting_device_id,
            target_device_id=target_device_id,
            capability_id=capability_id,
            permission_scope=permission_scope,
            reason=reason,
            requested_at=requested_at,
            expires_at=expires_at,
        )

    def to_dict(self) -> dict[str, str]:
        return {
            "request_id": self.request_id,
            "requesting_device_id": self.requesting_device_id,
            "target_device_id": self.target_device_id,
            "capability_id": self.capability_id,
            "permission_scope": self.permission_scope,
            "reason": self.reason,
            "requested_at": self.requested_at,
            "expires_at": self.expires_at,
        }

    @classmethod
    def from_dict(cls, data: Mapping[str, Any]) -> "PermissionRequest":
        return cls(**{
            key: data[key]
            for key in (
                "request_id",
                "requesting_device_id",
                "target_device_id",
                "capability_id",
                "permission_scope",
                "reason",
                "requested_at",
                "expires_at",
            )
        })


@dataclass(frozen=True, slots=True)
class ApprovalDecision:
    """Records the target device owner's decision."""

    request_id: str
    status: ApprovalStatus
    decided_by_device_id: str
    decided_at: str
    reason: str | None = None

    def __post_init__(self) -> None:
        _validate_uuid(self.request_id, "Request ID")
        _validate_uuid(self.decided_by_device_id, "Approving device ID")
        _validate_timestamp(self.decided_at, "Decision timestamp")

        if not isinstance(self.status, ApprovalStatus):
            raise ValueError("Invalid approval status.")

        if self.reason is not None and not self.reason.strip():
            raise ValueError("Decision reason cannot be blank.")

    def to_dict(self) -> dict[str, Any]:
        return {
            "request_id": self.request_id,
            "status": self.status.value,
            "decided_by_device_id": self.decided_by_device_id,
            "decided_at": self.decided_at,
            "reason": self.reason,
        }

    @classmethod
    def from_dict(cls, data: Mapping[str, Any]) -> "ApprovalDecision":
        return cls(
            request_id=data["request_id"],
            status=ApprovalStatus(data["status"]),
            decided_by_device_id=data["decided_by_device_id"],
            decided_at=data["decided_at"],
            reason=data.get("reason"),
        )


@dataclass(frozen=True, slots=True)
class PermissionGrant:
    """Represents approved, scoped access granted to another device."""

    grant_id: str
    grantee_device_id: str
    granting_device_id: str
    capability_id: str
    permission_scope: str
    granted_at: str
    expires_at: str | None = None

    def __post_init__(self) -> None:
        _validate_uuid(self.grant_id, "Grant ID")
        _validate_uuid(self.grantee_device_id, "Grantee device ID")
        _validate_uuid(self.granting_device_id, "Granting device ID")
        _validate_capability_id(self.capability_id)

        if self.grantee_device_id == self.granting_device_id:
            raise ValueError("A device cannot grant permission to itself.")

        if not self.permission_scope.strip():
            raise ValueError("Permission scope cannot be empty.")

        granted = _validate_timestamp(self.granted_at, "Grant timestamp")

        if self.expires_at is not None:
            expires = _validate_timestamp(
                self.expires_at,
                "Grant expiry timestamp",
            )

            if expires <= granted:
                raise ValueError("Grant must expire after it is issued.")

    @classmethod
    def create(
        cls,
        grantee_device_id: str,
        granting_device_id: str,
        capability_id: str,
        permission_scope: str,
        granted_at: str,
        expires_at: str | None = None,
    ) -> "PermissionGrant":
        return cls(
            grant_id=str(uuid4()),
            grantee_device_id=grantee_device_id,
            granting_device_id=granting_device_id,
            capability_id=capability_id,
            permission_scope=permission_scope,
            granted_at=granted_at,
            expires_at=expires_at,
        )

    def to_dict(self) -> dict[str, Any]:
        return {
            "grant_id": self.grant_id,
            "grantee_device_id": self.grantee_device_id,
            "granting_device_id": self.granting_device_id,
            "capability_id": self.capability_id,
            "permission_scope": self.permission_scope,
            "granted_at": self.granted_at,
            "expires_at": self.expires_at,
        }

    @classmethod
    def from_dict(cls, data: Mapping[str, Any]) -> "PermissionGrant":
        return cls(
            grant_id=data["grant_id"],
            grantee_device_id=data["grantee_device_id"],
            granting_device_id=data["granting_device_id"],
            capability_id=data["capability_id"],
            permission_scope=data["permission_scope"],
            granted_at=data["granted_at"],
            expires_at=data.get("expires_at"),
        )


@dataclass(frozen=True, slots=True)
class DeviceTaskRequest:
    """Describes a task requested on a target device."""

    task_id: str
    requesting_device_id: str
    target_device_id: str
    capability_id: str
    payload: Mapping[str, Any]
    created_at: str
    expires_at: str

    def __post_init__(self) -> None:
        _validate_uuid(self.task_id, "Task ID")
        _validate_uuid(self.requesting_device_id, "Requesting device ID")
        _validate_uuid(self.target_device_id, "Target device ID")
        _validate_capability_id(self.capability_id)

        if self.requesting_device_id == self.target_device_id:
            raise ValueError("A device cannot target itself with a remote task.")

        if not isinstance(self.payload, Mapping):
            raise ValueError("Task payload must be an object.")

        try:
            json.dumps(dict(self.payload))
        except (TypeError, ValueError) as exc:
            raise ValueError("Task payload must contain JSON-compatible data.") from exc

        object.__setattr__(self, "payload", dict(self.payload))

        created = _validate_timestamp(self.created_at, "Task creation timestamp")
        expires = _validate_timestamp(self.expires_at, "Task expiry timestamp")

        if expires <= created:
            raise ValueError("Task must expire after creation.")

    @classmethod
    def create(
        cls,
        requesting_device_id: str,
        target_device_id: str,
        capability_id: str,
        payload: Mapping[str, Any],
        created_at: str,
        expires_at: str,
    ) -> "DeviceTaskRequest":
        return cls(
            task_id=str(uuid4()),
            requesting_device_id=requesting_device_id,
            target_device_id=target_device_id,
            capability_id=capability_id,
            payload=payload,
            created_at=created_at,
            expires_at=expires_at,
        )

    def to_dict(self) -> dict[str, Any]:
        return {
            "task_id": self.task_id,
            "requesting_device_id": self.requesting_device_id,
            "target_device_id": self.target_device_id,
            "capability_id": self.capability_id,
            "payload": dict(self.payload),
            "created_at": self.created_at,
            "expires_at": self.expires_at,
        }

    @classmethod
    def from_dict(cls, data: Mapping[str, Any]) -> "DeviceTaskRequest":
        return cls(
            task_id=data["task_id"],
            requesting_device_id=data["requesting_device_id"],
            target_device_id=data["target_device_id"],
            capability_id=data["capability_id"],
            payload=data["payload"],
            created_at=data["created_at"],
            expires_at=data["expires_at"],
        )
