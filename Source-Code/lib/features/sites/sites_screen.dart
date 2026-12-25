import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state_view.dart';

class SitesScreen extends StatelessWidget {
  const SitesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateView(
      icon: Icons.location_on_outlined,
      title: 'Pickup Sites',
      message: 'Primary and backup reunification sites will be implemented in M4.',
    );
  }
}
