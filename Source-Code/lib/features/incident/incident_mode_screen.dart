import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/checklist_item.dart';
import '../../models/pickup_plan_state.dart';
import '../../state/plan_scope.dart';
import '../sites/rally_zone_board_screen.dart';
import 'guardian_handoff_pass_screen.dart';
import 'reunited_confirmation_screen.dart';
import 'widgets/calm_breathing_banner.dart';
import 'widgets/live_response_checklist_card.dart';

class IncidentModeScreen extends StatelessWidget {
  const IncidentModeScreen({super.key});

  Future<void> _copy(BuildContext context, String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _confirmExitIncident(BuildContext context) async {
    final controller = PlanScope.of(context);
    if (!controller.state.incidentModeActive) {
      Navigator.of(context).pop();
      return;
    }
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Exit Active Incident Mode?'),
        content: const Text(
          'Confirm that pickup is complete or you want to return to Prepare Mode.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Stay in Incident Mode'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Stand Down & Exit'),
          ),
        ],
      ),
    );
    if (shouldExit == true && context.mounted) {
      await controller.setIncidentMode(false);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final state = controller.state;
    final colors = context.pickupColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final primarySite = state.primarySite;
    final duringSteps = state.checklistFor(PlanPhase.during);

    return WarmHorizonSurface(
      overrideMode: SafetyMode.incident,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: colors.urgent,
          foregroundColor: Colors.white,
          leading: IconButton(
            tooltip: 'Exit Incident Mode',
            onPressed: () => _confirmExitIncident(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          title: const Text(
            'Emergency Pickup Guide',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: Colors.white),
              onPressed: () => _confirmExitIncident(context),
              icon: Icon(
                state.incidentModeActive
                    ? Icons.check_circle_outline
                    : Icons.priority_high_rounded,
              ),
              label: Text(
                state.incidentModeActive ? 'Stand Down' : 'Active',
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const CalmBreathingBanner(),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const GuardianHandoffPassScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.badge_outlined),
                      label: const Text('Guardian Handoff Pass'),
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
                            builder: (_) => const ReunitedConfirmationScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.verified_outlined),
                      label: const Text('Reunited'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const LiveResponseChecklistCard(),
                const SizedBox(height: AppSpacing.md),
                if (primarySite != null)
                  Card(
                    color: colors.urgentContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.cardRadius),
                      side: BorderSide(color: colors.urgent, width: 1.5),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusBadge(
                            label: 'PRIMARY REUNIFICATION SITE',
                            icon: Icons.location_on_outlined,
                            backgroundColor: colors.urgent,
                            foregroundColor: Colors.white,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            primarySite.name,
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: colors.onUrgentContainer,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            primarySite.address,
                            style: textTheme.titleSmall?.copyWith(
                              color: colors.onUrgentContainer,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            primarySite.directions,
                            style: textTheme.bodyMedium?.copyWith(
                              color: colors.onUrgentContainer
                                  .withValues(alpha: 0.9),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              ActionChip(
                                avatar: const Icon(Icons.copy, size: 16),
                                label: const Text('Copy Address'),
                                onPressed: () => _copy(
                                  context,
                                  primarySite.address,
                                  'Primary site address',
                                ),
                              ),
                              if (primarySite.contactPhone.isNotEmpty)
                                ActionChip(
                                  avatar: const Icon(Icons.phone, size: 16),
                                  label: Text(primarySite.contactPhone),
                                  onPressed: () => _copy(
                                    context,
                                    primarySite.contactPhone,
                                    'Site phone',
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'Verification Codewords & Contacts',
                  subtitle: 'Show photo ID and confirm codeword at check-in',
                ),
                const SizedBox(height: AppSpacing.sm),
                ...state.contacts.map(
                  (contact) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.urgentContainer,
                          foregroundColor: colors.onUrgentContainer,
                          child: const Icon(Icons.key_outlined),
                        ),
                        title: Text(
                          '${contact.name} (${contact.relationship})',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(contact.phone),
                        trailing: ActionChip(
                          label: Text(
                            contact.verificationCode,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                            ),
                          ),
                          onPressed: () => _copy(
                            context,
                            contact.verificationCode,
                            'Codeword',
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(
                  title: 'During-Incident Action Steps',
                  subtitle: 'Check off each step as you complete it',
                ),
                const SizedBox(height: AppSpacing.sm),
                ...duringSteps.map(
                  (step) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Card(
                      child: CheckboxListTile(
                        value: step.isCompleted,
                        onChanged: (_) =>
                            controller.toggleChecklistItem(step.id),
                        title: Text(
                          '${step.order}. ${step.title}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            decoration: step.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: Text(
                          step.guidance,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}
