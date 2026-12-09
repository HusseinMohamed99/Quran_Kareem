// Pure-Dart search helpers for the Quran screens — no Flutter imports,
// so they are unit-testable without pumping any widget.
import 'package:moshaf_app/model/ayat_model.dart';
import 'package:moshaf_app/model/surah_model.dart';

/// Converts Eastern Arabic (٠-٩) and Persian (۰-۹) digits to Western digits.
String _normalizeDigits(String input) {
  const eastern = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final easternIndex = eastern.indexOf(char);
    if (easternIndex >= 0) {
      buffer.write(easternIndex);
      continue;
    }
    final persianIndex = persian.indexOf(char);
    if (persianIndex >= 0) {
      buffer.write(persianIndex);
      continue;
    }
    buffer.write(char);
  }
  return buffer.toString();
}

/// Normalizes Arabic text for search: unifies alef forms, teh marbuta,
/// alef maksura and strips diacritics / tatweel, so "الفاتحة" matches
/// "الفاتحه" and "أحمد" matches "احمد".
String _normalizeArabic(String input) {
  var text = _normalizeDigits(input);
  text = text.replaceAll(RegExp('[أإآٱ]'), 'ا');
  text = text.replaceAll('ة', 'ه');
  text = text.replaceAll('ى', 'ي');
  text = text.replaceAll('ـ', '');
  // Arabic diacritics: 064B-0652 + 0670 (superscript alef).
  text = text.replaceAll(RegExp('[ً-ٰٓ]'), '');
  return text.trim();
}

/// Parses a (possibly Eastern-Arabic-digit) ayah/surah number.
/// Returns null when the query is not a plain number.
int? parseAyahNumber(String query) {
  final digits = _normalizeDigits(query.trim());
  if (digits.isEmpty) return null;
  if (RegExp(r'^\d+$').hasMatch(digits)) {
    return int.tryParse(digits);
  }
  return null;
}

/// Returns the ORIGINAL indices of the suwar matching [query]:
/// by Arabic name, or by surah number (Western or Eastern Arabic digits).
/// An empty query returns every index, in order.
List<int> filterSurahIndices(List<Suwar>? suwar, String query) {
  if (suwar == null) return <int>[];
  final trimmed = query.trim();
  if (trimmed.isEmpty) {
    return List<int>.generate(suwar.length, (index) => index);
  }
  final number = parseAyahNumber(trimmed);
  final normalizedQuery = _normalizeArabic(trimmed);
  final result = <int>[];
  for (var i = 0; i < suwar.length; i++) {
    final surah = suwar[i];
    if (number != null && surah.id == number) {
      result.add(i);
      continue;
    }
    final name = _normalizeArabic(surah.name ?? '');
    if (normalizedQuery.isNotEmpty && name.contains(normalizedQuery)) {
      result.add(i);
    }
  }
  return result;
}

/// Filters [ayahs] by [query]: a plain number returns only that
/// numberInSurah, otherwise returns the ayahs whose text contains the query.
/// An empty query returns every ayah, in order.
List<Ayahs> searchAyahs(List<Ayahs>? ayahs, String query) {
  if (ayahs == null) return <Ayahs>[];
  final trimmed = query.trim();
  if (trimmed.isEmpty) return List<Ayahs>.from(ayahs);
  final number = parseAyahNumber(trimmed);
  if (number != null) {
    return ayahs.where((ayah) => ayah.numberInSurah == number).toList();
  }
  final normalizedQuery = _normalizeArabic(trimmed);
  if (normalizedQuery.isEmpty) return List<Ayahs>.from(ayahs);
  return ayahs
      .where(
        (ayah) => _normalizeArabic(ayah.text ?? '').contains(normalizedQuery),
      )
      .toList();
}

/// One match from searching the whole Quran text.
class AyahSearchResult {
  const AyahSearchResult({
    required this.surahIndex,
    required this.surahNumber,
    required this.surahName,
    required this.ayah,
  });

  final int surahIndex;
  final int surahNumber;
  final String surahName;
  final Ayahs ayah;
}

/// Searches every ayah in the whole Quran for [query] (diacritic-insensitive,
/// Arabic normalization shared with the surah/ayah filters). Queries shorter
/// than two characters return nothing, so the UI can prompt for more input.
/// Results are capped at [limit] to keep the list responsive.
List<AyahSearchResult> searchWholeQuran(
  AyatModel? model,
  String query, {
  int limit = 100,
}) {
  final surahs = model?.data?.surah;
  final normalizedQuery = _normalizeArabic(query.trim());
  if (surahs == null || normalizedQuery.length < 2) {
    return const <AyahSearchResult>[];
  }
  final results = <AyahSearchResult>[];
  for (var i = 0; i < surahs.length && results.length < limit; i++) {
    final surah = surahs[i];
    for (final ayah in surah.ayahs ?? const <Ayahs>[]) {
      if (_normalizeArabic(ayah.text ?? '').contains(normalizedQuery)) {
        results.add(
          AyahSearchResult(
            surahIndex: i,
            surahNumber: surah.number ?? i + 1,
            surahName: surah.name ?? '',
            ayah: ayah,
          ),
        );
        if (results.length >= limit) break;
      }
    }
  }
  return results;
}
