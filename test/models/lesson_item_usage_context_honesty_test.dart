import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/lesson_item_model.dart';
import 'package:lingafriq/screens/practice/practice_lesson.dart';

const String _modelPath = 'lib/models/lesson_item_model.dart';

Map<String, dynamic> _payload({
  Object? usageContext,
  bool includeUsageContext = false,
}) {
  return <String, dynamic>{
    'id': 'item-1',
    'language': 'Yoruba',
    'language_code': 'yo',
    'level': 'A1',
    'category': 'greeting',
    'type': 'vocabulary',
    'text': 'bawo',
    'translation': 'hello',
    'difficulty': 0.4,
    'quality_score': 1,
    if (includeUsageContext) 'usage_context': usageContext,
  };
}

LessonItem _constructed({String? usageContext}) {
  return LessonItem(
    id: 'item-1',
    language: 'Yoruba',
    languageCode: 'yo',
    level: 'A1',
    category: 'greeting',
    type: 'vocabulary',
    text: 'bawo',
    translation: 'hello',
    difficulty: 0.4,
    qualityScore: 1,
    usageContext: usageContext ?? '',
  );
}

void _expectUnlabeled(String usageContext) {
  expect(usageContext, isEmpty);
  expect(usageContext, isNot('general'));
  expect(usageContext, isNot('General'));
  expect(usageContext, isNot('pending'));
  expect(usageContext, isNot('Classroom'));
  expect(usageContext, isNot('Learner'));
  expect(usageContext, isNot('User'));
  expect(usageContext, isNot('Unknown'));
}

void main() {
  test('missing, null, or blank usage_context stays unlabeled', () {
    _expectUnlabeled(LessonItem.fromJson(_payload()).usageContext);
    _expectUnlabeled(
      LessonItem.fromJson(_payload(includeUsageContext: true)).usageContext,
    );
    _expectUnlabeled(
      LessonItem.fromJson(
        _payload(usageContext: '', includeUsageContext: true),
      ).usageContext,
    );
    _expectUnlabeled(
      LessonItem.fromJson(
        _payload(usageContext: '   ', includeUsageContext: true),
      ).usageContext,
    );
    _expectUnlabeled(storedLessonItemUsageContext(null));
    _expectUnlabeled(storedLessonItemUsageContext(''));
    _expectUnlabeled(storedLessonItemUsageContext('   '));
  });

  test('stored usage context still loads as that stored value', () {
    expect(
      LessonItem.fromJson(
        _payload(usageContext: 'formal', includeUsageContext: true),
      ).usageContext,
      'formal',
    );
    expect(
      LessonItem.fromJson(
        _payload(usageContext: 'informal', includeUsageContext: true),
      ).usageContext,
      'informal',
    );
    expect(
      LessonItem.fromJson(
        _payload(usageContext: 'general', includeUsageContext: true),
      ).usageContext,
      'general',
    );
    expect(storedLessonItemUsageContext('formal'), 'formal');
  });

  test('LessonItem construction without usageContext stays unlabeled', () {
    final LessonItem omitted = LessonItem(
      id: 'item-1',
      language: 'Yoruba',
      languageCode: 'yo',
      level: 'A1',
      category: 'greeting',
      type: 'vocabulary',
      text: 'bawo',
      translation: 'hello',
      difficulty: 0.4,
      qualityScore: 1,
    );
    _expectUnlabeled(omitted.usageContext);
    expect(omitted.toJson()['usage_context'], isNot('general'));
    expect(omitted.toJson()['usage_context'], isNot('General'));

    _expectUnlabeled(_constructed(usageContext: '').usageContext);
    _expectUnlabeled(_constructed(usageContext: '   ').usageContext);
    _expectUnlabeled(practiceLessonFromRoute(null).usageContext);
  });

  test(
    'lesson item source does not invent general for missing usage context',
    () {
      final String source = File(_modelPath).readAsStringSync();
      expect(source, isNot(contains("?? 'general'")));
      expect(source, isNot(contains('?? "general"')));
      expect(source, isNot(contains("?? 'General'")));
      expect(source, isNot(contains("= 'general'")));
      expect(source, isNot(contains('= "general"')));
      expect(source, contains('storedLessonItemUsageContext'));
    },
  );
}
