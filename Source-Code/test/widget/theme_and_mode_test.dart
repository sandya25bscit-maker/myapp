import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_safe/app.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/models/pickup_plan_state.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ThemeSelectionScreen previews, applies, and persists calming themes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings & export'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calming Themes (Sunrise Peach)'));
    await tester.pumpAndSettle();

    expect(find.text('Calming Themes'), findsOneWidget);
    expect(find.text('Sea-Glass Calm'), findsOneWidget);
    expect(find.text('Twilight Safe'), findsOneWidget);
    expect(find.text('Golden Sage'), findsOneWidget);

    await tester.tap(find.text('Sea-Glass Calm'));
    await tester.pumpAndSettle();

    expect(controller.calmingTheme, CalmingTheme.seaGlassCalm);

    // Verify persistence across reload
    final reloaded =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));
    expect(reloaded.calmingTheme, CalmingTheme.seaGlassCalm);
  });

  testWidgets('Respond tab switches between Prepare, Incident, and All Clear modes',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 1),
    );
    await tester.pumpAndSettle();

    expect(controller.safetyMode, SafetyMode.prepare);

    await tester.tap(find.text('Incident'));
    await tester.pumpAndSettle();
    expect(controller.safetyMode, SafetyMode.incident);
    expect(controller.state.incidentModeActive, isTrue);

    await tester.tap(find.text('All Clear'));
    await tester.pumpAndSettle();
    expect(controller.safetyMode, SafetyMode.allClear);
    expect(controller.state.incidentModeActive, isFalse);
  });
}
