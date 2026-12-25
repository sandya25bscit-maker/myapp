import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  LocalStorageService(this._prefs);

  static const String stateKey = 'pickupsafe_state_v1';

  final SharedPreferences _prefs;

  String? readStateJson() => _prefs.getString(stateKey);

  Future<bool> writeStateJson(String json) => _prefs.setString(stateKey, json);

  Future<bool> clearState() => _prefs.remove(stateKey);
}
