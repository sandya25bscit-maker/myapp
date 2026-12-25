import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/models/authorized_contact.dart';
import 'package:pickup_safe/models/child_profile.dart';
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

  test('upserting and deleting children and contacts unlinks references',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    final newContact = const AuthorizedContact(
      id: 'cnt-test',
      name: 'Rohan Rao',
      relationship: 'Uncle',
      phone: '+91 90000 11111',
      verificationCode: 'PINE-42',
      priority: ContactPriority.backup,
    );
    await controller.upsertContact(newContact);

    final newChild = ChildProfile(
      id: 'ch-test',
      name: 'Kabir Patel',
      ageOrGrade: 'Grade 2',
      schoolOrGroup: 'Oakridge',
      roomOrGate: 'Room 102',
      authorizedContactIds: const ['cnt-test'],
      updatedAt: DateTime(2026, 12, 25),
    );
    await controller.upsertChild(newChild);
    expect(controller.state.children.any((c) => c.id == 'ch-test'), isTrue);

    await controller.deleteContact('cnt-test');
    final savedChild =
        controller.state.children.firstWhere((c) => c.id == 'ch-test');
    expect(savedChild.authorizedContactIds, isEmpty);

    await controller.deleteChild('ch-test');
    expect(controller.state.children.any((c) => c.id == 'ch-test'), isFalse);
  });
}
