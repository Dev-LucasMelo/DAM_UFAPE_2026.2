import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeViewModel extends ChangeNotifier {
  static const String _darkModeKey = 'isDarkMode';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;

  Future<void> load() async {
    try {
      final savedDarkMode = await _prefs.getBool(_darkModeKey);
      if (savedDarkMode == null) return;

      final savedMode = savedDarkMode ? ThemeMode.dark : ThemeMode.light;
      if (savedMode == _themeMode) return;

      _themeMode = savedMode;
      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao carregar o tema: $e');
    }
  }

  Future<void> setDarkMode(bool value) async {
    final newMode = value ? ThemeMode.dark : ThemeMode.light;
    if (newMode == _themeMode) return;

    _themeMode = newMode;
    notifyListeners();

    try {
      await _prefs.setBool(_darkModeKey, value);
    } catch (e) {
      debugPrint('Erro ao salvar o tema: $e');
    }
  }
}