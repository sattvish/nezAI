
import unittest
from uuid import uuid4

from nez_core.devices.contracts import (
    ApprovalDecision,
    ApprovalStatus,
    CapabilityRisk,
    DeviceCapability,
    DeviceTaskRequest,
    PermissionGrant,
    PermissionRequest,
)


DEVICE_A = "b3d2f3f4-1f80-4c8a-8b9d-1b8a1b2c3d4e"
DEVICE_B = "c4e3f4a5-2a91-4d9b-9c0e-2c9b2c3d4e5f"

CREATED_AT = "2026-12-27T10:00:00+00:00"
EXPIRES_AT = "2026-12-27T11:00:00+00:00"


class DeviceCapabilityTests(unittest.TestCase):
    def setUp(self) -> None:
        self.capability = DeviceCapability(
            capability_id="image.search",
            version="1.0",
            display_name="Search Images",
            description="Search images stored on this device.",
            permission_scope="media.read",
            risk_level=CapabilityRisk.MEDIUM,
            requires_approval=True,
        )

    def test_capability_creation(self) -> None:
        self.assertEqual(self.capability.capability_id, "image.search")
        self.assertEqual(self.capability.risk_level, CapabilityRisk.MEDIUM)
        self.assertTrue(self.capability.requires_approval)

    def test_capability_serialization_round_trip(self) -> None:
        restored = DeviceCapability.from_dict(self.capability.to_dict())

        self.assertEqual(restored, self.capability)

    def test_invalid_capability_id_is_rejected(self) -> None:
        with self.assertRaises(ValueError):
            DeviceCapability(
                capability_id="Image Search",
                version="1.0",
                display_name="Search Images",
                description="Search images.",
                permission_scope="media.read",
                risk_level=CapabilityRisk.LOW,
            )

    def test_empty_permission_scope_is_rejected(self) -> None:
        with self.assertRaises(ValueError):
            DeviceCapability(
                capability_id="image.search",
                version="1.0",
                display_name="Search Images",
                description="Search images.",
                permission_scope=" ",
                risk_level=CapabilityRisk.LOW,
            )


class PermissionRequestTests(unittest.TestCase):
    def setUp(self) -> None:
        self.request = PermissionRequest.create(
            requesting_device_id=DEVICE_A,
            target_device_id=DEVICE_B,
            capability_id="image.search",
            permission_scope="media.read",
            reason="Find a selected image on the Android device.",
            requested_at=CREATED_AT,
            expires_at=EXPIRES_AT,
        )

    def test_request_creation_generates_id(self) -> None:
        self.assertTrue(self.request.request_id)
        self.assertEqual(self.request.requesting_device_id, DEVICE_A)
        self.assertEqual(self.request.target_device_id, DEVICE_B)

    def test_request_serialization_round_trip(self) -> None:
        restored = PermissionRequest.from_dict(self.request.to_dict())

        self.assertEqual(restored, self.request)

    def test_request_cannot_target_same_device(self) -> None:
        with self.assertRaises(ValueError):
            PermissionRequest.create(
                requesting_device_id=DEVICE_A,
                target_device_id=DEVICE_A,
                capability_id="image.search",
                permission_scope="media.read",
                reason="Test request.",
                requested_at=CREATED_AT,
                expires_at=EXPIRES_AT,
            )

    def test_expiry_must_follow_request_time(self) -> None:
        with self.assertRaises(ValueError):
            PermissionRequest.create(
                requesting_device_id=DEVICE_A,
                target_device_id=DEVICE_B,
                capability_id="image.search",
                permission_scope="media.read",
                reason="Test request.",
                requested_at=EXPIRES_AT,
                expires_at=CREATED_AT,
            )

    def test_timezone_is_required(self) -> None:
        with self.assertRaises(ValueError):
            PermissionRequest.create(
                requesting_device_id=DEVICE_A,
                target_device_id=DEVICE_B,
                capability_id="image.search",
                permission_scope="media.read",
                reason="Test request.",
                requested_at="2026-12-27T10:00:00",
                expires_at=EXPIRES_AT,
            )


class ApprovalDecisionTests(unittest.TestCase):
    def test_approved_decision(self) -> None:
        decision = ApprovalDecision(
            request_id=str(uuid4()),
            status=ApprovalStatus.APPROVED,
            decided_by_device_id=DEVICE_B,
            decided_at=CREATED_AT,
            reason="User approved access.",
        )

        restored = ApprovalDecision.from_dict(decision.to_dict())

        self.assertEqual(restored, decision)

    def test_denied_decision(self) -> None:
        decision = ApprovalDecision(
            request_id=str(uuid4()),
            status=ApprovalStatus.DENIED,
            decided_by_device_id=DEVICE_B,
            decided_at=CREATED_AT,
        )

        self.assertEqual(decision.status, ApprovalStatus.DENIED)

    def test_invalid_decision_status_is_rejected(self) -> None:
        with self.assertRaises(ValueError):
            ApprovalDecision(
                request_id=str(uuid4()),
                status="pending",
                decided_by_device_id=DEVICE_B,
                decided_at=CREATED_AT,
            )


