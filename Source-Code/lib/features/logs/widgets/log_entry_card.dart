import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/handoff_log_entry.dart';

class LogEntryCard extends StatelessWidget {
  const LogEntryCard({
    super.key,
    required this.entry,
    required this.onDelete,
  });

  final HandoffLogEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = context.pickupColors;

    final badgeBg =
        entry.isDrill ? colorScheme.secondaryContainer : colors.urgentContainer;
    final badgeFg = entry.isDrill
        ? colorScheme.onSecondaryContainer
        : colors.onUrgentContainer;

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
                  radius: 22,
                  backgroundColor: badgeBg,
                  foregroundColor: badgeFg,
                  child: Icon(
                    entry.isDrill
                        ? Icons.assignment_turned_in_outlined
                        : Icons.warning_amber_rounded,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.childName} → ${entry.pickedUpByName}',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${entry.siteName} · ${DateFormatters.dateTime(entry.timestamp)}',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Delete log entry',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline,
                    color: colorScheme.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm + 2),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                StatusBadge(
                  label: entry.isDrill ? 'Practice Drill' : 'Real Incident',
                  icon: entry.isDrill
                      ? Icons.event_available_outlined
                      : Icons.priority_high_rounded,
                  backgroundColor: badgeBg,
                  foregroundColor: badgeFg,
                ),
                StatusBadge(
                  label:
                      entry.codeVerified ? 'Code Verified' : 'Code Pending',
                  icon: entry.codeVerified
                      ? Icons.check_circle_outline
                      : Icons.error_outline,
                  backgroundColor: entry.codeVerified
                      ? colors.readyContainer
                      : colors.warningContainer,
                  foregroundColor: entry.codeVerified
                      ? colors.onReadyContainer
                      : colors.onWarningContainer,
                ),
                StatusBadge(
                  label: entry.idVerified ? 'Photo ID Checked' : 'No ID Check',
                  icon: entry.idVerified
                      ? Icons.badge_outlined
                      : Icons.help_outline,
                  backgroundColor: entry.idVerified
                      ? colors.readyContainer
                      : colorScheme.surfaceContainerHighest,
                  foregroundColor: entry.idVerified
                      ? colors.onReadyContainer
                      : colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            if (entry.notes.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                entry.notes,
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
