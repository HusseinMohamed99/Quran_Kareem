import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Export/import the user's local data (bookmarks, notes, khatma,
/// last read, favorites, settings) as one JSON string.
abstract final class BackupService {
  static const List<String> _keys = [
    'bookmarked_ayahs',
    'bookmark_meta',
    'last_read',
    'favorite_reciter_ids',
    'khatma_start',
    'khatma_duration_days',
    'khatma_completed_juz',
    'khatma_reading_days',
    'theme_mode',
    'quran_text_size',
    'ayah_reciter_edition',
  ];

  static Future<String> exportBackup() async {
    final prefs = await SharedPreferences.getInstance();
    final data = <String, dynamic>{};
    for (final key in _keys) {
      final value = prefs.get(key);
      if (value != null) data[key] = value;
    }
    return jsonEncode({'app': 'quran_kareem', 'version': 1, 'data': data});
  }

  /// Returns true when the backup was valid and restored.
  static Future<bool> importBackup(String raw) async {
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded['app'] != 'quran_kareem') return false;
      final data = decoded['data'] as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      for (final entry in data.entries) {
        if (!_keys.contains(entry.key)) continue;
        final value = entry.value;
        if (value is String) {
          await prefs.setString(entry.key, value);
        } else if (value is int) {
          await prefs.setInt(entry.key, value);
        } else if (value is double) {
          await prefs.setDouble(entry.key, value);
        } else if (value is bool) {
          await prefs.setBool(entry.key, value);
        } else if (value is List) {
          await prefs.setStringList(
            entry.key,
            value.map((e) => e.toString()).toList(),
          );
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
