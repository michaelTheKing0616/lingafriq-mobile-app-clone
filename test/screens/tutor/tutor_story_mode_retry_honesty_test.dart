import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _screenPath = 'lib/screens/tutor/tutor_story_mode_screen.dart';

const String _failedSaveCopy = 'The story was not saved. Retry.';
const String _aiUnavailableCopy =
    'No reply came back. The tutor cannot answer right now. Try again later. Polie did not speak for you.';

void main() {
  test('failed story save copy uses Retry, not Try again', () {
    final String source = File(_screenPath).readAsStringSync();

    expect(source, contains(_failedSaveCopy));
    expect(source, isNot(contains('The story was not saved. Try again.')));
    expect(source, contains(_aiUnavailableCopy));
  });
}