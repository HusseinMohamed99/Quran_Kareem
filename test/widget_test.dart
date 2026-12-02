// Pure-Dart model tests — no import of main.dart, so no Firebase init.
// The old counter widget test was broken: the app has no counter at all.

import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/model/ayat_model.dart';
import 'package:moshaf_app/model/surah_model.dart';

void main() {
  group('SurahModel', () {
    test('parses suwar list from JSON', () {
      final model = SurahModel.fromJson({
        'suwar': [
          {
            'id': 1,
            'name': 'الفاتحة',
            'start_page': 1,
            'end_page': 1,
            'makkia': 1,
            'type': 0,
          },
          {
            'id': 2,
            'name': 'البقرة',
            'start_page': 2,
            'end_page': 49,
            'makkia': 0,
            'type': 1,
          },
        ],
      });

      expect(model.suwar?.length, 2);
      expect(model.suwar?[0].name, 'الفاتحة');
      expect(model.suwar?[1].id, 2);
      expect(model.suwar?[1].makkia, 0);
    });

    test('handles missing suwar', () {
      final model = SurahModel.fromJson({});
      expect(model.suwar, isNull);
    });
  });

  group('AyatModel', () {
    Map<String, dynamic> ayatJson({Object? audioSecondary}) {
      return {
        'code': 200,
        'status': 'OK',
        'data': {
          'surahs': [
            {
              'number': 1,
              'name': 'سُورَةُ ٱلْفَاتِحَةِ',
              'englishName': 'Al-Faatiha',
              'englishNameTranslation': 'The Opening',
              'revelationType': 'Meccan',
              'ayahs': [
                {
                  'number': 1,
                  'audio': 'https://example.com/1.mp3',
                  'audioSecondary': audioSecondary,
                  'text': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  'numberInSurah': 1,
                  'juz': 1,
                  'manzil': 1,
                  'page': 1,
                  'ruku': 1,
                  'hizbQuarter': 1,
                },
              ],
            },
          ],
          'edition': {
            'identifier': 'ar.alafasy',
            'language': 'ar',
            'name': 'Mishary Rashid Alafasy',
            'englishName': 'Mishary Rashid Alafasy',
            'format': 'audio',
            'type': 'versebyverse',
          },
        },
      };
    }

    test('parses surahs and ayahs with audioSecondary', () {
      final model = AyatModel.fromJson(
        ayatJson(audioSecondary: ['https://example.com/1-alt.mp3']),
      );

      expect(model.code, 200);
      expect(model.data?.surah?.length, 1);
      final ayah = model.data?.surah?[0].ayahs?[0];
      expect(ayah?.numberInSurah, 1);
      expect(ayah?.text, contains('بِسْمِ'));
      expect(ayah?.audioSecondary, ['https://example.com/1-alt.mp3']);
    });

    test('parses ayah with null audioSecondary without crashing', () {
      final model = AyatModel.fromJson(ayatJson(audioSecondary: null));

      final ayah = model.data?.surah?[0].ayahs?[0];
      expect(ayah?.audioSecondary, isNull);
      expect(ayah?.text, contains('بِسْمِ'));
    });

    test('parses ayah with missing audioSecondary key', () {
      final json = ayatJson(audioSecondary: null)
        ..['data']['surahs'][0]['ayahs'][0].remove('audioSecondary');
      final model = AyatModel.fromJson(json);

      expect(model.data?.surah?[0].ayahs?[0].audioSecondary, isNull);
    });
  });
}
