import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/liar_liar_game.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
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
      sessionId: 'sess_liar_liar_test',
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

void _expectNoFallbackSentences() {
  expect(find.text('Mo wa ile naa.'), findsNothing);
  expect(find.text('Mimi ni mwalimu.'), findsNothing);
  expect(find.text('Ina son karatu.'), findsNothing);
  expect(find.text('Achọrọ m ịgụ akwụkwọ.'), findsNothing);
  expect(find.text('Hello, how are you?'), findsNothing);
  expect(
    find.text('Check grammar, word order, and verb conjugation.'),
    findsNothing,
  );
  expect(find.text('Check grammar carefully.'), findsNothing);
}

void _expectNoUnreviewedBundledRounds() {
  expect(find.text('Mo ti jeun.'), findsNothing);
  expect(find.text('Mo ti je.'), findsNothing);
  expect(find.text('O n lo si oja.'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀.'), findsNothing);
  expect(find.text('Correct: ti + jeun (I have eaten).'), findsNothing);
  expect(
    find.text('Missing final syllable — jeun is the verb to eat.'),
    findsNothing,
  );
}

void _expectNoAccuracyPercents() {
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.text('Close'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You detected'), findsNothing);
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackSentences();
  _expectNoUnreviewedBundledRounds();
  _expectNoAccuracyPercents();
}

LiarLiarReviewedItem _reviewedFixture() {
  return const LiarLiarReviewedItem(
    id: 'yo.liar.reviewed',
    sentence: 'Stored sentence',
    hasError: true,
    explanation: 'Stored explanation',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_liarLiar': true,
    });
  });

  test(
    'parser skips unreviewed Liar Liar rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "liar_liar",
      "label": "draft",
      "sentence": "Mo ti jeun.",
      "has_error": false,
      "explanation": "Correct: ti + jeun (I have eaten)."
    },
    {
      "id": "yo.liar.reviewed",
      "kind": "liar_liar",
      "label": "expert_reviewed",
      "sentence": "Stored sentence",
      "has_error": true,
      "explanation": "Stored explanation"
    }
  ]
}
''';
      final items = parseLiarLiarReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.sentence, 'Stored sentence');
      expect(items.single.hasError, isTrue);
      expect(items.single.explanation, 'Stored explanation');
    },
  );

  test(
    'parser skips reviewed rows that omit a stored sentence, error flag, or explanation',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "missing.sentence",
      "kind": "liar_liar",
      "label": "expert_reviewed",
      "has_error": true,
      "explanation": "Stored explanation"
    },
    {
      "id": "missing.flag",
      "kind": "liar_liar",
      "label": "expert_reviewed",
      "sentence": "Stored sentence",
      "explanation": "Stored explanation"
    },
    {
      "id": "missing.explanation",
      "kind": "liar_liar",
      "label": "expert_reviewed",
      "sentence": "Stored sentence",
      "has_error": false
    }
  ]
}
''';
      final items = parseLiarLiarReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, isEmpty);
    },
  );

  testWidgets(
    'fallback sentences, unreviewed bundled rounds, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const LiarLiarGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(LiarLiarGame.emptyKey));

      expect(find.byKey(LiarLiarGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const LiarLiarGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(LiarLiarGame.emptyKey));
      expect(find.byKey(LiarLiarGame.emptyKey), findsOneWidget);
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
          LiarLiarGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(LiarLiarGame.emptyKey));

      expect(find.byKey(LiarLiarGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(LiarLiarGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(LiarLiarGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(LiarLiarGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'load failure shows LingErrorState with Retry and no fallback sentences',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          LiarLiarGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              throw StateError('pack closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(LiarLiarGame.unavailableKey));

      expect(find.byKey(LiarLiarGame.unavailableKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'a finished reviewed round opens mastery results without a score or accuracy percent',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          LiarLiarGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [_reviewedFixture()],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored sentence'));

      expect(find.text('Stored sentence'), findsOneWidget);
      _expectNoFallbackSentences();
      _expectNoAccuracyPercents();

      tester
          .widget<FilledButton>(find.byKey(LiarLiarGame.hasErrorKey))
          .onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byKey(LiarLiarGame.finishKey));
      expect(find.text('Stored explanation'), findsOneWidget);
      tester.widget<FilledButton>(find.byKey(LiarLiarGame.finishKey)).onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

      expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
      expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
      expect(find.text('Game Complete!'), findsNothing);
      expect(find.textContaining('Accuracy:'), findsNothing);
      expect(find.textContaining('You detected'), findsNothing);
      await _unmount(tester);
    },
  );
}
