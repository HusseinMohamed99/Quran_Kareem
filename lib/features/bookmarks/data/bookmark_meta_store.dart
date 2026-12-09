import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Color + note attached to a bookmarked ayah, keyed "surah:ayah".
class BookmarkMeta {
  const BookmarkMeta({this.colorIndex = 0, this.note = ''});

  final int colorIndex;
  final String note;

  Map<String, dynamic> toJson() => {'c': colorIndex, 'n': note};

  factory BookmarkMeta.fromJson(Map<String, dynamic> json) => BookmarkMeta(
        colorIndex: (json['c'] as num?)?.toInt() ?? 0,
        note: json['n'] as String? ?? '',
      );
}

abstract final class BookmarkMetaStore {
  static const String _key = 'bookmark_meta';

  static Future<Map<String, BookmarkMeta>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(
          key,
          BookmarkMeta.fromJson(value as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  static Future<void> save(Map<String, BookmarkMeta> meta) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(meta.map((key, value) => MapEntry(key, value.toJson()))),
    );
  }
}
