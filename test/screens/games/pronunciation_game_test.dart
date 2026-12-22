import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/models/offline/local_vocabulary.dart';
import 'package:lingafriq/screens/games/pronunciation_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Language _hausa() {
  return Language(
    id: 1,
    total_score: 0,
    total_count: 0,
    completed: 0,
    name: 'Hausa',
    background: '',
    Inrtoduction: '',
    is_published: true,
    is_featured: false,
    level_language: 'beginner',
  );
}

LocalVocabulary _reviewedWord({
  required String id,
  required String word,
  required String translation,
  String? audioPath,
}) {
  return LocalVocabulary(
    id: id,
    word: word,
    translation: translation,
    language: 'Hausa',
    audioPath: audioPath,
    lastReviewedAt: DateTime.utc(2026, 1, 1),
    totalReviews: 1,
  );
}

PhraseCard _fallbackCard({
  List<String> tags = const ['universal-fallback'],
  String text = 'Sannu',
  String gloss = 'Hello',
}) {
  return PhraseCard(
    cardId: 'hausa_card_0',
    language: 'Hausa',
    text: text,
    ascii: text,
    gloss: gloss,
    level: 'A0',
    tags: tags,
    audioNativeUrl: 'https://cdn.example/sannu.mp3',
  );
}

PhraseCard _verifiedCard({String? audioNativeUrl}) {
  return PhraseCard(
    cardId: 'hausa_verified_1',
    language: 'Hausa',
    text: 'Ina kwana',
    ascii: 'Ina kwana',
    gloss: 'Good morning',
    level: 'A1',
    tags: const ['greeting'],
    audioNativeUrl: audioNativeUrl,
  );
}

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

void _expectNoStaticPool() {
  expect(find.text('Sannu'), findsNothing);
  expect(find.text('Hello'), findsNothing);
  expect(find.text('Na gode'), findsNothing);
  expect(find.text('Thank you'), findsNothing);
  expect(find.text('Ruwa'), findsNothing);
  expect(find.text('Bawo'), findsNothing);
}

void _expectNoNumericScore() {
  expect(find.textContaining('Score'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
  expect(find.textContaining('Points Earned'), findsNothing);
  expect(find.textContaining('+'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('fallback-tagged cards are excluded from Pronunciation Practice', () {
    final selected = selectPronunciationGameItems(
      due: const [],
      reviewed: const [],
      loadedCards: [
        _fallbackCard(),
        _fallbackCard(tags: const ['language-words'], text: 'Gida', gloss: 'House'),
        _verifiedCard(),
      ],
    );

    expect(selected, hasLength(1));
    expect(selected.single.target, 'Ina kwana');
    expect(pronunciationGameIsFallbackCard(_fallbackCard()), isTrue);
    expect(pronunciationGameHasRealRecording(null), isFalse);
  });

  testWidgets(
    'static and fallback pools are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          PronunciationGame(
            language: _hausa(),
            dueWordsResolver: (_) => const [],
            reviewedWordsResolver: (_) => const [],
            loadedCardsResolver: () => [
              _fallbackCard(),
              _fallbackCard(
                tags: const ['language-words'],
                text: 'Gida',
                gloss: 'House',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      _expectNoStaticPool();
      expect(find.text('Gida'), findsNothing);
      expect(find.text('House'), findsNothing);
      _expectNoNumericScore();
    },
  );

  testWidgets(
    'missing content shows empty or unavailable with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          PronunciationGame(
            language: _hausa(),
            dueWordsResolver: (_) {
              loads += 1;
              return const [];
            },
            reviewedWordsResolver: (_) => const [],
            loadedCardsResolver: () => [
              _fallbackCard(),
              _fallbackCard(
                tags: const ['language-words'],
                text: 'Gida',
                gloss: 'House',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(PronunciationGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoStaticPool();
      _expectNoNumericScore();

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(loads, greaterThan(1));
      expect(find.byKey(PronunciationGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    },
  );

  testWidgets(
    'missing audio is named without TTS',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var ttsOrPlayCalls = 0;
      await tester.pumpWidget(
        _host(
          PronunciationGame(
            language: _hausa(),
            dueWordsResolver: (_) => const [],
            reviewedWordsResolver: (_) => [
              _reviewedWord(
                id: '1',
                word: 'Ina kwana',
                translation: 'Good morning',
              ),
            ],
            loadedCardsResolver: () => const [],
            playWordAudio: (_) async {
              ttsOrPlayCalls += 1;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ina kwana'), findsOneWidget);
      expect(
        find.text(
          'This word has no real recording. Synthetic voice is not used.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(PronunciationGame.audioMissingKey), findsOneWidget);
      _expectNoNumericScore();

      await tester.tap(find.byKey(PronunciationGame.playAudioKey));
      await tester.pumpAndSettle();
      expect(ttsOrPlayCalls, 0);
      expect(
        find.text(
          'This word has no real recording. Synthetic voice is not used.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'reviewed play shows no numeric score',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          PronunciationGame(
            language: _hausa(),
            dueWordsResolver: (_) => [
              _reviewedWord(
                id: '1',
                word: 'Ina kwana',
                translation: 'Good morning',
                audioPath: 'https://cdn.example/ina-kwana.mp3',
              ),
            ],
            reviewedWordsResolver: (_) => const [],
            loadedCardsResolver: () => [_fallbackCard()],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Ina kwana'), findsOneWidget);
      expect(find.text('Good morning'), findsOneWidget);
      expect(find.text('Sannu'), findsNothing);
      _expectNoNumericScore();
    },
  );
}
