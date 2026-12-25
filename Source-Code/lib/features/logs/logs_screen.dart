import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state_view.dart';

class LogsScreen extends StatelessWidget {
  const LogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateView(
      icon: Icons.history_outlined,
      title: 'Handoff Logs',
      message: 'Pickup and drill handoff log will be implemented in M5.',
    );
  }
}
