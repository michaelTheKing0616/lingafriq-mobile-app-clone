import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/games/proverb_weaver/proverb_weaver_game.dart';
import 'package:lingafriq/games/traditional/ayo_engine.dart';
import 'package:lingafriq/screens/games/traditional/ayo_mancala_screen.dart';

const String _ayoPath = 'lib/screens/games/traditional/ayo_mancala_screen.dart';
const String _proverbGamePath =
    'lib/games/proverb_weaver/proverb_weaver_game.dart';
const String _proverbScreenPath =
    'lib/games/proverb_weaver/proverb_weaver_screen.dart';

void main() {
  test('missing, null, or blank Ayo level is not treated as A1', () {
    const missingLevels = <String?>[null, '', '   '];
    for (final level in missingLevels) {
      final difficulty = ayoAiDifficultyFromLevel(level);
      expect(difficulty, isNot(ayoAiDifficultyFromLevel('A1')));
      expect(difficulty, AyoAiDifficulty.medium);
    }
  });

  test('stored A1 still selects the A1 Ayo difficulty', () {
    expect(ayoAiDifficultyFromLevel('A1'), AyoAiDifficulty.easy);
    expect(ayoAiDifficultyFromLevel('a1'), AyoAiDifficulty.easy);
  });

  test('stored B1 still selects the B1 Ayo difficulty', () {
    expect(ayoAiDifficultyFromLevel('B1'), AyoAiDifficulty.medium);
    expect(ayoAiDifficultyFromLevel('b1'), AyoAiDifficulty.medium);
  });

  test(
    'missing, null, or blank Proverb Weaver level does not rank as A1 or unlock',
    () {
      const missingLevels = <String?>[null, '', '   '];
      for (final level in missingLevels) {
        expect(cefrRank(level), isNull);
        expect(cefrRank(level), isNot(cefrRank('A1')));
        expect(proverbWeaverUnlockedForLevel(level), isFalse);
      }
    },
  );

  test('stored B1 still unlocks Proverb Weaver and stored A2 stays locked', () {
    expect(cefrRank('A1'), 1);
    expect(cefrRank('B1'), isNotNull);
    expect(proverbWeaverUnlockedForLevel('B1'), isTrue);
    expect(proverbWeaverUnlockedForLevel('A2'), isFalse);
  });

  test('Ayo and Proverb Weaver sources do not invent A1 for a missing level', () {
    final ayoSource = File(_ayoPath).readAsStringSync();
    final proverbGameSource = File(_proverbGamePath).readAsStringSync();
    final proverbScreenSource = File(_proverbScreenPath).readAsStringSync();

    expect(ayoSource, isNot(contains("?? 'A1'")));
    expect(ayoSource, isNot(contains('?? "A1"')));
    expect(proverbGameSource, isNot(contains("?? 'A1'")));
    expect(proverbGameSource, isNot(contains('?? "A1"')));
    expect(proverbScreenSource, isNot(contains("?? 'A1'")));
    expect(proverbScreenSource, isNot(contains("'A1'")));
    expect(ayoSource, isNot(contains("'Try again'")));
    expect(proverbGameSource, isNot(contains("'Try again'")));
  });
}
