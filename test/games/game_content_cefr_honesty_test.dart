import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/game/game_content_models.dart';
import 'package:lingafriq/providers/game_provider.dart';

void _expectUnlabeled(String? level) {
  expect(level, anyOf(isNull, isEmpty));
  expect(level, isNot('A1'));
  expect(level, isNot('A2'));
  expect(level, isNot('B1'));
  expect(level, isNot('beginner'));
  expect(level, isNot('Beginner'));
  expect(level, isNot('Yoruba'));
  expect(level, isNot('English'));
  expect(level, isNot('Unknown'));
}

Map<String, dynamic> _grammarJson({Object? cefr, bool includeCefr = true}) {
  return <String, dynamic>{
    'id': 1,
    'language': 'hausa',
    'phrase': '___ gida',
    'correct': 'a',
    'options': <String>['a', 'b'],
    'tip': 'stored tip',
    if (includeCefr) 'cefr': cefr,
  };
}

Map<String, dynamic> _liarJson({Object? cefr, bool includeCefr = true}) {
  return <String, dynamic>{
    'id': 2,
    'language': 'hausa',
    'sentence': 'Ina gida.',
    'has_error': false,
    'explanation': 'stored explanation',
    if (includeCefr) 'cefr': cefr,
  };
}

void main() {
  test('missing, null, or blank grammar drill CEFR stays unlabeled', () {
    _expectUnlabeled(GrammarDrill.fromJson(_grammarJson(includeCefr: false)).cefr);
    _expectUnlabeled(GrammarDrill.fromJson(_grammarJson(cefr: null)).cefr);
    _expectUnlabeled(GrammarDrill.fromJson(_grammarJson(cefr: '')).cefr);
    _expectUnlabeled(GrammarDrill.fromJson(_grammarJson(cefr: '   ')).cefr);
  });

  test('stored grammar drill A1 or B1 still loads', () {
    expect(GrammarDrill.fromJson(_grammarJson(cefr: 'A1')).cefr, 'A1');
    expect(GrammarDrill.fromJson(_grammarJson(cefr: 'B1')).cefr, 'B1');
  });

  test('missing, null, or blank liar-liar CEFR stays unlabeled', () {
    _expectUnlabeled(LiarLiarRound.fromJson(_liarJson(includeCefr: false)).cefr);
    _expectUnlabeled(LiarLiarRound.fromJson(_liarJson(cefr: null)).cefr);
    _expectUnlabeled(LiarLiarRound.fromJson(_liarJson(cefr: '')).cefr);
    _expectUnlabeled(LiarLiarRound.fromJson(_liarJson(cefr: '   ')).cefr);
  });

  test('stored liar-liar A1 or B1 still loads', () {
    expect(LiarLiarRound.fromJson(_liarJson(cefr: 'A1')).cefr, 'A1');
    expect(LiarLiarRound.fromJson(_liarJson(cefr: 'B1')).cefr, 'B1');
  });

  test('missing card CEFR stays unlabeled when session level is also missing', () {
    for (final Object? missing in <Object?>[null, '', '   ']) {
      _expectUnlabeled(
        resolvePhraseCardCefr(itemCefr: missing, sessionLevel: null),
      );
      _expectUnlabeled(
        resolvePhraseCardCefr(itemCefr: missing, sessionLevel: ''),
      );
      _expectUnlabeled(
        resolveAssetWordRepoPhraseCardLevel(
          itemCefr: missing,
          sessionLevel: null,
        ),
      );
      _expectUnlabeled(
        resolveAssetWordRepoPhraseCardLevel(
          itemCefr: missing,
          sessionLevel: '   ',
        ),
      );
    }
  });

  test('stored card A1 or B1 still loads even without a session level', () {
    expect(resolvePhraseCardCefr(itemCefr: 'A1'), 'A1');
    expect(resolvePhraseCardCefr(itemCefr: 'B1'), 'B1');
    expect(
      resolveAssetWordRepoPhraseCardLevel(itemCefr: 'A1'),
      'A1',
    );
    expect(
      resolveAssetWordRepoPhraseCardLevel(itemCefr: 'B1'),
      'B1',
    );
  });

  test('stored session level is used only when the item has no CEFR', () {
    expect(
      resolvePhraseCardCefr(itemCefr: null, sessionLevel: 'B1'),
      'B1',
    );
    expect(
      resolveAssetWordRepoPhraseCardLevel(
        itemCefr: '',
        sessionLevel: 'B1',
      ),
      'B1',
    );
    expect(
      resolveAssetWordRepoPhraseCardLevel(
        itemCefr: 'A1',
        sessionLevel: 'B1',
      ),
      'A1',
    );
  });

  test('UI omits unlabeled CEFR and does not leave a dangling separator', () {
    expect(displayedGameContentCefr(null), isNull);
    expect(displayedGameContentCefr(''), isNull);
    expect(displayedGameContentCefr('   '), isNull);
    expect(displayedGameContentCefr('A1'), 'A1');
    expect(displayedGameContentCefr('B1'), 'B1');

    expect(joinDisplayedGameContentLabels(<Object?>['Hausa', null]), 'Hausa');
    expect(joinDisplayedGameContentLabels(<Object?>['Hausa', '']), 'Hausa');
    expect(joinDisplayedGameContentLabels(<Object?>[null, 'A1']), 'A1');
    expect(
      joinDisplayedGameContentLabels(<Object?>['Hausa', 'B1']),
      'Hausa · B1',
    );
    expect(
      joinDisplayedGameContentLabels(<Object?>['Hausa', null]),
      isNot(contains('·')),
    );
  });

  test('game content loaders no longer invent A1 for missing CEFR', () {
    final models = File('lib/models/game/game_content_models.dart')
        .readAsStringSync();
    final assetRepo =
        File('lib/features/games/providers/game_provider_asset_repo.dart')
            .readAsStringSync();

    expect(models.contains("json['cefr'] as String? ?? 'A1'"), isFalse);
    expect(assetRepo.contains("item['cefr'] ?? level ?? 'A1'"), isFalse);
    expect(assetRepo.contains('resolveAssetWordRepoPhraseCardLevel'), isTrue);
  });
}
