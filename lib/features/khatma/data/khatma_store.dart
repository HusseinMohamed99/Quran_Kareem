import 'package:shared_preferences/shared_preferences.dart';

/// A khatma plan: finish the 30 ajzaa over [durationDays], tracking which
/// ajzaa are done and on which days reading happened (for the streak).
class KhatmaPlan {
  const KhatmaPlan({
    required this.startDate,
    required this.durationDays,
    required this.completedJuz,
    required this.readingDays,
  });

  final DateTime startDate;
  final int durationDays;
  final Set<int> completedJuz;
  final Set<String> readingDays;

  static const int totalJuz = 30;

  double get progress => completedJuz.length / totalJuz;
  bool get isComplete => completedJuz.length >= totalJuz;

  /// Ajzaa to read per day to finish on time (at least 1).
  int get juzPerDay => (totalJuz / durationDays).ceil().clamp(1, totalJuz);

  /// Next juz to read (1-based), or null when complete.
  int? get nextJuz {
    for (var juz = 1; juz <= totalJuz; juz++) {
      if (!completedJuz.contains(juz)) return juz;
    }
    return null;
  }

  DateTime get targetDate => startDate.add(Duration(days: durationDays - 1));

  /// Consecutive reading days ending today or yesterday.
  int streak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!readingDays.contains(dayKey(day))) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (readingDays.contains(dayKey(day))) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  static String dayKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  KhatmaPlan copyWith({Set<int>? completedJuz, Set<String>? readingDays}) {
    return KhatmaPlan(
      startDate: startDate,
      durationDays: durationDays,
      completedJuz: completedJuz ?? this.completedJuz,
      readingDays: readingDays ?? this.readingDays,
    );
  }
}

abstract final class KhatmaStore {
  static const String _startKey = 'khatma_start';
  static const String _durationKey = 'khatma_duration_days';
  static const String _completedKey = 'khatma_completed_juz';
  static const String _daysKey = 'khatma_reading_days';

  static Future<KhatmaPlan?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final startRaw = prefs.getString(_startKey);
    final start = startRaw == null ? null : DateTime.tryParse(startRaw);
    if (start == null) return null;
    return KhatmaPlan(
      startDate: start,
      durationDays: prefs.getInt(_durationKey) ?? 30,
      completedJuz: (prefs.getStringList(_completedKey) ?? const [])
          .map(int.tryParse)
          .whereType<int>()
          .where((juz) => juz >= 1 && juz <= KhatmaPlan.totalJuz)
          .toSet(),
      readingDays: (prefs.getStringList(_daysKey) ?? const []).toSet(),
    );
  }

  static Future<KhatmaPlan> start(int durationDays, {DateTime? today}) async {
    final now = today ?? DateTime.now();
    final plan = KhatmaPlan(
      startDate: DateTime(now.year, now.month, now.day),
      durationDays: durationDays,
      completedJuz: const {},
      readingDays: const {},
    );
    await save(plan);
    return plan;
  }

  static Future<void> save(KhatmaPlan plan) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_startKey, plan.startDate.toIso8601String());
    await prefs.setInt(_durationKey, plan.durationDays);
    await prefs.setStringList(
      _completedKey,
      plan.completedJuz.map((juz) => '$juz').toList(),
    );
    await prefs.setStringList(_daysKey, plan.readingDays.toList());
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_startKey);
    await prefs.remove(_durationKey);
    await prefs.remove(_completedKey);
    await prefs.remove(_daysKey);
  }
}
