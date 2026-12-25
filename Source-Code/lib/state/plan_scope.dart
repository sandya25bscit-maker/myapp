import 'package:material_ui/material_ui.dart';

import 'pickup_plan_controller.dart';

class PlanScope extends InheritedNotifier<PickupPlanController> {
  const PlanScope({
    super.key,
    required PickupPlanController controller,
    required super.child,
  }) : super(notifier: controller);

  static PickupPlanController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PlanScope>();
    assert(scope != null, 'No PlanScope found in widget tree');
    return scope!.notifier!;
  }

  static PickupPlanController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<PlanScope>()?.notifier;
  }
}
