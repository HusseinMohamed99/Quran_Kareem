import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/model/riwayat_model.dart';
import 'package:moshaf_app/model/video_model.dart';
import 'package:moshaf_app/shared/cubit/cubit/main_state.dart';
import 'package:video_player/video_player.dart';

class _FakeVideoPlayerController extends ValueNotifier<VideoPlayerValue>
    implements VideoPlayerController {
  _FakeVideoPlayerController({this.shouldFailInit = false})
      : super(const VideoPlayerValue.uninitialized());

  final bool shouldFailInit;
  int initializeCalls = 0;
  int playCalls = 0;
  int pauseCalls = 0;
  int disposeCalls = 0;

  @override
  int get playerId => 1;

  @override
  Future<void> initialize() async {
    initializeCalls++;
    if (shouldFailInit) {
      throw Exception('Failed to load stream');
    }
    value = value.copyWith(
      isInitialized: true,
      size: const Size(1280, 720),
      duration: const Duration(minutes: 2),
    );
  }

  @override
  Future<void> play() async {
    playCalls++;
    value = value.copyWith(isPlaying: true);
  }

  @override
  Future<void> pause() async {
    pauseCalls++;
    value = value.copyWith(isPlaying: false);
  }

  @override
  Future<void> dispose() async {
    disposeCalls++;
    super.dispose();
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

RiwayatModel _sampleRiwayat() => RiwayatModel(
      riwayat: [
        Riwayat(id: 1, name: 'حفص عن عاصم'),
        Riwayat(id: 7, name: 'قالون عن نافع'),
      ],
    );

VideosModel _sampleVideos() => VideosModel(
      videos: [
        Videos(
          id: 1,
          reciterName: 'ماهر المعيقلي',
          videosVideos: [
            VideosVideos(
              id: 10,
              videoType: 1,
              videoUrl: 'https://example.com/v1.mp4',
              videoThumbUrl: '',
            ),
            VideosVideos(
              id: 11,
              videoType: 1,
              videoUrl: 'https://example.com/v2.mp4',
              videoThumbUrl: '',
            ),
          ],
        ),
      ],
    );

void main() {
  group('RiwayatScreen', () {
    testWidgets('renders loading, error, empty, list, and detail bottom sheet',
        (tester) async {
      final cubit = MainCubit();
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapPhoneApp(tester, RiwayatScreen(cubit: cubit)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EmptyState), findsOneWidget);

      cubit.emit(GetRiwayatError('Network error'));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorState), findsOneWidget);

      cubit.riwayatModel = _sampleRiwayat();
      cubit.emit(GetRiwayatSuccess());
      await tester.pumpAndSettle();

      expect(find.byType(QuranAppBar), findsOneWidget);
      expect(find.byType(RiwayatWidget), findsNWidgets(2));

      await tester.tap(find.text('قالون عن نافع'));
      await tester.pumpAndSettle();

      expect(find.text('معرّف الرواية: 7'), findsOneWidget);
      expect(find.text('قالون عن نافع'), findsNWidgets(2));
    });
  });

  group('VideoScreen & VideoDetailsScreen', () {
    testWidgets('VideoScreen renders error, empty, and reciter video cards',
        (tester) async {
      final cubit = MainCubit();
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapPhoneApp(tester, VideoScreen(cubit: cubit)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(EmptyState), findsOneWidget);

      cubit.emit(GetVideosError('Failed'));
      await tester.pumpAndSettle();
      expect(find.byType(ErrorState), findsOneWidget);

      cubit.videosModel = _sampleVideos();
      cubit.emit(GetVideosSuccess());
      await tester.pumpAndSettle();

      expect(find.byType(VideoListItem), findsOneWidget);
      expect(find.text('ماهر المعيقلي'), findsOneWidget);
      expect(find.text('2 فيديو'), findsOneWidget);
    });

    testWidgets(
        'VideoDetailsScreen uses one controller, preserves aspect ratio, and handles switching/errors',
        (tester) async {
      final cubit = MainCubit()..videosModel = _sampleVideos();
      addTearDown(cubit.close);

      final created = <_FakeVideoPlayerController>[];

      await tester.pumpWidget(
        _wrapPhoneApp(
          tester,
          VideoDetailsScreen(
            number: 0,
            mainCubit: cubit,
            controllerFactory: (uri) {
              final ctrl = _FakeVideoPlayerController();
              created.add(ctrl);
              return ctrl;
            },
            playerBuilder: (_) => const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Only 1 controller created for the whole detail screen (not 2!).
      expect(created.length, 1);
      expect(created.first.initializeCalls, 1);
      expect(find.byType(VideosDetailsWidget), findsNWidgets(2));
      expect(
        tester.widget<AspectRatio>(find.byType(AspectRatio)).aspectRatio,
        closeTo(16 / 9, 0.01),
      );

      // Tap to play, tap again to pause.
      await tester.tap(find.byType(BuildVideoItem));
      await tester.pumpAndSettle();
      expect(created.first.playCalls, 1);

      await tester.tap(find.byType(BuildVideoItem));
      await tester.pumpAndSettle();
      expect(created.first.pauseCalls, 1);

      // Select second video -> disposes first controller and initializes second.
      await tester.tap(find.text('ماهر المعيقلي — فيديو 2'));
      await tester.pumpAndSettle();
      expect(created.length, 2);
      expect(created[0].disposeCalls, 1);
      expect(created[1].initializeCalls, 1);
      expect(created[1].playCalls, 1);
    });

    testWidgets('VideoDetailsScreen shows ErrorState when video init fails',
        (tester) async {
      final cubit = MainCubit()..videosModel = _sampleVideos();
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapPhoneApp(
          tester,
          VideoDetailsScreen(
            number: 0,
            mainCubit: cubit,
            controllerFactory: (uri) =>
                _FakeVideoPlayerController(shouldFailInit: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.text('تعذّر تحميل الفيديو'), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);
    });
  });
}
