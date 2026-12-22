import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/board_word_games.dart';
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
      sessionId: 'sess_board_word_test',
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

void _expectNoInventedMarketPlay() {
  expect(find.text('Rainy season supply drop'), findsNothing);
  expect(find.text('Festival demand spike'), findsNothing);
  expect(find.text('Neighbor market undercuts price'), findsNothing);
  expect(find.text('Tourist route opens today'), findsNothing);
  expect(find.text('Fresh produce arrives early'), findsNothing);
  expect(find.text('Transport strike limits stock'), findsNothing);
  expect(find.text('Community fair boosts traffic'), findsNothing);
  expect(find.text('Market Bank: 180 cowries'), findsNothing);
  expect(find.text('180 cowries'), findsNothing);
  expect(find.textContaining('180 cowries'), findsNothing);
  expect(find.text('Strong trade. You negotiated an excellent margin.'), findsNothing);
  expect(find.text('Place Bid'), findsNothing);
  expect(find.text('Set your bid'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Good morning'), findsNothing);
}

void _expectNoHardcodedOrFallbackWordBanks() {
  expect(find.text('AMANI'), findsNothing);
  expect(find.text('A M A N I'), findsNothing);
  expect(find.text('UMOJA'), findsNothing);
  expect(find.text('BARAKA'), findsNothing);
  expect(find.text('SAFARI'), findsNothing);
  expect(find.text('MAJI'), findsNothing);
  expect(find.text('JAMII'), findsNothing);
  expect(find.text('RAFIKI'), findsNothing);
  expect(find.text('SHULE'), findsNothing);
  expect(find.text('ALAFIA'), findsNothing);
  expect(find.text('A feeling people seek after conflict'), findsNothing);
  expect(find.text('A principle celebrated on Kwanzaa'), findsNothing);
  expect(find.text('Something an elder might bestow'), findsNothing);
  expect(find.text('Check Word'), findsNothing);
  expect(find.text('Brilliant word build!'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Good morning'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_marketMonopolyChallenge': true,
      'game_tutorial_v1_scrabbleSprintArena': true,
    });
  });

  test(
    'market parser skips unreviewed rows and keeps expert_reviewed events',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "market",
      "label": "draft",
      "market_event": "Rainy season supply drop",
      "target_bid": 24
    },
    {
      "id": "yo.market.reviewed",
      "kind": "market_event",
      "label": "expert_reviewed",
      "market_event": "Stored market event",
      "target_bid": 31
    }
  ]
}
''';
      final items = parseMarketMonopolyReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.marketEvent, 'Stored market event');
      expect(items.single.targetBid, 31);
    },
  );

  test(
    'scrabble parser skips unreviewed rows and keeps expert_reviewed boards',
    () {
      const raw = '''
{
  "language": "swahili",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "board_word",
      "label": "draft",
      "letters": "A M A N I",
      "word": "AMANI",
      "hint": "A feeling people seek after conflict"
    },
    {
      "id": "sw.board.reviewed",
      "kind": "scrabble",
      "label": "expert_reviewed",
      "letters": "S T O R E D",
      "word": "STORED",
      "hint": "Stored board hint"
    }
  ]
}
''';
      final items = parseScrabbleSprintReviewedItemsFromJson(
        raw,
        language: 'swahili',
      );
      expect(items, hasLength(1));
      expect(items.single.word, 'STORED');
      expect(items.single.letters, 'S T O R E D');
      expect(items.single.hint, 'Stored board hint');
    },
  );

  testWidgets(
    'invented market events and cowrie banks are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const MarketMonopolyChallengeGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(MarketMonopolyChallengeGame.emptyKey));

      expect(find.byKey(MarketMonopolyChallengeGame.emptyKey), findsOneWidget);
      _expectNoInventedMarketPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'hardcoded word banks and the Swahili fallback bank are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const ScrabbleSprintArenaGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(ScrabbleSprintArenaGame.emptyKey));
      expect(find.byKey(ScrabbleSprintArenaGame.emptyKey), findsOneWidget);
      _expectNoHardcodedOrFallbackWordBanks();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const ScrabbleSprintArenaGame(language: 'amharic')),
      );
      await _pumpUntil(tester, find.byKey(ScrabbleSprintArenaGame.emptyKey));
      expect(find.byKey(ScrabbleSprintArenaGame.emptyKey), findsOneWidget);
      _expectNoHardcodedOrFallbackWordBanks();
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing reviewed content shows empty, unavailable, or content under review with Retry for both games',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var marketLoads = 0;
      await tester.pumpWidget(
        _host(
          MarketMonopolyChallengeGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              marketLoads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(MarketMonopolyChallengeGame.emptyKey));

      expect(find.byKey(MarketMonopolyChallengeGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedMarketPlay();

      tester
          .widget<LingEmptyState>(
            find.byKey(MarketMonopolyChallengeGame.emptyKey),
          )
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(MarketMonopolyChallengeGame.emptyKey));
      expect(marketLoads, greaterThan(1));
      expect(find.byKey(MarketMonopolyChallengeGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedMarketPlay();
      await _unmount(tester);

      var scrabbleLoads = 0;
      await tester.pumpWidget(
        _host(
          ScrabbleSprintArenaGame(
            language: 'amharic',
            reviewedItemsResolver: (_) async {
              scrabbleLoads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ScrabbleSprintArenaGame.emptyKey));

      expect(find.byKey(ScrabbleSprintArenaGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoHardcodedOrFallbackWordBanks();

      tester
          .widget<LingEmptyState>(find.byKey(ScrabbleSprintArenaGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ScrabbleSprintArenaGame.emptyKey));
      expect(scrabbleLoads, greaterThan(1));
      expect(find.byKey(ScrabbleSprintArenaGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoHardcodedOrFallbackWordBanks();
      await _unmount(tester);
    },
  );
}
