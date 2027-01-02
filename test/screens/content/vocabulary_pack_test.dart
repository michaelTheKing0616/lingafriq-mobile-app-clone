import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/design/tone_lens/tone_contour.dart';
import 'package:lingafriq/design/tone_lens/tone_lens.dart';
import 'package:lingafriq/design/word_card/word_card.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/models/verified_lexeme.dart';
import 'package:lingafriq/navigation/feature_directory.dart';
import 'package:lingafriq/screens/content/vocabulary_builder_screen.dart';
import 'package:lingafriq/screens/content/vocabulary_pack.dart';
import 'package:lingafriq/screens/learn/words_tab.dart';
import 'package:lingafriq/services/word_card_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/content_test_host.dart';
import '../../support/fake_content_http.dart';

const List<Map<String, Object>> _cards = <Map<String, Object>>[
  <String, Object>{
    'card_id': 'c1',
    'text': 'ilé',
    'gloss': 'house',
    'tags': <String>['family'],
    'audio_native_url': 'https://cdn.test/ile.mp3',
    'tone_pattern': <String>['M', 'H'],
  },
  <String, Object>{
    'card_id': 'c2',
    'text': 'bàbá',
    'gloss': 'father',
    'tags': <String>['family'],
  },
  <String, Object>{
    'card_id': 'c3',
    'text': 'Ilé',
    'gloss': 'home',
    'tags': <String>['family'],
  },
];

const Key _addAll = Key('vocab-add-all');
const Key _confirm = Key('vocab-add-all-confirm');
const Key _cancel = Key('vocab-add-all-cancel');
const Key _result = Key('vocab-add-all-result');

Future<void> _openPack(WidgetTester tester, Widget screen) async {
  setContentTestSurface(tester);
  await tester.pumpWidget(contentTestHost(screen));
  await waitForContent(tester, find.text('Family'));
  await tester.tap(find.text('Family'));
  await flushContent(tester, rounds: 3);
}

Future<WordCardTone> _noTone(String language, String word) async =>
    const WordCardTone.unverified();

