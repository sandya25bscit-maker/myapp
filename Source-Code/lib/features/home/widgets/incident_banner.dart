import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/status_badge.dart';

class IncidentBanner extends StatelessWidget {
  const IncidentBanner({
    super.key,
    required this.isActive,
    required this.primarySiteName,
    required this.onToggle,
    required this.onOpenPlan,
  });

  final bool isActive;
  final String? primarySiteName;
  final VoidCallback onToggle;
  final VoidCallback onOpenPlan;

  @override
  Widget build(BuildContext context) {
    final colors = context.pickupColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final bg = isActive ? colors.urgentContainer : colorScheme.primaryContainer;
    final fg =
        isActive ? colors.onUrgentContainer : colorScheme.onPrimaryContainer;
    final accent = isActive ? colors.urgent : colorScheme.primary;

    return Card(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        side: BorderSide(color: accent.withValues(alpha: 0.45), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(
                  label: isActive ? 'INCIDENT MODE ACTIVE' : 'STANDBY · READY',
                  icon: isActive
                      ? Icons.warning_amber_rounded
                      : Icons.verified_user_outlined,
                  backgroundColor: accent,
                  foregroundColor: Colors.white,
                ),
                const Spacer(),
                Icon(
                  isActive
                      ? Icons.emergency_share_outlined
                      : Icons.shield_outlined,
                  color: fg,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            Text(
              isActive
                  ? 'Follow the during-incident pickup steps calmly'
                  : 'Your emergency child pickup plan is ready offline',
              style: textTheme.titleMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              isActive
                  ? 'Primary site: ${primarySiteName ?? "Not set yet"}. Bring photo ID and verify shared codewords before departure.'
                  : 'All children, authorized contacts, verification codes, and reunification gates are stored on this device.',
              style: textTheme.bodyMedium?.copyWith(
                color: fg.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: accent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: onToggle,
                  icon: Icon(
                    isActive
                        ? Icons.check_circle_outline
                        : Icons.priority_high_rounded,
                  ),
                  label: Text(
                    isActive ? 'Stand Down Mode' : 'Activate Incident Mode',
                  ),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: fg,
                    side: BorderSide(color: fg.withValues(alpha: 0.45)),
                  ),
                  onPressed: onOpenPlan,
                  icon: const Icon(Icons.emergency_outlined),
                  label: Text(
                    isActive
                        ? 'Open During-Incident Steps'
                        : 'Start Pickup Response',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
