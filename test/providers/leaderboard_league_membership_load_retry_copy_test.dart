// Source contract: failed league membership load uses "Retry", not "Try again".
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _providerPath = 'lib/providers/leaderboard_provider.dart';

const _expectedMessage =
    'We could not load leagues right now. Retry shortly.';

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
    'refreshLeagueMembership failure message says Retry shortly',
    () {
      final code = _code(_providerPath);
      expect(code.contains(_expectedMessage), isTrue);
      expect(
        code.contains(
          'We could not load leagues right now. Try again shortly.',
        ),
        isFalse,
      );
    },
  );
}