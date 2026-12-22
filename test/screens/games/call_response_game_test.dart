import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/call_response_game.dart';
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
      sessionId: 'sess_call_response_test',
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

void _expectNoFallbackCalls() {
  expect(find.text('Bawo ni?'), findsNothing);
  expect(find.text('Habari?'), findsNothing);
  expect(find.text('Yaya kake?'), findsNothing);
  expect(find.text('Kedu?'), findsNothing);
  expect(find.text('How are you?'), findsNothing);
}

void _expectNoFallbackResponses() {
  expect(find.text('E kaaro'), findsNothing);
  expect(find.text('Nzuri'), findsNothing);
  expect(find.text('Lafiya'), findsNothing);
  expect(find.text('O di mma'), findsNothing);
  expect(find.text('Good'), findsNothing);
  expect(find.text('Fine'), findsNothing);
  expect(find.text('Well'), findsNothing);
  expect(find.text('Thanks'), findsNothing);
}

void _expectNoUnreviewedBundledPrompts() {
  expect(find.text('Ẹ kú ilé o!'), findsNothing);
  expect(find.text('Sannu da zuwa!'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀, gbogbo wa.'), findsNothing);
  expect(find.text('Lafiya lau, na gode.'), findsNothing);
  expect(find.text('Call: Ẹ kú ilé o!'), findsNothing);
  expect(find.text('Respond: Ẹ kú àárọ̀, gbogbo wa.'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Pattern Complete!'), findsNothing);
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
  expect(find.textContaining('You mastered'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackCalls();
  _expectNoFallbackResponses();
  _expectNoUnreviewedBundledPrompts();
  _expectNoAccuracyPercents();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_callAndResponse': true,
    });
  });

  test(
    'parser skips unreviewed CallAndResponse rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "call_and_response",
      "label": "draft",
      "call": "Ẹ kú ilé o!",
      "response_options": ["Ẹ kú àárọ̀, gbogbo wa.", "E kaaro"],
      "correct_response": "Ẹ kú àárọ̀, gbogbo wa.",
      "audio_path": "assets/audio/unreviewed.mp3"
    },
    {
      "id": "yo.call.reviewed",
      "kind": "call_and_response",
      "label": "expert_reviewed",
      "call": "Stored call",
      "response_options": ["Stored response A", "Stored response B"],
      "correct_response": "Stored response A",
      "audio_path": "assets/audio/reviewed-call.mp3"
    }
  ]
}
''';
      final items = parseCallResponseReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.call, 'Stored call');
      expect(items.single.responseOptions, [
        'Stored response A',
        'Stored response B',
      ]);
      expect(items.single.correctResponse, 'Stored response A');
      expect(items.single.audioPath, 'assets/audio/reviewed-call.mp3');
    },
  );

  testWidgets(
    'fallback calls, fallback responses, unreviewed bundled CallAndResponse prompts, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const CallResponseGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(CallResponseGame.emptyKey));

      expect(find.byKey(CallResponseGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const CallResponseGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(CallResponseGame.emptyKey));
      expect(find.byKey(CallResponseGame.emptyKey), findsOneWidget);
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
          CallResponseGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(CallResponseGame.emptyKey));

      expect(find.byKey(CallResponseGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.byKey(CallResponseGame.audioMissingKey), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(CallResponseGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(CallResponseGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(CallResponseGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );
}
