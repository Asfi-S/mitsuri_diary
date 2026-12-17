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

  // -------------------------
  // DAILY REMINDER
  // -------------------------
  static const _dailyOn = "daily_reminder_on";
  static const _dailyTime = "daily_reminder_time"; // "HH:mm"
  static const _dailyTitle = "daily_reminder_title";
  static const _dailyBody = "daily_reminder_body";

  static bool get dailyReminderEnabled => _prefs.getBool(_dailyOn) ?? false;

  static TimeOfDay get dailyReminderTime {
    final parts = (_prefs.getString(_dailyTime) ?? "21:00").split(":");
    final h = int.tryParse(parts.first) ?? 21;
    final m = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  /// Текст сповіщення зберігається разом із часом — його треба знати,
  /// щоб перевстановити нагадування без BuildContext (після відновлення бекапу).
  static ({String title, String body})? get dailyReminderText {
    final title = _prefs.getString(_dailyTitle);
    final body = _prefs.getString(_dailyBody);
    if (title == null || body == null) return null;
    return (title: title, body: body);
  }

  static Future<void> saveDailyReminder({
    required bool enabled,
    required TimeOfDay time,
    required String title,
    required String body,
  }) async {
    String two(int v) => v.toString().padLeft(2, "0");
    await _prefs.setBool(_dailyOn, enabled);
    await _prefs.setString(_dailyTime, "${two(time.hour)}:${two(time.minute)}");
    await _prefs.setString(_dailyTitle, title);
    await _prefs.setString(_dailyBody, body);
  }
}
