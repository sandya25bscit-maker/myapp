import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/models/authorized_contact.dart';
import 'package:pickup_safe/models/checklist_item.dart';
import 'package:pickup_safe/models/child_profile.dart';
import 'package:pickup_safe/models/handoff_log_entry.dart';
import 'package:pickup_safe/models/pickup_site.dart';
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

  test('checklist toggle, custom add, delete, and phase reset persist cleanly',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    final beforeInitial = controller.state.readiness.beforeCompleted;
    await controller.toggleChecklistItem('chk-b6');
    expect(controller.state.readiness.beforeCompleted, beforeInitial + 1);

    await controller.addChecklistItem(
      const ChecklistItem(
        id: 'chk-c1',
        phase: PlanPhase.during,
        title: 'Carry spare glasses',
        guidance: 'Check backpack pocket before leaving.',
        category: 'Medical',
        isCustom: true,
        order: 99,
      ),
    );
    expect(controller.state.checklist.any((i) => i.id == 'chk-c1'), isTrue);

    await controller.resetChecklistPhase(PlanPhase.before);
    expect(controller.state.readiness.beforeCompleted, 0);

    await controller.deleteChecklistItem('chk-c1');
    expect(controller.state.checklist.any((i) => i.id == 'chk-c1'), isFalse);
  });

  test('setting or deleting primary site preserves single-primary invariant',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await controller.setPrimarySite('site-2');
    expect(
      controller.state.sites.where((s) => s.isPrimary).map((s) => s.id),
      ['site-2'],
    );

    await controller.deleteSite('site-2');
    expect(
      controller.state.sites.where((s) => s.isPrimary).length,
      1,
    );

    await controller.upsertSite(
      const PickupSite(
        id: 'site-new',
        name: 'West Library Plaza',
        type: SiteType.backupReunification,
        address: '45 Main St',
        directions: 'Meet near bike racks.',
        isPrimary: true,
      ),
    );
    expect(
      controller.state.sites.where((s) => s.isPrimary).map((s) => s.id),
      ['site-new'],
    );
  });

  test('handoff logs add sorted newest-first and delete cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    final countBefore = controller.state.logs.length;
    await controller.addLogEntry(
      HandoffLogEntry(
        id: 'log-new',
        childId: 'ch-1',
        childName: 'Aarav Patel',
        pickedUpByName: 'Maya Patel',
        siteName: 'Oakridge East Gate',
        codeVerified: true,
        idVerified: true,
        isDrill: false,
        timestamp: DateTime.now().add(const Duration(minutes: 5)),
        notes: 'Test incident handoff.',
      ),
    );

    expect(controller.state.logs.length, countBefore + 1);
    expect(controller.state.logs.first.id, 'log-new');

    await controller.deleteLogEntry('log-new');
    expect(controller.state.logs.length, countBefore);
  });
}
