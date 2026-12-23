// Source contract: failed league join uses "Retry", not "try again".
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _providerPath = 'lib/providers/leaderboard_provider.dart';

const _expectedMessage =
    'Could not join leagues. Check your connection and Retry.';

String _code(String path) {
  final file = File(path);
  expect(file.existsSync(), isTrue, reason: '$path must exist');
  return file
      .readAsStringSync()
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'//[^\n]*'), '');
}

void main() {
  test(
    'optInToLeagues failure message says Retry',
    () {
      final code = _code(_providerPath);
      expect(code.contains(_expectedMessage), isTrue);
      expect(
        code.contains(
          'Could not join leagues. Check your connection and try again.',
        ),
        isFalse,
      );
    },
  );
}