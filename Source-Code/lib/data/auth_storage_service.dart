import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';

class AuthStorageService {
  AuthStorageService(this._prefs);

  static const String usersKey = 'pickupsafe_auth_users_v1';
  static const String sessionKey = 'pickupsafe_auth_session_v1';
  static const String rememberedIdentifierKey =
      'pickupsafe_remembered_identifier_v1';

  final SharedPreferences _prefs;

  List<AuthUser> readUsers() {
    final raw = _prefs.getString(usersKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(AuthUser.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> writeUsers(List<AuthUser> users) {
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    return _prefs.setString(usersKey, encoded);
  }

  AuthSession? readSession() {
    final raw = _prefs.getString(sessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final session = AuthSession.fromJson(map);
      if (session.token.isEmpty || session.userId.isEmpty || session.isExpired) {
        return null;
      }
      return session;
    } catch (_) {
      return null;
    }
  }

  Future<bool> writeSession(AuthSession session) {
    return _prefs.setString(sessionKey, jsonEncode(session.toJson()));
  }

  Future<bool> clearSession() => _prefs.remove(sessionKey);

  String? readRememberedIdentifier() =>
      _prefs.getString(rememberedIdentifierKey);

  Future<bool> writeRememberedIdentifier(String? identifier) {
    if (identifier == null || identifier.trim().isEmpty) {
      return _prefs.remove(rememberedIdentifierKey);
    }
    return _prefs.setString(rememberedIdentifierKey, identifier.trim());
  }
}
