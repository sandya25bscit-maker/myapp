import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_safe/core/utils/plan_exporter.dart';
import 'package:pickup_safe/data/sample_seed_data.dart';
import 'package:pickup_safe/models/pickup_plan_state.dart';

void main() {
  test('PickupPlanState JSON round-trips all fields accurately', () {
    final seed = SampleSeedData.build(now: DateTime(2026, 12, 25, 10, 0));
    final json = seed.toJson();
    final restored = PickupPlanState.fromJson(json);

    expect(restored.schemaVersion, 1);
    expect(restored.children.length, seed.children.length);
    expect(restored.contacts.length, seed.contacts.length);
    expect(restored.checklist.length, seed.checklist.length);
    expect(restored.sites.length, seed.sites.length);
    expect(restored.logs.length, seed.logs.length);
    expect(restored.primarySite?.name, 'Oakridge East Gate');
  });

  test('readiness score computes weighted total for sample data', () {
    final seed = SampleSeedData.build(now: DateTime(2026, 12, 25, 10, 0));
    final breakdown = seed.readiness;

    // 1 child + >=2 contacts with codes = 30
    expect(breakdown.peopleScore, 30);
    // primary + backup site = 20
    expect(breakdown.sitesScore, 20);
    // 5/8 before-incident steps = round(21.875) = 22
    expect(breakdown.beforeCompleted, 5);
    expect(breakdown.beforeTotal, 8);
    expect(breakdown.checklistScore, 22);
    // drill logged = 15
    expect(breakdown.drillScore, 15);
    expect(breakdown.totalScore, 87);
  });

  test('empty PickupPlanState has 0% readiness and null primarySite', () {
    const empty = PickupPlanState();
    expect(empty.readiness.totalScore, 0);
    expect(empty.primarySite, isNull);
  });

  test('PlanExporter renders plain-text emergency summary', () {
    final seed = SampleSeedData.build(now: DateTime(2026, 12, 25, 10, 0));
    final text = PlanExporter.toPlainText(seed);

    expect(text, contains('PICKUPSAFE EMERGENCY CHILD PICKUP PLAN'));
    expect(text, contains('Aarav Patel'));
    expect(text, contains('CEDAR-74'));
    expect(text, contains('[PRIMARY] Oakridge East Gate'));
  });
}
