import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/folktale_reconstruction_screen.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

PhraseCard _fallbackCard() {
  return PhraseCard(
    cardId: 'swahili_card_0',
    language: 'Swahili',
    text: 'Habari yako',
    ascii: 'Habari yako',
    gloss: 'How are you',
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
      sessionId: 'sess_folktale_test',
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

void _expectNoFallbackOrInventedCaptions() {
  expect(find.text('Habari yako'), findsNothing);
  expect(find.text('How are you'), findsNothing);
  expect(find.text('Hadithi ya kwanza'), findsNothing);
  expect(find.text('Sehemu ya pili'), findsNothing);
  expect(find.text('Sura ya tatu'), findsNothing);
  expect(find.text('Mwisho wa hadithi'), findsNothing);
  expect(find.text('Scene 1'), findsNothing);
  expect(find.text('Scene 2'), findsNothing);
  expect(find.text('Scene N'), findsNothing);
  expect(find.text('Check Order'), findsNothing);
  expect(find.text('Thread of Time'), findsNothing);
}

void _expectNoNumericScore() {
  expect(find.textContaining('%'), findsNothing);
  expect(find.textContaining('pts'), findsNothing);
  expect(find.textContaining('points'), findsNothing);
  expect(find.text('100'), findsNothing);
  expect(find.text('850'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_folktaleReconstruction': true,
    });
  });

  test(
    'parser skips unreviewed folktale-like rows and keeps expert_reviewed tales with stored order',
    () {
      const raw = '''
{
  "language": "swahili",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "folktale",
      "label": "draft",
      "scenes": [
        {"id": "a", "text": "Unreviewed opening", "order": 1},
        {"id": "b", "text": "Unreviewed close", "order": 2}
      ]
    },
    {
      "id": "sw.folktale.reviewed",
      "kind": "folktale",
      "label": "expert_reviewed",
      "title": "Reviewed hare tale",
      "scenes": [
        {"id": "s2", "text": "The hare waits", "order": 2, "caption": "Waiting"},
        {"id": "s1", "text": "The hare starts", "order": 1, "caption": "Starting"}
      ]
    }
  ]
}
''';
      final tales = parseFolktaleReviewedTalesFromJson(
        raw,
        language: 'swahili',
      );
      expect(tales, hasLength(1));
      expect(tales.single.title, 'Reviewed hare tale');
      expect(tales.single.scenes.map((s) => s.text).toList(), [
        'The hare starts',
        'The hare waits',
      ]);
      expect(tales.single.scenes.map((s) => s.order).toList(), [1, 2]);
    },
  );

  testWidgets(
    'fallback cards and invented captions are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const FolktaleGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(FolktaleGame.emptyKey));

      expect(find.byKey(FolktaleGame.emptyKey), findsOneWidget);
      _expectNoFallbackOrInventedCaptions();
      _expectNoNumericScore();
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing reviewed tales show empty, unavailable, or content under review with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var loads = 0;
      await tester.pumpWidget(
        _host(
          FolktaleGame(
            language: 'swahili',
            reviewedTalesResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(FolktaleGame.emptyKey));

      expect(find.byKey(FolktaleGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoFallbackOrInventedCaptions();
      _expectNoNumericScore();

      tester
          .widget<LingEmptyState>(find.byKey(FolktaleGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(FolktaleGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(FolktaleGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoFallbackOrInventedCaptions();
      await _unmount(tester);
    },
  );

  testWidgets(
    'no numeric score is shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          FolktaleGame(
            language: 'swahili',
            reviewedTalesResolver: (_) async => const [],
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(FolktaleGame.emptyKey));

      _expectNoNumericScore();
      expect(find.text('Well Done!'), findsNothing);
      expect(
        find.text('The folktale is restored! The ancestors smile upon you.'),
        findsNothing,
      );
      await _unmount(tester);
    },
  );
}