VerifiedLexeme _lexeme(String status) =>
    VerifiedLexeme.fromApiJson(<String, dynamic>{
      'id': 'yo.lex.ile.1',
      'label': status,
      'lemma': 'ilé',
      'tone_pattern': <String>['M', 'H'],
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeContentHttp http;
  HttpOverrides? previous;

  late MemoryVocabularyStore store;

  setUpAll(silenceContentAudio);

  VocabularyBuilderScreen screen({PackAudioPlayer? play}) =>
      VocabularyBuilderScreen(
        language: 'yoruba',
        playAudio: play,
        lookupTone: _noTone,
        store: store,
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    store = MemoryVocabularyStore();
    previous = HttpOverrides.current;
    http = FakeContentHttp()
      ..respond = (Uri uri) => uri.path.contains('/phrase-cards')
          ? <String, Object>{'cards': _cards}
          : <String, Object>{};
    HttpOverrides.global = http;
  });

  tearDown(() => HttpOverrides.global = previous);

  test('vocabulary builder is open in the All features directory', () {
    final FeatureEntry entry = FeatureDirectory.shipped().entries.firstWhere(
      (FeatureEntry e) => e.routeKey == 'vocabulary-builder',
    );
    expect(entry.locked, isFalse);
  });

  test('only a checked lexicon row with the same spelling gives a tone', () {
    expect(
      packToneFromLexeme(_lexeme('expert_reviewed'), 'Ilé').unverified,
      isFalse,
    );
    expect(packToneFromLexeme(_lexeme('beta'), 'ilé').unverified, isTrue);
    expect(
      packToneFromLexeme(_lexeme('expert_reviewed'), 'ile').unverified,
      isTrue,
    );
    expect(packToneFromCard(<String, dynamic>{}), isNull);
    expect(
      packToneFromCard(<String, dynamic>{
        'tone_pattern': <String>['?'],
      })!.unverified,
      isTrue,
    );
  });

  testWidgets('tapping a pack word plays native audio with its Tone Lens', (
    WidgetTester tester,
  ) async {
    final List<String> played = <String>[];
    await _openPack(
      tester,
      screen(play: (String url) async => played.add(url)),
    );
    await tester.tap(find.byKey(const Key('vocab-word-c1')));
    await flushContent(tester, rounds: 2);

    final ToneLens lens = tester.widget<ToneLens>(find.byType(ToneLens));
    expect(lens.word, 'ilé');
    expect(lens.contours, <ToneContourKind>[
      ToneContourKind.mid,
      ToneContourKind.high,
    ]);
    expect(lens.unverified, isFalse);
    expect(played, <String>['https://cdn.test/ile.mp3']);
    expect(find.text('Tone: mid, high'), findsOneWidget);
    await closeContent(tester);
  });

  testWidgets('a word without tone data shows the unchecked lens', (
    WidgetTester tester,
  ) async {
    await _openPack(tester, screen());
    await tester.tap(find.byKey(const Key('vocab-word-c2')));
    await flushContent(tester, rounds: 4);

    final ToneLens lens = tester.widget<ToneLens>(find.byType(ToneLens));
    expect(lens.unverified, isTrue);
    expect(lens.contours, isEmpty);
    expect(
      find.text('Native audio is not available for this word.'),
      findsOneWidget,
    );
    await closeContent(tester);
  });

  testWidgets('add all queues each word once and keeps earlier progress', (
    WidgetTester tester,
  ) async {
    store.rows['older'] = LocalVocabulary(
      id: 'older',
      word: 'bàbá',
      translation: 'dad',
      language: 'yo',
      interval: 6,
      repetitions: 2,
    );
    await _openPack(tester, screen());

    await tester.tap(find.byKey(_addAll));
    await flushContent(tester);
    await tester.tap(find.byKey(_cancel));
    await flushContent(tester, rounds: 2);
    expect(store.rows.length, 1);

    for (var round = 0; round < 2; round++) {
      await tester.tap(find.byKey(_addAll));
      await flushContent(tester);
      await tester.tap(find.byKey(_confirm));
      await flushContent(tester, rounds: 4);
      await waitForContent(tester, find.byKey(_result));
    }

    final List<LocalVocabulary> due = store.getWordsDueForReview('yoruba');
    expect(due, hasLength(2));
    expect(store.getVocabulary('older')!.interval, 6);
    final LocalVocabulary added = due.firstWhere((w) => w.word == 'ilé');
    expect(added.translation, 'house');
    expect(added.audioPath, 'https://cdn.test/ile.mp3');
    expect(
      find.text('These words are already in your review.'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('vocab-open-review')));
    await flushContent(tester, rounds: 2);
    expect(find.byType(WordsTab), findsOneWidget);
    await closeContent(tester);
  });

  testWidgets('holding a word opens its word card and saves it once', (
    WidgetTester tester,
  ) async {
    await _openPack(tester, screen());
    for (var round = 0; round < 2; round++) {
      await tester.longPress(find.byKey(const Key('vocab-word-c1')));
      await flushContent(tester, rounds: 2);
      expect(find.byKey(WordCard.meaningKey), findsOneWidget);
      await tester.tap(find.byKey(WordCard.saveKey));
      await waitForContent(tester, find.byKey(WordCard.savedKey));
      await tester.tap(find.byKey(WordCard.closeKey));
      await flushContent(tester, rounds: 2);
    }
    expect(store.rows.length, 1);
    await closeContent(tester);
  });

  testWidgets('a failed save says so and offers no review link', (
    WidgetTester tester,
  ) async {
    store.fails = true;
    await _openPack(tester, screen());
    await tester.tap(find.byKey(_addAll));
    await flushContent(tester);
    await tester.tap(find.byKey(_confirm));
    await flushContent(tester);
    expect(
      find.text('We could not add these words. Try again in a moment.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('vocab-open-review')), findsNothing);
    await closeContent(tester);
  });

  testWidgets('the pack fits a phone at 200% text in dark mode', (
    WidgetTester tester,
  ) async {
    setContentTestSurface(tester, const Size(360, 740));
    await tester.pumpWidget(
      contentTestHost(
        Scaffold(
          body: VocabularyPackView(
            words: const <PackWord>[
              PackWord(
                id: 'c1',
                word: 'ilé',
                meaning: 'house',
                language: 'yoruba',
                tone: WordCardTone.checked(
                  contours: <ToneContourKind>[
                    ToneContourKind.mid,
                    ToneContourKind.high,
                  ],
                  validatedAudio: false,
                ),
              ),
            ],
            playAudio: (String url) async {},
          ),
        ),
        brightness: Brightness.dark,
        textScale: 2,
      ),
    );
    await tester.tap(find.byKey(_addAll));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(_cancel));
    await tester.tap(find.byKey(_cancel));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('vocab-word-c1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('vocab-word-c1')));
    await tester.pumpAndSettle();
    expect(find.byType(ToneLens), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
