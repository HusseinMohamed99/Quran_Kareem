/// Formatted share strings matching the ayah share style.
abstract final class ShareTexts {
  static const String appSignature = 'من تطبيق قرآن كريم';

  static String formatSurah(String surahName) {
    final trimmed = surahName.trim();
    final hasPrefix =
        trimmed.startsWith('سورة') || trimmed.startsWith('سُورَة');
    final label = hasPrefix ? trimmed : 'سورة $trimmed';
    return '$label — $appSignature';
  }

  static String formatReciter(String reciterName) {
    final trimmed = reciterName.trim();
    return 'القارئ $trimmed — $appSignature';
  }

  static String formatRadio(String stationName) {
    final trimmed = stationName.trim();
    final hasPrefix = trimmed.startsWith('إذاعة');
    final label = hasPrefix ? trimmed : 'إذاعة $trimmed';
    return '$label — $appSignature';
  }

  static String formatApp(String packageName) {
    final base = 'تطبيق قرآن كريم — تلاوة ودراسة واستماع للقرآن الكريم';
    if (packageName.trim().isEmpty) return base;
    return '$base\nhttps://play.google.com/store/apps/details?id=$packageName';
  }
}
