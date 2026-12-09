import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/features/offline/data/offline_audio_service.dart';

void main() {
  group('OfflineAudioService', () {
    test('builds surah url and file name', () {
      expect(
        OfflineAudioService.surahAudioUrl(2),
        'https://listen.ourquraan.com/Mishary_Alafasy/002.mp3',
      );
      expect(OfflineAudioService.fileNameFor(114), 'surah_114.mp3');
    });

    test('formats bytes in Arabic', () {
      expect(OfflineAudioService.formatBytes(512), '512 بايت');
      expect(OfflineAudioService.formatBytes(2048), '2.0 كيلوبايت');
      expect(OfflineAudioService.formatBytes(5 * 1024 * 1024), '5.0 ميجابايت');
    });
  });
}
