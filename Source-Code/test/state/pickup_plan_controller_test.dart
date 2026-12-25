import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('controller loads seed data and persists incident/theme toggles',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = PickupPlanRepository(LocalStorageService(prefs));
    final controller = PickupPlanController(repository);

    expect(controller.state.children.length, 2);
    expect(controller.state.incidentModeActive, isFalse);

    await controller.toggleIncidentMode();
    await controller.setThemeMode(ThemeMode.dark);

    final reloaded = PickupPlanController(repository);
    expect(reloaded.state.incidentModeActive, isTrue);
    expect(reloaded.themeMode, ThemeMode.dark);
  });

  test('repository recovers gracefully from corrupted JSON', () async {
    SharedPreferences.setMockInitialValues({
      LocalStorageService.stateKey: '{not-valid-json',
    });
    final prefs = await SharedPreferences.getInstance();
    final repository = PickupPlanRepository(LocalStorageService(prefs));

    final state = repository.loadOrSeed();
    expect(state.children, isNotEmpty);
    expect(state.sites, isNotEmpty);
  });
}
