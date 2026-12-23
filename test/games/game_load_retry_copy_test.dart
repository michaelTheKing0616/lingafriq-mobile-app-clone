import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/danfo_rush/danfo_rush_screen.dart';
import 'package:lingafriq/games/echo_karaoke/echo_karaoke_screen.dart';

void main() {
  test('Echo Karaoke failed-load copy says Retry, not try again', () {
    expect(
      EchoKaraokeScreen.errorCopy,
      'We could not load songs for this language yet. Check your connection and Retry.',
    );
    expect(EchoKaraokeScreen.errorCopy.toLowerCase(), isNot(contains('try again')));
    expect(EchoKaraokeScreen.retryLabel, 'Retry');
    expect(
      EchoKaraokeScreen.whyWrongCopy,
      contains('try a smoother line'),
    );
  });

  test('Danfo Rush failed-load copy says Retry, not try again', () {
    expect(
      DanfoRushScreen.errorCopy,
      'We could not load this round. Check your connection and Retry.',
    );
    expect(DanfoRushScreen.errorCopy.toLowerCase(), isNot(contains('try again')));
  });
}