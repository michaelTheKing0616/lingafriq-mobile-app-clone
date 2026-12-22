import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/traditional/ayo_mancala_screen.dart';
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
      sessionId: 'sess_ayo_mancala_test',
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

void _expectNoBundledFallbackWords() {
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

void _expectNoInventedCaptureGlosses() {
  expect(find.text('Capture challenge'), findsNothing);
  expect(find.byKey(AyoMancalaGame.captureChallengeKey), findsNothing);
  expect(find.textContaining('Tap the meaning of'), findsNothing);
  expect(find.text('Missed gloss — capture forfeited to the opponent.'), findsNothing);
  expect(find.text('Good morning'), findsNothing);
  expect(find.text('Good afternoon'), findsNothing);
  expect(find.text('How are you? (informal)'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You completed'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoBundledFallbackWords();
  _expectNoInventedCaptureGlosses();
  _expectNoAccuracyPercents();
}

AyoMancalaReviewedItem _reviewedFixture() {
  return const AyoMancalaReviewedItem(
    id: 'yo.ayo.reviewed',
    word: 'Stored pit word',
    gloss: 'Stored pit gloss',
    glossOptions: ['Stored pit gloss', 'Stored other gloss'],
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_ayoMancala': true,
    });
  });

  test(
    'parser skips unreviewed Ayo rows and keeps expert_reviewed word and gloss',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "mancala",
      "label": "draft",
      "word": "Ẹ kú àárọ̀",
      "gloss": "Good morning (to elders/group)"
    },
    {
      "id": "bundled.vocabulary",
      "game": "vocabulary",
      "language": "yoruba",
      "word": "Báwo ni",
      "english_meaning": "How are you? (informal)"
    },
    {
      "id": "yo.ayo.reviewed",
      "kind": "ayo_mancala",
      "label": "expert_reviewed",
      "word": "Stored pit word",
      "gloss": "Stored pit gloss",
      "gloss_options": ["Stored pit gloss", "Stored other gloss"]
    }
  ]
}
''';
      final items = parseAyoMancalaReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.word, 'Stored pit word');
      expect(items.single.gloss, 'Stored pit gloss');
      expect(items.single.glossOptions, [
        'Stored pit gloss',
        'Stored other gloss',
      ]);
    },
  );

  test(
    'parser skips reviewed rows that omit a stored word or stored gloss',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "missing.word",
      "kind": "ayo",
      "label": "expert_reviewed",
      "gloss": "Stored pit gloss"
    },
    {
      "id": "missing.gloss",
      "kind": "ayo",
      "label": "expert_reviewed",
      "word": "Stored pit word"
    }
  ]
}
''';
      final items = parseAyoMancalaReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, isEmpty);
    },
  );

  testWidgets(
    'bundled mancala and vocabulary fallback words are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const AyoMancalaGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(AyoMancalaGame.emptyKey));

      expect(find.byKey(AyoMancalaGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const AyoMancalaGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(AyoMancalaGame.emptyKey));
      expect(find.byKey(AyoMancalaGame.emptyKey), findsOneWidget);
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
          AyoMancalaGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(AyoMancalaGame.emptyKey));

      expect(find.byKey(AyoMancalaGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(AyoMancalaGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(AyoMancalaGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(AyoMancalaGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'reviewed pit words do not invent capture glosses or distractors',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          AyoMancalaGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [_reviewedFixture()],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored pit word'));

      expect(find.text('Stored pit word'), findsWidgets);
      expect(find.text('Capture challenge'), findsNothing);
      expect(find.text('Good morning (to elders/group)'), findsNothing);
      expect(find.text('How are you? (informal)'), findsNothing);
      expect(find.text('Good afternoon'), findsNothing);
      _expectNoBundledFallbackWords();
      _expectNoAccuracyPercents();
      await _unmount(tester);
    },
  );
}
