import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/features/ayah_of_the_day/data/ayah_of_the_day.dart';
import 'package:moshaf_app/model/ayat_model.dart';

void main() {
  final model = AyatModel(
    data: Data(
      surah: [
        Surahs(number: 1, name: 'الفاتحة', ayahs: [
          Ayahs(number: 1, numberInSurah: 1, text: 'أ'),
          Ayahs(number: 2, numberInSurah: 2, text: 'ب'),
        ]),
        Surahs(number: 2, name: 'البقرة', ayahs: [
          Ayahs(number: 3, numberInSurah: 1, text: 'ج'),
        ]),
      ],
    ),
  );

  test('same day gives same ayah, next day can differ', () {
    final a = ayahOfTheDay(model, DateTime(2026, 12, 9, 8));
    final b = ayahOfTheDay(model, DateTime(2026, 12, 9, 23));
    expect(a?.ayah.number, b?.ayah.number);
    expect(a, isNotNull);
  });

  test('null model returns null', () {
    expect(ayahOfTheDay(null, DateTime(2026, 12, 9)), isNull);
  });
}
