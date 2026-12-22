import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/clan_lineage_story_builder_screen.dart';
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
      sessionId: 'sess_clan_lineage_test',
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

void _expectNoInventedAncestorsOrVillageQuest() {
  expect(find.text('Elder Ifeoma'), findsNothing);
  expect(find.text('The Matriarch'), findsNothing);
  expect(find.text('Obi the Seer'), findsNothing);
  expect(find.text('Village Oracle'), findsNothing);
  expect(find.text('Commander K'), findsNothing);
  expect(find.text('War Chief'), findsNothing);
  expect(find.text('Amara of the River'), findsNothing);
  expect(find.text('Kofi the Builder'), findsNothing);
  expect(find.text('Community greeting'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀, bàbá. Sé àlàáfíà ni?'), findsNothing);
  expect(find.text('Morning + ask after wellbeing'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Good morning'), findsNothing);
  expect(find.text("Griot's Story Chain"), findsNothing);
  expect(find.text('Classic clan lineage builder'), findsNothing);
}

void _expectNoAlwaysCorrectInventedJournal() {
  expect(find.text('Living Journal'), findsNothing);
  expect(find.text('Append Narrative'), findsNothing);
  expect(find.text('Choose the next chapter:'), findsNothing);
  expect(
    find.textContaining('The story of the yoruba clan begins'),
    findsNothing,
  );
  expect(
    find.textContaining('nestled between ancient baobab trees'),
    findsNothing,
  );
  expect(
    find.textContaining('And so the lineage lives on'),
    findsNothing,
  );
  expect(find.textContaining('talking drum'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
  expect(find.textContaining('pts'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_clanLineageStoryBuilder': true,
    });
  });

  test(
    'parser skips unreviewed clan-like rows and keeps expert_reviewed items with stored choices',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "clan",
      "label": "draft",
      "prompt": "Unreviewed clan prompt",
      "choices": ["A", "B"],
      "correct": "A"
    },
    {
      "id": "yo.clan.reviewed",
      "kind": "lineage",
      "label": "expert_reviewed",
      "name": "Stored elder",
      "role": "Stored role",
      "prompt": "Who keeps the stored lineage?",
      "choices": ["The stored keeper", "A market trader"],
      "correct": "The stored keeper"
    }
  ]
}
''';
      final items = parseClanLineageReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.prompt, 'Who keeps the stored lineage?');
      expect(items.single.correctChoice, 'The stored keeper');
      expect(items.single.name, 'Stored elder');
      expect(items.single.role, 'Stored role');
    },
  );

  testWidgets(
    'invented ancestors and VillageQuest fallback scenes are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const ClanStoryGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(ClanStoryGame.emptyKey));

      expect(find.byKey(ClanStoryGame.emptyKey), findsOneWidget);
      _expectNoInventedAncestorsOrVillageQuest();
      _expectNoAlwaysCorrectInventedJournal();
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing reviewed clan content shows empty, unavailable, or content under review with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          ClanStoryGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ClanStoryGame.emptyKey));

      expect(find.byKey(ClanStoryGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedAncestorsOrVillageQuest();
      _expectNoAlwaysCorrectInventedJournal();

      tester
          .widget<LingEmptyState>(find.byKey(ClanStoryGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ClanStoryGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(ClanStoryGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedAncestorsOrVillageQuest();
      await _unmount(tester);
    },
  );

  testWidgets(
    'no always-correct invented journal is shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ClanStoryGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => const [],
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ClanStoryGame.emptyKey));

      _expectNoAlwaysCorrectInventedJournal();
      expect(find.text('Clan Lineage (1/5)'), findsNothing);
      expect(find.text('Well Done!'), findsNothing);
      await _unmount(tester);
    },
  );
}
