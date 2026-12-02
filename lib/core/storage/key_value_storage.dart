import 'package:shared_preferences/shared_preferences.dart';

/// Contrato de armazenamento chave-valor. Os datasources dependem desta
/// abstração e não do SharedPreferences diretamente (DIP + Adapter).
abstract interface class KeyValueStorage {
  String? getString(String key);
  Future<void> setString(String key, String value);
  bool? getBool(String key);
  Future<void> setBool(String key, {required bool value});
  Future<void> remove(String key);
}

/// Adapter do SharedPreferences (no navegador usa o localStorage).
class SharedPreferencesStorage implements KeyValueStorage {
  const SharedPreferencesStorage(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  bool? getBool(String key) => _prefs.getBool(key);

  @override
  Future<void> setBool(String key, {required bool value}) async {
    await _prefs.setBool(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }
}
