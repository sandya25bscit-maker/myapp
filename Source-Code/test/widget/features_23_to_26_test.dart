import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/app.dart';
import 'package:pickup_safe/core/l10n/app_strings.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/models/one_time_pass.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('OneTimePass auto-expires after pickup or expiry time', () {
    final now = DateTime.now();
    final active = OneTimePass(
      id: 'p1',
      adultName: 'Aunt Meera',
      adultPhone: '5551234567',
      childId: 'c1',
      childLabel: 'Aarav',
      pickupDate: now,
      expiresAt: now.add(const Duration(hours: 2)),
    );
    expect(active.isExpiredAt(now), isFalse);
    expect(active.statusLabel(now), 'Active · Verified');

    final used = active.copyWith(usedAt: now);
    expect(used.isExpiredAt(now), isTrue);
    expect(used.statusLabel(now), 'Used (Expired)');
  });

  test('AppStrings localizes all 6 languages and Plain Language mode', () {
    for (final lang in AppLanguage.values) {
      final strings = AppStrings(lang, plainLanguage: true);
      expect(strings.tabPlan.isNotEmpty, isTrue);
      expect(strings.tabCircle.isNotEmpty, isTrue);
      expect(strings.standbyHeadline.isNotEmpty, isTrue);
    }
  });

  testWidgets('Circle directory filters, One-Time Pass, and Status Broadcast work',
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

    expect(find.text('Trusted Neighbors'), findsOneWidget);
    expect(find.text('One-Time Backup Pass'), findsOneWidget);
    expect(find.text('Status Broadcast'), findsOneWidget);

    await tester.tap(find.text('Status Broadcast'));
    await tester.pumpAndSettle();
    expect(find.text('One-Tap Status Broadcast'), findsOneWidget);
    expect(find.text('On my way.'), findsOneWidget);
    expect(find.text('Estimated arrival in 12 minutes.'), findsOneWidget);

    await tester.tap(find.byTooltip('Copy status').first);
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('One-Tap Status Broadcast'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('One-Time Backup Pass'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Authorized adult name'),
      'Neighbor Sam',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Adult mobile number'),
      '5557654321',
    );
    await tester.ensureVisible(find.text('Issue One-Time Pass'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Issue One-Time Pass'));
    await tester.pumpAndSettle();

    expect(controller.state.oneTimePasses.length, 1);
    expect(controller.state.oneTimePasses.first.adultName, 'Neighbor Sam');
  });

  testWidgets('Settings switches language to Spanish and enables Plain Language Mode',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));

    await tester.pumpWidget(PickupSafeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings & export'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Plain Language Mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Plain Language Mode'));
    await tester.pumpAndSettle();
    expect(controller.state.plainLanguageMode, isTrue);

    await controller.setAppLanguage(AppLanguage.spanish);
    await tester.pumpAndSettle();
    expect(find.text('Círculo'), findsOneWidget);
  });
}
