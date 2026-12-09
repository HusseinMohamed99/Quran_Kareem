import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:moshaf_app/core/helpers/export_manager/export_manager.dart';
import 'package:moshaf_app/design/mushaf_theme.dart';
import 'package:moshaf_app/firebase_options.dart';
import 'package:moshaf_app/shared/Network/dio_helper.dart';
import 'package:moshaf_app/shared/audio/quran_audio_handler.dart';
import 'package:moshaf_app/shared/bloc_observer.dart';
import 'package:moshaf_app/shared/cubit/cubit/internet_bloc.dart';
import 'package:moshaf_app/shared/settings/settings_cubit.dart';
import 'package:moshaf_app/shared/settings/settings_store.dart';
import 'package:moshaf_app/shared/telemetry/sentry_config.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize Firebase and set up Crashlytics error handling
  await _initializeFirebase();

  // Initialize Dio helper, Bloc observer, background audio, and settings
  DioHelper.init();
  await MainCubit.loadTextEdition();
  Bloc.observer = MyBlocObserver();
  await QuranAudioHandler.init();
  final initialThemeMode = await SettingsStore.loadThemeMode();
  final initialQuranTextSize = await SettingsStore.loadQuranTextSize();
  await ScreenUtil.ensureScreenSize();

  void startApp() {
    runApp(
      QuranKareemApp(
        initialThemeMode: initialThemeMode,
        initialQuranTextSize: initialQuranTextSize,
      ),
    );
  }

  // Only initialize Sentry when a DSN is provided via --dart-define=SENTRY_DSN=...
  // Runs after Firebase init so Sentry chains and preserves Crashlytics handlers.
  if (SentryConfig.isEnabled) {
    await SentryFlutter.init(
      (options) {
        options.dsn = SentryConfig.dsn;
        options.sendDefaultPii = false;
      },
      appRunner: startApp,
    );
  } else {
    startApp();
  }
}

Future<void> _initializeFirebase() async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (kReleaseMode) {
    // Pass all uncaught "fatal" errors from the framework to Crashlytics
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

    // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }
}

class QuranKareemApp extends StatelessWidget {
  const QuranKareemApp({
    super.key,
    this.initialThemeMode = ThemeMode.system,
    this.initialQuranTextSize = SettingsStore.defaultQuranTextSize,
  });

  final ThemeMode initialThemeMode;
  final double initialQuranTextSize;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            _setPreferredOrientations();
            return InternetCubit();
          },
        ),
        BlocProvider(
          create: (context) => SettingsCubit(
            initialThemeMode: initialThemeMode,
            initialQuranTextSize: initialQuranTextSize,
          ),
        ),
      ],
      child: _buildApp(),
    );
  }

  Widget _buildApp() {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settingsState) {
        return ScreenUtilInit(
          designSize: const Size(360, 690),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'قرآن كريم',
              theme: MushafTheme.light,
              darkTheme: MushafTheme.dark,
              themeMode: settingsState.themeMode,
              locale: const Locale('ar', 'EG'),
              supportedLocales: const [Locale('ar', 'EG')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              builder: (context, child) => Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              ),
              home: const LayoutPage(),
            );
          },
        );
      },
    );
  }

  void _setPreferredOrientations() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
}
