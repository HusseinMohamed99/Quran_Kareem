import 'package:shared_preferences/shared_preferences.dart';

/// Persistent storage for favorite reciter ids (C5).
/// Stored as a sorted list of strings under a single key, so the
/// favorites survive closing the app.
class FavoritesStore {
  static const String favoriteRecitersKey = 'favorite_reciter_ids';

  static List<String> encodeIds(Set<int> ids) {
    final sorted = ids.toList()..sort();
    return sorted.map((id) => id.toString()).toList();
  }

  static Set<int> decodeIds(List<String>? values) {
    if (values == null) return <int>{};
    final ids = <int>{};
    for (final value in values) {
      final id = int.tryParse(value);
      if (id != null) ids.add(id);
    }
    return ids;
  }

  static Future<Set<int>> loadFavoriteReciterIds() async {
    final prefs = await SharedPreferences.getInstance();
    return decodeIds(prefs.getStringList(favoriteRecitersKey));
  }

  static Future<void> saveFavoriteReciterIds(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(favoriteRecitersKey, encodeIds(ids));
  }
}
