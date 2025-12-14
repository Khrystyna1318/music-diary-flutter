// lib/providers/theme_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const _key = 'isDarkTheme';

  final SharedPreferences _prefs;
  bool _isDark;

  ThemeProvider._(this._prefs, this._isDark);

  // ✅ створення з уже завантаженим значенням
  static Future<ThemeProvider> create() async {
    final prefs = await SharedPreferences.getInstance();
    final initial = prefs.getBool(_key) ?? false;
    return ThemeProvider._(prefs, initial);
  }

  bool get isDark => _isDark;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  Future<void> setDark(bool value) async {
    // 1) спочатку міняємо стан (UI)
    _isDark = value;
    notifyListeners();

    // 2) потім гарантовано зберігаємо
    await _prefs.setBool(_key, value);
  }
}
