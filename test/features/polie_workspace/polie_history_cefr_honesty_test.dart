import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_history_helpers.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models_core.dart';
import 'package:lingafriq/models/tutor_progress_model.dart';

const String _helperPath =
    'lib/features/polie_workspace/polie_workspace_history_helpers.dart';
const String _callerPath =
    'lib/features/polie_workspace/build_host/polie_workspace_host_handlers_2.dart';

const TutorFeedbackPayload _verdict = TutorFeedbackPayload(
  verdict: 'correct',
  score: 80,
  encouragement: 'Good',
  correction: '-',
  why: 'Clear answer',
  nativeSpeakerNote: null,
  nextStep: 'Continue',
  drill: 'Repeat',
);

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

TutorSessionResult _build({String? cefrLevel}) {
  return polieBuildTutorSessionResult(
    language: 'Hausa',
    answer: 'Sannu',
    verdict: _verdict,
    concept: 'Greetings',
    cefrLevel: cefrLevel,
  );
}

void main() {
  test('missing, null, or blank Polie tutor CEFR stays unlabeled', () {
    _expectUnlabeled(_build().cefrLevel);
    _expectUnlabeled(_build(cefrLevel: null).cefrLevel);
    _expectUnlabeled(_build(cefrLevel: '').cefrLevel);
    _expectUnlabeled(_build(cefrLevel: '   ').cefrLevel);

    expect(_build().toJson()['cefr_level'], isNot('A1'));
    _expectUnlabeled(_build().toJson()['cefr_level'] as String?);
  });

  test('stored A1 still loads on a Polie tutor session', () {
    expect(_build(cefrLevel: 'A1').cefrLevel, 'A1');
    expect(_build(cefrLevel: 'A1').toJson()['cefr_level'], 'A1');
  });

  test('stored B1 still loads on a Polie tutor session', () {
    expect(_build(cefrLevel: 'B1').cefrLevel, 'B1');
    expect(_build(cefrLevel: 'B1').toJson()['cefr_level'], 'B1');
  });

  test('Polie tutor session source does not invent A1 for a missing CEFR', () {
    final String helper = File(_helperPath).readAsStringSync();
    final String caller = File(_callerPath).readAsStringSync();

    expect(helper, isNot(contains("cefrLevel: 'A1'")));
    expect(helper, isNot(contains('cefrLevel: "A1"')));
    expect(helper, contains('storedTutorCefrLevel'));
    expect(caller, contains('readStoredProgress'));
    expect(caller, contains('cefrLevel: storedCefrLevel'));
    expect(caller, isNot(contains("cefrLevel: 'A1'")));
    expect(caller, isNot(contains("'Try again'")));
    expect(caller, isNot(contains("'Try Again'")));
  });
}
