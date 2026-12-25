import 'package:material_ui/material_ui.dart';

import '../core/security/password_hasher.dart';
import '../data/auth_storage_service.dart';
import '../models/auth_user.dart';

class AuthResult {
  const AuthResult._({required this.success, this.errorMessage});

  const AuthResult.ok() : this._(success: true);

  const AuthResult.failure(String message)
      : this._(success: false, errorMessage: message);

  final bool success;
  final String? errorMessage;
}

class AuthController extends ChangeNotifier {
  AuthController(this._storage) {
    _users = _storage.readUsers();
    _rememberedIdentifier = _storage.readRememberedIdentifier();
    final savedSession = _storage.readSession();
    if (savedSession != null &&
        _users.any((user) => user.id == savedSession.userId)) {
      _session = savedSession;
    } else if (savedSession != null) {
      _storage.clearSession();
    }
  }

  final AuthStorageService _storage;

  late List<AuthUser> _users;
  AuthSession? _session;
  String? _rememberedIdentifier;
  bool _offlineEmergencyView = false;

  AuthSession? get session => _session;
  String? get rememberedIdentifier => _rememberedIdentifier;
  bool get offlineEmergencyView => _offlineEmergencyView;

  bool get isAuthenticated =>
      _session != null && !_session!.isExpired && currentUser != null;

  bool get needsOnboarding => _session?.needsOnboarding ?? false;

  AuthUser? get currentUser {
    final userId = _session?.userId;
    if (userId == null) return null;
    for (final user in _users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  bool get hasRegisteredUsers => _users.isNotEmpty;

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String mobile,
    required String password,
    required UserRole role,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final normalizedMobile = _normalizePhone(mobile);

    if (_users.any((u) => _normalizeEmail(u.email) == normalizedEmail)) {
      return const AuthResult.failure(
        'An account with this email address already exists.',
      );
    }
    if (normalizedMobile.isNotEmpty &&
        _users.any((u) => _normalizePhone(u.mobile) == normalizedMobile)) {
      return const AuthResult.failure(
        'An account with this mobile number already exists.',
      );
    }

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hashPassword(password, salt);
    final now = DateTime.now();
    final user = AuthUser(
      id: 'usr_${now.microsecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      mobile: mobile.trim(),
      role: role,
      passwordHash: hash,
      salt: salt,
      createdAt: now,
    );

    _users = [..._users, user];
    await _storage.writeUsers(_users);

    final session = AuthSession(
      userId: user.id,
      token: PasswordHasher.generateSessionToken(),
      issuedAt: now,
      expiresAt: now.add(const Duration(days: 30)),
      rememberMe: true,
      needsOnboarding: true,
    );
    _session = session;
    _rememberedIdentifier = user.email;
    _offlineEmergencyView = false;
    await _storage.writeSession(session);
    await _storage.writeRememberedIdentifier(user.email);
    notifyListeners();
    return const AuthResult.ok();
  }

  Future<AuthResult> login({
    required String identifier,
    required String password,
    required bool rememberMe,
  }) async {
    final user = _findUserByIdentifier(identifier);
    if (user == null ||
        !PasswordHasher.verifyPassword(password, user.salt, user.passwordHash)) {
      return const AuthResult.failure(
        'Invalid email/mobile or password. Please check your credentials and try again.',
      );
    }

    final now = DateTime.now();
    final session = AuthSession(
      userId: user.id,
      token: PasswordHasher.generateSessionToken(),
      issuedAt: now,
      expiresAt: now.add(
        rememberMe ? const Duration(days: 30) : const Duration(hours: 12),
      ),
      rememberMe: rememberMe,
      needsOnboarding: false,
    );
    _session = session;
    _offlineEmergencyView = false;

    if (rememberMe) {
      _rememberedIdentifier = identifier.trim();
      await _storage.writeSession(session);
      await _storage.writeRememberedIdentifier(_rememberedIdentifier);
    } else {
      _rememberedIdentifier = null;
      await _storage.clearSession();
      await _storage.writeRememberedIdentifier(null);
    }

    notifyListeners();
    return const AuthResult.ok();
  }

  Future<AuthResult> resetPassword({
    required String identifier,
    required String newPassword,
  }) async {
    final user = _findUserByIdentifier(identifier);
    if (user == null) {
      return const AuthResult.failure(
        'No account found matching that email address or mobile number.',
      );
    }

    final newSalt = PasswordHasher.generateSalt();
    final newHash = PasswordHasher.hashPassword(newPassword, newSalt);
    final updated = user.copyWith(salt: newSalt, passwordHash: newHash);
    _users = [
      for (final u in _users)
        if (u.id == updated.id) updated else u,
    ];
    await _storage.writeUsers(_users);
    return const AuthResult.ok();
  }

  Future<void> completeOnboarding() async {
    final current = _session;
    if (current == null || !current.needsOnboarding) return;
    final updated = current.copyWith(needsOnboarding: false);
    _session = updated;
    if (updated.rememberMe) {
      await _storage.writeSession(updated);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _session = null;
    _offlineEmergencyView = false;
    await _storage.clearSession();
    notifyListeners();
  }

  void enterOfflineEmergencyView() {
    _offlineEmergencyView = true;
    notifyListeners();
  }

  void exitOfflineEmergencyView() {
    _offlineEmergencyView = false;
    notifyListeners();
  }

  AuthUser? _findUserByIdentifier(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final email = _normalizeEmail(trimmed);
    final phone = _normalizePhone(trimmed);
    for (final user in _users) {
      if (_normalizeEmail(user.email) == email) return user;
      if (phone.length >= 7 && _normalizePhone(user.mobile) == phone) {
        return user;
      }
    }
    return null;
  }

  static String _normalizeEmail(String email) => email.trim().toLowerCase();

  static String _normalizePhone(String phone) =>
      phone.replaceAll(RegExp(r'[^0-9]'), '');
}
