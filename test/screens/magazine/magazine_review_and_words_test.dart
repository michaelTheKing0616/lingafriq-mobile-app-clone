import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/magazine/culture_magazine_enhanced_features.dart';
import 'package:lingafriq/screens/magazine/magazine_article_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/content_test_host.dart';
import '../../support/fake_api_adapter.dart';

const Key _label = Key('magazine-review-label');
const Key _save = Key('magazine-save-ọjà');

Map<String, dynamic> _article([Map<String, dynamic> extra = const {}]) =>
    <String, dynamic>{
      '_id': 'a1',
      'title': 'Market day',
      'content': 'People meet at the market.',
      'language': 'yoruba',
      'vocabulary': <Map<String, dynamic>>[
        <String, dynamic>{'word': 'ọjà', 'meaning': 'market'},
      ],
      ...extra,
    };

Future<void> _open(WidgetTester tester, Widget screen) async {
  setContentTestSurface(tester);
  await tester.pumpWidget(contentTestHost(screen));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  late FakeApiAdapter api;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    api = FakeApiAdapter.bind();
  });

  testWidgets('an AI-assisted draft is labelled above the body', (
    tester,
  ) async {
    await _open(
      tester,
      ArticleDetailEnhanced(
        article: _article(<String, dynamic>{
          'provenance': <String, dynamic>{'ai_assisted': true},
          'label': 'beta',
        }),
      ),
    );
    expect(find.text('AI draft, not checked yet'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(_label)).dy,
      lessThan(tester.getTopLeft(find.text('People meet at the market.')).dy),
    );
    await closeContent(tester);
  });

  testWidgets('a checked AI-assisted article says so', (tester) async {
    await _open(
      tester,
      ArticleDetailEnhanced(
        article: _article(<String, dynamic>{
          'ai_assisted': true,
          'review_status': 'expert_reviewed',
        }),
      ),
    );
    expect(find.text('Written with AI, checked by a reviewer'), findsOneWidget);
    await closeContent(tester);
  });

  testWidgets('an article with no AI marker has no label', (tester) async {
    await _open(tester, ArticleDetailEnhanced(article: _article()));
    expect(find.byKey(_label), findsNothing);
    await closeContent(tester);
  });

  test('only a clear approval counts as reviewed', () {
    MagazineAiReview of(Map<String, dynamic> extra) => magazineAiReview(
      _article(<String, dynamic>{'ai_generated': true, ...extra}),
    );
    expect(of(<String, dynamic>{}), MagazineAiReview.draft);
    expect(
      of(<String, dynamic>{'review_status': 'in_review'}),
      MagazineAiReview.inReview,
    );
    expect(
      of(<String, dynamic>{'label': 'beta', 'human_reviewed': true}),
      MagazineAiReview.draft,
    );
    expect(
      of(<String, dynamic>{
        'review': <String, dynamic>{
          'reviewers': <Map<String, dynamic>>[
            <String, dynamic>{'approved': true},
          ],
        },
      }),
      MagazineAiReview.reviewed,
    );
    expect(
      magazineAiReview(_article(<String, dynamic>{'label': 'beta'})),
      MagazineAiReview.none,
    );
  });

  test('words from an English article go to the study language', () {
    const MagazineWord word = MagazineWord(word: 'ọjà', meaning: 'market');
    String? of(String? article, String? learner) => magazineWordLanguage(
      word: word,
      articleLanguage: article,
      learnerLanguage: learner,
    );
    expect(of('english', 'yoruba'), 'yoruba');
    expect(of('hausa', 'yoruba'), 'hausa');
    expect(of(null, ' '), isNull);
  });

  testWidgets('a word can be saved without any AI call', (tester) async {
    final MemoryVocabularyStore store = MemoryVocabularyStore();
    await _open(
      tester,
      ArticleDetailEnhanced(article: _article(), store: store),
    );
    await tester.tap(find.text('Vocabulary'));
    await tester.pump();
    expect(find.byKey(_save), findsOneWidget);
    await tester.tap(find.byKey(_save));
    await tester.pump();
    expect(find.text('Saved to My Words'), findsOneWidget);
    expect(store.rows.values.single.word, 'ọjà');
    expect(store.rows.values.single.translation, 'market');
    expect(store.rows.values.single.language, 'yoruba');
    expect(find.byKey(const Key('magazine-open-my-words')), findsOneWidget);
    for (final request in api.requests) {
      expect(request.uri.host, 'api.test');
      expect(request.method, 'GET');
    }
    await closeContent(tester);
  });

  testWidgets('a failed save is reported and can be retried', (tester) async {
    final MemoryVocabularyStore store = MemoryVocabularyStore()..fails = true;
    setContentTestSurface(tester, const Size(360, 740));
    await tester.pumpWidget(
      contentTestHost(
        Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                const MagazineReviewLabel(review: MagazineAiReview.draft),
                MagazineWordsPanel(article: _article(), store: store),
              ],
            ),
          ),
        ),
        brightness: Brightness.dark,
        textScale: 2,
      ),
    );
    await tester.pump();
    await tester.ensureVisible(find.byKey(_save));
    await tester.pump();
    await tester.tap(find.byKey(_save));
    await tester.pump();
    expect(
      find.text('We could not save this word. Try again in a moment.'),
      findsOneWidget,
    );
    store.fails = false;
    await tester.tap(find.byKey(_save));
    await tester.pump();
    expect(find.text('Saved to My Words'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('magazine code has no client AI calls', () {
    for (final FileSystemEntity file in Directory(
      'lib/screens/magazine',
    ).listSync()) {
      final String source = File(file.path).readAsStringSync().toLowerCase();
      expect(source, isNot(contains('groq')), reason: file.path);
      expect(source, isNot(contains('openai')), reason: file.path);
    }
  });
}
