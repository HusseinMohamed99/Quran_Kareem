import 'package:flutter_test/flutter_test.dart';
import 'package:moshaf_app/shared/telemetry/sentry_config.dart';

void main() {
  group('SentryConfig', () {
    test('is disabled by default when SENTRY_DSN define is omitted', () {
      expect(SentryConfig.rawDsn, isEmpty);
      expect(SentryConfig.dsn, isEmpty);
      expect(SentryConfig.isEnabled, isFalse);
    });

    test('treats empty and whitespace-only DSN strings as disabled', () {
      expect(SentryConfig.isDsnEnabled(''), isFalse);
      expect(SentryConfig.isDsnEnabled('   \t\n  '), isFalse);
    });

    test('treats non-empty DSN strings as enabled', () {
      expect(
        SentryConfig.isDsnEnabled('https://public@example.ingest.sentry.io/1'),
        isTrue,
      );
    });
  });
}
