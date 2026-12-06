import 'package:moshaf_app/model/reciters_model.dart';

/// Parses the comma-separated 1-based surah IDs from a [Moshaf].
///
/// Falls back to `1..surahTotal` if `surahList` is empty and `surahTotal > 0`.
List<int> parseMoshafSurahIds(Moshaf moshaf) {
  final raw = moshaf.surahList?.trim() ?? '';
  if (raw.isNotEmpty) {
    final ids = <int>[];
    for (final part in raw.split(',')) {
      final parsed = int.tryParse(part.trim());
      if (parsed != null && parsed > 0) {
        ids.add(parsed);
      }
    }
    if (ids.isNotEmpty) return ids;
  }

  final total = moshaf.surahTotal ?? 0;
  if (total > 0) {
    return List<int>.generate(total, (index) => index + 1);
  }
  return const <int>[];
}

/// Builds the MP3 URL for [surahId] on an mp3quran.net [server] base URL.
String buildMoshafSurahUrl(String server, int surahId) {
  final trimmed = server.trim();
  if (trimmed.isEmpty || surahId <= 0) return '';
  final base = trimmed.endsWith('/') ? trimmed : '$trimmed/';
  return '$base${surahId.toString().padLeft(3, '0')}.mp3';
}
