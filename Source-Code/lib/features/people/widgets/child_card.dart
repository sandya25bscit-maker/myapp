import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/authorized_contact.dart';
import '../../../models/child_profile.dart';

class ChildCard extends StatelessWidget {
  const ChildCard({
    super.key,
    required this.child,
    required this.linkedContacts,
    required this.onEdit,
    required this.onDelete,
  });

  final ChildProfile child;
  final List<AuthorizedContact> linkedContacts;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = context.pickupColors;
    final hasMedical = child.medicalNotes.trim().isNotEmpty &&
        !child.medicalNotes.toLowerCase().startsWith('none');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: colorScheme.primaryContainer,
                  foregroundColor: colorScheme.onPrimaryContainer,
                  child: Text(
                    _initials(child.name),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        child.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${child.ageOrGrade} · ${child.schoolOrGroup}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit child profile',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete child profile',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs + 2,
              children: [
                StatusBadge(
                  label: child.roomOrGate,
                  icon: Icons.meeting_room_outlined,
                  backgroundColor: colorScheme.secondaryContainer,
                  foregroundColor: colorScheme.onSecondaryContainer,
                ),
                StatusBadge(
                  label:
                      '${linkedContacts.length} authorized ${linkedContacts.length == 1 ? 'adult' : 'adults'}',
                  icon: Icons.verified_user_outlined,
                  backgroundColor: linkedContacts.isNotEmpty
                      ? colors.readyContainer
                      : colors.warningContainer,
                  foregroundColor: linkedContacts.isNotEmpty
                      ? colors.onReadyContainer
                      : colors.onWarningContainer,
                ),
                if (hasMedical)
                  StatusBadge(
                    label: 'Medical Note',
                    icon: Icons.medical_information_outlined,
                    backgroundColor: colors.warningContainer,
                    foregroundColor: colors.onWarningContainer,
                  ),
              ],
            ),
            if (child.medicalNotes.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.sm + 2),
                decoration: BoxDecoration(
                  color: hasMedical
                      ? colors.warningContainer.withValues(alpha: 0.45)
                      : colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.medical_services_outlined,
                      size: 16,
                      color: hasMedical
                          ? colors.onWarningContainer
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        child.medicalNotes,
                        style: textTheme.bodySmall?.copyWith(
                          color: hasMedical
                              ? colors.onWarningContainer
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (linkedContacts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Authorized: ${linkedContacts.map((c) => '${c.name} (${c.relationship})').join(' · ')}',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
