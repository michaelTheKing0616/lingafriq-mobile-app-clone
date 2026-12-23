import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/historical_personality_enhanced_model.dart';
import 'package:lingafriq/services/historical_personality_enhanced_service.dart';

EnhancedHistoricalPersonality _personality({
  String? birthDate,
  bool includeBirthDate = true,
}) {
  return EnhancedHistoricalPersonality(
    id: 'personality-honesty-1',
    name: 'Stored Name',
    birthDate: includeBirthDate ? birthDate : null,
    country: 'Stored Country',
    language: 'hausa',
    biography: 'Stored biography',
    achievements: const <String>['Stored achievement'],
    traits: const <String>[],
    speechPatterns: const <String, dynamic>{},
    knowledgeTopics: const <String>[],
    culturalContext: const <String, dynamic>{},
  );
}

List<Map<String, dynamic>> _questions(Map<String, dynamic> quiz) {
  final Object? raw = quiz['questions'];
  expect(raw, isA<List<dynamic>>());
  return (raw as List<dynamic>)
      .map((Object? item) => Map<String, dynamic>.from(item as Map))
      .toList();
}

void _expectNoBirthDateQuestion(Map<String, dynamic> quiz) {
  final List<Map<String, dynamic>> questions = _questions(quiz);
  expect(
    questions.any(
      (Map<String, dynamic> question) =>
          (question['question'] as String).contains('born'),
    ),
    isFalse,
  );
  for (final Map<String, dynamic> question in questions) {
    final Object? options = question['options'];
    expect(options, isA<List<dynamic>>());
    expect(options, isNot(contains('Unknown')));
    expect(options, isNot(contains('unknown')));
  }
  expect(jsonEncode(quiz), isNot(contains('Unknown')));
}

void _expectAchievementsQuestion(Map<String, dynamic> quiz) {
  final List<Map<String, dynamic>> questions = _questions(quiz);
  expect(
    questions.any(
      (Map<String, dynamic> question) =>
          question['question'] == 'What is Stored Name known for?',
    ),
    isTrue,
  );
  final Map<String, dynamic> achievementsQuestion = questions.firstWhere(
    (Map<String, dynamic> question) =>
        question['question'] == 'What is Stored Name known for?',
  );
  expect(achievementsQuestion['options'], contains('Stored achievement'));
  expect(achievementsQuestion['correct'], 0);
}

void main() {
  test('service source does not invent Unknown for a missing birth date', () {
    final String source = File(
      'lib/services/historical_personality_enhanced_service.dart',
    ).readAsStringSync();

    expect(source, isNot(contains("?? 'Unknown'")));
    expect(source, isNot(contains('?? "Unknown"')));
    expect(source, isNot(contains("birthDate ?? 'Unknown'")));
    expect(source, contains('storedHistoricalPersonalityBirthDate'));
    expect(source, contains('generateHistoricalPersonalityQuiz'));
  });

  test('missing, null, or blank birth date stays unlabeled', () {
    expect(storedHistoricalPersonalityBirthDate(null), isNull);
    expect(storedHistoricalPersonalityBirthDate(''), isNull);
    expect(storedHistoricalPersonalityBirthDate('   '), isNull);
    expect(storedHistoricalPersonalityBirthDate(null), isNot('Unknown'));
    expect(storedHistoricalPersonalityBirthDate(''), isNot('Unknown'));
    expect(storedHistoricalPersonalityBirthDate('   '), isNot('Unknown'));
  });

  test('stored birth date is kept as stored', () {
    expect(storedHistoricalPersonalityBirthDate('1868'), '1868');
    expect(storedHistoricalPersonalityBirthDate('  1868  '), '  1868  ');
    expect(storedHistoricalPersonalityBirthDate('Unknown'), 'Unknown');
  });

  test('missing birth date omits the birth-date question', () {
    final Map<String, dynamic> quiz = generateHistoricalPersonalityQuiz(
      _personality(includeBirthDate: false),
    );
    _expectNoBirthDateQuestion(quiz);
    _expectAchievementsQuestion(quiz);
  });

  test('null birth date omits the birth-date question', () {
    final Map<String, dynamic> quiz = generateHistoricalPersonalityQuiz(
      _personality(birthDate: null),
    );
    _expectNoBirthDateQuestion(quiz);
    _expectAchievementsQuestion(quiz);
  });

  test('blank birth date omits the birth-date question', () {
    final Map<String, dynamic> emptyQuiz = generateHistoricalPersonalityQuiz(
      _personality(birthDate: ''),
    );
    _expectNoBirthDateQuestion(emptyQuiz);
    _expectAchievementsQuestion(emptyQuiz);

    final Map<String, dynamic> blankQuiz = generateHistoricalPersonalityQuiz(
      _personality(birthDate: '   '),
    );
    _expectNoBirthDateQuestion(blankQuiz);
    _expectAchievementsQuestion(blankQuiz);
  });

  test('stored birth date still appears and is the correct option', () {
    final Map<String, dynamic> quiz = generateHistoricalPersonalityQuiz(
      _personality(birthDate: '1868'),
    );
    final List<Map<String, dynamic>> questions = _questions(quiz);
    final Map<String, dynamic> birthQuestion = questions.firstWhere(
      (Map<String, dynamic> question) =>
          question['question'] == 'When was Stored Name born?',
    );
    expect(birthQuestion['options'], contains('1868'));
    expect((birthQuestion['options'] as List<dynamic>).first, '1868');
    expect(birthQuestion['correct'], 0);
    expect(birthQuestion['options'], isNot(contains('Unknown')));
    _expectAchievementsQuestion(quiz);
  });
}
