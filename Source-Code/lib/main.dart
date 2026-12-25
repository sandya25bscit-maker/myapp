import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/auth_storage_service.dart';
import 'data/local_storage_service.dart';
import 'data/pickup_plan_repository.dart';
import 'state/auth_controller.dart';
import 'state/pickup_plan_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final repository = PickupPlanRepository(storage);
  final controller = PickupPlanController(repository);
  final authController = AuthController(AuthStorageService(prefs));
  final qp = Uri.base.queryParameters;
  final tabParam = int.tryParse(qp['tab'] ?? '') ?? 0;
  final openSettings = qp['settings'] == '1';
  final overrideTheme = switch (qp['theme']) {
    'dark' => ThemeMode.dark,
    'light' => ThemeMode.light,
    _ => null,
  };
  if (overrideTheme != null) {
    await controller.setThemeMode(overrideTheme);
  }
  runApp(
    PickupSafeApp(
      controller: controller,
      authController: authController,
      initialTabIndex: tabParam,
      openSettingsOnStart: openSettings,
    ),
  );
}
