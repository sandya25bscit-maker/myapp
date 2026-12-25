import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/plan_exporter.dart';
import '../../core/widgets/safety_illustrations.dart';
import '../../state/plan_scope.dart';
import '../logs/logs_screen.dart';
import '../sites/community_guidance_screen.dart';
import '../sites/sites_screen.dart';
import 'edge_case_guides_screen.dart';
import 'emergency_card_export_sheet.dart';
import 'practice_drill_screen.dart';

enum _KitSubTab { drillsAndLogs, rallySites }

class KitScreen extends StatefulWidget {
  const KitScreen({super.key});

  @override
  State<KitScreen> createState() => _KitScreenState();
}

class _KitScreenState extends State<KitScreen> {
  _KitSubTab _subTab = _KitSubTab.drillsAndLogs;

  Future<void> _copyOfflineCard(BuildContext context) async {
    final controller = PlanScope.of(context);
    final text = PlanExporter.toPlainText(controller.state);
    await Clipboard.setData(ClipboardData(text: text));
    await controller.markEmergencyCardSaved();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Offline emergency card copied')),
    );
  }

  Future<void> _previewOfflineCard(BuildContext context) async {
    final state = PlanScope.of(context).state;
    final text = PlanExporter.toPlainText(state);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Offline Emergency Card'),
        content: SizedBox(
          width: 540,
          child: SingleChildScrollView(
            child: SelectableText(
              text,
              style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              final controller = PlanScope.of(context);
              await Clipboard.setData(ClipboardData(text: text));
              await controller.markEmergencyCardSaved();
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy Card'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const UmbrellaShieldBadge(size: 46),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Offline Emergency Kit & Card',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Community Guide',
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const CommunityGuidanceScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.menu_book_outlined),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Print or save a zero-battery plain-text backup of your rally zones, contacts, and drill history.',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              FilledButton.icon(
                                onPressed: () {
                                  showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    showDragHandle: true,
                                    builder: (_) =>
                                        const EmergencyCardExportSheet(),
                                  );
                                },
                                icon: const Icon(Icons.badge_outlined),
                                label: const Text('Export Visual Card'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const PracticeDrillScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.timer_outlined),
                                label: const Text('60s Practice Drill'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const EdgeCaseGuidesScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.help_outline_rounded),
                                label: const Text('Edge Cases'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => _copyOfflineCard(context),
                                icon: const Icon(Icons.copy_outlined),
                                label: const Text('Copy Text'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => _previewOfflineCard(context),
                                icon: const Icon(Icons.print_outlined),
                                label: const Text('Preview Printable'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SegmentedButton<_KitSubTab>(
                    segments: const [
                      ButtonSegment(
                        value: _KitSubTab.drillsAndLogs,
                        icon: Icon(Icons.history_outlined),
                        label: Text('Drills & Logs'),
                      ),
                      ButtonSegment(
                        value: _KitSubTab.rallySites,
                        icon: Icon(Icons.location_on_outlined),
                        label: Text('Rally Sites'),
                      ),
                    ],
                    selected: {_subTab},
                    onSelectionChanged: (values) {
                      setState(() => _subTab = values.first);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: _subTab == _KitSubTab.drillsAndLogs
              ? const LogsScreen()
              : const SitesScreen(),
        ),
      ],
    );
  }
}
