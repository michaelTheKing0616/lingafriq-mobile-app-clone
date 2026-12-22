import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/traditional/suwe_hopscotch_screen.dart';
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
      sessionId: 'sess_suwe_test',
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

void _expectNoBundledFallbackContent() {
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Good morning (to elders/group)'), findsNothing);
  expect(find.text('Ẹ kú ọ̀sán'), findsNothing);
  expect(find.text('Good afternoon'), findsNothing);
  expect(find.text('Báwo ni'), findsNothing);
  expect(find.text('How are you? (informal)'), findsNothing);
  expect(find.text('Ẹ ṣé'), findsNothing);
  expect(find.text('Thank you'), findsNothing);
  expect(find.text('Sannu'), findsNothing);
  expect(find.text('Ndewo'), findsNothing);
}

void _expectNoInventedDistractors() {
  expect(find.byKey(SuweHopscotchGame.hopChallengeKey), findsNothing);
  expect(find.text('Hop challenge'), findsNothing);
  expect(find.textContaining('Pick the meaning of'), findsNothing);
  expect(find.textContaining('Pick the stored meaning of'), findsNothing);
  expect(find.text('Good morning (to elders/group)'), findsNothing);
  expect(find.text('How are you? (informal)'), findsNothing);
  expect(find.text('Good afternoon'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You completed'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoBundledFallbackContent();
  _expectNoInventedDistractors();
  _expectNoAccuracyPercents();
}

SuweReviewedItem _reviewedFixtureWithoutOptions() {
  return const SuweReviewedItem(
    id: 'yo.suwe.reviewed',
    text: 'Stored suwe word',
    gloss: 'Stored suwe gloss',
  );
}

SuweReviewedItem _reviewedFixtureWithOptions() {
  return const SuweReviewedItem(
    id: 'yo.suwe.reviewed.options',
    text: 'Stored suwe word',
    gloss: 'Stored suwe gloss',
    options: ['Stored suwe gloss', 'Stored other gloss'],
    kind: 'suwe',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_suweHopscotch': true,
    });
  });

  test(
    'parser skips unreviewed Suwe rows and vocabulary rows and keeps expert_reviewed text and gloss',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "hopscotch",
      "label": "draft",
      "word": "Ẹ kú àárọ̀",
      "english_meaning": "Good morning (to elders/group)"
    },
    {
      "id": "bundled.vocabulary",
      "game": "vocabulary",
      "language": "yoruba",
      "word": "Báwo ni",
      "english_meaning": "How are you? (informal)"
    },
    {
      "id": "yo.suwe.reviewed",
      "kind": "suwe",
      "label": "expert_reviewed",
      "word": "Stored suwe word",
      "gloss": "Stored suwe gloss",
      "gloss_options": ["Stored suwe gloss", "Stored other gloss"]
    }
  ]
}
''';
      final items = parseSuweReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.text, 'Stored suwe word');
      expect(items.single.gloss, 'Stored suwe gloss');
      expect(items.single.options, [
        'Stored suwe gloss',
        'Stored other gloss',
      ]);
    },
  );

  test(
    'parser skips reviewed rows that omit stored word text or stored gloss',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "missing.text",
      "kind": "suwe",
      "label": "expert_reviewed",
      "gloss": "Stored suwe gloss"
    },
    {
      "id": "missing.gloss",
      "kind": "suwe",
      "label": "expert_reviewed",
      "word": "Stored suwe word"
    }
  ]
}
''';
      final items = parseSuweReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, isEmpty);
    },
  );

  testWidgets(
    'bundled suwe and vocabulary fallbacks are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const SuweHopscotchGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(SuweHopscotchGame.emptyKey));

      expect(find.byKey(SuweHopscotchGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const SuweHopscotchGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(SuweHopscotchGame.emptyKey));
      expect(find.byKey(SuweHopscotchGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing reviewed content shows content under review with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          SuweHopscotchGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(SuweHopscotchGame.emptyKey));

      expect(find.byKey(SuweHopscotchGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(SuweHopscotchGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(SuweHopscotchGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(SuweHopscotchGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'reviewed items without stored options do not invent distractors',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          SuweHopscotchGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [
              _reviewedFixtureWithoutOptions(),
            ],
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(SuweHopscotchGame.gridKey));

      expect(find.byKey(SuweHopscotchGame.gridKey), findsOneWidget);
      expect(find.text('Stored suwe word'), findsWidgets);
      expect(find.text('Stored suwe gloss'), findsNothing);
      expect(find.text('Stored other gloss'), findsNothing);
      _expectNoInventedPlay();

      await tester.tap(find.byKey(SuweHopscotchGame.squareKey(1)));
      await tester.pump();
      await tester.tap(find.byKey(SuweHopscotchGame.squareKey(2)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byKey(SuweHopscotchGame.hopChallengeKey), findsNothing);
      expect(find.text('Hop challenge'), findsNothing);
      expect(find.text('Stored suwe gloss'), findsNothing);
      expect(find.text('Stored other gloss'), findsNothing);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'reviewed stored options are not padded with invented distractors',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          SuweHopscotchGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [_reviewedFixtureWithOptions()],
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(SuweHopscotchGame.gridKey));

      expect(find.byKey(SuweHopscotchGame.gridKey), findsOneWidget);
      expect(find.text('Character is beauty'), findsNothing);
      expect(find.text('Good morning (to elders/group)'), findsNothing);
      expect(find.text('How are you? (informal)'), findsNothing);
      expect(find.text('Good afternoon'), findsNothing);
      _expectNoBundledFallbackContent();
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );

  testWidgets(
    'ready Suwe grid does not show an accuracy percent',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          SuweHopscotchGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [
              _reviewedFixtureWithoutOptions(),
            ],
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(SuweHopscotchGame.gridKey));

      expect(find.byKey(SuweHopscotchGame.gridKey), findsOneWidget);
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );
}
