import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/features/tafsir/data/tafsir_service.dart';

void main() {
  group('TafsirService', () {
    test('builds the alquran.cloud muyassar url', () {
      expect(
        TafsirService.tafsirUrl(2, 255),
        'https://api.alquran.cloud/v1/ayah/2:255/ar.muyassar',
      );
    });

    test('parses tafsir text from the response envelope', () {
      expect(
        TafsirService.parseTafsirText({
          'data': {'text': '  تفسير الآية  '},
        }),
        'تفسير الآية',
      );
    });

    test('returns null for unexpected shapes', () {
      expect(TafsirService.parseTafsirText(null), isNull);
      expect(TafsirService.parseTafsirText({'data': {}}), isNull);
      expect(TafsirService.parseTafsirText('x'), isNull);
    });
  });
}
