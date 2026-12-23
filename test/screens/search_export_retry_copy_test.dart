// Focused copy contract for search, export, profile save, and clip upload failures.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

typedef _CopyPair = ({String path, String retryPhrase, String retiredPhrase});

const _pairs = <_CopyPair>[
  (
    path: 'lib/screens/social/global_people_search_screen.dart',
    retryPhrase: 'Something went wrong. Please Retry.',
    retiredPhrase: 'Something went wrong. Please try again.',
  ),
  (
    path: 'lib/screens/chat/user_search_global_id_screen.dart',
    retryPhrase: 'Failed to search users. Please Retry.',
    retiredPhrase: 'Failed to search users. Please try again.',
  ),
  (
    path: 'lib/screens/settings/data_export_screen.dart',
    retryPhrase: 'Something went wrong — Retry',
    retiredPhrase: 'Something went wrong — try again',
  ),
  (
    path: 'lib/screens/settings/edit_profile_screen.dart',
    retryPhrase: r"We couldn\'t save. Your changes are still here, so Retry.",
    retiredPhrase: r"We couldn\'t save. Your changes are still here, so try again.",
  ),
  (
    path: 'lib/screens/lens/lens_share_sheet.dart',
    retryPhrase: 'Could not upload your Clip. Check your connection and Retry.',
    retiredPhrase:
        'Could not upload your Clip. Check your connection and try again.',
  ),
];

String _read(String path) {
  final file = File(path);
  expect(file.existsSync(), isTrue, reason: '$path must exist');
  return file.readAsStringSync();
}

void main() {
  test('search, export, profile save, and clip upload failures say Retry', () {
    for (final pair in _pairs) {
      final code = _read(pair.path);
      expect(code, contains(pair.retryPhrase), reason: pair.path);
      expect(code, isNot(contains(pair.retiredPhrase)), reason: pair.path);
    }
  });
}