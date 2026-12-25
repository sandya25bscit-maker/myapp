import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../state/plan_scope.dart';

class _RallyZoneSpec {
  const _RallyZoneSpec({
    required this.name,
    required this.color,
    required this.icon,
    required this.landmark,
    required this.instructions,
  });

  final String name;
  final Color color;
  final IconData icon;
  final String landmark;
  final String instructions;
}

class RallyZoneBoardScreen extends StatelessWidget {
  const RallyZoneBoardScreen({super.key});

  static const List<_RallyZoneSpec> _zones = [
    _RallyZoneSpec(
      name: 'Amber Gate',
      color: Color(0xFFD97706),
      icon: Icons.wb_sunny_outlined,
      landmark: 'Main campus east gate under the oak tree & flagpoles',
      instructions:
          'Primary dismissal line. Show Photo ID and confirm secret phrase with gate staff.',
    ),
    _RallyZoneSpec(
      name: 'Teal Lot',
      color: Color(0xFF0F766E),
      icon: Icons.local_parking_outlined,
      landmark: 'North staff parking bay beside the community garden',
      instructions:
          'Use during weather closures or carpool reroutes. Remain in vehicle until waved forward.',
    ),
    _RallyZoneSpec(
      name: 'Coral Sidewalk',
      color: Color(0xFFE05A47),
      icon: Icons.directions_walk_rounded,
      landmark: 'Crosswalk corner across from the public library bench',
      instructions:
          'Walk-up reunification spot for neighbor helpers and nearby families.',
    ),
    _RallyZoneSpec(
      name: 'Indigo Annex',
      color: Color(0xFF4338CA),
      icon: Icons.apartment_rounded,
      landmark: 'Greenfield Community Hall side entrance & covered porch',
      instructions:
          'Off-campus backup rally zone if main campus gates are closed.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = PlanScope.of(context);
    final selectedZone = controller.state.selectedRallyZone;
    final textTheme = Theme.of(context).textTheme;

    return WarmHorizonSurface(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text(
            'Color-Coded Rally Zone Board',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        body: ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: _zones.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 2),
          itemBuilder: (context, index) {
            final zone = _zones[index];
            final isSelected = zone.name == selectedZone;
            return Center(
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(
                      color: zone.color.withValues(
                        alpha: isSelected ? 0.95 : 0.35,
                      ),
                      width: isSelected ? 2.2 : 1.2,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor:
                                  zone.color.withValues(alpha: 0.16),
                              foregroundColor: zone.color,
                              child: Icon(zone.icon),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    zone.name,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    zone.landmark,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              Chip(
                                label: const Text('Active Zone'),
                                backgroundColor:
                                    zone.color.withValues(alpha: 0.18),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          zone.instructions,
                          style: textTheme.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Align(
                          alignment: Alignment.centerRight,
                          child: isSelected
                              ? FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: zone.color,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () {},
                                  icon: const Icon(Icons.check_circle_outline),
                                  label: const Text('Selected Rally Zone'),
                                )
                              : OutlinedButton(
                                  onPressed: () =>
                                      controller.setSelectedRallyZone(zone.name),
                                  child: const Text('Set Active Zone'),
                                ),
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
