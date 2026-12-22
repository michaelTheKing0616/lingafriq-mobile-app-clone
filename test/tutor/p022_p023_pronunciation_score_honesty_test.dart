// Focused source contract for P-022 / P-023 pronunciation scoring honesty.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _tutorPath = 'lib/screens/tutor/tutor_pronunciation_mode_screen.dart';
const _karaokePath = 'lib/screens/games/pronunciation_karaoke_screen.dart';
const _echoKaraokePath = 'lib/games/echo_karaoke/echo_karaoke_screen.dart';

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
    'P-022 tutor shows ToneOverlayView after a successful scorer response',
    () {
      final code = _code(_tutorPath);
      expect(code.contains('/api/ai/score/utterance'), isTrue);
      expect(code.contains('ToneOverlayView'), isTrue);
      expect(code.contains('_ScoreRing('), isFalse);
      expect(code.contains('overall_score'), isFalse);
    },
  );

  test('P-022 tutor scoring failure shows unavailable copy and Retry', () {
    final code = _code(_tutorPath);
    expect(
      code.contains("'pron.unavailable'") ||
          code.contains('"pron.unavailable"'),
      isTrue,
    );
    expect(code.contains("'Retry'") || code.contains('"Retry"'), isTrue);
    expect(code.contains('retryScoring'), isTrue);
    expect(
      RegExp(r'\b503\b').hasMatch(code) || code.contains('retryable'),
      isTrue,
    );
  });

  test(
    'P-023 karaoke scores through Echo Karaoke and has no coming-soon copy',
    () {
      final code = _code(_karaokePath);
      expect(code.contains('EchoKaraokeScreen'), isTrue);
      expect(code.toLowerCase().contains('coming soon'), isFalse);
      expect(
        code.contains("'pron.scoring_soon'") ||
            code.contains('"pron.scoring_soon"'),
        isTrue,
      );
    },
  );

  test(
    'P-023 Echo Karaoke offline scoring offers Retry and no fabricated score',
    () {
      final code = _code(_echoKaraokePath);
      expect(code.contains('EchoKaraokePhase.offline'), isTrue);
      expect(
        code.contains("'Retry'") ||
            code.contains('"Retry"') ||
            code.contains('retryLabel'),
        isTrue,
      );
      expect(code.contains('_retryScoring'), isTrue);
      expect(code.toLowerCase().contains('coming soon'), isFalse);
      expect(code.contains("actionLabel: 'Continue'"), isFalse);
    },
  );
}
