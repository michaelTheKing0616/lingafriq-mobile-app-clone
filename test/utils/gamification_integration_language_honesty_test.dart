import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/utils/gamification_integration.dart';

void _expectUnlabeled(String? language) {
  expect(language, isNull);
  expect(language, isNot('en'));
  expect(language, isNot('English'));
  expect(language, isNot('yo'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('swahili'));
  expect(language, isNot('Unknown'));
  expect(language, isNot('A1'));
  expect(language, isNot('beginner'));
}

void main() {
  test('missing, null, or blank currentLanguage stays unlabeled', () {
    _expectUnlabeled(learnerActivityLanguage(null));
    _expectUnlabeled(learnerActivityLanguage(''));
    _expectUnlabeled(learnerActivityLanguage('   '));
    _expectUnlabeled(learnerActivityLanguage('\t'));
  });

  test('stored currentLanguage is kept, including en and hausa', () {
    expect(learnerActivityLanguage('en'), 'en');
    expect(learnerActivityLanguage('hausa'), 'hausa');
    expect(learnerActivityLanguage('yoruba'), 'yoruba');
  });

  test('lesson activity does not invent English when language is missing', () {
    final source =
        File('lib/utils/gamification_integration.dart').readAsStringSync();
    expect(source, isNot(contains("currentLanguage ?? 'en'")));
    expect(source, contains('learnerActivityLanguage(gamification.currentLanguage)'));
    expect(
      source,
      contains('if (user != null && language != null)'),
    );
  });
}
