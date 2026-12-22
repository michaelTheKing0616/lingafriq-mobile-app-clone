import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _duelPath = 'lib/screens/games/pronunciation_duel_game.dart';

String _code(String path) {
  final file = File(path);
  expect(file.existsSync(), isTrue, reason: '$path must exist');
  return file
      .readAsStringSync()
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'//[^\n]*'), '');
}

void main() {
  test('duel uploads the recorded take to the utterance scorer', () {
    final code = _code(_duelPath);
    expect(code.contains('/api/ai/score/utterance'), isTrue);
    expect(code.contains('FormData'), isTrue);
    expect(code.contains('MultipartFile'), isTrue);
    expect(code.contains('expected_text'), isTrue);
    expect(code.contains("'language'"), isTrue);
    expect(code.contains('scorePronunciation'), isFalse);
    expect(code.contains('audioUrl:'), isFalse);
  });

  test('duel shows honest feedback or tone rows, never a numeric score', () {
    final code = _code(_duelPath);
    expect(code.contains('overallScore.toString()'), isFalse);
    expect(code.contains('overallScore'), isFalse);
    expect(code.contains('ToneOverlayView'), isTrue);
    expect(code.contains('Retry'), isTrue);
    expect(code.contains('coming soon'), isFalse);
    expect(code.contains('GriotMasteryRing'), isFalse);
    expect(code.contains('_pronunciationScore'), isFalse);
  });
}
