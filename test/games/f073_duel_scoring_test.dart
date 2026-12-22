import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _duelPath = 'lib/screens/games/pronunciation_duel_game.dart';
const _scorerPath = 'lib/services/pronunciation_scoring_service.dart';

String _code(String path) {
  final file = File(path);
  expect(file.existsSync(), isTrue, reason: '$path must exist');
  return file
      .readAsStringSync()
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'//[^\n]*'), '');
}

void main() {
  test('duel calls the existing pronunciation scorer after an attempt', () {
    final code = _code(_duelPath);
    expect(code.contains('PronunciationScoringService'), isTrue);
    expect(code.contains('scorePronunciation'), isTrue);
    expect(code.contains('audioUrl:'), isTrue);
    expect(code.contains('referenceText:'), isTrue);
  });

  test('duel shows the scorer result and an honest unavailable retry', () {
    final code = _code(_duelPath);
    expect(code.contains('overallScore'), isTrue);
    expect(code.contains('Retry'), isTrue);
    expect(code.contains('coming soon'), isFalse);
    expect(code.contains('GriotMasteryRing'), isFalse);
    expect(code.contains('_pronunciationScore'), isFalse);
  });

  test('scorer refuses a missing numeric score instead of inventing one', () {
    final code = _code(_scorerPath);
    expect(code.contains("data['score'] ?? 0.5"), isFalse);
    expect(code.contains('rawScore is! num'), isTrue);
  });
}
