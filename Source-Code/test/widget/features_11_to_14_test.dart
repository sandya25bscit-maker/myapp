import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/app.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/models/code_word_vault.dart';
import 'package:pickup_safe/models/scenario_plan.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('ScenarioBuilderScreen displays 5 scenarios and saves edits',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Scenarios'));
    await tester.pumpAndSettle();

    expect(find.text('Smart Scenario Plan Builder'), findsOneWidget);
    expect(find.text('Weather Closure'), findsOneWidget);

    await tester.ensureVisible(find.text('Configure Plan').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Configure Plan').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Responsible pickup adult'),
      'Grandma Priya',
    );
    await tester.ensureVisible(find.text('Save Scenario Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Scenario Plan'));
    await tester.pumpAndSettle();

    expect(
      controller.state.effectiveScenarios
          .firstWhere((s) => s.type == ScenarioType.weatherClosure)
          .responsibleAdult,
      'Grandma Priya',
    );

    await tester.scrollUntilVisible(
      find.text('Power / Comm Outage'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Power / Comm Outage'), findsOneWidget);
  });

  testWidgets('CodeWordVaultCard generates, reveals, and practices code words',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 2),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Authorized (3)'));
    await tester.pumpAndSettle();

    expect(find.text('Secret Phonetic Code Word Vault'), findsOneWidget);
    expect(CodeWordVault.generateRandom().split(' ').length, 2);

    await tester.scrollUntilVisible(
      find.text('Generate New'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate New'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Practiced'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practiced'));
    await tester.pumpAndSettle();
    expect(controller.state.effectiveVault.practiceCount, 1);
  });

  testWidgets('ReadinessCard shows 5 milestones and updates Offline card',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Primary adult'), findsOneWidget);
    expect(find.text('Backup adults'), findsOneWidget);
    expect(find.text('Rally locations'), findsOneWidget);
    expect(find.text('Offline card'), findsOneWidget);
    expect(find.text('60s drill'), findsOneWidget);
    expect(controller.state.emergencyCardSaved, isFalse);

    await controller.markEmergencyCardSaved();
    await tester.pumpAndSettle();
    expect(controller.state.emergencyCardSaved, isTrue);
  });
}
