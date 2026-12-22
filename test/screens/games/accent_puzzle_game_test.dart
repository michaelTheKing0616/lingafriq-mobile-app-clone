import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/accent_puzzle_game.dart';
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
      sessionId: 'sess_accent_puzzle_test',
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

void _expectNoFallbackWords() {
  expect(find.text('Bàtà'), findsNothing);
  expect(find.text('Jambo'), findsNothing);
  expect(find.text('Sannu'), findsNothing);
  expect(find.text('Kedu'), findsNothing);
  expect(find.text('Hello'), findsNothing);
}

void _expectNoInventedRegions() {
  expect(find.text('Northern'), findsNothing);
  expect(find.text('Southern'), findsNothing);
  expect(find.text('Central'), findsNothing);
  expect(find.text('Eastern'), findsNothing);
}

void _expectNoWordMatchFallbackContent() {
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Good morning'), findsNothing);
  expect(find.text('Ẹ kú ọ̀sán'), findsNothing);
  expect(find.text('Match the accent to its region:'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Puzzle Complete!'), findsNothing);
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
  expect(find.textContaining('You matched'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackWords();
  _expectNoInventedRegions();
  _expectNoWordMatchFallbackContent();
  _expectNoAccuracyPercents();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_accentDecodingPuzzle': true,
    });
  });

  test(
    'parser skips unreviewed WordMatch-like rows and keeps expert_reviewed accent puzzles',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "accent_puzzle",
      "label": "draft",
      "target_phrase": "Bàtà",
      "region_options": ["Northern", "Southern", "Central", "Eastern"],
      "correct_region": "Central",
      "audio_path": "assets/audio/unreviewed.mp3"
    },
    {
      "id": "yo.accent.reviewed",
      "kind": "accent_decoding_puzzle",
      "label": "expert_reviewed",
      "target_phrase": "Stored accent phrase",
      "region_options": ["Stored North", "Stored South"],
      "correct_region": "Stored North",
      "audio_path": "assets/audio/reviewed-accent.mp3"
    }
  ]
}
''';
      final items = parseAccentPuzzleReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.targetPhrase, 'Stored accent phrase');
      expect(items.single.regionOptions, ['Stored North', 'Stored South']);
      expect(items.single.correctRegion, 'Stored North');
      expect(items.single.audioPath, 'assets/audio/reviewed-accent.mp3');
    },
  );

  testWidgets(
    'fallback words, invented regions, WordMatch fallback content, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const AccentPuzzleGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(AccentPuzzleGame.emptyKey));

      expect(find.byKey(AccentPuzzleGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const AccentPuzzleGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(AccentPuzzleGame.emptyKey));
      expect(find.byKey(AccentPuzzleGame.emptyKey), findsOneWidget);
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
          AccentPuzzleGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(AccentPuzzleGame.emptyKey));

      expect(find.byKey(AccentPuzzleGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byKey(AccentPuzzleGame.audioMissingKey), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(AccentPuzzleGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(AccentPuzzleGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(AccentPuzzleGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );
}
