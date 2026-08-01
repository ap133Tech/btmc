// lib/core/storage/prefs_storage.dart

import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Key-value store for non-sensitive app state and cached JSON payloads.
///
/// This replaces the previous Hive boxes: cached lists are now stored as JSON
/// strings under the keys in `StorageKeys`.
@lazySingleton
class PrefsStorage {
  const PrefsStorage(this._prefs);

  final SharedPreferences _prefs;

  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  String? getString(String key) => _prefs.getString(key);

  Future<bool> setBool(String key, bool value) => _prefs.setBool(key, value);

  bool? getBool(String key) => _prefs.getBool(key);

  Future<bool> setInt(String key, int value) => _prefs.setInt(key, value);

  int? getInt(String key) => _prefs.getInt(key);

  bool contains(String key) => _prefs.containsKey(key);

  Future<bool> remove(String key) => _prefs.remove(key);

  Future<bool> clear() => _prefs.clear();
}
