import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_safe/app.dart';

void main() {
  testWidgets('renders PickupSafe shell with 5 navigation tabs', (tester) async {
    await tester.pumpWidget(const PickupSafeApp());

    expect(find.text('PickupSafe'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('People'), findsOneWidget);
    expect(find.text('Plan'), findsOneWidget);
    expect(find.text('Sites'), findsOneWidget);
    expect(find.text('Logs'), findsOneWidget);
  });
}
