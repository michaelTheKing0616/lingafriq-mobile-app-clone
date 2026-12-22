import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/multilingual_relay_game.dart';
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
      sessionId: 'sess_multilingual_relay_test',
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
  expect(find.text('Hola'), findsNothing);
  expect(find.text('Sannu'), findsNothing);
  expect(find.text('Habari'), findsNothing);
  expect(find.text('Bawo'), findsNothing);
  expect(find.text('Kedu'), findsNothing);
}

void _expectNoGreetingDiplomacyScenarios() {
  expect(find.text('Ẹ kú àárọ̀, bàbá. Sé àlàáfíà ni?'), findsNothing);
  expect(find.text('Meeting an elder'), findsNothing);
  expect(find.text('Morning + ask after wellbeing'), findsNothing);
  expect(find.text('Ẹ káàbọ̀. Mo wá láti rí ẹ̀bí mi.'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.text('Relay Complete!'), findsNothing);
  expect(find.text('Close'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You completed'), findsNothing);
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackPhrases();
  _expectNoGreetingDiplomacyScenarios();
  _expectNoAccuracyPercents();
}

MultilingualRelayReviewedItem _reviewedFixture() {
  return const MultilingualRelayReviewedItem(
    id: 'yo.relay.reviewed',
    sourcePhrase: 'Stored source',
    intermediatePhrase: 'Stored intermediate',
    targetOptions: ['Stored option', 'Stored correct'],
    correctTarget: 'Stored correct',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_multilingualRelayRace': true,
    });
  });

  test(
    'parser skips unreviewed Multilingual Relay rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "multilingual_relay",
      "label": "draft",
      "source_phrase": "Hello",
      "intermediate_phrase": "Hola",
      "target_options": ["Sannu", "Habari", "Bawo", "Kedu"],
      "correct_target": "Sannu"
    },
    {
      "id": "greeting.diplomacy",
      "kind": "GreetingDiplomacy",
      "label": "expert_reviewed",
      "source_phrase": "Ẹ kú àárọ̀, bàbá. Sé àlàáfíà ni?",
      "intermediate_phrase": "Meeting an elder",
      "target_options": ["Morning + ask after wellbeing"],
      "correct_target": "Morning + ask after wellbeing"
    },
    {
      "id": "yo.relay.reviewed",
      "kind": "multilingual_relay",
      "label": "expert_reviewed",
      "source_phrase": "Stored source",
      "intermediate_phrase": "Stored intermediate",
      "target_options": ["Stored option", "Stored correct"],
      "correct_target": "Stored correct"
    }
  ]
}
''';
      final items = parseMultilingualRelayReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.sourcePhrase, 'Stored source');
      expect(items.single.intermediatePhrase, 'Stored intermediate');
      expect(items.single.targetOptions, ['Stored option', 'Stored correct']);
      expect(items.single.correctTarget, 'Stored correct');
    },
  );

  test(
    'parser skips reviewed rows that omit stored source, intermediate, options, or correct target',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "missing.source",
      "kind": "multilingual_relay",
      "label": "expert_reviewed",
      "intermediate_phrase": "Stored intermediate",
      "target_options": ["Stored option", "Stored correct"],
      "correct_target": "Stored correct"
    },
    {
      "id": "missing.intermediate",
      "kind": "multilingual_relay",
      "label": "expert_reviewed",
      "source_phrase": "Stored source",
      "target_options": ["Stored option", "Stored correct"],
      "correct_target": "Stored correct"
    },
    {
      "id": "missing.options",
      "kind": "multilingual_relay",
      "label": "expert_reviewed",
      "source_phrase": "Stored source",
      "intermediate_phrase": "Stored intermediate",
      "correct_target": "Stored correct"
    },
    {
      "id": "missing.correct",
      "kind": "multilingual_relay",
      "label": "expert_reviewed",
      "source_phrase": "Stored source",
      "intermediate_phrase": "Stored intermediate",
      "target_options": ["Stored option", "Stored correct"]
    },
    {
      "id": "correct.not.in.options",
      "kind": "multilingual_relay",
      "label": "expert_reviewed",
      "source_phrase": "Stored source",
      "intermediate_phrase": "Stored intermediate",
      "target_options": ["Stored option"],
      "correct_target": "Stored correct"
    }
  ]
}
''';
      final items = parseMultilingualRelayReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, isEmpty);
    },
  );

  testWidgets(
    'fallback phrases, GreetingDiplomacy scenarios, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const MultilingualRelayGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(MultilingualRelayGame.emptyKey));

      expect(find.byKey(MultilingualRelayGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const MultilingualRelayGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(MultilingualRelayGame.emptyKey));
      expect(find.byKey(MultilingualRelayGame.emptyKey), findsOneWidget);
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
          MultilingualRelayGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(MultilingualRelayGame.emptyKey));

      expect(find.byKey(MultilingualRelayGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(MultilingualRelayGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(MultilingualRelayGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(MultilingualRelayGame.emptyKey), findsOneWidget);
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
          MultilingualRelayGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              throw StateError('pack closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(MultilingualRelayGame.unavailableKey));

      expect(find.byKey(MultilingualRelayGame.unavailableKey), findsOneWidget);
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
          MultilingualRelayGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [_reviewedFixture()],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored source'));

      expect(find.text('Stored source'), findsOneWidget);
      expect(find.text('Stored intermediate'), findsOneWidget);
      expect(find.text('Stored option'), findsOneWidget);
      expect(find.text('Stored correct'), findsOneWidget);
      _expectNoFallbackPhrases();
      _expectNoAccuracyPercents();

      tester
          .widget<FilledButton>(
            find.byKey(MultilingualRelayGame.optionKey('Stored correct')),
          )
          .onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byKey(MultilingualRelayGame.finishKey));
      tester
          .widget<FilledButton>(find.byKey(MultilingualRelayGame.finishKey))
          .onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

      expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
      expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
      expect(find.text('Game Complete!'), findsNothing);
      expect(find.textContaining('Accuracy:'), findsNothing);
      expect(find.textContaining('You completed'), findsNothing);
      await _unmount(tester);
    },
  );
}
