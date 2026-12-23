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

void _expectUnlabeled(ChapterStory story) {
  expect(story.language, isEmpty);
  expect(story.languages, isEmpty);
  expect(story.language, isNot('English'));
  expect(story.language, isNot('english'));
  expect(story.language, isNot('Yoruba'));
  expect(story.language, isNot('yoruba'));
  expect(story.language, isNot('yo'));
  expect(story.language, isNot('Swahili'));
  expect(story.language, isNot('swahili'));
  expect(story.language, isNot('General'));
  expect(story.language, isNot('Learner'));
  expect(story.language, isNot('User'));
  expect(story.language, isNot('pending'));
  expect(story.language, isNot('0'));
}

QuestChapter _liveChapter(String id) {
  return QuestDefinitions.getGreatJourneyChapters().firstWhere(
    (QuestChapter chapter) => chapter.id == id,
  );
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
    _expectUnlabeled(missing);

    final ChapterStory nullLanguage = await _generate(
      chapter: _chapter(metadata: <String, dynamic>{'language': null}),
      targetLanguage: 'English',
    );
    _expectUnlabeled(nullLanguage);

    final ChapterStory blank = await _generate(
      chapter: _chapter(metadata: <String, dynamic>{'language': ''}),
      targetLanguage: 'yoruba',
    );
    _expectUnlabeled(blank);

    final ChapterStory whitespace = await _generate(
      chapter: _chapter(metadata: <String, dynamic>{'language': '   '}),
      targetLanguage: 'yo',
    );
    _expectUnlabeled(whitespace);
  });

  test('stored yoruba, yo, hausa, or English still loads', () async {
    Future<void> expectStored(String stored) async {
      expect(storedPolieChapterLanguage(stored), stored);
      final ChapterStory story = await _generate(
        chapter: _chapter(metadata: <String, dynamic>{'language': stored}),
        targetLanguage: 'hausa',
      );
      expect(story.language, stored);
      expect(story.languages, <String>[stored]);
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
    _expectUnlabeled(unreadable);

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
      _expectUnlabeled(missingTarget);
      expect(fixture.lastSourceLanguage, 'English');
      expect(fixture.lastTargetLanguage, '   ');

      final ChapterStory storedChapter = await _generate(
        chapter: _chapter(metadata: <String, dynamic>{'language': 'hausa'}),
        targetLanguage: '',
        fixture: _PolieStoryFixture(throwOnStream: true),
      );
      expect(storedChapter.language, 'hausa');
      expect(storedChapter.languages, <String>['hausa']);
    },
  );

  test('live Great Journey chapters load stored metadata languages', () async {
    final ChapterStory nile = await _generate(
      chapter: _liveChapter('nile_awakening'),
      targetLanguage: 'hausa',
    );
    expect(nile.languages, <String>['Egyptian Arabic', 'Sudanese Arabic']);
    expect(nile.language, contains('Egyptian Arabic'));
    expect(nile.language, contains('Sudanese Arabic'));
    expect(nile.language, isNot('Egyptian Arabic'));
    expect(nile.language, isNot('Sudanese Arabic'));
    expect(nile.language, isNot('English'));
    expect(nile.languages, isNot(<String>['Egyptian Arabic']));
    expect(nile.languages, isNot(<String>['Sudanese Arabic']));

    final ChapterStory savannah = await _generate(
      chapter: _liveChapter('savannah_secrets'),
      targetLanguage: 'yoruba',
    );
    expect(savannah.languages, <String>['Swahili']);
    expect(savannah.language, 'Swahili');
    expect(savannah.language, isNot('swahili'));
    expect(savannah.language, isNot('English'));

    final ChapterStory yorubaOracle = await _generate(
      chapter: _liveChapter('yoruba_oracle'),
      targetLanguage: 'hausa',
    );
    expect(yorubaOracle.languages, <String>['Yoruba']);
    expect(yorubaOracle.language, 'Yoruba');
    expect(yorubaOracle.language, isNot('yo'));
    expect(yorubaOracle.language, isNot('English'));
  });

  test('missing languages list and blank list entries stay unlabeled', () async {
    final ChapterStory missingList = await _generate(
      chapter: _chapter(metadata: <String, dynamic>{'region': 'West Africa'}),
      targetLanguage: 'hausa',
    );
    _expectUnlabeled(missingList);

    final ChapterStory emptyList = await _generate(
      chapter: _chapter(metadata: <String, dynamic>{'languages': <String>[]}),
      targetLanguage: 'English',
    );
    _expectUnlabeled(emptyList);

    final ChapterStory blankEntries = await _generate(
      chapter: _chapter(
        metadata: <String, dynamic>{
          'languages': <Object?>['', '   ', null],
        },
      ),
      targetLanguage: 'yo',
    );
    _expectUnlabeled(blankEntries);

    final ChapterStory mixedBlank = await _generate(
      chapter: _chapter(
        metadata: <String, dynamic>{
          'languages': <Object?>['', 'hausa', '  '],
        },
      ),
      targetLanguage: 'English',
    );
    expect(mixedBlank.languages, <String>['hausa']);
    expect(mixedBlank.language, 'hausa');
  });

  test('stored languages list loads yoruba, yo, hausa, or English', () async {
    Future<void> expectStoredList(String stored) async {
      final ChapterStory story = await _generate(
        chapter: _chapter(
          metadata: <String, dynamic>{
            'languages': <String>[stored],
          },
        ),
        targetLanguage: 'Swahili',
      );
      expect(story.language, stored);
      expect(story.languages, <String>[stored]);
    }

    await expectStoredList('yoruba');
    await expectStoredList('yo');
    await expectStoredList('hausa');
    await expectStoredList('English');
  });
}
