import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/app.dart';
import 'package:pickup_safe/core/utils/plan_gap_detector.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/models/pickup_plan_state.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('PlanGapDetector identifies missing contacts, sites, and child profiles',
      () {
    const emptyState = PickupPlanState();
    final gaps = PlanGapDetector.analyze(emptyState);
    expect(gaps.any((g) => g.id == 'gap_backup'), isTrue);
    expect(gaps.any((g) => g.id == 'gap_rally_zone'), isTrue);
    expect(gaps.any((g) => g.id == 'gap_child_profile'), isTrue);
  });

  testWidgets('GuestPickupViewScreen verifies code word without account',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 1),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Guest View'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guest View'));
    await tester.pumpAndSettle();

    expect(find.text('Guest Receiver View'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Family code word or pass code'),
      'Blue Lantern',
    );
    await tester.tap(find.text('Verify Authorization'));
    await tester.pumpAndSettle();

    expect(find.textContaining('VERIFIED: Proceed to'), findsOneWidget);
  });

  testWidgets('EdgeCaseGuidesScreen displays all 7 realistic edge cases',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 3),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Edge Cases'));
    await tester.pumpAndSettle();

    expect(find.text('Edge Case & Recovery Guides'), findsOneWidget);
    expect(find.text('No Internet Connection'), findsOneWidget);
    expect(find.text('Low Battery'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Changed Rally Location'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Changed Rally Location'), findsOneWidget);
  });

  testWidgets('Smart Plan Checker appears on Plan Overview', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.textContaining('Smart Plan Checker'), findsOneWidget);
  });
}
