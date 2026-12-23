import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('failed suggest-fix send shows Retry, not Try again', () {
    final source =
        File('lib/screens/suggest_fix_sheet.dart').readAsStringSync();

    expect(
      source,
      contains('Could not send your suggestion. Retry.'),
    );
    expect(source, isNot(contains('Try again')));

    expect(
      source,
      contains(
        'Your suggestion is in the Verify queue. The lesson stays as-is until validators review it.',
      ),
    );
  });
}