import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/security/role_permissions.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/voice_reader.dart';
import '../../core/widgets/safety_illustrations.dart';
import '../../core/widgets/section_header.dart';
import '../../models/auth_user.dart';
import '../../models/checklist_item.dart';
import '../../models/pickup_plan_state.dart';
import '../../state/auth_scope.dart';
import '../../state/plan_scope.dart';
import '../home/widgets/incident_banner.dart';
import '../incident/incident_mode_screen.dart';
import '../plan/widgets/checklist_tile.dart';
import '../sites/community_guidance_screen.dart';
import '../sites/rally_zone_board_screen.dart';
import 'guardian_handoff_pass_screen.dart';
import 'guest_pickup_view_screen.dart';
import 'reunited_confirmation_screen.dart';
import 'widgets/status_broadcast_sheet.dart';

class RespondScreen extends StatelessWidget {
  const RespondScreen({
    super.key,
    required this.onNavigateToTab,
  });

  final ValueChanged<int> onNavigateToTab;

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final state = controller.state;
    final primarySite = state.primarySite;
    final duringItems = state.checklistFor(PlanPhase.during);
    final colors = context.pickupColors;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final auth = AuthScope.maybeOf(context);
    final role = auth?.currentUser?.role ?? UserRole.parentGuardian;
    final perms = RolePermissions(role);
    final strings = AppStrings(
      state.appLanguage,
      plainLanguage: state.plainLanguageMode,
    );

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
                onOpenPlan: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const IncidentModeScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              SegmentedButton<SafetyMode>(
                segments: const [
                  ButtonSegment(
                    value: SafetyMode.prepare,
                    icon: Icon(Icons.shield_outlined),
                    label: Text('Prepare'),
                  ),
                  ButtonSegment(
                    value: SafetyMode.incident,
                    icon: Icon(Icons.warning_amber_rounded),
                    label: Text('Incident'),
                  ),
                  ButtonSegment(
                    value: SafetyMode.allClear,
                    icon: Icon(Icons.verified_outlined),
                    label: Text('All Clear'),
                  ),
                ],
                selected: {controller.safetyMode},
                onSelectionChanged: (values) {
                  controller.setSafetyMode(values.first);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            color: colors.ready,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              primarySite != null
                                  ? 'Active Rally Zone: ${primarySite.name}'
                                  : 'No Primary Rally Zone Set',
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => onNavigateToTab(3),
                            child: const Text('Sites'),
                          ),
                        ],
                      ),
                      if (primarySite != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          primarySite.address,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (primarySite.directions.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            primarySite.directions,
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      const NeighborhoodMapIllustration(height: 86),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const IncidentModeScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.flash_on_rounded),
                            label: const Text('Open Full Incident Guide'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const GuardianHandoffPassScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.badge_outlined),
                            label: const Text('Handoff Pass'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const RallyZoneBoardScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.flag_outlined),
                            label: const Text('Rally Zones'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const ReunitedConfirmationScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.verified_outlined),
                            label: const Text('Reunited Screen'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                showDragHandle: true,
                                builder: (_) => const StatusBroadcastSheet(),
                              );
                            },
                            icon: const Icon(Icons.campaign_outlined),
                            label: const Text('Broadcast'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const CommunityGuidanceScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.menu_book_outlined),
                            label: const Text('Community'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const GuestPickupViewScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.qr_code_scanner_rounded),
                            label: const Text('Guest View'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              final siteLabel =
                                  primarySite?.name ?? 'Primary Gate';
                              VoiceReader.speak(
                                context,
                                'Active rally zone is $siteLabel. Bring photo ID and confirm your family code word.',
                              );
                            },
                            icon: const Icon(Icons.volume_up_outlined),
                            label: const Text('Read Aloud'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => onNavigateToTab(2),
                            icon: const Icon(Icons.groups_outlined),
                            label: Text(
                              perms.canViewCodewords
                                  ? 'Circle & Codewords'
                                  : 'Pickup Circle',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: 'Live Incident Guidance (${duringItems.where((i) => i.isCompleted).length}/${duringItems.length})',
                subtitle: strings.incidentGuidanceSubtitle,
              ),
              const SizedBox(height: AppSpacing.sm),
              if (duringItems.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Text('No "During" incident steps added yet.'),
                  ),
                )
              else
                ...duringItems.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ChecklistTile(
                      item: item,
                      onToggle: () => controller.toggleChecklistItem(item.id),
                      onDelete: () => controller.deleteChecklistItem(item.id),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
