import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../models/pickup_plan_state.dart';
import '../../../models/response_step.dart';
import '../../../state/plan_scope.dart';

class LiveResponseChecklistCard extends StatelessWidget {
  const LiveResponseChecklistCard({super.key});

  Future<void> _handleStepAction(
    BuildContext context,
    ResponseStep step,
  ) async {
    if (step.isCompleted) return;
    final controller = PlanScope.of(context);
    final state = controller.state;

    if (step.id == 'resp_2' && state.contacts.isNotEmpty) {
      final chosen = await showDialog<String>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: const Text('Assign Authorized Pickup Adult'),
          children: state.contacts
              .map(
                (c) => SimpleDialogOption(
                  onPressed: () => Navigator.of(ctx).pop(c.name),
                  child: Text('${c.name} (${c.relationship})'),
                ),
              )
              .toList(),
        ),
      );
      if (chosen == null) return;
      await controller.completeResponseStep(step.id, assignedAdultName: chosen);
      return;
    }

    if (step.id == 'resp_3') {
      final child = state.children.isNotEmpty ? state.children.first : null;
      final site = state.primarySite;
      final vault = state.effectiveVault;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Guardian Handoff Pass'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Child: ${child?.name ?? 'Child Profile'}'),
              Text('School / Gate: ${child?.schoolOrGroup ?? 'School'} · ${child?.roomOrGate ?? 'Gate'}'),
              Text('Rally Zone: ${site?.name ?? 'Primary Gate'}'),
              const SizedBox(height: 8),
              Text(
                'Code Word: ${vault.codeWord}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                vault.phoneticHint,
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Pass Shown · Mark Complete'),
            ),
          ],
        ),
      );
      await controller.completeResponseStep(step.id);
      return;
    }

    await controller.completeResponseStep(step.id);
    if (step.id == 'resp_4' && context.mounted) {
      await controller.setSafetyMode(SafetyMode.allClear);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final steps = controller.state.effectiveResponseSteps;
    final completedCount = steps.where((s) => s.isCompleted).length;
    final nextStep = steps.where((s) => !s.isCompleted).firstOrNull;
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Live Step-by-Step Response',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Chip(
                  label: Text('$completedCount / ${steps.length}'),
                  visualDensity: VisualDensity.compact,
                ),
                if (completedCount > 0)
                  IconButton(
                    tooltip: 'Reset response steps',
                    onPressed: controller.resetResponseSteps,
                    icon: const Icon(Icons.refresh, size: 20),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: steps.isEmpty ? 0 : completedCount / steps.length,
                minHeight: 7,
                color: colors.ready,
              ),
            ),
            if (nextStep != null) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.urgentContainer.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.urgent.withValues(alpha: 0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'NEXT ACTION · STEP ${nextStep.order}',
                      style: textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onUrgentContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nextStep.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onUrgentContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nextStep.subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onUrgentContainer,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.urgent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => _handleStepAction(context, nextStep),
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Complete Next Step'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            ...steps.map((step) {
              final done = step.isCompleted;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 16,
                  backgroundColor: done
                      ? colors.readyContainer
                      : colorScheme.surfaceContainerHighest,
                  foregroundColor:
                      done ? colors.onReadyContainer : colorScheme.onSurface,
                  child: done
                      ? const Icon(Icons.check, size: 16)
                      : Text(
                          '${step.order}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
                title: Text(
                  step.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    decoration: done ? TextDecoration.lineThrough : null,
                  ),
                ),
                subtitle: Text(
                  done
                      ? 'Completed at ${DateFormatters.dateTime(step.completedAt!)}${step.assignedAdultName != null ? ' · ${step.assignedAdultName}' : ''}'
                      : step.subtitle,
                  style: textTheme.bodySmall,
                ),
                trailing: done
                    ? Icon(Icons.lock_clock_outlined,
                        size: 18, color: colors.ready)
                    : TextButton(
                        onPressed: () => _handleStepAction(context, step),
                        child: const Text('Done'),
                      ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
