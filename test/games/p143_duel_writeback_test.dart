import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/pronunciation/tone_overlay_view.dart';

void main() {
  final code = File('lib/screens/games/pronunciation_duel_game.dart').readAsStringSync();

  test('P-143 duel records learner outcomes only from verified syllable verdicts', () {
    expect(code.contains('_recordVerifiedOutcome(rows);'), isTrue);
    expect(
      code.contains('if (rows.any((row) => row.isUnsure || row.correct == null)) return;'),
      isTrue,
    );
    expect(code.contains('wordMatchVocabularyWritebackMetadata('), isTrue);
    // Recorded only after a scored (not unsure / unavailable) result.
    final unsureReturn = code.indexOf('_scoringUnavailable = true;\n      });\n      return;\n    }\n\n    if (rows.isEmpty');
    final record = code.indexOf('_recordVerifiedOutcome(rows);');
    expect(unsureReturn, greaterThan(-1));
    expect(record, greaterThan(unsureReturn));
  });

  test('P-143 syllable verdicts: unsure rows are never treated as correct or incorrect', () {
    final unsure = SyllableToneOverlayRow.fromJson(<String, dynamic>{'syllable': 'ba'});
    expect(unsure.isUnsure, isTrue);
    final wrong = SyllableToneOverlayRow.fromJson(<String, dynamic>{'syllable': 'ba', 'correct': false});
    expect(wrong.isUnsure, isFalse);
    expect(wrong.correct, isFalse);
  });
}
