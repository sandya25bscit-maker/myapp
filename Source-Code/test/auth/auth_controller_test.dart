import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_safe/core/security/password_hasher.dart';
import 'package:pickup_safe/data/auth_storage_service.dart';
import 'package:pickup_safe/models/auth_user.dart';
import 'package:pickup_safe/state/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('PasswordHasher uses salted hash and never matches wrong password', () {
    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword('SafePickup9', salt);

    expect(hash, isNot('SafePickup9'));
    expect(PasswordHasher.verifyPassword('SafePickup9', salt, hash), isTrue);
    expect(PasswordHasher.verifyPassword('WrongPass9', salt, hash), isFalse);
  });

  test('register stores salted hash (never plaintext) and triggers onboarding',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = AuthStorageService(prefs);
    final auth = AuthController(storage);

    final result = await auth.register(
      fullName: 'Maya Lin',
      email: 'Maya@Example.com',
      mobile: '(555) 234-5678',
      password: 'SafePickup9',
      role: UserRole.parentGuardian,
    );

    expect(result.success, isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.needsOnboarding, isTrue);
    expect(auth.currentUser?.role, UserRole.parentGuardian);

    final rawUsers = prefs.getString(AuthStorageService.usersKey) ?? '';
    expect(rawUsers.contains('SafePickup9'), isFalse);

    await auth.completeOnboarding();
    expect(auth.needsOnboarding, isFalse);
  });

  test('login supports email or mobile, rememberMe, and password reset',
      () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = AuthStorageService(prefs);
    final auth = AuthController(storage);

    await auth.register(
      fullName: 'Carlos Rivera',
      email: 'carlos@example.com',
      mobile: '555-987-6543',
      password: 'OldPassword1',
      role: UserRole.neighborHelper,
    );
    await auth.logout();
    expect(auth.isAuthenticated, isFalse);

    final badLogin = await auth.login(
      identifier: '5559876543',
      password: 'WrongPassword1',
      rememberMe: false,
    );
    expect(badLogin.success, isFalse);

    final goodLogin = await auth.login(
      identifier: '5559876543',
      password: 'OldPassword1',
      rememberMe: false,
    );
    expect(goodLogin.success, isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.needsOnboarding, isFalse);
    expect(storage.readSession(), isNull);

    final resetRes = await auth.resetPassword(
      identifier: 'carlos@example.com',
      newPassword: 'NewPassword2',
    );
    expect(resetRes.success, isTrue);
    await auth.logout();

    final newLogin = await auth.login(
      identifier: 'carlos@example.com',
      password: 'NewPassword2',
      rememberMe: true,
    );
    expect(newLogin.success, isTrue);
    expect(storage.readSession(), isNotNull);
  });
}
