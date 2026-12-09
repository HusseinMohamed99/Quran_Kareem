# القرآن الكريم — Quran Kareem

A Flutter application for reading, searching, and listening to the Holy Quran, styled with a Light & Dark design system (`2.2.0+19`).

## Features

- **Light & Dark Themes**: Warm parchment & emerald-gold palette in Light mode paired with deep sapphire-gold night reading in Dark mode, switchable across Light / Dark / System.
- **Surah & Ayah Reading**: Complete 114-surah index with Arabic/numeric search (supporting Western and Eastern/Persian numerals), in-surah ayah text & number search, adjustable Quran font size, ayah audio playback, ayah sharing, **bookmarks**, and **last-read** tracking.
- **Audio & Background Playback**: Background audio service with lock-screen & notification controls (`audio_service`) across full surah recitations, **Reciters** (favorites filter + playable moshaf selections), **Radio** station list & player, and **Tafasir** audio list & player.
- **Riwayat & Videos**: Browse Quranic riwayat with detail sheets, and watch reciter videos with cached thumbnails, in-screen player controls, and formatted sharing.
- **Settings & Update Checks**: Theme selector, live Quran text-size slider, About/version info, and Firebase Remote Config update prompts (optional & force update).
- **Observability**: Firebase Crashlytics in release builds plus opt-in Sentry error reporting configured strictly at build time via `--dart-define=SENTRY_DSN=...`.

## Tech Stack

- **Flutter / Dart**: SDK `^3.8.0` (`package: moshaf_app`, Android/iOS ID `com.hsmsoftware.qurankareem`)
- **State Management**: `flutter_bloc` / `bloc` (`MainCubit`, `InternetBloc`, `SettingsCubit`)
- **Backend & Telemetry**: `dio`, `firebase_core`, `firebase_crashlytics`, `firebase_remote_config`, `sentry_flutter`
- **Media & Persistence**: `audioplayers`, `audio_service`, `video_player`, `shared_preferences`, `sqflite`

---

## Getting Started & Local Development

```bash
flutter pub get
flutter analyze --fatal-infos
flutter test
```

### Running & Building with Sentry

Sentry stays **completely disabled** unless a non-empty `SENTRY_DSN` is passed via `--dart-define`:

```bash
# Run locally without Sentry
flutter run

# Build Android APK / App Bundle with Sentry enabled
flutter build apk --release --dart-define=SENTRY_DSN="https://<key>@<org>.ingest.sentry.io/<project>"
flutter build appbundle --release --dart-define=SENTRY_DSN="https://<key>@<org>.ingest.sentry.io/<project>"

# Build iOS without code signing (unsigned archive/runner)
flutter build ios --release --no-codesign --dart-define=SENTRY_DSN="https://<key>@<org>.ingest.sentry.io/<project>"
```

When Firebase initializes in release mode, Crashlytics `FlutterError` and `PlatformDispatcher` handlers are registered first, and `SentryFlutter.init` chains them so both telemetry backends receive uncaught release errors whenever `SENTRY_DSN` is supplied.

---

## Firebase Remote Config

The app checks two Remote Config string parameters at startup (with the installed app version as the in-app default when offline):

| Key | Description | Example Value | Behavior |
| --- | --- | --- | --- |
| `latest_version` | Latest store release version (`MAJOR.MINOR.PATCH`). | `"2.1.0"` | Shows a dismissible optional update dialog if installed version is older. |
| `min_supported_version` | Minimum required version (`MAJOR.MINOR.PATCH`). | `"2.0.0"` | Shows a non-dismissible force-update dialog if installed version is older. |

---

## CI / CD & Fastlane

### GitHub Actions

- **Pull Requests (`.github/workflows/ci.yml`)**: Runs `flutter pub get`, `flutter analyze --fatal-infos`, and `flutter test` on every PR.
- **Master Builds (`.github/workflows/build.yml`)**: On pushes to `master`, builds an Android AAB (`build/app/outputs/bundle/release/app-release.aab`) and an unsigned iOS IPA (`build/ios/ipa/QuranKareem-unsigned.ipa`) and uploads both as workflow artifacts. Uses `secrets.SENTRY_DSN` if configured in repository secrets.

### Fastlane

Fastlane configurations live in `fastlane/` (`Pluginfile` installs `fastlane-plugin-firebase_app_distribution`):

```bash
# First-time plugin install
bundle exec fastlane install_plugins # or: fastlane install_plugins

# Android beta -> builds release APK and uploads to Firebase App Distribution
FIREBASE_SERVICE_CREDENTIALS="/path/to/service-account.json" \
  FIREBASE_APP_DIST_GROUPS="testers" \
  SENTRY_DSN="https://..." \
  fastlane android beta

# Android release -> builds signed release AAB (requires local android/key.properties)
SENTRY_DSN="https://..." fastlane android release

# iOS release unsigned runner (no Apple Developer account required)
IOS_NO_CODESIGN=1 fastlane ios release

# iOS beta & signed IPA (deferred until Apple Developer account & signing are set up)
fastlane ios beta
```

---

## Manual Setup Required by the Repository Owner

The items below require private credentials, console configuration, or paid accounts and are intentionally excluded from git:

1. **Sentry Project & DSN**:
   - Create a Flutter project in Sentry and copy its DSN.
   - Add `SENTRY_DSN` to **GitHub Actions secrets** (`Settings > Secrets and variables > Actions`) so CI release builds enable Sentry, and pass `--dart-define=SENTRY_DSN=...` for local release builds.
2. **Firebase Remote Config Parameters**:
   - Open Firebase Console (`qurankareem-7094c`) -> **Remote Config**.
   - Create and publish string parameters `latest_version` (e.g., `"2.1.0"`) and `min_supported_version` (e.g., `"2.0.0"`).
3. **Firebase App Distribution Tester Group & Service Account**:
   - In Firebase Console -> **App Distribution**, create a tester group named `testers` (or set `FIREBASE_APP_DIST_GROUPS` to your group alias) and invite testers.
   - Generate a Google Cloud service-account JSON key with the *Firebase App Distribution Admin* role, keep it **outside the repository**, and pass its path via `FIREBASE_SERVICE_CREDENTIALS` when running `fastlane android beta`.
4. **Android Release Signing (`android/key.properties`)**:
   - Place your Play upload keystore and `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) locally outside version control before uploading signed AABs to Google Play.
5. **iOS Signing & iOS App Distribution (Deferred)**:
   - The owner does not currently have an Apple Developer Program account. Once enrolled:
     - Configure Signing & Capabilities (`Team` and `com.hsmsoftware.qurankareem` provisioning profile) in `ios/Runner.xcworkspace`.
     - Create an `ExportOptions.plist` (kept outside git or passed via `IOS_EXPORT_OPTIONS_PLIST`) and register iOS tester UDIDs for Ad Hoc `fastlane ios beta` distribution.


## What's new in 2.2.0

- Arabic-only interface with shimmer loading skeletons.
- Full-Quran ayah text search (diacritic-insensitive).
- Written tafsir (التفسير الميسر) per ayah.
- Khatma plan and tracking with daily wird and streak.
- Hifz mode: hide ayah text and repeat ayah audio.
- Offline full-surah audio downloads.
- Ayah of the day, reading stats, quick navigation by juz or surah/ayah.
- Night reading mode, playback speed, and sleep timer.
- Colored bookmarks with personal notes.
- Production crash fix for late cubit emits.
