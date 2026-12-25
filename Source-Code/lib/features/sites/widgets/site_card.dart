import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/pickup_site.dart';

class SiteCard extends StatelessWidget {
  const SiteCard({
    super.key,
    required this.site,
    required this.onSetPrimary,
    required this.onEdit,
    required this.onDelete,
  });

  final PickupSite site;
  final VoidCallback onSetPrimary;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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

  IconData _iconForType(SiteType type) => switch (type) {
        SiteType.primaryGate => Icons.school_outlined,
        SiteType.backupReunification => Icons.location_city_outlined,
        SiteType.neighborhoodSafeSpot => Icons.home_outlined,
        SiteType.medicalShelter => Icons.local_hospital_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = context.pickupColors;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(
          color: site.isPrimary
              ? colors.ready
              : colorScheme.outlineVariant.withValues(alpha: 0.65),
          width: site.isPrimary ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: site.isPrimary
                      ? colors.readyContainer
                      : colorScheme.secondaryContainer,
                  foregroundColor: site.isPrimary
                      ? colors.onReadyContainer
                      : colorScheme.onSecondaryContainer,
                  child: Icon(_iconForType(site.type)),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.name,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          if (site.isPrimary)
                            StatusBadge(
                              label: 'PRIMARY SITE',
                              icon: Icons.star_rounded,
                              backgroundColor: colors.ready,
                              foregroundColor: Colors.white,
                            ),
                          StatusBadge(
                            label: site.type.label,
                            backgroundColor: colorScheme.secondaryContainer,
                            foregroundColor: colorScheme.onSecondaryContainer,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit site',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete site',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.place_outlined,
                  size: 18,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    site.address,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm + 2),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                site.directions,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.copy_outlined, size: 16),
                  label: const Text('Copy Address'),
                  onPressed: () => _copy(context, site.address, 'Address'),
                ),
                if (site.contactPhone.trim().isNotEmpty)
                  ActionChip(
                    avatar: const Icon(Icons.phone_outlined, size: 16),
                    label: Text(site.contactPhone),
                    onPressed: () =>
                        _copy(context, site.contactPhone, 'Site phone'),
                  ),
                if (!site.isPrimary)
                  TextButton.icon(
                    onPressed: onSetPrimary,
                    icon: const Icon(Icons.star_outline_rounded, size: 18),
                    label: const Text('Set as Primary'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
