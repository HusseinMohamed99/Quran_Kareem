import 'dart:io';

import 'package:moshaf_app/shared/Network/dio_helper.dart';
import 'package:path_provider/path_provider.dart';

/// Downloads full-surah audio for offline listening into the app documents
/// directory (owner approved path_provider by name for this).
abstract final class OfflineAudioService {
  static String surahAudioUrl(int surahNumber) =>
      'https://listen.ourquraan.com/Mishary_Alafasy/${surahNumber.toString().padLeft(3, '0')}.mp3';

  static String fileNameFor(int surahNumber) =>
      'surah_${surahNumber.toString().padLeft(3, '0')}.mp3';

  static Future<Directory> _audioDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/quran_audio');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<File> fileFor(int surahNumber) async {
    final dir = await _audioDir();
    return File('${dir.path}/${fileNameFor(surahNumber)}');
  }

  static Future<bool> isDownloaded(int surahNumber) async {
    final file = await fileFor(surahNumber);
    return await file.exists() && await file.length() > 0;
  }

  /// Downloads the surah audio; returns true on success.
  static Future<bool> downloadSurah(
    int surahNumber, {
    void Function(int received, int total)? onProgress,
  }) async {
    try {
      final file = await fileFor(surahNumber);
      await DioHelper.dio.download(
        surahAudioUrl(surahNumber),
        file.path,
        onReceiveProgress: onProgress,
      );
      return await file.exists() && await file.length() > 0;
    } catch (_) {
      return false;
    }
  }

  static Future<void> deleteSurah(int surahNumber) async {
    final file = await fileFor(surahNumber);
    if (await file.exists()) await file.delete();
  }

  /// Total bytes of downloaded surah audio.
  static Future<int> totalDownloadedBytes() async {
    final dir = await _audioDir();
    var total = 0;
    await for (final entity in dir.list()) {
      if (entity is File) total += await entity.length();
    }
    return total;
  }

  static String formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes بايت';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} كيلوبايت';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} ميجابايت';
  }
}
