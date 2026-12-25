import '../../models/auth_user.dart';

/// Role-based access control for PickupSafe's community-first architecture.
///
/// Prevents unauthorized access to children's personal information while
/// giving each community role the exact tools they need.
class RolePermissions {
  const RolePermissions(this.role);

  final UserRole role;

  /// Full CRUD on child profiles and pickup permissions.
  bool get canManageChildren => role == UserRole.parentGuardian;

  /// Access to children's private details (school room, medical/allergy notes).
  bool get canViewPrivateChildInfo =>
      role == UserRole.parentGuardian || role == UserRole.backupPickupAdult;

  /// Manage trusted pickup adults and verification codewords.
  bool get canManageContacts => role == UserRole.parentGuardian;

  /// View family verification codewords.
  bool get canViewCodewords =>
      role == UserRole.parentGuardian || role == UserRole.backupPickupAdult;

  /// Manage approved pickup locations and rally zones.
  bool get canManageSites =>
      role == UserRole.parentGuardian || role == UserRole.siteCoordinator;

  /// Add, edit, or reset preparedness checklists.
  bool get canManageChecklists =>
      role == UserRole.parentGuardian || role == UserRole.siteCoordinator;

  /// Record or review handoff logs and drills.
  bool get canLogHandoffs => role != UserRole.neighborHelper;

  /// Neighbor Helpers only see explicitly shared pickup instructions.
  bool get isRestrictedNeighbor => role == UserRole.neighborHelper;

  /// Site Coordinators focus on locations, community guidance, and handoffs.
  bool get isSiteCoordinator => role == UserRole.siteCoordinator;
}
