import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/phrase_sniper_game.dart';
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
      sessionId: 'sess_phrase_sniper_test',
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

void _expectNoFallbackPhrases() {
  expect(find.text('Hello'), findsNothing);
  expect(find.text('Thank you'), findsNothing);
  expect(find.text('Goodbye'), findsNothing);
  expect(find.text('Please'), findsNothing);
  expect(find.text('Bawo ni?'), findsNothing);
  expect(find.text('Habari?'), findsNothing);
  expect(find.text('Yaya kake?'), findsNothing);
  expect(find.text('Kedu?'), findsNothing);
}

void _expectNoUnreviewedBundledRows() {
  expect(find.text('Jọ̀ọ́!'), findsNothing);
  expect(find.text('Catch the bargain'), findsNothing);
  expect(find.text('Polite price reduction.'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.text('Sniper Complete!'), findsNothing);
  expect(find.text('Close'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You sniped'), findsNothing);
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackPhrases();
  _expectNoUnreviewedBundledRows();
  _expectNoAccuracyPercents();
}

PhraseSniperReviewedItem _reviewedFixture() {
  return const PhraseSniperReviewedItem(
    id: 'yo.sniper.reviewed',
    phrase: 'Stored phrase',
    translationOptions: ['Stored option', 'Stored correct'],
    correctTranslation: 'Stored correct',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_phraseSniper': true,
    });
  });

  test(
    'parser skips unreviewed Phrase Sniper rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "phrase_sniper",
      "label": "draft",
      "phrase": "Hello",
      "translation_options": ["Thank you", "Goodbye", "Please", "Hello"],
      "correct_translation": "Hello"
    },
    {
      "id": "bundled.game_content",
      "game": "PhraseSniper",
      "language": "yoruba",
      "title": "Catch the bargain",
      "prompt": "Jọ̀ọ́!",
      "expected_response": "Polite price reduction."
    },
    {
      "id": "yo.sniper.reviewed",
      "kind": "phrase_sniper",
      "label": "expert_reviewed",
      "phrase": "Stored phrase",
      "translation_options": ["Stored option", "Stored correct"],
      "correct_translation": "Stored correct"
    }
  ]
}
''';
      final items = parsePhraseSniperReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.phrase, 'Stored phrase');
      expect(items.single.translationOptions, [
        'Stored option',
        'Stored correct',
      ]);
      expect(items.single.correctTranslation, 'Stored correct');
    },
  );

  test(
    'parser skips reviewed rows that omit stored phrase, options, or correct translation',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "missing.phrase",
      "kind": "phrase_sniper",
      "label": "expert_reviewed",
      "translation_options": ["Stored option", "Stored correct"],
      "correct_translation": "Stored correct"
    },
    {
      "id": "missing.options",
      "kind": "phrase_sniper",
      "label": "expert_reviewed",
      "phrase": "Stored phrase",
      "correct_translation": "Stored correct"
    },
    {
      "id": "missing.correct",
      "kind": "phrase_sniper",
      "label": "expert_reviewed",
      "phrase": "Stored phrase",
      "translation_options": ["Stored option", "Stored correct"]
    },
    {
      "id": "correct.not.in.options",
      "kind": "phrase_sniper",
      "label": "expert_reviewed",
      "phrase": "Stored phrase",
      "translation_options": ["Stored option"],
      "correct_translation": "Stored correct"
    }
  ]
}
''';
      final items = parsePhraseSniperReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, isEmpty);
    },
  );

  testWidgets(
    'fallback phrases, unreviewed bundled rows, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const PhraseSniperGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(PhraseSniperGame.emptyKey));

      expect(find.byKey(PhraseSniperGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const PhraseSniperGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(PhraseSniperGame.emptyKey));
      expect(find.byKey(PhraseSniperGame.emptyKey), findsOneWidget);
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
          PhraseSniperGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(PhraseSniperGame.emptyKey));

      expect(find.byKey(PhraseSniperGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(PhraseSniperGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(PhraseSniperGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(PhraseSniperGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'load failure shows LingErrorState with Retry and no fallback phrases',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          PhraseSniperGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              throw StateError('pack closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(PhraseSniperGame.unavailableKey));

      expect(find.byKey(PhraseSniperGame.unavailableKey), findsOneWidget);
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
          PhraseSniperGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [_reviewedFixture()],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored phrase'));

      expect(find.text('Stored phrase'), findsOneWidget);
      expect(find.text('Stored option'), findsOneWidget);
      expect(find.text('Stored correct'), findsOneWidget);
      _expectNoFallbackPhrases();
      _expectNoAccuracyPercents();

      tester
          .widget<FilledButton>(
            find.byKey(PhraseSniperGame.optionKey('Stored correct')),
          )
          .onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byKey(PhraseSniperGame.finishKey));
      tester
          .widget<FilledButton>(find.byKey(PhraseSniperGame.finishKey))
          .onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

      expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
      expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
      expect(find.text('Game Complete!'), findsNothing);
      expect(find.textContaining('Accuracy:'), findsNothing);
      expect(find.textContaining('You sniped'), findsNothing);
      await _unmount(tester);
    },
  );
}
