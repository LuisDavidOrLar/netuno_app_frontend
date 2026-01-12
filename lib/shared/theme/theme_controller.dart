import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  static final ThemeController _instance = ThemeController._internal();
  factory ThemeController() => _instance;
  ThemeController._internal();

  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void setThemeMode(ThemeMode mode) {
    if (_themeMode != mode) {
      _themeMode = mode;
      notifyListeners();
    }
  }

  // Helper to convert string from settings to ThemeMode
  void setThemeFromSelection(String selection) {
    switch (selection) {
      case 'Oscuro':
        setThemeMode(ThemeMode.dark);
        break;
      case 'Claro':
        setThemeMode(ThemeMode.light);
        break;
      case 'Predeterminado del sistema':
      default:
        setThemeMode(ThemeMode.system);
        break;
    }
  }

  String get currentSelection {
    if (_themeMode == ThemeMode.dark) return 'Oscuro';
    if (_themeMode == ThemeMode.light) return 'Claro';
    return 'Predeterminado del sistema';
  }
}
