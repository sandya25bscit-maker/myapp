import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state_view.dart';

class PlanScreen extends StatelessWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateView(
      icon: Icons.checklist_outlined,
      title: 'Incident Plan',
      message: 'Before & during incident checklists will be implemented in M3.',
    );
  }
}
