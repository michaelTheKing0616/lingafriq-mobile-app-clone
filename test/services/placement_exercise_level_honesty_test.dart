import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/placement_question.dart';
import 'package:lingafriq/services/placement_test_service.dart';

const String _servicePath = 'lib/services/placement_test_service.dart';

void _expectUnlabeled(String? level) {
  expect(level, anyOf(isNull, isEmpty));
  expect(level, isNot('A1'));
  expect(level, isNot('A2'));
  expect(level, isNot('B1'));
  expect(level, isNot('pending'));
  expect(level, isNot('0'));
  expect(level, isNot('Classroom'));
  expect(level, isNot('Community classroom'));
  expect(level, isNot('General'));
  expect(level, isNot('Learner'));
  expect(level, isNot('User'));
  expect(level, isNot('Yoruba'));
  expect(level, isNot('yo'));
  expect(level, isNot('English'));
  expect(level, isNot('swahili'));
  expect(level, isNot('Participant'));
  expect(level, isNot('Unknown'));
}

Map<String, dynamic> _generatedExercise({
  Object? level,
  bool includeLevel = true,
}) {
  return <String, dynamic>{
    'type': 'vocab',
    'prompt': 'What does “Sannu” mean?',
    'options': <String>['Hello', 'Goodbye', 'Please'],
    'answer': 'Hello',
    if (includeLevel) 'level': level,
  };
}

PlacementQuestion _mapped({
  Object? level,
  bool includeLevel = true,
}) {
  final PlacementQuestion? question = placementQuestionFromGeneratedExercise(
    exercise: _generatedExercise(level: level, includeLevel: includeLevel),
    languageCode: 'hausa',
    counter: 0,
  );
  expect(question, isNotNull);
  return question!;
}

void main() {
  test('missing, null, or blank generated exercise level stays unlabeled', () {
    _expectUnlabeled(storedPlacementExerciseLevel(null));
    _expectUnlabeled(storedPlacementExerciseLevel(''));
    _expectUnlabeled(storedPlacementExerciseLevel('   '));

    _expectUnlabeled(_mapped(includeLevel: false).level);
    _expectUnlabeled(_mapped(level: null).level);
    _expectUnlabeled(_mapped(level: '').level);
    _expectUnlabeled(_mapped(level: '   ').level);
  });

  test('stored generated A1 still loads as A1', () {
    expect(storedPlacementExerciseLevel('A1'), 'A1');
    expect(storedPlacementExerciseLevel('  A1  '), 'A1');
    expect(_mapped(level: 'A1').level, 'A1');
  });

  test('stored generated B1 still loads as B1', () {
    expect(storedPlacementExerciseLevel('B1'), 'B1');
    expect(_mapped(level: 'B1').level, 'B1');
  });

  test('authored A1 placement questions keep stored A1', () {
    final List<PlacementQuestion> hausa =
        PlacementTestService.questionsForLanguage('hausa');
    expect(hausa, isNotEmpty);
    expect(hausa.first.level, 'A1');
    expect(
      hausa.where((PlacementQuestion question) => question.level == 'A1'),
      isNotEmpty,
    );
  });

  test('placement service source does not invent A1 for a missing exercise level',
      () {
    final String source = File(_servicePath).readAsStringSync();

    expect(source, isNot(contains("?? 'A1'")));
    expect(source, isNot(contains('?? "A1"')));
    expect(source, isNot(contains("ex['level']?.toString() ?? 'A1'")));
    expect(source, contains('storedPlacementExerciseLevel'));
    expect(source, contains('placementQuestionFromGeneratedExercise'));
  });
}
