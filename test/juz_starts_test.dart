import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/features/quick_navigation/data/juz_starts.dart';

void main() {
  test('30 ajzaa in order with valid starts', () {
    expect(juzStarts.length, 30);
    for (var i = 0; i < juzStarts.length; i++) {
      expect(juzStarts[i].juz, i + 1);
      expect(juzStarts[i].surah, inInclusiveRange(1, 114));
      expect(juzStarts[i].ayah, greaterThan(0));
    }
    expect(juzStarts.first.surah, 1);
    expect(juzStarts.last.surah, 78);
  });
}
