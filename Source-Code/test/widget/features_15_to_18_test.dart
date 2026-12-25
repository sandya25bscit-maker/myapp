import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_safe/app.dart';
import 'package:pickup_safe/core/utils/pdf_card_generator.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('PdfCardGenerator outputs valid PDF and omits secret codewords', () {
    final state = PickupPlanRepository(
      LocalStorageService(
        _FakePrefs(),
      ),
    ).loadOrSeed();
    final pdfBytes = PdfCardGenerator.generateEmergencyCardPdf(state);
    final text = utf8.decode(pdfBytes);

    expect(text.startsWith('%PDF-1.4'), isTrue);
    expect(text.contains('FRIDGE & BACKPACK EMERGENCY CARD'), isTrue);
    expect(text.contains('CEDAR-74'), isFalse);
  });

  testWidgets('Kit Export Visual Card generates PDF and marks card saved',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 3),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Export Visual Card'));
    await tester.pumpAndSettle();

    expect(find.text('Fridge & Backpack Card'), findsOneWidget);
    await tester.tap(find.text('Save & Share PDF'));
    await tester.pumpAndSettle();

    expect(controller.state.emergencyCardSaved, isTrue);
  });

  testWidgets('60-Second Practice Drill completes and logs drill entry',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));
    final initialLogs = controller.state.logs.length;

    await tester.pumpWidget(
      PickupSafeApp(controller: controller, initialTabIndex: 3),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('60s Practice Drill'));
    await tester.pumpAndSettle();

    expect(find.text('60-Second Practice Drill'), findsOneWidget);
    await tester.tap(find.text('Next: Assign Backup Adult'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next: Confirm Rally Point'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Complete 60s Drill'));
    await tester.pumpAndSettle();

    expect(find.text('Drill Summary'), findsOneWidget);
    expect(controller.state.logs.length, initialLogs + 1);
  });

  testWidgets(
      'Start Pickup Response opens IncidentModeScreen and Live Response Checklist completes steps',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start Pickup Response'));
    await tester.pumpAndSettle();

    expect(controller.state.incidentModeActive, isTrue);
    expect(find.text('Live Step-by-Step Response'), findsOneWidget);
    expect(find.text('NEXT ACTION · STEP 1'), findsOneWidget);

    await tester.tap(find.text('Complete Next Step'));
    await tester.pumpAndSettle();

    expect(controller.state.effectiveResponseSteps.first.isCompleted, isTrue);
    expect(find.text('NEXT ACTION · STEP 2'), findsOneWidget);

    // Safe exit confirmation dialog
    await tester.tap(find.byTooltip('Exit Incident Mode'));
    await tester.pumpAndSettle();
    expect(find.text('Exit Active Incident Mode?'), findsOneWidget);
    await tester.tap(find.text('Stand Down & Exit'));
    await tester.pumpAndSettle();
    expect(controller.state.incidentModeActive, isFalse);
  });
}

class _FakePrefs implements SharedPreferences {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;

  @override
  String? getString(String key) => null;
}
