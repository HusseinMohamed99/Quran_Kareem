import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persistent user preferences for theme mode and Quran reading text size.
class SettingsStore {
  static const String themeModeKey = 'theme_mode';
  static const String quranTextSizeKey = 'quran_text_size';

  static const double defaultQuranTextSize = 22.0;
  static const double minQuranTextSize = 16.0;
  static const double maxQuranTextSize = 34.0;

  static String encodeThemeMode(ThemeMode mode) {
    return switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
  }

  static ThemeMode decodeThemeMode(String? raw) {
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static double clampTextSize(double size) =>
      size.clamp(minQuranTextSize, maxQuranTextSize).toDouble();

  static Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return decodeThemeMode(prefs.getString(themeModeKey));
  }

  static Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(themeModeKey, encodeThemeMode(mode));
  }

  static Future<double> loadQuranTextSize() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getDouble(quranTextSizeKey);
    if (stored == null) return defaultQuranTextSize;
    return clampTextSize(stored);
  }

  static Future<void> saveQuranTextSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(quranTextSizeKey, clampTextSize(size));
  }
}
