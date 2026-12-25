import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/app.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('renders Home readiness dashboard and toggles Incident Mode',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('PickupSafe'), findsOneWidget);
    expect(find.text('87%'), findsOneWidget);
    expect(find.text('STANDBY · READY'), findsOneWidget);

    final navBar = find.byType(NavigationBar);
    expect(
      find.descendant(of: navBar, matching: find.text('Home')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('People')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Plan')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Sites')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Logs')),
      findsOneWidget,
    );

    await tester.tap(find.text('Activate Incident Mode'));
    await tester.pumpAndSettle();

    expect(find.text('INCIDENT MODE ACTIVE'), findsOneWidget);
    expect(find.text('Stand Down Mode'), findsOneWidget);
  });
}
