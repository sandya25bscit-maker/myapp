import '../../models/authorized_contact.dart';
import '../../models/pickup_plan_state.dart';

enum PlanGapTarget {
  circle,
  sites,
  passes,
  codeVault,
  children,
}

class PlanGap {
  const PlanGap({
    required this.id,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.target,
  });

  final String id;
  final String title;
  final String description;
  final String actionLabel;
  final PlanGapTarget target;
}

/// Intelligent Plan Checker that detects conflicts and readiness gaps.
abstract final class PlanGapDetector {
  static List<PlanGap> analyze(PickupPlanState state, {DateTime? now}) {
    final gaps = <PlanGap>[];
    final current = now ?? DateTime.now();

    final hasBackup = state.contacts
        .any((c) => c.priority != ContactPriority.primary && c.isAuthorized);
    if (!hasBackup) {
      gaps.add(
        const PlanGap(
          id: 'gap_backup',
          title: 'Missing backup pickup adult',
          description:
              'Add at least one authorized backup adult in case the primary guardian is delayed.',
          actionLabel: 'Add Backup',
          target: PlanGapTarget.circle,
        ),
      );
    }

    final hasEmergencyContact = state.contacts
        .any((c) => c.category == ContactCategory.emergencyContact);
    if (!hasEmergencyContact && state.contacts.length < 2) {
      gaps.add(
        const PlanGap(
          id: 'gap_emergency_contact',
          title: 'Missing emergency contact',
          description:
              'Include an emergency contact for rapid neighborhood or school coordination.',
          actionLabel: 'Add Contact',
          target: PlanGapTarget.circle,
        ),
      );
    }

    if (state.sites.isEmpty || state.selectedRallyZone.trim().isEmpty) {
      gaps.add(
        const PlanGap(
          id: 'gap_rally_zone',
          title: 'Missing rally zone information',
          description:
              'Set a primary pickup site and color-coded rally zone so everyone meets at the same spot.',
          actionLabel: 'Set Rally Zone',
          target: PlanGapTarget.sites,
        ),
      );
    }

    final hasExpiredPass =
        state.oneTimePasses.any((p) => p.isExpiredAt(current));
    if (hasExpiredPass) {
      gaps.add(
        const PlanGap(
          id: 'gap_expired_pass',
          title: 'Expired pickup authorization',
          description:
              'One or more One-Time Backup Passes have expired. Issue a fresh pass if still needed.',
          actionLabel: 'Review Passes',
          target: PlanGapTarget.passes,
        ),
      );
    }

    if (state.effectiveVault.needsRotation) {
      gaps.add(
        const PlanGap(
          id: 'gap_codeword',
          title: 'Outdated code word',
          description:
              'Your family secret code word is due for rotation to keep handoffs secure.',
          actionLabel: 'Rotate Code',
          target: PlanGapTarget.codeVault,
        ),
      );
    }

    final hasIncompleteChild = state.children.isEmpty ||
        state.children.any(
          (c) =>
              c.roomOrGate.trim().isEmpty ||
              c.schoolOrGroup.trim().isEmpty ||
              c.authorizedContactIds.isEmpty,
        );
    if (hasIncompleteChild) {
      gaps.add(
        const PlanGap(
          id: 'gap_child_profile',
          title: 'Incomplete child profile',
          description:
              'Ensure every child has a school/gate and at least one linked pickup adult.',
          actionLabel: 'Update Profile',
          target: PlanGapTarget.children,
        ),
      );
    }

    return gaps;
  }
}
