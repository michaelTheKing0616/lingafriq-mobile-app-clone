import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _screenPath = 'lib/screens/tutor/tutor_dashboard_screen.dart';

String _screenSource() {
  final file = File(_screenPath);
  expect(file.existsSync(), isTrue, reason: _screenPath);
  return file.readAsStringSync();
}

void main() {
  test(
    'failed skill-score load buttons use Retry, not Try again',
    () {
      final String code = _screenSource();
      expect(code, isNot(contains('Try again')));
      expect(code, isNot(contains('Try Again')));

      expect(
        code,
        contains(
          'Skill scores could not be read because the phone is offline.',
        ),
      );
      expect(code, contains('Saved skill scores did not load.'));

      final RegExp retryButton =
          RegExp(r"child:\s*const Text\('Retry'\)");
      expect(retryButton.allMatches(code).length, greaterThanOrEqualTo(2));

      expect(code, contains('onPressed: _loadRecommendation'));
    },
  );
}