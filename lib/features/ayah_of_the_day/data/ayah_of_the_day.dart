import 'package:moshaf_app/model/ayat_model.dart';
import 'package:moshaf_app/shared/quran_search.dart';

/// Deterministic ayah of the day: same ayah all day, changes daily,
/// spread across the whole Quran by a fixed step.
AyahSearchResult? ayahOfTheDay(AyatModel? model, DateTime date) {
  final surahs = model?.data?.surah;
  if (surahs == null || surahs.isEmpty) return null;
  var total = 0;
  for (final surah in surahs) {
    total += surah.ayahs?.length ?? 0;
  }
  if (total == 0) return null;
  final dayNumber =
      DateTime(date.year, date.month, date.day).millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay;
  var target = (dayNumber * 37) % total;
  for (var i = 0; i < surahs.length; i++) {
    final ayahs = surahs[i].ayahs ?? const <Ayahs>[];
    if (target < ayahs.length) {
      return AyahSearchResult(
        surahIndex: i,
        surahNumber: surahs[i].number ?? i + 1,
        surahName: surahs[i].name ?? '',
        ayah: ayahs[target],
      );
    }
    target -= ayahs.length;
  }
  return null;
}
