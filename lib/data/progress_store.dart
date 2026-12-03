import 'package:shared_preferences/shared_preferences.dart';

/// A narrow key/value surface so progress logic never talks to
/// `SharedPreferences` directly. Two reasons:
///
///  1. Progress rules (stars, unlocks) become unit-testable without a
///     platform plugin.
///  2. Swapping storage later (sqlite, a server, encrypted storage for
///     child data) is a single new implementation.
abstract interface class ProgressStore {
  int getInt(String key, int fallback);
  Future<void> setInt(String key, int value);

  double getDouble(String key, double fallback);
  Future<void> setDouble(String key, double value);

  bool getBool(String key, bool fallback);
  Future<void> setBool(String key, bool value);

  String? getString(String key);
  Future<void> setString(String key, String value);

  List<String> getStringList(String key);
  Future<void> setStringList(String key, List<String> value);

  Future<void> remove(String key);
}

/// Production implementation, backed by `shared_preferences`.
class PrefsProgressStore implements ProgressStore {
  PrefsProgressStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  int getInt(String key, int fallback) => _prefs.getInt(key) ?? fallback;

  @override
  Future<void> setInt(String key, int value) => _prefs.setInt(key, value);

  @override
  double getDouble(String key, double fallback) =>
      _prefs.getDouble(key) ?? fallback;

  @override
  Future<void> setDouble(String key, double value) =>
      _prefs.setDouble(key, value);

  @override
  bool getBool(String key, bool fallback) => _prefs.getBool(key) ?? fallback;

  @override
  Future<void> setBool(String key, bool value) => _prefs.setBool(key, value);

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  List<String> getStringList(String key) =>
      _prefs.getStringList(key) ?? const <String>[];

  @override
  Future<void> setStringList(String key, List<String> value) =>
      _prefs.setStringList(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// In-memory implementation for tests and for previewing the app with a
/// throwaway profile.
class MemoryProgressStore implements ProgressStore {
  MemoryProgressStore([Map<String, Object?>? seed])
      : _values = {...?seed};

  final Map<String, Object?> _values;

  @override
  int getInt(String key, int fallback) {
    final value = _values[key];
    return value is int ? value : fallback;
  }

  @override
  Future<void> setInt(String key, int value) async => _values[key] = value;

  @override
  double getDouble(String key, double fallback) {
    final value = _values[key];
    return value is double ? value : fallback;
  }

  @override
  Future<void> setDouble(String key, double value) async =>
      _values[key] = value;

  @override
  bool getBool(String key, bool fallback) {
    final value = _values[key];
    return value is bool ? value : fallback;
  }

  @override
  Future<void> setBool(String key, bool value) async => _values[key] = value;

  @override
  String? getString(String key) {
    final value = _values[key];
    return value is String ? value : null;
  }

  @override
  Future<void> setString(String key, String value) async =>
      _values[key] = value;

  @override
  List<String> getStringList(String key) {
    final value = _values[key];
    return value is List<String> ? List<String>.of(value) : const <String>[];
  }

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      _values[key] = List<String>.of(value);

  @override
  Future<void> remove(String key) async => _values.remove(key);
}
