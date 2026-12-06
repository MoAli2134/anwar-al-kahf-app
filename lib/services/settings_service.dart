import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent app settings: theme, launcher-icon variant, reciter.
/// Abstracted so widget tests can use an in-memory store.
abstract class SettingsStore extends ChangeNotifier {
  String? getString(String key);
  Future<void> setString(String key, String value);
}

class SharedPrefsSettingsStore extends SettingsStore {
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  @override
  String? getString(String key) => _prefs?.getString(key);

  @override
  Future<void> setString(String key, String value) async {
    await init();
    await _prefs!.setString(key, value);
    notifyListeners();
  }
}

class InMemorySettingsStore extends SettingsStore {
  final Map<String, String> _values = {};
  void setInitial(String key, String value) => _values[key] = value;
  @override
  String? getString(String key) => _values[key];
  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
    notifyListeners();
  }
}
