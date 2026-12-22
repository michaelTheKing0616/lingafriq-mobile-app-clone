import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/elders_blessings_screen.dart';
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
    tags: const ['universal-fallback'],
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
      sessionId: 'sess_elders_blessings_test',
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

void _expectNoFallbackOrInventedPlay() {
  expect(find.text('An elder enters the room. What is the proper greeting?'),
      findsNothing);
  expect(find.text('Elder Enters'), findsNothing);
  expect(find.text('Rise and prostrate'), findsNothing);
  expect(find.text('You receive a blessing from a chief. How do you respond?'),
      findsNothing);
  expect(find.text('Cup both hands, bow head'), findsNothing);
  expect(find.text('Nod quietly'), findsNothing);
  expect(find.text('Just wave and move on'), findsNothing);
  expect(find.text('Formal Yoruba'), findsNothing);
  expect(find.text('Royal Igbo'), findsNothing);
  expect(find.text('Casual Pidgin'), findsNothing);
  expect(
    find.text('Respect for elders is the foundation of African culture.'),
    findsNothing,
  );
  expect(find.text('After helping an elder'), findsNothing);
  expect(find.text('Ẹ ṣé, ìyá. Mo ń lọ.'), findsNothing);
  expect(find.text('Naming ceremony visit'), findsNothing);
}

void _expectNoRespectPointsOrRanks() {
  expect(find.text('850 pts'), findsNothing);
  expect(find.textContaining('pts'), findsNothing);
  expect(find.text('Omoluabi Gold'), findsNothing);
  expect(find.text('Omoluabi Platinum'), findsNothing);
  expect(find.text('Omoluabi Silver'), findsNothing);
  expect(find.text('Omoluabi Bronze'), findsNothing);
  expect(find.textContaining('Omoluabi'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_eldersBlessingsChallenge': true,
    });
  });

  test(
    'parser skips unreviewed EldersBlessings-like rows and keeps expert_reviewed scenarios',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "elders_blessings",
      "label": "draft",
      "prompt": "Unreviewed elder greeting",
      "choices": ["A", "B"],
      "correct": "A"
    },
    {
      "id": "yo.blessing.reviewed",
      "kind": "blessing_scenario",
      "label": "expert_reviewed",
      "prompt": "Reviewed journey blessing",
      "choices": ["Receive the blessing", "Walk away"],
      "correct": "Receive the blessing"
    }
  ]
}
''';
      final scenarios = parseEldersBlessingsReviewedScenariosFromJson(
        raw,
        language: 'yoruba',
      );
      expect(scenarios, hasLength(1));
      expect(scenarios.single.prompt, 'Reviewed journey blessing');
      expect(scenarios.single.choices, ['Receive the blessing', 'Walk away']);
    },
  );

  testWidgets(
    'fallback scenarios are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const EldersBlessingsGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(EldersBlessingsGame.emptyKey));

      expect(find.byKey(EldersBlessingsGame.emptyKey), findsOneWidget);
      _expectNoFallbackOrInventedPlay();
      _expectNoRespectPointsOrRanks();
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
          EldersBlessingsGame(
            language: 'yoruba',
            reviewedScenariosResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(EldersBlessingsGame.emptyKey));

      expect(find.byKey(EldersBlessingsGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoFallbackOrInventedPlay();
      _expectNoRespectPointsOrRanks();

      tester
          .widget<LingEmptyState>(find.byKey(EldersBlessingsGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(EldersBlessingsGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(EldersBlessingsGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoFallbackOrInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'respect points and invented ranks are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          EldersBlessingsGame(
            language: 'yoruba',
            reviewedScenariosResolver: (_) async => const [],
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(EldersBlessingsGame.emptyKey));

      _expectNoRespectPointsOrRanks();
      expect(find.text('850'), findsNothing);
      await _unmount(tester);
    },
  );
}
