import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/village_quest_game.dart';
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
      sessionId: 'sess_village_quest_test',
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

void _expectNoFallbackResponses() {
  expect(find.text('Village Elder'), findsNothing);
  expect(
    find.text('Welcome to our village! How can I help you?'),
    findsNothing,
  );
  expect(find.text('A village elder greets you.'), findsNothing);
  expect(find.text('Hello! Nice to meet you.'), findsNothing);
  expect(find.text('Thank you for your help.'), findsNothing);
  expect(find.text('Can you show me around?'), findsNothing);
  expect(find.text('I am learning your language.'), findsNothing);
}

void _expectNoUnreviewedBundledRows() {
  expect(find.text('Community greeting'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀, bàbá. Sé àlàáfíà ni?'), findsNothing);
  expect(find.text('Morning + ask after wellbeing'), findsNothing);
  expect(find.text('Sannu da safe. Ina lafiya?'), findsNothing);
  expect(find.text('Ndewo, nna. Kedu ka ị mere?'), findsNothing);
  expect(find.text('Shikamoo, baba.'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Quest Complete!'), findsNothing);
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.text('Close'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You completed'), findsNothing);
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackResponses();
  _expectNoUnreviewedBundledRows();
  _expectNoAccuracyPercents();
}

VillageQuestReviewedItem _reviewedFixture() {
  return const VillageQuestReviewedItem(
    id: 'yo.village.reviewed',
    npcName: 'Stored villager',
    npcLine: 'Stored greeting line',
    responseOptions: ['Stored response A', 'Stored response B'],
    correctResponse: 'Stored response A',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_villageQuest': true,
    });
  });

  test(
    'parser skips unreviewed VillageQuest rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "village_quest",
      "label": "draft",
      "npc_name": "Village Elder",
      "npc_line": "Welcome to our village! How can I help you?",
      "response_options": [
        "Hello! Nice to meet you.",
        "Thank you for your help.",
        "Can you show me around?",
        "I am learning your language."
      ],
      "correct_response": "Hello! Nice to meet you."
    },
    {
      "id": "bundled.scenario",
      "game": "VillageQuest",
      "language": "yoruba",
      "title": "Community greeting",
      "prompt": "Ẹ kú àárọ̀, bàbá. Sé àlàáfíà ni?",
      "expected_response": "Morning + ask after wellbeing"
    },
    {
      "id": "yo.village.reviewed",
      "kind": "village_quest",
      "label": "expert_reviewed",
      "npc_name": "Stored villager",
      "npc_line": "Stored greeting line",
      "response_options": ["Stored response A", "Stored response B"],
      "correct_response": "Stored response A"
    }
  ]
}
''';
      final items = parseVillageQuestReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.npcName, 'Stored villager');
      expect(items.single.npcLine, 'Stored greeting line');
      expect(items.single.responseOptions, [
        'Stored response A',
        'Stored response B',
      ]);
      expect(items.single.correctResponse, 'Stored response A');
    },
  );

  test(
    'parser skips reviewed rows that omit stored NPC line or response options',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "missing.line",
      "kind": "village_quest",
      "label": "expert_reviewed",
      "npc_name": "Stored NPC",
      "response_options": ["Stored response A", "Stored response B"],
      "correct_response": "Stored response A"
    },
    {
      "id": "missing.options",
      "kind": "village_quest",
      "label": "expert_reviewed",
      "npc_name": "Stored NPC",
      "npc_line": "Stored NPC line",
      "correct_response": "Stored response A"
    }
  ]
}
''';
      final items = parseVillageQuestReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, isEmpty);
    },
  );

  testWidgets(
    'fallback responses, unreviewed bundled VillageQuest rows, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const VillageQuestGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(VillageQuestGame.emptyKey));

      expect(find.byKey(VillageQuestGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const VillageQuestGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(VillageQuestGame.emptyKey));
      expect(find.byKey(VillageQuestGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const VillageQuestGame(language: 'hausa')),
      );
      await _pumpUntil(tester, find.byKey(VillageQuestGame.emptyKey));
      expect(find.byKey(VillageQuestGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const VillageQuestGame(language: 'igbo')),
      );
      await _pumpUntil(tester, find.byKey(VillageQuestGame.emptyKey));
      expect(find.byKey(VillageQuestGame.emptyKey), findsOneWidget);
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
          VillageQuestGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(VillageQuestGame.emptyKey));

      expect(find.byKey(VillageQuestGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(VillageQuestGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(VillageQuestGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(VillageQuestGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'load failure shows LingErrorState with Retry and no fallback responses',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          VillageQuestGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              throw StateError('pack closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(VillageQuestGame.unavailableKey));

      expect(find.byKey(VillageQuestGame.unavailableKey), findsOneWidget);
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
          VillageQuestGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [_reviewedFixture()],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored greeting line'));

      expect(find.text('Stored villager'), findsOneWidget);
      expect(find.text('Stored greeting line'), findsOneWidget);
      expect(find.text('Stored response A'), findsOneWidget);
      expect(find.text('Stored response B'), findsOneWidget);
      _expectNoFallbackResponses();
      _expectNoAccuracyPercents();

      tester
          .widget<InkWell>(
            find.descendant(
              of: find.byKey(VillageQuestGame.optionKey('Stored response A')),
              matching: find.byType(InkWell),
            ),
          )
          .onTap!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byKey(VillageQuestGame.finishKey));
      tester
          .widget<FilledButton>(find.byKey(VillageQuestGame.finishKey))
          .onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

      expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
      expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
      expect(find.text('Quest Complete!'), findsNothing);
      expect(find.textContaining('Accuracy:'), findsNothing);
      expect(find.textContaining('You completed'), findsNothing);
      await _unmount(tester);
    },
  );
}
