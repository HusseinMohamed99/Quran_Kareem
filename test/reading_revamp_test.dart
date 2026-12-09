import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/model/ayat_model.dart';
import 'package:moshaf_app/model/surah_model.dart';
import 'package:moshaf_app/shared/reading/reading_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAudioPlayer implements AudioPlayer {
  final StreamController<void> _completeController =
      StreamController<void>.broadcast();
  final List<String> events = <String>[];

  @override
  Stream<void> get onPlayerComplete => _completeController.stream;

  @override
  Future<void> play(
    Source source, {
    double? volume,
    double? balance,
    AudioContext? ctx,
    Duration? position,
    PlayerMode? mode,
  }) async {
    final url = source is UrlSource ? source.url : source.toString();
    events.add('play:$url');
  }

  @override
  Future<void> stop() async {
    events.add('stop');
  }

  @override
  Future<void> setPlaybackRate(double playbackRate) async {
    events.add('rate:$playbackRate');
  }

  @override
  Future<void> dispose() async {
    events.add('dispose');
    await _completeController.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Widget _wrapPhoneApp(WidgetTester tester, Widget child) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  return ScreenUtilInit(
    designSize: const Size(360, 690),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: MushafTheme.light,
      darkTheme: MushafTheme.dark,
      home: child,
    ),
  );
}

AyatModel _sampleAyatModel() {
  return AyatModel.fromJson({
    'code': 200,
    'status': 'OK',
    'data': {
      'surahs': [
        {
          'number': 1,
          'name': 'سُورَةُ ٱلْفَاتِحَةِ',
          'englishName': 'Al-Faatiha',
          'englishNameTranslation': 'The Opening',
          'revelationType': 'Meccan',
          'ayahs': [
            {
              'number': 1,
              'audio': 'https://example.com/1.mp3',
              'text': 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
              'numberInSurah': 1,
              'juz': 1,
              'manzil': 1,
              'page': 1,
              'ruku': 1,
              'hizbQuarter': 1,
            },
            {
              'number': 2,
              'audio': 'https://example.com/2.mp3',
              'text': 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ',
              'numberInSurah': 2,
              'juz': 1,
              'manzil': 1,
              'page': 1,
              'ruku': 1,
              'hizbQuarter': 1,
            },
          ],
        },
        {
          'number': 2,
          'name': 'سُورَةُ البَقَرَةِ',
          'englishName': 'Al-Baqara',
          'englishNameTranslation': 'The Cow',
          'revelationType': 'Medinian',
          'ayahs': [
            {
              'number': 8,
              'audio': 'https://example.com/8.mp3',
              'text': 'الم',
              'numberInSurah': 1,
              'juz': 1,
              'manzil': 1,
              'page': 2,
              'ruku': 1,
              'hizbQuarter': 1,
            },
          ],
        },
      ],
    },
  });
}

SurahModel _sampleSurahModel() {
  return SurahModel.fromJson({
    'suwar': [
      {'id': 1, 'name': 'Al-Fatihah', 'makkia': 1},
      {'id': 2, 'name': 'Al-Baqarah', 'makkia': 0},
    ],
  });
}

