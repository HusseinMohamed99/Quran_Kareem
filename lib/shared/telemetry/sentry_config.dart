/// Compile-time Sentry configuration sourced exclusively from `--dart-define=SENTRY_DSN=...`.
class SentryConfig {
  SentryConfig._();

  /// Raw DSN injected at compile time via `--dart-define=SENTRY_DSN=...`.
  static const String rawDsn = String.fromEnvironment('SENTRY_DSN');

  /// Returns `true` when [dsn] contains a non-empty value.
  static bool isDsnEnabled(String dsn) => dsn.trim().isNotEmpty;

  /// Whether Sentry telemetry is enabled for this build.
  static bool get isEnabled => isDsnEnabled(rawDsn);

  /// Trimmed Sentry DSN string (empty when disabled).
  static String get dsn => rawDsn.trim();
}
