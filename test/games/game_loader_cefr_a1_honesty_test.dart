import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/game/game_content_models.dart';
import 'package:lingafriq/providers/game_provider.dart';

void _expectUnlabeled(String? level) {
  expect(level, anyOf(isNull, isEmpty));
  expect(level, isNot('A1'));
  expect(level, isNot('A2'));
  expect(level, isNot('B1'));
  expect(level, isNot('A0'));
  expect(level, isNot('beginner'));
  expect(level, isNot('Beginner'));
  expect(level, isNot('Yoruba'));
  expect(level, isNot('English'));
  expect(level, isNot('Unknown'));
}

GameLexiconPoolItem _poolItem() {
  return const GameLexiconPoolItem(
    id: 'yo.lex.1',
    language: 'yo',
    toneMarkedForm: 'ọkọ',
    licenceTag: 'FSI-PD',
    englishGloss: 'spouse',
  );
}

void main() {
  test('missing, null, or blank game-content level omits difficulty A1', () {
    for (final String? missing in <String?>[null, '', '   ']) {
      final request = buildGameContentRequestData(
        gameId: 'phrase_cards',
        language: 'hausa',
        count: 10,
        level: missing,
      );
      expect(request.containsKey('difficulty'), isFalse);
      expect(request.values, isNot(contains('A1')));
    }
  });

  test('stored A1 or B1 is still sent as game-content difficulty', () {
    expect(
      buildGameContentRequestData(
        gameId: 'phrase_cards',
        language: 'hausa',
        count: 10,
        level: 'A1',
      )['difficulty'],
      'A1',
    );
    expect(
      buildGameContentRequestData(
        gameId: 'phrase_cards',
        language: 'hausa',
        count: 10,
        level: 'B1',
      )['difficulty'],
      'B1',
    );
  });

  test('toGameWord with no stored CEFR does not become A1', () {
    _expectUnlabeled(_poolItem().toGameWord().cefr);
    _expectUnlabeled(_poolItem().toGameWord(cefr: null).cefr);
    _expectUnlabeled(_poolItem().toGameWord(cefr: '').cefr);
    _expectUnlabeled(_poolItem().toGameWord(cefr: '   ').cefr);
  });

  test('toGameWord with stored A1 still becomes A1', () {
    expect(_poolItem().toGameWord(cefr: 'A1').cefr, 'A1');
    expect(_poolItem().toGameWord(cefr: 'B1').cefr, 'B1');
  });

  test('parsed game cards with missing CEFR stay unlabeled', () {
    for (final Object? missing in <Object?>[null, '', '   ']) {
      _expectUnlabeled(
        resolvePhraseCardCefr(
          itemCefr: storedParsedGameCardCefr(<String, dynamic>{
            'level': missing,
            'cefr': missing,
          }),
          sessionLevel: null,
        ),
      );
      _expectUnlabeled(
        resolvePhraseCardCefr(
          itemCefr: storedParsedGameCardCefr(<String, dynamic>{}),
          sessionLevel: '',
        ),
      );
    }
  });

  test('parsed game cards keep a stored A1 or B1', () {
    expect(
      resolvePhraseCardCefr(
        itemCefr: storedParsedGameCardCefr(<String, dynamic>{'level': 'A1'}),
      ),
      'A1',
    );
    expect(
      resolvePhraseCardCefr(
        itemCefr: storedParsedGameCardCefr(<String, dynamic>{'cefr': 'B1'}),
      ),
      'B1',
    );
  });

  test('game loader and parse sources no longer invent A1', () {
    final loader = File(
      'lib/features/games/providers/game_provider_card_loader.dart',
    ).readAsStringSync();
    final parse = File(
      'lib/features/games/providers/game_provider_card_parse.dart',
    ).readAsStringSync();
    final models = File('lib/models/game/game_content_models.dart')
        .readAsStringSync();

    expect(loader.contains("level ?? 'A1'"), isFalse);
    expect(loader.contains("'difficulty': level ?? 'A1'"), isFalse);
    expect(parse.contains("?? 'A1'"), isFalse);
    expect(parse.contains("?? 'A0'"), isFalse);
    expect(models.contains("cefr = 'A1'"), isFalse);
    expect(loader.contains('buildGameContentRequestData'), isTrue);
  });
}