void main() {
  group('ReadingStore', () {
    test('encodes, decodes, and persists bookmarked_ayahs and last_read',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      expect(ReadingStore.parseKey('2:255'), const ReadingPosition(surah: 2, ayah: 255));
      expect(ReadingStore.parseKey('bad'), isNull);
      expect(ReadingStore.surahName(2), 'سورة البقرة');

      final encoded = ReadingStore.encodeBookmarks({'2:255', '1:2', '1:1', 'invalid'});
      expect(encoded, ['1:1', '1:2', '2:255']);

      await ReadingStore.saveBookmarks({'2:255', '1:1'});
      expect(await ReadingStore.loadBookmarks(), {'1:1', '2:255'});

      await ReadingStore.saveLastRead(2, 255);
      expect(
        await ReadingStore.loadLastRead(),
        const ReadingPosition(surah: 2, ayah: 255),
      );
    });
  });

  group('MainCubit Quran Cache & Audio', () {
    setUp(MainCubit.clearQuranCache);

    test('getQuran caches result by edition URL across cubit instances',
        () async {
      var fetchCount = 0;
      Future<AyatModel> fakeFetcher(String url) async {
        fetchCount++;
        return _sampleAyatModel();
      }

      final cubit1 = MainCubit();
      addTearDown(cubit1.close);
      await cubit1.getQuran(fetcher: fakeFetcher);
      expect(fetchCount, 1);
      expect(cubit1.ayatModel?.data?.surah?.length, 2);

      final cubit2 = MainCubit();
      addTearDown(cubit2.close);
      await cubit2.getQuran(fetcher: fakeFetcher);
      expect(fetchCount, 1);
      expect(cubit2.ayatModel?.data?.surah?.length, 2);

      await cubit2.getQuran(
        url: 'https://api.alquran.cloud/v1/quran/ar.husary',
        fetcher: fakeFetcher,
      );
      expect(fetchCount, 2);
    });

    test('toggleAyahAudio stops previous ayah before playing next ayah',
        () async {
      final player = _FakeAudioPlayer();
      final cubit = MainCubit(ayahPlayer: player);
      addTearDown(cubit.close);

      await cubit.toggleAyahAudio(
        surahNumber: 1,
        ayahNumber: 1,
        audioUrl: 'https://example.com/1.mp3',
      );
      expect(cubit.isAyahPlaying(1, 1), isTrue);

      await cubit.toggleAyahAudio(
        surahNumber: 1,
        ayahNumber: 2,
        audioUrl: 'https://example.com/2.mp3',
      );
      expect(cubit.isAyahPlaying(1, 1), isFalse);
      expect(cubit.isAyahPlaying(1, 2), isTrue);
      expect(player.events, [
        'stop',
        'play:https://example.com/1.mp3',
        'rate:1.0',
        'stop',
        'play:https://example.com/2.mp3',
        'rate:1.0',
      ]);

      await cubit.toggleAyahAudio(
        surahNumber: 1,
        ayahNumber: 2,
        audioUrl: 'https://example.com/2.mp3',
      );
      expect(cubit.isAyahPlaying(1, 2), isFalse);
    });
  });

  group('Rebuilt Reading Screens', () {
    testWidgets('HomeScreen hides Continue reading when no last_read exists',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      await tester.pumpWidget(_wrapPhoneApp(tester, const HomeScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(QuranAppBar), findsOneWidget);
      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
      expect(find.text('متابعة القراءة'), findsNothing);
      expect(find.text('Quran'), findsOneWidget);
      expect(find.text('Reciters'), findsOneWidget);
    });

    testWidgets('HomeScreen shows Continue reading card when last_read exists',
        (tester) async {
      await tester.pumpWidget(
        _wrapPhoneApp(
          tester,
          const HomeScreen(
            initialLastRead: ReadingPosition(surah: 2, ayah: 255),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('متابعة القراءة'), findsOneWidget);
      expect(find.text('سورة البقرة'), findsOneWidget);
      expect(find.text('Continue from Ayah 255'), findsOneWidget);
    });

    testWidgets('MoshafScreen renders surahs, searches, and clears query',
        (tester) async {
      final cubit = MainCubit()
        ..surahModel = _sampleSurahModel()
        ..ayatModel = _sampleAyatModel();
      cubit.filteredSurahIndices = [0, 1];
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapPhoneApp(tester, MoshafScreen(cubit: cubit)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QuranAppBar), findsOneWidget);
      expect(find.byType(SurahRow), findsNWidgets(2));

      await tester.enterText(find.byType(TextField), '2');
      await tester.pumpAndSettle();
      expect(find.byType(SurahRow), findsOneWidget);
      expect(find.text('Al-Baqarah'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(SurahRow), findsNWidgets(2));

      await tester.enterText(find.byType(TextField), '999');
      await tester.pumpAndSettle();
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('لا توجد سورة مطابقة لبحثك'), findsOneWidget);
    });

    testWidgets('AyatScreen renders header, ayahs, bookmarks, and search',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final ayatModel = _sampleAyatModel();
      final cubit = MainCubit()..ayatModel = ayatModel;
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapPhoneApp(
          tester,
          AyatScreen(
            surahs: ayatModel,
            number: 0,
            cubit: cubit,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QuranAppBar), findsOneWidget);
      expect(find.text('تشغيل السورة كاملة'), findsOneWidget);
      expect(find.byType(AyahCard), findsNWidgets(2));

      // Toggle bookmark on first ayah.
      await tester.tap(find.byIcon(Icons.bookmark_border_rounded).first);
      await tester.pumpAndSettle();

      expect(cubit.isBookmarked(1, 1), isTrue);
      expect(await ReadingStore.loadBookmarks(), {'1:1'});
      expect(
        await ReadingStore.loadLastRead(),
        const ReadingPosition(surah: 1, ayah: 1),
      );

      // Search inside surah by ayah number.
      await tester.enterText(find.byType(TextField), '2');
      await tester.pumpAndSettle();
      expect(find.byType(AyahCard), findsOneWidget);
    });
  });
}
