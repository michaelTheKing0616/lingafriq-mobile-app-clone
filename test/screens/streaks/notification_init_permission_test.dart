// P-061 (COMPLIANCE #10): local notification setup must not ask for permission.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('iOS local notification initialization does not request permission', () {
    final String source = File('lib/providers/notification_provider.dart').readAsStringSync();
    final int start = source.indexOf('DarwinInitializationSettings(');
    expect(start, greaterThan(-1));
    final String block = source.substring(start, source.indexOf(');', start));
    expect(block.contains('requestAlertPermission: false'), isTrue);
    expect(block.contains('requestBadgePermission: false'), isTrue);
    expect(block.contains('requestSoundPermission: false'), isTrue);
    expect(block.contains('Permission: true'), isFalse);
  });
}
