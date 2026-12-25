import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/local_storage_service.dart';
import 'data/pickup_plan_repository.dart';
import 'state/pickup_plan_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final repository = PickupPlanRepository(storage);
  final controller = PickupPlanController(repository);
  final tabParam = int.tryParse(Uri.base.queryParameters['tab'] ?? '') ?? 0;
  runApp(PickupSafeApp(controller: controller, initialTabIndex: tabParam));
}
