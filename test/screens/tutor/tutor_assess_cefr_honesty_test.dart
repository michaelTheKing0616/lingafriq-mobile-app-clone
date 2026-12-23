import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/tutor/tutor_assess_mode_screen.dart';

const String _screenPath = 'lib/screens/tutor/tutor_assess_mode_screen.dart';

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

Map<String, dynamic> _requestData({String? knownCefrLevel}) {
  return tutorAssessCompletionRequestData(
    messages: <Map<String, String>>[
      <String, String>{'role': 'user', 'content': 'assess'},
    ],
    language: 'hausa',
    languageCode: 'ha',
    knownCefrLevel: knownCefrLevel,
  );
}

void main() {
  test('missing, null, or blank known CEFR stays unlabeled and is omitted', () {
    _expectUnlabeled(storedTutorAssessCefrLevel(null));
    _expectUnlabeled(storedTutorAssessCefrLevel(''));
    _expectUnlabeled(storedTutorAssessCefrLevel('   '));

    final Map<String, dynamic> missing = _requestData();
    expect(missing.containsKey('cefr'), isFalse);
    expect(missing['cefr'], isNot('A1'));

    final Map<String, dynamic> blank = _requestData(knownCefrLevel: '   ');
    expect(blank.containsKey('cefr'), isFalse);
    expect(blank['cefr'], isNot('A1'));
  });

  test('stored A1 still sends and displays A1', () {
    expect(storedTutorAssessCefrLevel('A1'), 'A1');
    expect(tutorAssessDisplayedProficiency('A1'), 'A1');

    final Map<String, dynamic> request = _requestData(knownCefrLevel: 'A1');
    expect(request['cefr'], 'A1');
  });

  test('missing, null, or blank result proficiency stays unlabeled', () {
    _expectUnlabeled(tutorAssessDisplayedProficiency(null));
    _expectUnlabeled(tutorAssessDisplayedProficiency(''));
    _expectUnlabeled(tutorAssessDisplayedProficiency('   '));
    _expectUnlabeled(
      tutorAssessDisplayedProficiency(
        <String, dynamic>{}['proficiencyLevel'],
      ),
    );
    expect(
      tutorAssessDisplayedProficiency(
        <String, dynamic>{'proficiencyLevel': null}['proficiencyLevel'],
      ),
      isNot('A1'),
    );
  });

  test('stored result B1 still displays B1', () {
    expect(storedTutorAssessCefrLevel('B1'), 'B1');
    expect(tutorAssessDisplayedProficiency('B1'), 'B1');
    expect(
      tutorAssessDisplayedProficiency(
        <String, dynamic>{'proficiencyLevel': 'B1'}['proficiencyLevel'],
      ),
      'B1',
    );

    final Map<String, dynamic> request = _requestData(knownCefrLevel: 'B1');
    expect(request['cefr'], 'B1');
  });

  test('tutor assess source does not invent A1 for a missing CEFR', () {
    final String source = File(_screenPath).readAsStringSync();

    expect(source, isNot(contains("?? 'A1'")));
    expect(source, isNot(contains('?? "A1"')));
    expect(source, isNot(contains("knownCefrLevel ?? 'A1'")));
    expect(source, isNot(contains("proficiencyLevel']?.toString() ?? 'A1'")));
    expect(source, contains('storedTutorAssessCefrLevel'));
    expect(source, contains('tutorAssessDisplayedProficiency'));
    expect(source, contains('tutorAssessCompletionRequestData'));
    expect(source, isNot(contains("'Try again'")));
    expect(source, isNot(contains("'Try Again'")));
  });
}
