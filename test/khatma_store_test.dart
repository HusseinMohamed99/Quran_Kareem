import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/features/khatma/data/khatma_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('KhatmaPlan', () {
    final plan = KhatmaPlan(
      startDate: DateTime(2026, 12, 9),
      durationDays: 30,
      completedJuz: const {1, 2, 4},
      readingDays: const {'2026-12-07', '2026-12-08', '2026-12-09'},
    );

    test('progress, next juz and daily target', () {
      expect(plan.progress, closeTo(0.1, 0.001));
      expect(plan.nextJuz, 3);
      expect(plan.juzPerDay, 1);
      expect(plan.isComplete, isFalse);
    });

    test('streak counts consecutive days ending today', () {
      expect(plan.streak(DateTime(2026, 12, 9)), 3);
      expect(plan.streak(DateTime(2026, 12, 10)), 3);
      expect(plan.streak(DateTime(2026, 12, 12)), 0);
    });
  });

  group('KhatmaStore', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('start, save and load round-trip', () async {
      final plan = await KhatmaStore.start(14, today: DateTime(2026, 12, 9));
      expect(plan.juzPerDay, 3);
      final updated = plan.copyWith(
        completedJuz: {1, 2},
        readingDays: {'2026-12-09'},
      );
      await KhatmaStore.save(updated);
      final loaded = await KhatmaStore.load();
      expect(loaded?.durationDays, 14);
      expect(loaded?.completedJuz, {1, 2});
      expect(loaded?.readingDays, {'2026-12-09'});
      await KhatmaStore.clear();
      expect(await KhatmaStore.load(), isNull);
    });
  });
}
