import 'package:material_ui/material_ui.dart';

import '../../core/security/role_permissions.dart';
import '../../core/theme/app_spacing.dart';
import '../../models/auth_user.dart';
import '../../state/auth_scope.dart';
import '../home/home_screen.dart';
import 'plan_screen.dart';
import 'scenario_builder_screen.dart';

enum _PlanSubTab { overview, checklists, scenarios }

class PlanHubScreen extends StatefulWidget {
  const PlanHubScreen({
    super.key,
    required this.onNavigateToTab,
  });

  final ValueChanged<int> onNavigateToTab;

  @override
  State<PlanHubScreen> createState() => _PlanHubScreenState();
}

class _PlanHubScreenState extends State<PlanHubScreen> {
  _PlanSubTab _subTab = _PlanSubTab.overview;

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.maybeOf(context);
    final role = auth?.currentUser?.role ?? UserRole.parentGuardian;
    final perms = RolePermissions(role);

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
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<_PlanSubTab>(
                      segments: const [
                        ButtonSegment(
                          value: _PlanSubTab.overview,
                          icon: Icon(Icons.dashboard_outlined),
                          label: Text('Overview'),
                        ),
                        ButtonSegment(
                          value: _PlanSubTab.checklists,
                          icon: Icon(Icons.checklist_outlined),
                          label: Text('Checklists'),
                        ),
                        ButtonSegment(
                          value: _PlanSubTab.scenarios,
                          icon: Icon(Icons.auto_awesome_motion_outlined),
                          label: Text('Scenarios'),
                        ),
                      ],
                      selected: {_subTab},
                      onSelectionChanged: (values) {
                        setState(() => _subTab = values.first);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (perms.isRestrictedNeighbor)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.privacy_tip_outlined,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Neighbor Helper mode: Private child details are hidden. Only shared pickup guidance is shown.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        Expanded(
          child: switch (_subTab) {
            _PlanSubTab.overview => HomeScreen(
                onNavigateToTab: widget.onNavigateToTab,
                onOpenChecklists: () {
                  setState(() => _subTab = _PlanSubTab.checklists);
                },
              ),
            _PlanSubTab.checklists => const PlanScreen(),
            _PlanSubTab.scenarios => const ScenarioBuilderScreen(),
          },
        ),
      ],
    );
  }
}
