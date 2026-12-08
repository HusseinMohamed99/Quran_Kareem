import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:shimmer/shimmer.dart';

Widget _wrapWithApp({
  required Widget child,
  ThemeData? theme,
}) {
  return ScreenUtilInit(
    designSize: const Size(360, 690),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: theme ?? MushafTheme.light,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  group('MushafTokens', () {
    test('light theme palette matches Mushaf Noor spec', () {
      expect(MushafColors.light.background, const Color(0xFFFAF6EC));
      expect(MushafColors.light.surface, const Color(0xFFFFFFFF));
      expect(MushafColors.light.card, const Color(0xFFFFFFFF));
      expect(MushafColors.light.textPrimary, const Color(0xFF122A21));
      expect(MushafColors.light.textMuted, const Color(0xFF5C6B62));
      expect(MushafColors.light.gold, const Color(0xFFC9A227));
      expect(MushafColors.light.emerald, const Color(0xFF1E7A5A));
      expect(MushafColors.light.border, const Color(0xFFE7DFC8));
    });

    test('dark theme palette matches Mushaf Night spec', () {
      expect(MushafColors.dark.background, const Color(0xFF0C1B16));
      expect(MushafColors.dark.surface, const Color(0xFF122A21));
      expect(MushafColors.dark.card, const Color(0xFF14352A));
      expect(MushafColors.dark.textPrimary, const Color(0xFFF5EEDD));
      expect(MushafColors.dark.textMuted, const Color(0xFF9DB8A8));
      expect(MushafColors.dark.gold, const Color(0xFFD4A94E));
      expect(MushafColors.dark.emerald, const Color(0xFF1E7A5A));
    });

    test('radius and 8pt spacing scales are accurate', () {
      expect(MushafRadius.sm, 12.0);
      expect(MushafRadius.md, 16.0);
      expect(MushafRadius.lg, 20.0);
      expect(MushafRadius.xl, 24.0);

      expect(MushafSpacing.sm, 8.0);
      expect(MushafSpacing.md, 16.0);
      expect(MushafSpacing.lg, 24.0);
    });

    test('MushafColors copyWith and lerp work cleanly', () {
      final copied = MushafColors.light.copyWith(gold: const Color(0xFF111111));
      expect(copied.gold, const Color(0xFF111111));
      expect(copied.background, MushafColors.light.background);

      final mid = MushafColors.light.lerp(MushafColors.dark, 0.5);
      expect(
        mid.background,
        Color.lerp(MushafColors.light.background, MushafColors.dark.background, 0.5),
      );
    });
  });

  group('MushafTheme & MushafTypography', () {
    test('builds light and dark ThemeData with Cairo and MushafColors', () {
      expect(MushafTypography.uiFontFamily, 'Cairo');
      expect(MushafTypography.quranFontFamily, 'Amiri');

      expect(MushafTheme.light.brightness, Brightness.light);
      expect(
        MushafTheme.light.scaffoldBackgroundColor,
        MushafColors.light.background,
      );
      expect(
        MushafTheme.light.extension<MushafColors>(),
        MushafColors.light,
      );

      expect(MushafTheme.dark.brightness, Brightness.dark);
      expect(
        MushafTheme.dark.scaffoldBackgroundColor,
        MushafColors.dark.background,
      );
      expect(
        MushafTheme.dark.extension<MushafColors>(),
        MushafColors.dark,
      );
    });
  });

  group('Design System Widgets', () {
    testWidgets('SearchField shows clear button and clears text', (tester) async {
      String latest = '';
      var cleared = false;
      final controller = TextEditingController();

      await tester.pumpWidget(
        _wrapWithApp(
          child: SearchField(
            controller: controller,
            hintText: 'ابحث عن سورة',
            onChanged: (value) => latest = value,
            onClear: () => cleared = true,
          ),
        ),
      );

      expect(find.byIcon(Icons.close_rounded), findsNothing);
      await tester.enterText(find.byType(TextField), 'البقرة');
      await tester.pump();

      expect(latest, 'البقرة');
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();

      expect(controller.text, isEmpty);
      expect(latest, isEmpty);
      expect(cleared, isTrue);
      controller.dispose();
    });

    testWidgets('ErrorState invokes Retry callback', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        _wrapWithApp(
          theme: MushafTheme.dark,
          child: ErrorState(
            message: 'تعذّر الاتصال',
            onRetry: () => retried = true,
          ),
        ),
      );

      expect(find.text('تعذّر الاتصال'), findsOneWidget);
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('renders core shared widgets cleanly in light and dark',
        (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const QuranAppBar(title: 'القرآن الكريم', showBack: true),
                GoldButton(label: 'ابدأ', onPressed: () {}),
                const SurahRow(
                  number: 1,
                  arabicName: 'الفاتحة',
                  englishName: 'Al-Fatihah',
                  revelationType: 'Meccan',
                  ayahCount: 7,
                ),
                const AyahCard(
                  ayahNumber: 1,
                  text: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                ),
                const EmptyState(title: 'لا توجد نتائج'),
                const LoadingIndicator(message: 'جاري التحميل'),
                MiniPlayerBar(
                  title: 'العفاسي',
                  subtitle: 'سورة الفاتحة',
                  isPlaying: true,
                  onPlayPause: () {},
                  progress: 0.4,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('القرآن الكريم'), findsOneWidget);
      expect(find.text('الفاتحة'), findsOneWidget);
      expect(find.text('Al-Fatihah'), findsOneWidget);
      expect(find.text('العفاسي'), findsOneWidget);
    });
    testWidgets('LoadingIndicator renders Arabic shimmer skeleton', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(child: const LoadingIndicator(message: 'جاري التحميل')),
      );
      expect(find.byType(Shimmer), findsOneWidget);
      expect(find.text('جاري التحميل'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

  });
}
