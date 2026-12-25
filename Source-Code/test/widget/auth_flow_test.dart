import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pickup_safe/app.dart';
import 'package:pickup_safe/data/auth_storage_service.dart';
import 'package:pickup_safe/data/local_storage_service.dart';
import 'package:pickup_safe/data/pickup_plan_repository.dart';
import 'package:pickup_safe/state/auth_controller.dart';
import 'package:pickup_safe/state/pickup_plan_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
      'Welcome -> Register -> Onboarding -> Home and Offline Emergency Access',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final planController =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));
    final authController = AuthController(AuthStorageService(prefs));

    await tester.pumpWidget(
      PickupSafeApp(
        controller: planController,
        authController: authController,
      ),
    );
    await tester.pumpAndSettle();

    // Welcome screen shows branding & tagline
    expect(find.text('PickupSafe'), findsOneWidget);
    expect(find.text('Every Pickup. Every Child. Every Time.'), findsOneWidget);

    // Navigate to Registration
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    // Trigger validation errors on empty submit
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your full name'), findsOneWidget);

    // Fill valid registration form
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Elena Vance',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email address'),
      'elena@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mobile number'),
      '5552345678',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'SafePass9',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm password'),
      'SafePass9',
    );
    await tester.ensureVisible(find.text('Site Coordinator'));
    await tester.tap(find.text('Site Coordinator'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    // After registration -> 4-step Onboarding
    expect(find.text('Welcome, Elena Vance'), findsOneWidget);
    expect(find.text('Step 1 of 4 · Quick Setup'), findsOneWidget);
    expect(find.text('1. Build First Child Pickup Profile'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Child full name'),
      'Leo Vance',
    );
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 2: Secret pickup phrase
    expect(find.text('2. Choose a Secret Pickup Phrase'), findsOneWidget);
    await tester.tap(find.text('CEDAR HARBOR'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 3: Theme selection
    expect(find.text('3. Select Background Theme'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // Step 4: Preview Active Incident Mode
    expect(find.text('4. Preview Active Incident Mode'), findsOneWidget);
    expect(find.text('INCIDENT MODE PREVIEW'), findsOneWidget);
    await tester.tap(find.text('Finish & Open Home'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('STANDBY · READY'), findsOneWidget);
    expect(planController.state.children.any((c) => c.name == 'Leo Vance'),
        isTrue);

    // Sign out from Settings
    await tester.tap(find.byIcon(Icons.tune_outlined));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sign Out'));
    await tester.tap(find.text('Sign Out'));
    await tester.pumpAndSettle();

    // Back on Welcome -> test Login flow
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'SafePass9',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('Offline Emergency Access opens Home without signing in',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final planController =
        PickupPlanController(PickupPlanRepository(LocalStorageService(prefs)));
    final authController = AuthController(AuthStorageService(prefs));

    await tester.pumpWidget(
      PickupSafeApp(
        controller: planController,
        authController: authController,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Offline Emergency Access'));
    await tester.tap(find.text('Offline Emergency Access'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('STANDBY · READY'), findsOneWidget);
  });
}
