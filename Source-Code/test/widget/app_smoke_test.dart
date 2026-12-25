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

    expect(find.text('PickupSafe · Plan'), findsOneWidget);
    expect(find.text('87%'), findsOneWidget);
    expect(find.text('STANDBY · READY'), findsOneWidget);

    final navBar = find.byType(NavigationBar);
    expect(
      find.descendant(of: navBar, matching: find.text('Plan')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Respond')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Circle')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Kit')),
      findsOneWidget,
    );

    await tester.tap(find.text('Activate Incident Mode'));
    await tester.pumpAndSettle();

    expect(find.text('INCIDENT MODE ACTIVE'), findsOneWidget);
    expect(find.text('Stand Down Mode'), findsOneWidget);
  });

  testWidgets('People tab shows children, switches to contacts, toggles codeword',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 2),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aarav Patel'), findsOneWidget);
    expect(find.text('Diya Patel'), findsOneWidget);

    await tester.tap(find.text('Authorized (3)'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Maya Patel'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();

    expect(find.text('Maya Patel'), findsOneWidget);
    expect(find.text('CEDAR-74'), findsNothing);

    await tester.tap(find.byTooltip('Show codeword').first);
    await tester.pumpAndSettle();

    expect(find.text('CEDAR-74'), findsOneWidget);
  });

  testWidgets('Plan tab toggles checklist items and switches to During phase',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 0),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Checklists'));
    await tester.pumpAndSettle();

    expect(find.text('Before-Incident Preparedness'), findsOneWidget);
    expect(find.text('5 of 8 done'), findsOneWidget);

    await tester.tap(find.text('During (0/7)'));
    await tester.pumpAndSettle();

    expect(find.text('During-Incident Action Guide'), findsOneWidget);
    expect(find.text('Check official school or civic alert first'),
        findsOneWidget);
  });

  testWidgets('Sites tab shows primary site and allows switching primary',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 3),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Rally Sites'));
    await tester.pumpAndSettle();

    expect(find.text('Oakridge East Gate'), findsOneWidget);
    expect(find.text('PRIMARY SITE'), findsOneWidget);
    final greenfield = find.text('Greenfield Community Hall');
    await tester.scrollUntilVisible(
      greenfield,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(greenfield, findsOneWidget);

    final setPrimaryBtn = find.text('Set as Primary').first;
    await tester.ensureVisible(setPrimaryBtn);
    await tester.pumpAndSettle();
    await tester.tap(setPrimaryBtn);
    await tester.pumpAndSettle();

    expect(controller.state.primarySite?.name, 'Greenfield Community Hall');
  });

  testWidgets('Logs tab filters entries and opens Incident Mode guide',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 3),
    );
    await tester.pumpAndSettle();

    expect(find.text('Aarav Patel → Maya Patel'), findsOneWidget);
    expect(find.text('Incident Guide'), findsOneWidget);

    await tester.tap(find.text('Incident Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Emergency Pickup Guide'), findsOneWidget);
    expect(find.text('PRIMARY REUNIFICATION SITE'), findsOneWidget);
    expect(find.text('CEDAR-74'), findsOneWidget);
  });

  testWidgets('Settings sheet opens and switches theme mode to dark',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings & export'));
    await tester.pumpAndSettle();

    expect(find.text('Settings & Export'), findsOneWidget);
    expect(find.text('Copy Plan Summary'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.dark);
  });
}
