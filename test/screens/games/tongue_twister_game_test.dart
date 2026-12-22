import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/tongue_twister_game.dart';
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
      sessionId: 'sess_tongue_twister_test',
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

void _expectNoFallbackTwisters() {
  expect(find.text('Bàbá bá bàbá bá bàbá bá bàbá'), findsNothing);
  expect(find.text('Kaka kuku kaka kuku'), findsNothing);
  expect(find.text('Kaka kaka kaka'), findsNothing);
  expect(find.text('Nne nne nne'), findsNothing);
  expect(find.text('Practice makes perfect'), findsNothing);
  expect(find.text('Practice saying this quickly!'), findsNothing);
}

void _expectNoUnreviewedBundledRows() {
  expect(find.text('Ìwà lẹwà'), findsNothing);
  expect(find.text('Character is beauty'), findsNothing);
  expect(find.text('Inner conduct matters more than appearance.'), findsNothing);
  expect(find.text('Ọwọ́ ọ̀rẹ́ kò ṣeé fi we'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Race Complete!'), findsNothing);
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.text('Close'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You completed'), findsNothing);
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackTwisters();
  _expectNoUnreviewedBundledRows();
  _expectNoAccuracyPercents();
}

TongueTwisterReviewedItem _reviewedFixture() {
  return const TongueTwisterReviewedItem(
    id: 'yo.twister.reviewed',
    twister: 'Stored twister line',
    pronunciationGuide: 'Stored guide line',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_rapidTongueTwisterRace': true,
    });
  });

  test(
    'parser skips unreviewed Tongue Twister rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "tongue_twister",
      "label": "draft",
      "twister": "Bàbá bá bàbá bá bàbá bá bàbá",
      "pronunciation_guide": "Practice saying this quickly!"
    },
    {
      "id": "bundled.proverb",
      "game": "ProverbUnlocker",
      "language": "yoruba",
      "original": "Ìwà lẹwà",
      "meaning": "Inner conduct matters more than appearance."
    },
    {
      "id": "yo.twister.reviewed",
      "kind": "tongue_twister",
      "label": "expert_reviewed",
      "twister": "Stored twister line",
      "pronunciation_guide": "Stored guide line"
    }
  ]
}
''';
      final items = parseTongueTwisterReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.twister, 'Stored twister line');
      expect(items.single.pronunciationGuide, 'Stored guide line');
    },
  );

  test(
    'parser skips reviewed rows that omit stored twister or pronunciation guide',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "missing.twister",
      "kind": "tongue_twister",
      "label": "expert_reviewed",
      "pronunciation_guide": "Stored guide line"
    },
    {
      "id": "missing.guide",
      "kind": "tongue_twister",
      "label": "expert_reviewed",
      "twister": "Stored twister line"
    }
  ]
}
''';
      final items = parseTongueTwisterReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, isEmpty);
    },
  );

  testWidgets(
    'fallback twisters, unreviewed bundled proverb rows, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const TongueTwisterGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(TongueTwisterGame.emptyKey));

      expect(find.byKey(TongueTwisterGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const TongueTwisterGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(TongueTwisterGame.emptyKey));
      expect(find.byKey(TongueTwisterGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const TongueTwisterGame(language: 'hausa')),
      );
      await _pumpUntil(tester, find.byKey(TongueTwisterGame.emptyKey));
      expect(find.byKey(TongueTwisterGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const TongueTwisterGame(language: 'igbo')),
      );
      await _pumpUntil(tester, find.byKey(TongueTwisterGame.emptyKey));
      expect(find.byKey(TongueTwisterGame.emptyKey), findsOneWidget);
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
          TongueTwisterGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(TongueTwisterGame.emptyKey));

      expect(find.byKey(TongueTwisterGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(TongueTwisterGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(TongueTwisterGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(TongueTwisterGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'load failure shows LingErrorState with Retry and no fallback twisters',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          TongueTwisterGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              throw StateError('pack closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(TongueTwisterGame.unavailableKey));

      expect(find.byKey(TongueTwisterGame.unavailableKey), findsOneWidget);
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
          TongueTwisterGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [_reviewedFixture()],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored twister line'));

      expect(find.text('Stored twister line'), findsOneWidget);
      expect(find.text('Stored guide line'), findsOneWidget);
      _expectNoFallbackTwisters();
      _expectNoAccuracyPercents();

      tester
          .widget<FilledButton>(find.byKey(TongueTwisterGame.completeKey))
          .onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byKey(TongueTwisterGame.finishKey));
      tester
          .widget<FilledButton>(find.byKey(TongueTwisterGame.finishKey))
          .onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

      expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
      expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
      expect(find.text('Race Complete!'), findsNothing);
      expect(find.textContaining('Accuracy:'), findsNothing);
      expect(find.textContaining('You completed'), findsNothing);
      await _unmount(tester);
    },
  );
}
