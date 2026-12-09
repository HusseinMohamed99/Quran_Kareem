import 'package:moshaf_app/shared/Network/dio_helper.dart';

/// Written tafsir (التفسير الميسر) for a single ayah, fetched from the same
/// alquran.cloud source the app already uses for the Quran text and cached
/// in memory per ayah.
abstract final class TafsirService {
  static final Map<String, String> _cache = <String, String>{};

  static String tafsirUrl(int surahNumber, int ayahNumber) =>
      'https://api.alquran.cloud/v1/ayah/$surahNumber:$ayahNumber/ar.muyassar';

  /// Extracts the tafsir text from an alquran.cloud ayah response.
  /// Returns null for any unexpected shape instead of throwing.
  static String? parseTafsirText(Object? data) {
    if (data is Map) {
      final inner = data['data'];
      if (inner is Map) {
        final text = inner['text'];
        if (text is String && text.trim().isNotEmpty) return text.trim();
      }
    }
    return null;
  }

  static Future<String?> fetchTafsir(int surahNumber, int ayahNumber) async {
    final key = '$surahNumber:$ayahNumber';
    final cached = _cache[key];
    if (cached != null) return cached;
    try {
      final response = await DioHelper.getData(url: tafsirUrl(surahNumber, ayahNumber));
      final text = parseTafsirText(response.data);
      if (text != null) _cache[key] = text;
      return text;
    } catch (_) {
      return null;
    }
  }
}
