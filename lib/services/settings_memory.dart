// lib/services/settings_memory.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsMemory {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // -------------------------
  // THEME
  // -------------------------
  static void saveTheme(ThemeMode mode) {
    _prefs.setString("theme", mode.toString());
  }

  static ThemeMode loadTheme() {
    final saved = _prefs.getString("theme");

    switch (saved) {
      case "ThemeMode.dark":
        return ThemeMode.dark;
      case "ThemeMode.light":
        return ThemeMode.light;
    }
    return ThemeMode.light; // default
  }

  // -------------------------
  // LOCALE
  // -------------------------
  static void saveLocale(Locale locale) {
    _prefs.setString("locale", locale.languageCode);
  }

  static Locale? loadLocale() {
    final code = _prefs.getString("locale");
    if (code == null) return null;
    return Locale(code);
  }
}
