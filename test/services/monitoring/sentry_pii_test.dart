import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Sentry init disables default PII and keeps only the user id', () {
    final source =
        File('lib/services/monitoring/sentry_service.dart').readAsStringSync();

    expect(source, contains('SentryFlutter.init'));
    expect(source, contains('options.sendDefaultPii = false'));
    expect(source.contains('options.sendDefaultPii = true'), isFalse);

    expect(
      source,
      contains('event.user = userId == null ? null : SentryUser(id: userId)'),
    );
    expect(source.contains('SentryUser(id: userId, email:'), isFalse);
    expect(source.contains('SentryUser(id: userId, username:'), isFalse);
    expect(source.contains('ipAddress:'), isFalse);

    expect(source.contains("debugPrint('Sentry initialized: \$_dsn"), isFalse);
    expect(source.contains('debugPrint(dsn'), isFalse);
    expect(source.contains('debugPrint(_dsn'), isFalse);
  });
}
