import 'package:material_ui/material_ui.dart';

import '../../core/widgets/empty_state_view.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateView(
      icon: Icons.groups_outlined,
      title: 'People',
      message: 'Children and authorized pickup roster will be implemented in M2.',
    );
  }
}
