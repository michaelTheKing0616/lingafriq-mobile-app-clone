import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _helpersPath = 'lib/widgets/lingafriq_ui_helpers.dart';

void main() {
  test('shared error helpers use Retry, not Try again', () {
    final String source = File(_helpersPath).readAsStringSync();

    expect(source, contains("label: 'Retry'"));
    expect(source, contains("actionLabel: 'Retry'"));
    expect(source, contains("subtitle: 'Check your connection and Retry.'"));

    expect(source, isNot(contains("'Try again'")));
    expect(source, isNot(contains("'Try Again'")));
    expect(source, isNot(contains('try again')));
  });
}