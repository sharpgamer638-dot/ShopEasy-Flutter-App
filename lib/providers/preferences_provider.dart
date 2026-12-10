import 'package:flutter/material.dart';
import '../services/hive_service.dart';

class PreferencesProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  PreferencesProvider() {
    _isDarkMode =
        HiveService.settings.get('darkMode', defaultValue: false) as bool;
  }

  bool get isDarkMode => _isDarkMode;

  void toggleDarkMode(bool value) {
    _isDarkMode = value;
    HiveService.settings.put('darkMode', value);
    notifyListeners();
  }
}