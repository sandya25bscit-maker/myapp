import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../models/checklist_item.dart';
import '../../../state/plan_scope.dart';

class ChecklistTile extends StatefulWidget {
  const ChecklistTile({
    super.key,
    required this.item,
    required this.onToggle,
    this.onDelete,
  });

  final ChecklistItem item;
  final VoidCallback onToggle;
  final VoidCallback? onDelete;

  @override
  State<ChecklistTile> createState() => _ChecklistTileState();
}

class _ChecklistTileState extends State<ChecklistTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = context.pickupColors;
    final isDuring = item.phase == PlanPhase.during;
    final reducedMotion =
        PlanScope.maybeOf(context)?.state.reducedMotion ?? false;

    return AnimatedContainer(
      duration: reducedMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: item.isCompleted
            ? colors.readyContainer.withValues(alpha: 0.25)
            : colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        border: Border.all(
          color: item.isCompleted
              ? colors.ready.withValues(alpha: 0.45)
              : colorScheme.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: item.isCompleted,
                    onChanged: (_) => widget.onToggle(),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              decoration: item.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: item.isCompleted
                                  ? colorScheme.onSurfaceVariant
                                  : colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              StatusBadge(
                                label: item.category,
                                backgroundColor: isDuring
                                    ? colors.urgentContainer
                                    : colorScheme.secondaryContainer,
                                foregroundColor: isDuring
                                    ? colors.onUrgentContainer
                                    : colorScheme.onSecondaryContainer,
                              ),
                              if (item.isCustom)
                                StatusBadge(
                                  label: 'Custom',
                                  backgroundColor:
                                      colorScheme.primaryContainer,
                                  foregroundColor:
                                      colorScheme.onPrimaryContainer,
                                ),
                              if (item.completedAt != null)
                                Text(
                                  'Done ${DateFormatters.dateTime(item.completedAt!)}',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.ready,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (item.isCustom && widget.onDelete != null)
                    IconButton(
                      tooltip: 'Delete custom step',
                      onPressed: widget.onDelete,
                      icon: Icon(
                        Icons.delete_outline,
                        color: colorScheme.error,
                        size: 20,
                      ),
                    ),
                  IconButton(
                    tooltip: _expanded ? 'Hide guidance' : 'Show guidance',
                    onPressed: () => setState(() => _expanded = !_expanded),
                    icon: Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                    ),
                  ),
                ],
              ),
              if (_expanded) ...[
                const Divider(height: 16),
                Padding(
                  padding: const EdgeInsets.only(
                    left: 48,
                    right: AppSpacing.sm,
                    bottom: AppSpacing.xs,
                  ),
                  child: Text(
                    item.guidance,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
