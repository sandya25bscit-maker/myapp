import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/authorized_contact.dart';

class ContactCard extends StatefulWidget {
  const ContactCard({
    super.key,
    required this.contact,
    required this.linkedChildrenCount,
    required this.onEdit,
    required this.onDelete,
  });

  final AuthorizedContact contact;
  final int linkedChildrenCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<ContactCard> {
  bool _codeVisible = false;

  String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _copy(BuildContext context, String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final contact = widget.contact;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = context.pickupColors;

    final (badgeBg, badgeFg, badgeIcon) = switch (contact.priority) {
      ContactPriority.primary => (
          colors.readyContainer,
          colors.onReadyContainer,
          Icons.star_outline_rounded,
        ),
      ContactPriority.backup => (
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
          Icons.shield_outlined,
        ),
      ContactPriority.emergencyOnly => (
          colors.warningContainer,
          colors.onWarningContainer,
          Icons.priority_high_rounded,
        ),
    };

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
                  backgroundColor: badgeBg,
                  foregroundColor: badgeFg,
                  child: Text(
                    _initials(contact.name),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: badgeFg,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        contact.relationship,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          StatusBadge(
                            label: contact.priority.label,
                            icon: badgeIcon,
                            backgroundColor: badgeBg,
                            foregroundColor: badgeFg,
                          ),
                          StatusBadge(
                            label: contact.category.label,
                            icon: Icons.group_outlined,
                            backgroundColor: colorScheme.secondaryContainer,
                            foregroundColor: colorScheme.onSecondaryContainer,
                          ),
                          StatusBadge(
                            label: contact.isAuthorized
                                ? 'Authorized'
                                : 'Pending',
                            icon: contact.isAuthorized
                                ? Icons.verified_outlined
                                : Icons.hourglass_empty_rounded,
                            backgroundColor: contact.isAuthorized
                                ? colors.readyContainer
                                : colors.warningContainer,
                            foregroundColor: contact.isAuthorized
                                ? colors.onReadyContainer
                                : colors.onWarningContainer,
                          ),
                          if (contact.requiresPhotoId)
                            StatusBadge(
                              label: 'Photo ID',
                              icon: Icons.badge_outlined,
                              backgroundColor:
                                  colorScheme.surfaceContainerHighest,
                              foregroundColor: colorScheme.onSurfaceVariant,
                            ),
                          StatusBadge(
                            label:
                                '${widget.linkedChildrenCount} ${widget.linkedChildrenCount == 1 ? 'child' : 'children'}',
                            icon: Icons.child_care_outlined,
                            backgroundColor: colorScheme.primaryContainer,
                            foregroundColor: colorScheme.onPrimaryContainer,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Availability: ${contact.availability}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit contact',
                  onPressed: widget.onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete contact',
                  onPressed: widget.onDelete,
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
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.phone_outlined, size: 16),
                  label: Text(contact.phone),
                  onPressed: () => _copy(context, contact.phone, 'Phone number'),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.key_outlined,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _codeVisible ? contact.verificationCode : '••••••••',
                        style: textTheme.labelLarge?.copyWith(
                          fontFamily: 'monospace',
                          letterSpacing: _codeVisible ? 1.1 : 2.0,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        tooltip: _codeVisible ? 'Hide codeword' : 'Show codeword',
                        onPressed: () =>
                            setState(() => _codeVisible = !_codeVisible),
                        icon: Icon(
                          _codeVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        tooltip: 'Copy codeword',
                        onPressed: () => _copy(
                          context,
                          contact.verificationCode,
                          'Verification codeword',
                        ),
                        icon: const Icon(Icons.copy_outlined, size: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (contact.notes.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                contact.notes,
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
