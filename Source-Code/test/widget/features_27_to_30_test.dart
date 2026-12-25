import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/app.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Child edit PIN hashes securely and verifies correctly', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    expect(controller.state.hasChildEditPin, isFalse);
    await controller.setChildEditPin('4829');
    expect(controller.state.hasChildEditPin, isTrue);
    expect(controller.state.childEditPinHash, isNot('4829'));
    expect(controller.verifyChildEditPin('4829'), isTrue);
    expect(controller.verifyChildEditPin('0000'), isFalse);
  });

  testWidgets(
      'Accessibility, Low-Stimulus, Offline Badge, and Community Guidance work',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    // Offline badge visible in AppBar
    expect(find.text('Saved Offline'), findsOneWidget);

    // Open Settings -> toggle Reduced Motion & Low-Stimulus Theme
    await tester.tap(find.byTooltip('Settings & export'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Reduced Motion'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reduced Motion'));
    await tester.pumpAndSettle();
    expect(controller.state.reducedMotion, isTrue);

    await tester.ensureVisible(find.text('Low-Stimulus Theme'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Low-Stimulus Theme'));
    await tester.pumpAndSettle();
    expect(controller.state.lowStimulusMode, isTrue);

    await tester.ensureVisible(find.text('Mark Synced'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark Synced'));
    await tester.pumpAndSettle();
    expect(controller.state.lastSyncedAt, isNotNull);

    // Close settings and open Community Guidance from Respond tab
    Navigator.of(tester.element(find.text('Settings & Export'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Respond'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Community'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();

    expect(find.text('Community Resource Directory'), findsOneWidget);
    expect(find.text('Oakridge East Lawn Assembly'), findsOneWidget);
  });

  testWidgets('PIN protection gates child profile editing', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));
    await controller.setChildEditPin('1234');

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 2),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Child'));
    await tester.pumpAndSettle();

    expect(find.text('Enter Child Profile PIN'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'PIN'), '9999');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect PIN'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'PIN'), '1234');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('Child full name'), findsOneWidget);
  });
}
