import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatters.dart';
import '../../core/utils/plan_gap_detector.dart';
import '../../core/widgets/press_scale.dart';
import '../../core/widgets/section_header.dart';
import '../../state/plan_scope.dart';
import '../incident/incident_mode_screen.dart';
import '../people/one_time_pass_screen.dart';
import '../sites/rally_zone_board_screen.dart';
import 'widgets/incident_banner.dart';
import 'widgets/readiness_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onNavigateToTab,
    this.onOpenChecklists,
  });

  final ValueChanged<int> onNavigateToTab;
  final VoidCallback? onOpenChecklists;

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final state = controller.state;
    final breakdown = state.readiness;
    final primarySite = state.primarySite;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = context.pickupColors;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IncidentBanner(
                isActive: state.incidentModeActive,
                primarySiteName: primarySite?.name,
                onToggle: controller.toggleIncidentMode,
                onOpenPlan: () async {
                  if (!state.incidentModeActive) {
                    await controller.setIncidentMode(true);
                  }
                  if (!context.mounted) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const IncidentModeScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              ReadinessCard(breakdown: breakdown),
              const SizedBox(height: AppSpacing.md),
              _PlanGapSection(
                gaps: PlanGapDetector.analyze(state),
                onFix: (target) {
                  switch (target) {
                    case PlanGapTarget.circle:
                    case PlanGapTarget.codeVault:
                    case PlanGapTarget.children:
                      onNavigateToTab(2);
                    case PlanGapTarget.sites:
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RallyZoneBoardScreen(),
                        ),
                      );
                    case PlanGapTarget.passes:
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const OneTimePassScreen(),
                        ),
                      );
                  }
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(
                title: 'Plan Snapshot',
                subtitle: 'Sample offline plan — editable in each tab',
              ),
              const SizedBox(height: AppSpacing.sm),
              LayoutBuilder(
                builder: (context, constraints) {
                  final crossCount = constraints.maxWidth >= 640 ? 4 : 2;
                  return GridView.count(
                    crossAxisCount: crossCount,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: AppSpacing.sm,
                    mainAxisSpacing: AppSpacing.sm,
                    childAspectRatio: crossCount == 4 ? 1.35 : 1.55,
                    children: [
                      _MetricTile(
                        icon: Icons.child_care_outlined,
                        label: 'Children',
                        value: '${state.children.length}',
                        subtitle: 'Profiles saved',
                        onTap: () => onNavigateToTab(2),
                      ),
                      _MetricTile(
                        icon: Icons.verified_user_outlined,
                        label: 'Authorized',
                        value: '${state.contacts.length}',
                        subtitle: 'With codewords',
                        onTap: () => onNavigateToTab(2),
                      ),
                      _MetricTile(
                        icon: Icons.location_on_outlined,
                        label: 'Pickup Sites',
                        value: '${state.sites.length}',
                        subtitle: primarySite != null ? 'Primary set' : 'Add site',
                        onTap: () => onNavigateToTab(3),
                      ),
                      _MetricTile(
                        icon: Icons.fact_check_outlined,
                        label: 'Prep Steps',
                        value:
                            '${breakdown.beforeCompleted}/${breakdown.beforeTotal}',
                        subtitle: 'Completed',
                        onTap: () {
                          if (onOpenChecklists != null) {
                            onOpenChecklists!();
                          } else {
                            onNavigateToTab(1);
                          }
                        },
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              const SectionHeader(
                title: 'Quick Actions',
                subtitle: 'Jump straight to key pickup tasks',
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _QuickActionChip(
                    icon: Icons.groups_outlined,
                    label: 'View Circle & Codes',
                    onTap: () => onNavigateToTab(2),
                  ),
                  _QuickActionChip(
                    icon: Icons.checklist_outlined,
                    label: 'Open Checklists',
                    onTap: () {
                      if (onOpenChecklists != null) {
                        onOpenChecklists!();
                      } else {
                        onNavigateToTab(1);
                      }
                    },
                  ),
                  _QuickActionChip(
                    icon: Icons.emergency_outlined,
                    label: 'Respond Guide',
                    onTap: () => onNavigateToTab(1),
                  ),
                  _QuickActionChip(
                    icon: Icons.medical_services_outlined,
                    label: 'Kit & Logs (${state.logs.length})',
                    onTap: () => onNavigateToTab(3),
                  ),
                ],
              ),
              if (state.nextDrillDate != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Card(
                  color: colors.readyContainer.withValues(alpha: 0.45),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colors.ready,
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.event_available_outlined),
                    ),
                    title: Text(
                      'Next Community Pickup Drill',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${DateFormatters.shortDate(state.nextDrillDate!)} · ${DateFormatters.daysUntilLabel(state.nextDrillDate!)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    trailing: TextButton(
                      onPressed: () => onNavigateToTab(4),
                      child: const Text('Logs'),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.cardRadius),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 18, color: colorScheme.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                value,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: ActionChip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        onPressed: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
    );
  }
}

class _PlanGapSection extends StatelessWidget {
  const _PlanGapSection({
    required this.gaps,
    required this.onFix,
  });

  final List<PlanGap> gaps;
  final ValueChanged<PlanGapTarget> onFix;

  @override
  Widget build(BuildContext context) {
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;

    if (gaps.isEmpty) {
      return Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: colors.readyContainer,
            foregroundColor: colors.onReadyContainer,
            child: const Icon(Icons.verified_rounded),
          ),
          title: const Text(
            'Smart Plan Checker · All Clear',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: const Text(
            'No conflicts or gaps detected in your emergency pickup plan.',
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.auto_fix_high_outlined, color: colors.warning),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Smart Plan Checker (${gaps.length} ${gaps.length == 1 ? 'item' : 'items'})',
                    style: textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ...gaps.map(
              (gap) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.warningContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              gap.title,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              gap.description,
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonal(
                        onPressed: () => onFix(gap.target),
                        child: Text(gap.actionLabel),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
