import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../models/handoff_log_entry.dart';
import '../../state/plan_scope.dart';
import '../incident/incident_mode_screen.dart';
import 'widgets/add_log_sheet.dart';
import 'widgets/log_entry_card.dart';

enum _LogFilter { all, drill, incident }

class LogsScreen extends StatefulWidget {
  const LogsScreen({super.key});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  _LogFilter _filter = _LogFilter.all;

  Future<void> _openAddLog(BuildContext context) async {
    final controller = PlanScope.of(context);
    final state = controller.state;
    final entry = await showModalBottomSheet<HandoffLogEntry>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => AddLogSheet(
        children: state.children,
        contacts: state.contacts,
        sites: state.sites,
      ),
    );
    if (entry != null) {
      await controller.addLogEntry(entry);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    HandoffLogEntry entry,
  ) async {
    final controller = PlanScope.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete handoff log?'),
        content: Text(
          'Remove the record for ${entry.childName} picked up by ${entry.pickedUpByName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteLogEntry(entry.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final logs = controller.state.logs;
    final colors = context.pickupColors;
    final filtered = logs.where((entry) {
      return switch (_filter) {
        _LogFilter.all => true,
        _LogFilter.drill => entry.isDrill,
        _LogFilter.incident => !entry.isDrill,
      };
    }).toList();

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
                  final filterBar = SegmentedButton<_LogFilter>(
                    segments: [
                      ButtonSegment(
                        value: _LogFilter.all,
                        label: Text('All (${logs.length})'),
                      ),
                      ButtonSegment(
                        value: _LogFilter.drill,
                        label: Text(
                          'Drills (${logs.where((l) => l.isDrill).length})',
                        ),
                      ),
                      ButtonSegment(
                        value: _LogFilter.incident,
                        label: Text(
                          'Incidents (${logs.where((l) => !l.isDrill).length})',
                        ),
                      ),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (values) =>
                        setState(() => _filter = values.first),
                  );

                  final actions = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.urgent,
                          side: BorderSide(color: colors.urgent),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const IncidentModeScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.warning_amber_rounded, size: 18),
                        label: const Text('Incident Guide'),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilledButton.icon(
                        onPressed: () => _openAddLog(context),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Log Handoff'),
                      ),
                    ],
                  );

                  if (constraints.maxWidth >= 680) {
                    return Row(
                      children: [
                        Expanded(child: filterBar),
                        const SizedBox(width: AppSpacing.sm),
                        actions,
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      filterBar,
                      const SizedBox(height: AppSpacing.sm),
                      actions,
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.history_outlined,
                        title: logs.isEmpty
                            ? 'No handoffs recorded yet'
                            : 'No matching entries',
                        message: logs.isEmpty
                            ? 'Log practice drills or real incident pickups with verification status.'
                            : 'Switch filters or record a new handoff.',
                        actionLabel: 'Log Handoff',
                        onAction: () => _openAddLog(context),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm + 2),
                        itemBuilder: (context, index) {
                          final entry = filtered[index];
                          return LogEntryCard(
                            entry: entry,
                            onDelete: () => _confirmDelete(context, entry),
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
