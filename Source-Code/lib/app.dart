import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/auth_flow_screen.dart';
import 'features/auth/onboarding_screen.dart';
import 'navigation/app_shell.dart';
import 'state/auth_controller.dart';
import 'state/auth_scope.dart';
import 'state/pickup_plan_controller.dart';
import 'state/plan_scope.dart';

class PickupSafeApp extends StatelessWidget {
  const PickupSafeApp({
    super.key,
    required this.controller,
    this.authController,
    this.initialTabIndex = 0,
    this.openSettingsOnStart = false,
    this.overrideThemeMode,
  });

  final PickupPlanController controller;
  final AuthController? authController;
  final int initialTabIndex;
  final bool openSettingsOnStart;
  final ThemeMode? overrideThemeMode;

  Widget _buildHome() {
    final auth = authController;
    if (auth == null) {
      return AppShell(
        initialIndex: initialTabIndex,
        openSettingsOnStart: openSettingsOnStart,
      );
    }
    if (auth.isAuthenticated) {
      if (auth.needsOnboarding) {
        return const OnboardingScreen();
      }
      return AppShell(
        initialIndex: initialTabIndex,
        openSettingsOnStart: openSettingsOnStart,
      );
    }
    if (auth.offlineEmergencyView) {
      return AppShell(
        initialIndex: initialTabIndex,
        openSettingsOnStart: openSettingsOnStart,
      );
    }
    return const AuthFlowScreen();
  }

  @override
  Widget build(BuildContext context) {
    final listenable = authController != null
        ? Listenable.merge([controller, authController!])
        : controller;

    final app = ListenableBuilder(
      listenable: listenable,
      builder: (context, _) {
        final calmingTheme = controller.calmingTheme;
        final safetyMode = controller.safetyMode;
        final lowStimulus = controller.state.lowStimulusMode;
        final fontScale = controller.state.fontScale;
        return MaterialApp(
          title: 'PickupSafe',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(
            calmingTheme: calmingTheme,
            safetyMode: safetyMode,
            lowStimulus: lowStimulus,
          ),
          darkTheme: AppTheme.dark(
            calmingTheme: calmingTheme,
            safetyMode: safetyMode,
            lowStimulus: lowStimulus,
          ),
          themeMode: overrideThemeMode ?? controller.themeMode,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(fontScale)),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _buildHome(),
        );
      },
    );

    final scopedPlan = PlanScope(
      controller: controller,
      child: app,
    );

    if (authController == null) {
      return scopedPlan;
    }

    return AuthScope(
      controller: authController!,
      child: scopedPlan,
    );
  }
}
