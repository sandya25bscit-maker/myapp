import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/app.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
      'CalmBreathingBanner toggles 4-Second Reset and opens Guardian Handoff Pass',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Pickup Response'));
    await tester.pumpAndSettle();

    expect(find.text('4-Second Calm Reset'), findsOneWidget);
    await tester.tap(find.text('Start Reset'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Breathe in gently (4s)'), findsOneWidget);

    await tester.tap(find.text('Hide'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guardian Handoff Pass'));
    await tester.pumpAndSettle();

    expect(find.text('VERIFIED AUTHORIZED PICKUP'), findsOneWidget);
    expect(find.text('PICKUP CODE WORD'), findsOneWidget);
  });

  testWidgets('RallyZoneBoardScreen shows 4 color-coded zones and persists selection',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 1),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Rally Zones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rally Zones'));
    await tester.pumpAndSettle();

    expect(find.text('Amber Gate'), findsOneWidget);
    expect(find.text('Teal Lot'), findsOneWidget);

    await tester.ensureVisible(find.text('Set Active Zone').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Set Active Zone').first);
    await tester.pumpAndSettle();

    expect(controller.state.selectedRallyZone, 'Teal Lot');
  });

  testWidgets('ReunitedConfirmationScreen notifies circle and saves notes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 1),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Reunited Screen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reunited Screen'));
    await tester.pumpAndSettle();

    expect(find.text('Child Safely Reunited'), findsOneWidget);
    await tester.tap(find.text('Notify Trusted Circle'));
    await tester.pumpAndSettle();
    expect(find.text('Trusted Circle Notified'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'Smooth handoff at Amber Gate.',
    );
    await tester.ensureVisible(find.text('Save Notes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Notes'));
    await tester.pumpAndSettle();

    expect(controller.state.postIncidentNotes, 'Smooth handoff at Amber Gate.');
  });
}
