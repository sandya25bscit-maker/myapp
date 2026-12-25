import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../models/checklist_item.dart';
import '../../state/plan_scope.dart';
import 'widgets/add_step_sheet.dart';
import 'widgets/checklist_tile.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  PlanPhase _phase = PlanPhase.before;

  Future<void> _openAddStep(BuildContext context, int nextOrder) async {
    final controller = PlanScope.of(context);
    final item = await showModalBottomSheet<ChecklistItem>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddStepSheet(phase: _phase, nextOrder: nextOrder),
    );
    if (item != null) {
      await controller.addChecklistItem(item);
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final controller = PlanScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Reset ${_phase.label} checklist?'),
        content: const Text(
          'This clears all checkmarks in the current phase so you can run a fresh drill or response.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.resetChecklistPhase(_phase);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final state = controller.state;
    final items = state.checklistFor(_phase);
    final doneCount = items.where((i) => i.isCompleted).length;
    final totalCount = items.length;
    final ratio = totalCount == 0 ? 0.0 : doneCount / totalCount;
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.pickupColors;
    final isDuring = _phase == PlanPhase.during;
    final accent = isDuring ? colors.urgent : colorScheme.primary;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final switcher = SegmentedButton<PlanPhase>(
                    segments: [
                      ButtonSegment(
                        value: PlanPhase.before,
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: Text(
                          'Before (${state.readiness.beforeCompleted}/${state.readiness.beforeTotal})',
                        ),
                      ),
                      ButtonSegment(
                        value: PlanPhase.during,
                        icon: const Icon(Icons.warning_amber_rounded),
                        label: Text(
                          'During (${state.readiness.duringCompleted}/${state.readiness.duringTotal})',
                        ),
                      ),
                    ],
                    selected: {_phase},
                    onSelectionChanged: (values) =>
                        setState(() => _phase = values.first),
                  );

                  final actions = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton.icon(
                        onPressed: doneCount > 0
                            ? () => _confirmReset(context)
                            : null,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Reset'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton.icon(
                        onPressed: () => _openAddStep(context, totalCount + 1),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Step'),
                      ),
                    ],
                  );

                  if (constraints.maxWidth >= 600) {
                    return Row(
                      children: [
                        Expanded(child: switcher),
                        const SizedBox(width: AppSpacing.sm),
                        actions,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      switcher,
                      const SizedBox(height: AppSpacing.sm),
                      actions,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                color: isDuring
                    ? colors.urgentContainer.withValues(alpha: 0.45)
                    : colorScheme.primaryContainer.withValues(alpha: 0.45),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isDuring
                                  ? 'During-Incident Action Guide'
                                  : 'Before-Incident Preparedness',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            '$doneCount of $totalCount done',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: accent,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isDuring
                            ? 'Tap any step to expand practical pickup instructions. Work top to bottom calmly.'
                            : 'Complete these steps ahead of time to raise your readiness score and reduce stress during an incident.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          color: accent,
                          backgroundColor: colorScheme.surfaceContainerHighest,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: items.isEmpty
                    ? EmptyStateView(
                        icon: Icons.checklist_outlined,
                        title: 'No checklist steps',
                        message:
                            'Add custom steps tailored to your school or neighborhood pickup routine.',
                        actionLabel: 'Add Step',
                        onAction: () => _openAddStep(context, 1),
                      )
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return ChecklistTile(
                            item: item,
                            onToggle: () =>
                                controller.toggleChecklistItem(item.id),
                            onDelete: item.isCustom
                                ? () => controller.deleteChecklistItem(item.id)
                                : null,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
