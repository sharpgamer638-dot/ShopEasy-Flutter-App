import 'package:flutter/material.dart';

import '../database/hive_database.dart';

/// User preferences: dark mode and onboarding-seen flag (persisted in Hive).
class PreferencesProvider extends ChangeNotifier {
  final HiveDatabase _db = HiveDatabase.instance;

  bool _isDarkMode = false;
  bool _hasSeenOnboarding = false;

  bool get isDarkMode => _isDarkMode;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void load() {
    _isDarkMode = _db.isDarkMode;
    _hasSeenOnboarding = _db.hasSeenOnboarding;
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
    await _db.setDarkMode(value);
  }

  Future<void> toggleDarkMode() => setDarkMode(!_isDarkMode);

  Future<void> completeOnboarding() async {
    if (_hasSeenOnboarding) return;
    _hasSeenOnboarding = true;
    notifyListeners();
    await _db.setHasSeenOnboarding(true);
  }
}
