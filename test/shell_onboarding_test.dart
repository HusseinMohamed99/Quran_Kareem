import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/design.dart';
import 'package:moshaf_app/shared/cubit/cubit/internet_bloc.dart';
import 'package:moshaf_app/shared/enum/enum.dart';
import 'package:moshaf_app/shared/onboarding/onboarding_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

class _FakeInternetCubit extends Cubit<InternetState> implements InternetCubit {
  _FakeInternetCubit(super.initialState);

  int checkCount = 0;

  @override
  Future<void> checkConnection() async {
    checkCount++;
  }
}

Widget _wrapApp(Widget child, {InternetCubit? internetCubit}) {
  final app = ScreenUtilInit(
    designSize: const Size(360, 690),
    minTextAdapt: true,
    builder: (context, _) => MaterialApp(
      theme: MushafTheme.light,
      darkTheme: MushafTheme.dark,
      home: child,
    ),
  );
  if (internetCubit == null) return app;
  return BlocProvider<InternetCubit>.value(
    value: internetCubit,
    child: app,
  );
}

void main() {
  group('isVersionOlder', () {
    test('detects newer target version regardless of segment count', () {
      expect(isVersionOlder('2.0.1', '2.0.2'), isTrue);
      expect(isVersionOlder('2.0.1', '2.1.0'), isTrue);
      expect(isVersionOlder('2.0', '2.0.1'), isTrue);
      expect(isVersionOlder('2.0.1+17', '2.0.2'), isTrue);
    });

    test('returns false when installed version is same or newer', () {
      expect(isVersionOlder('2.0.1', '2.0.1'), isFalse);
      expect(isVersionOlder('2.0.2', '2.0.1'), isFalse);
      expect(isVersionOlder('2.0.1', '2.0'), isFalse);
      expect(isVersionOlder('2.0.0', '2.0'), isFalse);
      expect(isVersionOlder('2.1', '2.0.9'), isFalse);
    });
  });

  group('launchUpdateUrl', () {
    test('succeeds when launcher returns true', () async {
      Uri? launchedUri;
      await launchUpdateUrl(
        'https://play.google.com/store/apps/details?id=com.example.app',
        launcher: (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
          launchedUri = uri;
          return true;
        },
      );
      expect(
        launchedUri.toString(),
        'https://play.google.com/store/apps/details?id=com.example.app',
      );
    });

    test('throws only when launcher returns false', () async {
      await expectLater(
        () => launchUpdateUrl(
          'https://play.google.com/store/apps/details?id=com.example.app',
          launcher: (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
            return false;
          },
        ),
        throwsException,
      );
    });
  });

  group('OnboardingStore', () {
    test('defaults to false and persists true under onboarding_seen', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      expect(await OnboardingStore.isSeen(), isFalse);

      await OnboardingStore.markSeen();
      expect(await OnboardingStore.isSeen(), isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('onboarding_seen'), isTrue);
    });
  });

  group('InternetCubit.hasConnection', () {
    test('checks list of ConnectivityResult accurately', () {
      expect(
        InternetCubit.hasConnection(const [ConnectivityResult.none]),
        isFalse,
      );
      expect(InternetCubit.hasConnection(const []), isFalse);
      expect(
        InternetCubit.hasConnection(const [ConnectivityResult.wifi]),
        isTrue,
      );
      expect(
        InternetCubit.hasConnection(
          const [ConnectivityResult.none, ConnectivityResult.mobile],
        ),
        isTrue,
      );
    });
  });

  group('OnBoardingScreen', () {
    testWidgets('shows 3 pages, Skip, and Get Started on last page',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      var completed = false;

      await tester.pumpWidget(
        _wrapApp(
          OnBoardingScreen(onCompleted: () => completed = true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Get Started'), findsNothing);
      expect(find.text('القرآن الكريم • Quran Kareem'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('اقرأ وابحث بسهولة'), findsOneWidget);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('استمع بخشوع'), findsOneWidget);
      expect(find.text('Skip'), findsNothing);
      expect(find.text('Get Started'), findsOneWidget);

      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      expect(completed, isTrue);
      expect(await OnboardingStore.isSeen(), isTrue);
    });

    testWidgets('Skip persists onboarding_seen and completes onboarding',
        (tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      var completed = false;

      await tester.pumpWidget(
        _wrapApp(
          OnBoardingScreen(onCompleted: () => completed = true),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(completed, isTrue);
      expect(await OnboardingStore.isSeen(), isTrue);
    });
  });

  group('showUpdateDialog', () {
    testWidgets('optional update dialog is dismissible', (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () {
                showUpdateDialog(
                  context,
                  forceUpdate: false,
                  packageName: 'com.hsmsoftware.qurankareem',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('تحديث جديد متاح'), findsOneWidget);
      expect(find.text('لاحقًا'), findsOneWidget);
      expect(find.text('Update now'), findsOneWidget);

      await tester.tap(find.text('لاحقًا'));
      await tester.pumpAndSettle();
      expect(find.text('تحديث جديد متاح'), findsNothing);
    });

    testWidgets('force update dialog has no Later button and blocks dismissal',
        (tester) async {
      await tester.pumpWidget(
        _wrapApp(
          Builder(
            builder: (context) => TextButton(
              onPressed: () {
                showUpdateDialog(
                  context,
                  forceUpdate: true,
                  packageName: 'com.hsmsoftware.qurankareem',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('تحديث إلزامي مطلوب'), findsOneWidget);
      expect(find.text('لاحقًا'), findsNothing);
      expect(find.text('Update now'), findsOneWidget);

      // Tapping outside barrier should NOT dismiss a force update dialog.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text('تحديث إلزامي مطلوب'), findsOneWidget);
    });
  });

  group('LayoutPage', () {
    void setPhoneViewport(WidgetTester tester) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
    }

    testWidgets('offline state shows ErrorState and Retry re-checks connection',
        (tester) async {
      setPhoneViewport(tester);
      final cubit = _FakeInternetCubit(InternetState.lost);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapApp(
          const LayoutPage(initialOnboardingSeen: true),
          internetCubit: cubit,
        ),
      );
      await tester.pump();

      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.text('إعادة المحاولة'), findsOneWidget);

      await tester.ensureVisible(find.text('إعادة المحاولة'));
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pump();

      expect(cubit.checkCount, 1);
    });

    testWidgets('gained state skips onboarding when onboarding_seen is true',
        (tester) async {
      setPhoneViewport(tester);
      final cubit = _FakeInternetCubit(InternetState.gained);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapApp(
          const LayoutPage(initialOnboardingSeen: true),
          internetCubit: cubit,
        ),
      );
      await tester.pump();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(QuranAppBar), findsOneWidget);
      expect(find.byType(OnBoardingScreen), findsNothing);
    });

    testWidgets('gained state shows onboarding when onboarding_seen is false',
        (tester) async {
      setPhoneViewport(tester);
      final cubit = _FakeInternetCubit(InternetState.gained);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        _wrapApp(
          const LayoutPage(initialOnboardingSeen: false),
          internetCubit: cubit,
        ),
      );
      await tester.pump();

      expect(find.byType(OnBoardingScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
    });
  });
}
