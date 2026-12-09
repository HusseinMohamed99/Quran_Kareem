// Pure-Dart tests for lib/shared/quran_search.dart — no widget pumping,
// no Firebase, no network.
import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/model/ayat_model.dart';
import 'package:moshaf_app/model/surah_model.dart';
import 'package:moshaf_app/shared/quran_search.dart';

void main() {
  group('parseAyahNumber', () {
    test('parses western digits', () {
      expect(parseAyahNumber('5'), 5);
      expect(parseAyahNumber('  12 '), 12);
    });

    test('parses eastern arabic digits', () {
      expect(parseAyahNumber('١٢'), 12);
      expect(parseAyahNumber('٢'), 2);
    });

    test('returns null for non-numbers', () {
      expect(parseAyahNumber(''), isNull);
      expect(parseAyahNumber('abc'), isNull);
      expect(parseAyahNumber('الفاتحة'), isNull);
      expect(parseAyahNumber('1a'), isNull);
    });
  });

  group('filterSurahIndices', () {
    final suwar = <Suwar>[
      Suwar(id: 1, name: 'الفاتحة', startPage: 1, endPage: 1, makkia: 1),
      Suwar(id: 2, name: 'البقرة', startPage: 2, endPage: 49, makkia: 0),
      Suwar(id: 114, name: 'الناس', startPage: 604, endPage: 604, makkia: 1),
    ];

    test('empty query returns all original indices', () {
      expect(filterSurahIndices(suwar, ''), [0, 1, 2]);
      expect(filterSurahIndices(suwar, '   '), [0, 1, 2]);
    });

    test('finds by arabic name', () {
      expect(filterSurahIndices(suwar, 'البقرة'), [1]);
      expect(filterSurahIndices(suwar, 'بقرة'), [1]);
      expect(filterSurahIndices(suwar, 'الناس'), [2]);
    });

    test('finds by surah number, western or eastern digits', () {
      expect(filterSurahIndices(suwar, '2'), [1]);
      expect(filterSurahIndices(suwar, '١١٤'), [2]);
    });

    test('returns empty list when nothing matches', () {
      expect(filterSurahIndices(suwar, 'يس'), isEmpty);
      expect(filterSurahIndices(suwar, '999'), isEmpty);
    });

    test('returns empty list for null suwar', () {
      expect(filterSurahIndices(null, 'الفاتحة'), isEmpty);
    });
  });

  group('searchAyahs', () {
    final ayahs = <Ayahs>[
      Ayahs(number: 1, numberInSurah: 1, text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
      Ayahs(number: 2, numberInSurah: 2, text: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'),
      Ayahs(number: 3, numberInSurah: 3, text: 'الرَّحْمَٰنِ الرَّحِيمِ'),
    ];

    test('empty query returns all ayahs', () {
      expect(searchAyahs(ayahs, '').length, 3);
    });

    test('number query returns only that ayah', () {
      final result = searchAyahs(ayahs, '2');
      expect(result.length, 1);
      expect(result.first.numberInSurah, 2);
    });

    test('eastern digit number query works', () {
      expect(searchAyahs(ayahs, '٣').first.numberInSurah, 3);
    });

    test('text query returns ayahs containing it', () {
      final result = searchAyahs(ayahs, 'الرحمن');
      expect(result.length, 2);
      expect(
        result.map((ayah) => ayah.numberInSurah),
        [1, 3],
      );
    });

    test('returns empty list when nothing matches', () {
      expect(searchAyahs(ayahs, 'الجنة'), isEmpty);
      expect(searchAyahs(ayahs, '99'), isEmpty);
    });

    test('returns empty list for null ayahs', () {
      expect(searchAyahs(null, 'الله'), isEmpty);
    });
  });
  group('searchWholeQuran', () {
    final model = AyatModel(
      data: Data(
        surah: [
          Surahs(number: 1, name: 'الفاتحة', ayahs: [
            Ayahs(number: 1, numberInSurah: 1, text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ'),
            Ayahs(number: 2, numberInSurah: 2, text: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ'),
          ]),
          Surahs(number: 112, name: 'الإخلاص', ayahs: [
            Ayahs(number: 6222, numberInSurah: 1, text: 'قُلْ هُوَ اللَّهُ أَحَدٌ'),
          ]),
        ],
      ),
    );

    test('finds ayahs across surahs without diacritics', () {
      final results = searchWholeQuran(model, 'الرحمن');
      expect(results.length, 1);
      expect(results.first.surahName, 'الفاتحة');
      expect(results.first.ayah.numberInSurah, 1);
      expect(searchWholeQuran(model, 'الله احد').first.surahNumber, 112);
    });

    test('short or empty query returns nothing', () {
      expect(searchWholeQuran(model, ''), isEmpty);
      expect(searchWholeQuran(model, 'ا'), isEmpty);
      expect(searchWholeQuran(null, 'الرحمن'), isEmpty);
    });
  });

}
