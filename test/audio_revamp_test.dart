import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/model/radio_model.dart';
import 'package:moshaf_app/model/reciters_model.dart';
import 'package:moshaf_app/model/tafasir_model.dart';
import 'package:moshaf_app/shared/audio/quran_audio_handler.dart';
import 'package:moshaf_app/shared/audio/reciter_audio_utils.dart';
import 'package:moshaf_app/shared/cubit/cubit/main_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAudioPlayer implements AudioPlayer {
  final StreamController<void> _completeController =
      StreamController<void>.broadcast();
  final List<String> playedUrls = <String>[];
  PlayerState _state = PlayerState.stopped;
  int stopCount = 0;

  @override
  PlayerState get state => _state;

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
    _state = PlayerState.playing;
    if (source is UrlSource) {
      playedUrls.add(source.url);
    }
  }

  @override
  Future<void> pause() async {
    _state = PlayerState.paused;
  }

  @override
  Future<void> resume() async {
    _state = PlayerState.playing;
  }

  @override
  Future<void> stop() async {
    _state = PlayerState.stopped;
    stopCount++;
  }

  @override
  Future<void> dispose() async {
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

RecitersModel _sampleReciters() {
  return RecitersModel(
    reciters: [
      Reciters(
        id: 11,
        name: 'مشاري راشد العفاسي',
        letter: 'م',
        moshaf: [
          Moshaf(
            id: 101,
            name: 'حفص عن عاصم - مرتل',
            server: 'https://server8.mp3quran.net/afs',
            surahTotal: 2,
            surahList: '1,18',
          ),
        ],
      ),
    ],
  );
}

List<Radios> _sampleRadios() => [
      Radios(id: 1, name: 'إذاعة القرآن الكريم', url: 'https://example.com/r1'),
      Radios(id: 2, name: 'إذاعة العفاسي', url: 'https://example.com/r2'),
    ];

List<Soar> _sampleTafasir() => [
      Soar(id: 1, suraId: 1, name: 'تفسير الفاتحة', url: 'https://example.com/t1'),
      Soar(id: 2, suraId: 2, name: 'تفسير البقرة', url: 'https://example.com/t2'),
    ];

void main() {
  group('reciter_audio_utils', () {
    test('parseMoshafSurahIds parses surahList or falls back to surahTotal',
        () {
      expect(
        parseMoshafSurahIds(Moshaf(surahList: '1, 18, 36')),
        [1, 18, 36],
      );
      expect(
        parseMoshafSurahIds(Moshaf(surahTotal: 3)),
        [1, 2, 3],
      );
      expect(parseMoshafSurahIds(Moshaf()), isEmpty);
    });

    test('buildMoshafSurahUrl normalizes trailing slash and pads surah id', () {
      expect(
        buildMoshafSurahUrl('https://server8.mp3quran.net/afs', 1),
        'https://server8.mp3quran.net/afs/001.mp3',
      );
      expect(
        buildMoshafSurahUrl('https://server8.mp3quran.net/afs/', 18),
        'https://server8.mp3quran.net/afs/018.mp3',
      );
    });
  });

  group('MainCubit Audio Coordination & QuranAudioHandler', () {
    test('moshaf playback steps prev/next and binds QuranAudioHandler',
        () async {
      final handler = QuranAudioHandler();
      final reciterPlayer = _FakeAudioPlayer();
      final radioPlayer = _FakeAudioPlayer();
      final tafasirPlayer = _FakeAudioPlayer();
      final cubit = MainCubit(
        reciterPlayer: reciterPlayer,
        radioPlayer: radioPlayer,
        tafasirPlayer: tafasirPlayer,
        audioHandler: handler,
      );
      addTearDown(cubit.close);

      final reciters = _sampleReciters();
      final reciter = reciters.reciters!.first;
      final moshaf = reciter.moshaf!.first;

      await cubit.playMoshaf(reciter: reciter, moshaf: moshaf);
      expect(cubit.isReciterPlay, isTrue);
      expect(cubit.currentReciterSurahId, 1);
      expect(
        reciterPlayer.playedUrls,
        ['https://server8.mp3quran.net/afs/001.mp3'],
      );
      expect(handler.mediaItem.value?.title, 'سورة الفاتحة');
      expect(handler.playbackState.value.playing, isTrue);

      await handler.skipToNext();
      expect(cubit.currentReciterSurahId, 18);
      expect(
        reciterPlayer.playedUrls.last,
        'https://server8.mp3quran.net/afs/018.mp3',
      );

      await handler.skipToPrevious();
      expect(cubit.currentReciterSurahId, 1);

      await handler.pause();
      expect(cubit.isReciterPlay, isFalse);
      expect(handler.playbackState.value.playing, isFalse);
    });

    test('starting radio stops tafasir and starting tafasir stops radio',
        () async {
      final handler = QuranAudioHandler();
      final radioPlayer = _FakeAudioPlayer();
      final tafasirPlayer = _FakeAudioPlayer();
      final cubit = MainCubit(
        radioPlayer: radioPlayer,
        tafasirPlayer: tafasirPlayer,
        audioHandler: handler,
      );
      addTearDown(cubit.close);

      cubit.radios = _sampleRadios();
      cubit.currentRadio = cubit.radios!.first;
      cubit.soar = _sampleTafasir();
      cubit.currentTafasir = cubit.soar!.first;

      await cubit.clickOnPlay();
      expect(cubit.isRadioPlay, isTrue);
      expect(cubit.isTafasirPlay, isFalse);

      await cubit.clickOnTafasirPlay();
      expect(cubit.isTafasirPlay, isTrue);
      expect(cubit.isRadioPlay, isFalse);
      expect(radioPlayer.stopCount, greaterThanOrEqualTo(1));

      await cubit.selectRadio(1);
      expect(cubit.currentIndex, 1);
      expect(cubit.isRadioPlay, isTrue);
      expect(cubit.isTafasirPlay, isFalse);
      expect(tafasirPlayer.stopCount, greaterThanOrEqualTo(1));
    });
  });

  group('Audio Screens', () {
    testWidgets(
        'RecitersScreen renders list, favorites filter, and tappable details',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final reciterPlayer = _FakeAudioPlayer();
      final cubit = MainCubit(reciterPlayer: reciterPlayer)
        ..recitersModel = _sampleReciters();
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapPhoneApp(tester, RecitersScreen(cubit: cubit)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QuranAppBar), findsOneWidget);
      expect(find.text('مشاري راشد العفاسي'), findsOneWidget);

      // Toggle favorites filter while none are favorited -> EmptyState.
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد مقرئين في المفضلة بعد'), findsOneWidget);

      // Turn filter off, favorite reciter, then open details and tap moshaf row.
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.star_border_rounded));
      await tester.pumpAndSettle();
      expect(cubit.isFavoriteReciter(11), isTrue);

      await tester.tap(find.text('مشاري راشد العفاسي'));
      await tester.pumpAndSettle();

      expect(find.byType(RecitersDetailsScreen), findsOneWidget);
      expect(find.text('حفص عن عاصم - مرتل'), findsOneWidget);

      await tester.tap(find.text('حفص عن عاصم - مرتل'));
      await tester.pumpAndSettle();

      expect(cubit.isReciterPlay, isTrue);
      expect(find.byType(MiniPlayerBar), findsOneWidget);
      expect(find.text('سورة الفاتحة'), findsOneWidget);
    });

    testWidgets('RadioScreen handles null/empty, error, list tap & MiniPlayerBar',
        (tester) async {
      final radioPlayer = _FakeAudioPlayer();
      final cubit = MainCubit(radioPlayer: radioPlayer);
      addTearDown(cubit.close);

      // Empty state (no force-unwrap crash when currentRadio is null).
      await tester.pumpWidget(
        _wrapPhoneApp(tester, RadioScreen(cubit: cubit)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EmptyState), findsOneWidget);

      // Error state with Retry.
      cubit.emit(GetRadioError('Network error'));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      // Loaded stations + station list tap + MiniPlayerBar.
      cubit.radios = _sampleRadios();
      cubit.currentRadio = cubit.radios!.first;
      cubit.emit(GetRadioSuccess());
      await tester.pumpAndSettle();

      expect(find.byType(RadioWidget), findsOneWidget);
      expect(find.byType(MiniPlayerBar), findsOneWidget);

      await tester.tap(find.text('إذاعة العفاسي'));
      await tester.pumpAndSettle();
      expect(cubit.currentIndex, 1);
      expect(cubit.isRadioPlay, isTrue);
    });

    testWidgets(
        'TafasirScreen handles null/empty, error, list tap & MiniPlayerBar',
        (tester) async {
      final tafasirPlayer = _FakeAudioPlayer();
      final cubit = MainCubit(tafasirPlayer: tafasirPlayer);
      addTearDown(cubit.close);

      // Empty state (no force-unwrap crash when currentTafasir is null).
      await tester.pumpWidget(
        _wrapPhoneApp(tester, TafasirScreen(cubit: cubit)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EmptyState), findsOneWidget);

      // Error state with Retry.
      cubit.emit(GetTafasirError('Network error'));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorState), findsOneWidget);

      // Loaded items + list tap + MiniPlayerBar.
      cubit.soar = _sampleTafasir();
      cubit.currentTafasir = cubit.soar!.first;
      cubit.emit(GetTafasirSuccess());
      await tester.pumpAndSettle();

      expect(find.byType(TafasirWidget), findsOneWidget);
      expect(find.byType(MiniPlayerBar), findsOneWidget);

      await tester.tap(find.text('تفسير البقرة'));
      await tester.pumpAndSettle();
      expect(cubit.currentIndexTafasir, 1);
      expect(cubit.isTafasirPlay, isTrue);
    });
  });
}
