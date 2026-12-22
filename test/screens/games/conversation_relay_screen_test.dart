import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/conversation_relay_screen.dart';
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
      sessionId: 'sess_conversation_relay_test',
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

Future<void> _dismissTutorialIfPresent(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  tester.takeException();
  final dialog = find.byType(AlertDialog);
  if (dialog.evaluate().isEmpty) return;
  await tester.tapAt(const Offset(8, 8));
  await tester.pump();
  tester.takeException();
}

void _expectNoInventedGreetingOrUnreviewedRelay() {
  expect(find.text('Greeting chain'), findsNothing);
  expect(
    find.text('Start with a respectful greeting in yoruba.'),
    findsNothing,
  );
  expect(find.text('Reply with wellbeing, then ask a follow-up.'), findsNothing);
  expect(find.text('Relay = greet → respond → extend.'), findsNothing);
  expect(find.text('Market relay'), findsNothing);
  expect(find.text('Check-in relay'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀ → respond → ask price'), findsNothing);
  expect(find.text('Báwo ni? → wellbeing → family'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀. Ó dára. Ẹ́élo ni?'), findsNothing);
  expect(find.text('Mo ń ṣe dáadáa. Ẹ̀bí dára.'), findsNothing);
  expect(find.text('Three-turn market flow.'), findsNothing);
  expect(find.text('Conversation chain.'), findsNothing);
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Good morning'), findsNothing);
  expect(find.text('Your turn…'), findsNothing);
  expect(find.textContaining('Continue in'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_conversationRelay': true,
    });
  });

  test(
    'parser skips unreviewed ConversationRelay-like rows and keeps expert_reviewed prompts',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "conversation_relay",
      "label": "draft",
      "prompt": "Unreviewed relay prompt",
      "expected_response": "Unreviewed expected reply"
    },
    {
      "id": "yo.relay.reviewed",
      "kind": "relay",
      "label": "expert_reviewed",
      "title": "Stored relay",
      "prompt": "Stored relay prompt",
      "expected_response": "Stored expected reply"
    }
  ]
}
''';
      final items = parseConversationRelayReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.prompt, 'Stored relay prompt');
      expect(items.single.expectedResponse, 'Stored expected reply');
      expect(items.single.title, 'Stored relay');
    },
  );

  testWidgets(
    'invented Greeting chain and unreviewed bundled relay prompts are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const ConversationRelayGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(ConversationRelayGame.emptyKey));

      expect(find.byKey(ConversationRelayGame.emptyKey), findsOneWidget);
      _expectNoInventedGreetingOrUnreviewedRelay();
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
          ConversationRelayGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ConversationRelayGame.emptyKey));

      expect(find.byKey(ConversationRelayGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedGreetingOrUnreviewedRelay();

      tester
          .widget<LingEmptyState>(find.byKey(ConversationRelayGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(ConversationRelayGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(ConversationRelayGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedGreetingOrUnreviewedRelay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'a failed check does not invent a partner reply',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          ConversationRelayGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => const [
              ConversationRelayReviewedItem(
                id: 'yo.relay.reviewed',
                prompt: 'Stored relay prompt',
                expectedResponse: 'Stored expected reply',
                culturalNote: 'Stored cultural note',
              ),
            ],
            turnChecker: ({
              required String language,
              required ConversationRelayReviewedItem item,
              required String userTurn,
            }) async {
              throw StateError('gateway unavailable');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(ConversationRelayGame.inputKey));
      await _dismissTutorialIfPresent(tester);

      expect(find.text('Stored relay prompt'), findsOneWidget);
      await tester.enterText(
        find.byKey(ConversationRelayGame.inputKey),
        'Learner stored turn',
      );
      await tester.pump();
      final send = tester.widget<IconButton>(
        find.byKey(ConversationRelayGame.sendKey),
      );
      expect(send.onPressed, isNotNull);
      send.onPressed!();
      await tester.pump();
      await _pumpUntil(
        tester,
        find.byKey(ConversationRelayGame.checkUnavailableKey),
      );

      expect(
        find.byKey(ConversationRelayGame.checkUnavailableKey),
        findsOneWidget,
      );
      expect(
        find.text('The check is unavailable. A partner reply is not shown.'),
        findsOneWidget,
      );
      expect(find.text('Stored expected reply'), findsNothing);
      expect(find.text('Continue in yoruba.'), findsNothing);
      expect(find.textContaining('Continue in'), findsNothing);
      _expectNoInventedGreetingOrUnreviewedRelay();
      await _unmount(tester);
    },
  );
}
