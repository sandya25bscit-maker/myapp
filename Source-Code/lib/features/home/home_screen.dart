import 'package:flutter/material.dart';

import '../../core/widgets/empty_state_view.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateView(
      icon: Icons.shield_outlined,
      title: 'Home Dashboard',
      message: 'Emergency readiness overview will be implemented in M1.',
    );
  }
}
