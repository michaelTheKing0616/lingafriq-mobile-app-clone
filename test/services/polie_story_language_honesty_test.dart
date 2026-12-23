import 'dart:collection';

import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/models/quest_model.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
import 'package:lingafriq/services/gamification/polie_story_generator.dart';

const String _generatedStory = '''
STORY:
A stored chapter story.

VOCABULARY:
- hello - greeting - Hello there

CULTURAL NOTES:
- Stored note
''';

class _PolieStoryFixture extends GroqChatProvider {
  _PolieStoryFixture({this.throwOnStream = false});

  final bool throwOnStream;
  String? lastSourceLanguage;
  String? lastTargetLanguage;

  @override
  Future<void> setMode(PolieMode mode) async {}

  @override
  Future<void> setLanguageDirection(
    String sourceLanguage,
    String targetLanguage,
  ) async {
    lastSourceLanguage = sourceLanguage;
    lastTargetLanguage = targetLanguage;
  }

  @override
  Stream<String> sendMessageStream(
    String userMessage, {
    String? systemPromptOverride,
  }) async* {
    if (throwOnStream) {
      throw StateError('story stream failed');
    }
    yield _generatedStory;
  }
}

class _UnreadableLanguageMetadata extends MapBase<String, dynamic> {
  @override
  dynamic operator [](Object? key) {
    throw StateError('chapter language unreadable');
  }

  @override
  void operator []=(String key, dynamic value) {}

  @override
  void clear() {}

  @override
  Iterable<String> get keys => const <String>[];

  @override
  dynamic remove(Object? key) => null;
}

QuestChapter _chapter({Map<String, dynamic>? metadata}) {
  return QuestChapter(
    id: 'chapter-1',
    title: 'Stored chapter',
    description: 'A stored chapter description',
    icon: 'story',
    chapterNumber: 1,
    lessons: const <QuestLesson>[],
    metadata: metadata,
  );
}

void _expectUnlabeled(String language) {
  expect(language, isEmpty);
  expect(language, isNot('English'));
  expect(language, isNot('english'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('swahili'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
}

Future<ChapterStory> _generate({
  required QuestChapter chapter,
  required String targetLanguage,
  _PolieStoryFixture? fixture,
}) {
  return PolieStoryGenerator(
    fixture ?? _PolieStoryFixture(),
  ).generateChapterStory(
    chapter: chapter,
    targetLanguage: targetLanguage,
  );
}

void main() {
  test('missing stored chapter language helper stays empty', () {
    expect(storedPolieChapterLanguage(null), isEmpty);
    expect(storedPolieChapterLanguage(''), isEmpty);
    expect(storedPolieChapterLanguage('   '), isEmpty);
    expect(storedPolieChapterStoryLanguage(_chapter()), isEmpty);
    expect(
      storedPolieChapterStoryLanguage(_chapter(metadata: <String, dynamic>{})),
      isEmpty,
    );
    expect(
      storedPolieChapterStoryLanguage(
        _chapter(metadata: <String, dynamic>{'language': null}),
      ),
      isEmpty,
    );
    expect(
      storedPolieChapterStoryLanguage(
        _chapter(metadata: <String, dynamic>{'language': '   '}),
      ),
      isEmpty,
    );
  });

  test('missing, null, or blank chapter language stays empty', () async {
    final ChapterStory missing = await _generate(
      chapter: _chapter(),
      targetLanguage: 'hausa',
    );
    _expectUnlabeled(missing.language);

    final ChapterStory nullLanguage = await _generate(
      chapter: _chapter(metadata: <String, dynamic>{'language': null}),
      targetLanguage: 'English',
    );
    _expectUnlabeled(nullLanguage.language);

    final ChapterStory blank = await _generate(
      chapter: _chapter(metadata: <String, dynamic>{'language': ''}),
      targetLanguage: 'yoruba',
    );
    _expectUnlabeled(blank.language);

    final ChapterStory whitespace = await _generate(
      chapter: _chapter(metadata: <String, dynamic>{'language': '   '}),
      targetLanguage: 'yo',
    );
    _expectUnlabeled(whitespace.language);
  });

  test('stored yoruba, yo, hausa, or English still loads', () async {
    Future<void> expectStored(String stored) async {
      expect(storedPolieChapterLanguage(stored), stored);
      final ChapterStory story = await _generate(
        chapter: _chapter(metadata: <String, dynamic>{'language': stored}),
        targetLanguage: 'hausa',
      );
      expect(story.language, stored);
    }

    await expectStored('yoruba');
    await expectStored('yo');
    await expectStored('hausa');
    await expectStored('English');
  });

  test('parse failure does not invent English, Yoruba, or yo', () async {
    final ChapterStory unreadable = await _generate(
      chapter: _chapter(metadata: _UnreadableLanguageMetadata()),
      targetLanguage: 'hausa',
    );
    _expectUnlabeled(unreadable.language);

    expect(
      storedPolieChapterStoryLanguage(
        _chapter(metadata: <String, dynamic>{'language': 'yoruba'}),
      ),
      'yoruba',
    );
    expect(
      storedPolieChapterStoryLanguage(
        _chapter(metadata: _UnreadableLanguageMetadata()),
      ),
      isEmpty,
    );
  });

  test(
    'missing target language on generate failure stays empty and does not become English or Yoruba',
    () async {
      final _PolieStoryFixture fixture = _PolieStoryFixture(throwOnStream: true);
      final ChapterStory missingTarget = await _generate(
        chapter: _chapter(),
        targetLanguage: '   ',
        fixture: fixture,
      );
      _expectUnlabeled(missingTarget.language);
      expect(fixture.lastSourceLanguage, 'English');
      expect(fixture.lastTargetLanguage, '   ');

      final ChapterStory storedChapter = await _generate(
        chapter: _chapter(metadata: <String, dynamic>{'language': 'hausa'}),
        targetLanguage: '',
        fixture: _PolieStoryFixture(throwOnStream: true),
      );
      expect(storedChapter.language, 'hausa');
    },
  );
}
