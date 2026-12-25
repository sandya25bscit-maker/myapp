import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';

class EdgeCaseScenario {
  const EdgeCaseScenario({
    required this.id,
    required this.title,
    required this.icon,
    required this.situation,
    required this.recoverySteps,
  });

  final String id;
  final String title;
  final IconData icon;
  final String situation;
  final String recoverySteps;
}

class EdgeCaseGuidesScreen extends StatelessWidget {
  const EdgeCaseGuidesScreen({super.key});

  static const List<EdgeCaseScenario> scenarios = [
    EdgeCaseScenario(
      id: 'no_internet',
      title: 'No Internet Connection',
      icon: Icons.wifi_off_rounded,
      situation: 'Cell towers are overloaded or Wi-Fi is unavailable.',
      recoverySteps:
          'All child profiles, contacts, code words, and rally zones work 100% offline. Show your Guardian Handoff Pass or Printable Card.',
    ),
    EdgeCaseScenario(
      id: 'low_battery',
      title: 'Low Battery',
      icon: Icons.battery_alert_rounded,
      situation: 'Phone battery drops below 15% during dismissal.',
      recoverySteps:
          'Switch to Low-Stimulus / Dark mode, export your Lock-Screen Wallpaper card, or use your printed backpack emergency card.',
    ),
    EdgeCaseScenario(
      id: 'backup_unavailable',
      title: 'Backup Adult Unavailable',
      icon: Icons.person_off_outlined,
      situation: 'Assigned backup adult cannot reach the gate in time.',
      recoverySteps:
          'Open Circle, contact your next ranked Neighbor Helper, or issue a One-Time Backup Pass for a verified school-approved adult.',
    ),
    EdgeCaseScenario(
      id: 'expired_auth',
      title: 'Expired Authorization',
      icon: Icons.timer_off_outlined,
      situation: 'A single-event One-Time Pass has passed its expiry time.',
      recoverySteps:
          'Do not reuse expired passes. Have the Parent/Guardian issue a fresh One-Time Backup Pass or confirm directly with staff.',
    ),
    EdgeCaseScenario(
      id: 'missing_info',
      title: 'Missing Pickup Information',
      icon: Icons.help_outline_rounded,
      situation: 'Classroom, gate, or rally landmark is incomplete.',
      recoverySteps:
          'Run the Smart Plan Checker on the Plan tab to jump directly to missing fields, or check Community Guidance for school assembly points.',
    ),
    EdgeCaseScenario(
      id: 'duplicate_confirm',
      title: 'Duplicate Pickup Confirmation',
      icon: Icons.content_copy_outlined,
      situation: 'Two adults attempt to confirm the same pickup step.',
      recoverySteps:
          'PickupSafe locks completed Live Response steps with timestamps to prevent duplicate confirmations. Review Handoff Logs for the latest record.',
    ),
    EdgeCaseScenario(
      id: 'changed_rally',
      title: 'Changed Rally Location',
      icon: Icons.alt_route_rounded,
      situation: 'Primary gate is blocked and staff redirect to a backup site.',
      recoverySteps:
          'Open Rally Zones, tap the new color-coded zone (e.g., Indigo Annex), and send a One-Tap Status Broadcast to your trusted circle.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return WarmHorizonSurface(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Edge Case & Recovery Guides',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: scenarios.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
          itemBuilder: (context, index) {
            final item = scenarios[index];
            return Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: colorScheme.primaryContainer,
                              foregroundColor: colorScheme.onPrimaryContainer,
                              child: Icon(item.icon),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.title,
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.situation,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.recoverySteps,
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
