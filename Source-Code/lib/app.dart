import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'navigation/app_shell.dart';
import 'state/pickup_plan_controller.dart';
import 'state/plan_scope.dart';

class PickupSafeApp extends StatelessWidget {
  const PickupSafeApp({
    super.key,
    required this.controller,
    this.initialTabIndex = 0,
    this.openSettingsOnStart = false,
    this.overrideThemeMode,
  });

  final PickupPlanController controller;
  final int initialTabIndex;
  final bool openSettingsOnStart;
  final ThemeMode? overrideThemeMode;

  @override
  Widget build(BuildContext context) {
    return PlanScope(
      controller: controller,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'PickupSafe',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: overrideThemeMode ?? controller.themeMode,
            home: AppShell(
              initialIndex: initialTabIndex,
              openSettingsOnStart: openSettingsOnStart,
            ),
          );
        },
      ),
    );
  }
}
