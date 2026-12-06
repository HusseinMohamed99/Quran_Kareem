import 'package:shared_preferences/shared_preferences.dart';

/// Parsed reading reference (`surah:ayah`, both 1-based).
class ReadingPosition {
  const ReadingPosition({
    required this.surah,
    required this.ayah,
  });

  final int surah;
  final int ayah;

  String get key => '$surah:$ayah';

  String get surahName => ReadingStore.surahName(surah);

  @override
  bool operator ==(Object other) =>
      other is ReadingPosition && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);
}

/// Persistent storage for bookmarked ayahs and the last-read position.
class ReadingStore {
  static const String bookmarkedAyahsKey = 'bookmarked_ayahs';
  static const String lastReadKey = 'last_read';

  static String formatKey(int surah, int ayah) => '$surah:$ayah';

  static ReadingPosition? parseKey(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final parts = raw.trim().split(':');
    if (parts.length != 2) return null;
    final surah = int.tryParse(parts[0]);
    final ayah = int.tryParse(parts[1]);
    if (surah == null || ayah == null || surah <= 0 || ayah <= 0) {
      return null;
    }
    return ReadingPosition(surah: surah, ayah: ayah);
  }

  static List<String> encodeBookmarks(Set<String> keys) {
    final parsed = <ReadingPosition>[];
    for (final raw in keys) {
      final pos = parseKey(raw);
      if (pos != null) parsed.add(pos);
    }
    parsed.sort((a, b) {
      final surahCmp = a.surah.compareTo(b.surah);
      return surahCmp != 0 ? surahCmp : a.ayah.compareTo(b.ayah);
    });
    return parsed.map((p) => p.key).toSet().toList();
  }

  static Set<String> decodeBookmarks(List<String>? values) {
    if (values == null) return <String>{};
    final result = <String>{};
    for (final raw in values) {
      final pos = parseKey(raw);
      if (pos != null) result.add(pos.key);
    }
    return result;
  }

  static Future<Set<String>> loadBookmarks() async {
    final prefs = await SharedPreferences.getInstance();
    return decodeBookmarks(prefs.getStringList(bookmarkedAyahsKey));
  }

  static Future<void> saveBookmarks(Set<String> keys) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(bookmarkedAyahsKey, encodeBookmarks(keys));
  }

  static Future<ReadingPosition?> loadLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    return parseKey(prefs.getString(lastReadKey));
  }

  static Future<void> saveLastRead(int surah, int ayah) async {
    if (surah <= 0 || ayah <= 0) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(lastReadKey, formatKey(surah, ayah));
  }

  static String surahName(int surahNumber) {
    if (surahNumber < 1 || surahNumber > _surahNamesAr.length) {
      return 'سورة $surahNumber';
    }
    return 'سورة ${_surahNamesAr[surahNumber - 1]}';
  }

  static const List<String> _surahNamesAr = [
    'الفاتحة',
    'البقرة',
    'آل عمران',
    'النساء',
    'المائدة',
    'الأنعام',
    'الأعراف',
    'الأنفال',
    'التوبة',
    'يونس',
    'هود',
    'يوسف',
    'الرعد',
    'إبراهيم',
    'الحجر',
    'النحل',
    'الإسراء',
    'الكهف',
    'مريم',
    'طه',
    'الأنبياء',
    'الحج',
    'المؤمنون',
    'النور',
    'الفرقان',
    'الشعراء',
    'النمل',
    'القصص',
    'العنكبوت',
    'الروم',
    'لقمان',
    'السجدة',
    'الأحزاب',
    'سبأ',
    'فاطر',
    'يس',
    'الصافات',
    'ص',
    'الزمر',
    'غافر',
    'فصلت',
    'الشورى',
    'الزخرف',
    'الدخان',
    'الجاثية',
    'الأحقاف',
    'محمد',
    'الفتح',
    'الحجرات',
    'ق',
    'الذاريات',
    'الطور',
    'النجم',
    'القمر',
    'الرحمن',
    'الواقعة',
    'الحديد',
    'المجادلة',
    'الحشر',
    'الممتحنة',
    'الصف',
    'الجمعة',
    'المنافقون',
    'التغابن',
    'الطلاق',
    'التحريم',
    'الملك',
    'القلم',
    'الحاقة',
    'المعارج',
    'نوح',
    'الجن',
    'المزمل',
    'المدثر',
    'القيامة',
    'الإنسان',
    'المرسلات',
    'النبأ',
    'النازعات',
    'عبس',
    'التكوير',
    'الانفطار',
    'المطففين',
    'الانشقاق',
    'البروج',
    'الطارق',
    'الأعلى',
    'الغاشية',
    'الفجر',
    'البلد',
    'الشمس',
    'الليل',
    'الضحى',
    'الشرح',
    'التين',
    'العلق',
    'القدر',
    'البينة',
    'الزلزلة',
    'العاديات',
    'القارعة',
    'التكاثر',
    'العصر',
    'الهمزة',
    'الفيل',
    'قريش',
    'الماعون',
    'الكوثر',
    'الكافرون',
    'النصر',
    'المسد',
    'الإخلاص',
    'الفلق',
    'الناس',
  ];
}
