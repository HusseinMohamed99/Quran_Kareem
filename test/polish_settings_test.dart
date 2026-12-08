import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/model/ayat_model.dart';
import 'package:moshaf_app/model/radio_model.dart';
import 'package:moshaf_app/model/reciters_model.dart';
import 'package:moshaf_app/screens/SettingsScreen/settings_screen.dart';
import 'package:moshaf_app/shared/cubit/cubit/main_state.dart';
import 'package:moshaf_app/shared/settings/settings_cubit.dart';
import 'package:moshaf_app/shared/settings/settings_store.dart';
import 'package:moshaf_app/shared/share/share_texts.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithSettings(
  WidgetTester tester,
  Widget child, {
  SettingsCubit? settingsCubit,
}) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  final app = ScreenUtilInit(
    designSize: const Size(360, 690),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: MushafTheme.light,
      darkTheme: MushafTheme.dark,
      home: child,
    ),
  );

  if (settingsCubit == null) return app;
  return BlocProvider<SettingsCubit>.value(
    value: settingsCubit,
    child: app,
  );
}

void main() {
  group('SettingsStore & SettingsCubit', () {
    test('persists theme_mode and quran_text_size in shared_preferences',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      expect(await SettingsStore.loadThemeMode(), ThemeMode.system);
      expect(
        await SettingsStore.loadQuranTextSize(),
        SettingsStore.defaultQuranTextSize,
      );

      final cubit = SettingsCubit();
      addTearDown(cubit.close);

      await cubit.setThemeMode(ThemeMode.dark);
      await cubit.setQuranTextSize(28.0);

      expect(await SettingsStore.loadThemeMode(), ThemeMode.dark);
      expect(await SettingsStore.loadQuranTextSize(), 28.0);

      await cubit.setQuranTextSize(50.0);
      expect(cubit.state.quranTextSize, SettingsStore.maxQuranTextSize);
    });
  });

  group('ShareTexts', () {
    test('formats surah, reciter, and radio share strings consistently', () {
      expect(
        ShareTexts.formatSurah('الفاتحة'),
        'سورة الفاتحة — من تطبيق قرآن كريم',
      );
      expect(
        ShareTexts.formatSurah('سُورَةُ ٱلْفَاتِحَةِ'),
        'سُورَةُ ٱلْفَاتِحَةِ — من تطبيق قرآن كريم',
      );
      expect(
        ShareTexts.formatReciter('مشاري العفاسي'),
        'القارئ مشاري العفاسي — من تطبيق قرآن كريم',
      );
      expect(
        ShareTexts.formatRadio('إذاعة القرآن الكريم'),
        'إذاعة القرآن الكريم — من تطبيق قرآن كريم',
      );
      expect(
        ShareTexts.formatRadio('العفاسي'),
        'إذاعة العفاسي — من تطبيق قرآن كريم',
      );
    });
  });

  group('SettingsScreen & Navigation', () {
    testWidgets(
        'SettingsScreen changes theme mode, text size, shows about & shares app',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final settingsCubit = SettingsCubit();
      addTearDown(settingsCubit.close);
      String? sharedAppText;

      final info = PackageInfo(
        appName: 'Quran Kareem',
        packageName: 'com.hsmsoftware.qurankareem',
        version: '2.0.1',
        buildNumber: '17',
      );

      await tester.pumpWidget(
        _wrapWithSettings(
          tester,
          SettingsScreen(
            cubit: settingsCubit,
            packageInfo: info,
            onShareApp: (text) async => sharedAppText = text,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QuranAppBar), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('2.0.1 (17)'), findsOneWidget);
      expect(find.text('Quran Kareem'), findsOneWidget);

      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      expect(settingsCubit.state.themeMode, ThemeMode.dark);
      expect(await SettingsStore.loadThemeMode(), ThemeMode.dark);

      final slider = tester.widget<Slider>(find.byType(Slider));
      slider.onChanged?.call(28.0);
      await tester.pumpAndSettle();
      expect(settingsCubit.state.quranTextSize, 28.0);
      expect(await SettingsStore.loadQuranTextSize(), 28.0);

      await tester.ensureVisible(find.text('مشاركة التطبيق'));
      await tester.tap(find.text('مشاركة التطبيق'));
      await tester.pumpAndSettle();
      expect(sharedAppText, contains('com.hsmsoftware.qurankareem'));
    });

    testWidgets('HomeScreen settings gear opens SettingsScreen',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final settingsCubit = SettingsCubit();
      addTearDown(settingsCubit.close);

      await tester.pumpWidget(
        _wrapWithSettings(
          tester,
          const HomeScreen(),
          settingsCubit: settingsCubit,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
    });
  });

  group('Share Entry Points & Live Text Size', () {
    testWidgets('AyatScreen applies SettingsCubit text size and shows surah share',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final settingsCubit = SettingsCubit(initialQuranTextSize: 28.0);
      addTearDown(settingsCubit.close);

      final ayatModel = AyatModel.fromJson({
        'code': 200,
        'status': 'OK',
        'data': {
          'surahs': [
            {
              'number': 1,
              'name': 'سُورَةُ ٱلْفَاتِحَةِ',
              'englishName': 'Al-Faatiha',
              'revelationType': 'Meccan',
              'ayahs': [
                {
                  'number': 1,
                  'audio': 'https://example.com/1.mp3',
                  'text': 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                  'numberInSurah': 1,
                },
              ],
            },
          ],
        },
      });
      final mainCubit = MainCubit()..ayatModel = ayatModel;
      addTearDown(mainCubit.close);

      await tester.pumpWidget(
        _wrapWithSettings(
          tester,
          AyatScreen(surahs: ayatModel, number: 0, cubit: mainCubit),
          settingsCubit: settingsCubit,
        ),
      );
      await tester.pumpAndSettle();

      final card = tester.widget<AyahCard>(find.byType(AyahCard).first);
      expect(card.fontSize, 28.0);
      expect(find.byTooltip('مشاركة السورة'), findsOneWidget);
    });

    testWidgets('RecitersScreen and RadioScreen expose share entry points',
        (tester) async {
      final mainCubit = MainCubit()
        ..recitersModel = RecitersModel(
          reciters: [
            Reciters(id: 1, name: 'مشاري العفاسي', letter: 'م', moshaf: []),
          ],
        )
        ..radios = [
          Radios(id: 1, name: 'إذاعة القرآن الكريم', url: 'https://example.com/r1'),
        ];
      mainCubit.currentRadio = mainCubit.radios!.first;
      addTearDown(mainCubit.close);

      await tester.pumpWidget(
        _wrapWithSettings(tester, RecitersScreen(cubit: mainCubit)),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('مشاركة القارئ'), findsOneWidget);

      mainCubit.emit(GetRadioSuccess());
      await tester.pumpWidget(
        _wrapWithSettings(tester, RadioScreen(cubit: mainCubit)),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('مشاركة المحطة'), findsOneWidget);
    });
  });
}
