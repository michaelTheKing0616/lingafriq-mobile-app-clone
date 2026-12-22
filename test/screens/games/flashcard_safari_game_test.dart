import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/flashcard_safari_game.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

PhraseCard _fallbackCard() {
  return PhraseCard(
    cardId: 'yoruba_card_0',
    language: 'Yoruba',
    text: 'Ẹ kú àárọ̀',
    ascii: 'E ku aaro',
    gloss: 'Good morning',
    level: 'A0',
    tags: const ['universal-fallback', 'language-words'],
  );
}

class _FakeGameProvider extends GameProvider {
  GameSession? _session;

  @override
  List<PhraseCard> get availableCards => [_fallbackCard()];

  @override
  Future<GameSession> startGame({
    required String userId,
    required GameType gameType,
    required String language,
    String? level,
    int? cardCount,
  }) async {
    _session = GameSession(
      sessionId: 'sess_flashcard_safari_test',
      userId: userId,
      gameType: gameType.name,
      language: language,
      level: level,
      startTime: DateTime.utc(2026, 1, 1),
    );
    return _session!;
  }

  @override
  Future<void> completeTurn({
    required String cardId,
    required GameResult result,
    required int durationMs,
    double? confidence,
    Map<String, dynamic>? feedback,
    String? userAction,
  }) async {
    final current = _session;
    if (current == null) return;
    _session = current.copyWith(
      turns: [
        ...current.turns,
        GameTurn(
          cardId: cardId,
          userAction: userAction,
          result: result,
          durationMs: durationMs,
          confidence: confidence,
          feedback: feedback,
        ),
      ],
    );
  }

  @override
  Future<GameSession> endGame() async {
    final current = _session;
    if (current == null) {
      throw StateError('No active session');
    }
    final ended = current.copyWith(endTime: DateTime.utc(2026, 1, 1, 0, 1));
    _session = null;
    return ended;
  }
}

Widget _host(Widget child) {
  return ProviderScope(
    overrides: [
      gameProvider.overrideWith(_FakeGameProvider.new),
      lazyGameLoaderProvider.overrideWith(
        (ref) => LazyGameLoader(
          ref,
          prefetchCards: (GameType _, {required String language}) async {},
        ),
      ),
    ],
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

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

void _expectNoFallbackWord() {
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
}

void _expectNoFallbackTranslations() {
  expect(find.text('Good morning'), findsNothing);
  expect(find.text('Thank you'), findsNothing);
  expect(find.text('How are you'), findsNothing);
  expect(find.text('Welcome'), findsNothing);
}

void _expectNoUnreviewedBundledWords() {
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Ẹ kú ọ̀sán'), findsNothing);
  expect(find.text('Good morning (to elders/group)'), findsNothing);
  expect(find.text('Good afternoon'), findsNothing);
}

void _expectNoPaddedOptions() {
  expect(find.text('—'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Safari complete'), findsNothing);
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackWord();
  _expectNoFallbackTranslations();
  _expectNoUnreviewedBundledWords();
  _expectNoPaddedOptions();
  _expectNoAccuracyPercents();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_flashcardSafari': true,
    });
  });

  test(
    'parser skips unreviewed FlashcardSafari rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "cards": [
    {
      "id": "bundled.unreviewed",
      "kind": "flashcard_safari",
      "label": "draft",
      "word": "Ẹ kú àárọ̀",
      "translation_options": ["Good morning", "Thank you", "How are you", "—"],
      "correct_translation": "Good morning",
      "audio_path": "assets/audio/unreviewed.mp3"
    },
    {
      "id": "yo.safari.reviewed",
      "kind": "flashcard_safari",
      "label": "expert_reviewed",
      "word": "Stored word",
      "translation_options": ["Stored translation A", "Stored translation B"],
      "correct_translation": "Stored translation A",
      "audio_path": "assets/audio/reviewed-safari.mp3"
    }
  ]
}
''';
      final cards = parseFlashcardSafariReviewedCardsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(cards, hasLength(1));
      expect(cards.single.word, 'Stored word');
      expect(cards.single.translationOptions, [
        'Stored translation A',
        'Stored translation B',
      ]);
      expect(cards.single.correctTranslation, 'Stored translation A');
      expect(cards.single.audioPath, 'assets/audio/reviewed-safari.mp3');
    },
  );

  testWidgets(
    'fallback word Ẹ kú àárọ̀, fallback translations, unreviewed bundled FlashcardSafari words, padded — options, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const FlashcardSafariGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(FlashcardSafariGame.emptyKey));

      expect(find.byKey(FlashcardSafariGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const FlashcardSafariGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(FlashcardSafariGame.emptyKey));
      expect(find.byKey(FlashcardSafariGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing reviewed content shows empty, unavailable, or content under review with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          FlashcardSafariGame(
            language: 'yoruba',
            reviewedCardsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(FlashcardSafariGame.emptyKey));

      expect(find.byKey(FlashcardSafariGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byKey(FlashcardSafariGame.audioMissingKey), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(FlashcardSafariGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(FlashcardSafariGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(FlashcardSafariGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );
}