class PermissionGrantTests(unittest.TestCase):
    def setUp(self) -> None:
        self.grant = PermissionGrant.create(
            grantee_device_id=DEVICE_A,
            granting_device_id=DEVICE_B,
            capability_id="image.search",
            permission_scope="media.read",
            granted_at=CREATED_AT,
            expires_at=EXPIRES_AT,
        )

    def test_grant_creation(self) -> None:
        self.assertTrue(self.grant.grant_id)
        self.assertEqual(self.grant.grantee_device_id, DEVICE_A)
        self.assertEqual(self.grant.granting_device_id, DEVICE_B)

    def test_grant_serialization_round_trip(self) -> None:
        restored = PermissionGrant.from_dict(self.grant.to_dict())

        self.assertEqual(restored, self.grant)

    def test_grant_can_have_no_expiry(self) -> None:
        grant = PermissionGrant.create(
            grantee_device_id=DEVICE_A,
            granting_device_id=DEVICE_B,
            capability_id="image.search",
            permission_scope="media.read",
            granted_at=CREATED_AT,
        )

        self.assertIsNone(grant.expires_at)

    def test_grant_cannot_expire_before_it_is_issued(self) -> None:
        with self.assertRaises(ValueError):
            PermissionGrant.create(
                grantee_device_id=DEVICE_A,
                granting_device_id=DEVICE_B,
                capability_id="image.search",
                permission_scope="media.read",
                granted_at=EXPIRES_AT,
                expires_at=CREATED_AT,
            )

    def test_device_cannot_grant_permission_to_itself(self) -> None:
        with self.assertRaises(ValueError):
            PermissionGrant.create(
                grantee_device_id=DEVICE_A,
                granting_device_id=DEVICE_A,
                capability_id="image.search",
                permission_scope="media.read",
                granted_at=CREATED_AT,
            )


class DeviceTaskRequestTests(unittest.TestCase):
    def setUp(self) -> None:
        self.task = DeviceTaskRequest.create(
            requesting_device_id=DEVICE_A,
            target_device_id=DEVICE_B,
            capability_id="image.search",
            payload={
                "query": "motorcycle",
                "limit": 10,
            },
            created_at=CREATED_AT,
            expires_at=EXPIRES_AT,
        )

    def test_task_creation(self) -> None:
        self.assertTrue(self.task.task_id)
        self.assertEqual(self.task.capability_id, "image.search")
        self.assertEqual(self.task.payload["query"], "motorcycle")

    def test_task_serialization_round_trip(self) -> None:
        restored = DeviceTaskRequest.from_dict(self.task.to_dict())

        self.assertEqual(restored, self.task)

    def test_task_rejects_non_json_payload(self) -> None:
        with self.assertRaises(ValueError):
            DeviceTaskRequest.create(
                requesting_device_id=DEVICE_A,
                target_device_id=DEVICE_B,
                capability_id="image.search",
                payload={"invalid": object()},
                created_at=CREATED_AT,
                expires_at=EXPIRES_AT,
            )

    def test_task_rejects_non_mapping_payload(self) -> None:
        with self.assertRaises(ValueError):
            DeviceTaskRequest.create(
                requesting_device_id=DEVICE_A,
                target_device_id=DEVICE_B,
                capability_id="image.search",
                payload=["not", "an", "object"],
                created_at=CREATED_AT,
                expires_at=EXPIRES_AT,
            )

    def test_task_expiry_must_follow_creation(self) -> None:
        with self.assertRaises(ValueError):
            DeviceTaskRequest.create(
                requesting_device_id=DEVICE_A,
                target_device_id=DEVICE_B,
                capability_id="image.search",
                payload={},
                created_at=EXPIRES_AT,
                expires_at=CREATED_AT,
            )

    def test_task_cannot_target_requesting_device(self) -> None:
        with self.assertRaises(ValueError):
            DeviceTaskRequest.create(
                requesting_device_id=DEVICE_A,
                target_device_id=DEVICE_A,
                capability_id="image.search",
                payload={},
                created_at=CREATED_AT,
                expires_at=EXPIRES_AT,
            )


if __name__ == "__main__":
    unittest.main()
