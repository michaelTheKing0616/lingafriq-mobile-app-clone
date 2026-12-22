import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/roleplay_adventure_game.dart';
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
      sessionId: 'sess_roleplay_adventure_test',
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

void _expectNoUnreviewedRoleplayAdventureContent() {
  expect(find.text('Market Greeting'), findsNothing);
  expect(find.text('A vendor greets you warmly at the stall.'), findsNothing);
  expect(find.text('Family Visit'), findsNothing);
  expect(find.text('Transport Hub'), findsNothing);
  expect(find.text('Elder Council'), findsNothing);
  expect(find.text('Festive Gathering'), findsNothing);
  expect(find.text('Respond respectfully'), findsNothing);
  expect(find.text('Switch to English casually'), findsNothing);
  expect(find.text('Stay silent and walk away'), findsNothing);
  expect(find.text('Always greet elders before conducting business.'), findsNothing);
  expect(find.text("Griot's Wisdom"), findsNothing);
  expect(find.text('Respect'), findsNothing);
  expect(find.text('75%'), findsNothing);
  expect(find.text('Voice note from cousin'), findsNothing);
  expect(find.text('First day at work'), findsNothing);
  expect(find.text('Báwo ni? Mo ń rò ẹ. Báwo ni ìlé?'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'parser skips unreviewed RoleplayAdventure-like rows and keeps expert_reviewed scenes',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "roleplay_adventure",
      "label": "draft",
      "prompt": "Unreviewed market stall",
      "choices": ["A", "B"],
      "correct": "A"
    },
    {
      "id": "yo.adventure.reviewed",
      "kind": "roleplay_adventure",
      "label": "expert_reviewed",
      "prompt": "Reviewed greeting at the stall",
      "choices": ["Greet the vendor", "Walk away"],
      "correct": "Greet the vendor"
    }
  ]
}
''';
      final scenes = parseRoleplayAdventureReviewedScenesFromJson(
        raw,
        language: 'yoruba',
      );
      expect(scenes, hasLength(1));
      expect(scenes.single.prompt, 'Reviewed greeting at the stall');
      expect(scenes.single.choices, ['Greet the vendor', 'Walk away']);
    },
  );

  testWidgets(
    'opening Roleplay Adventure does not show fallback scenes or unreviewed bundled scenarios',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const RoleplayAdventureGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(RoleplayAdventureGame.emptyKey));

      expect(find.byKey(RoleplayAdventureGame.emptyKey), findsOneWidget);
      _expectNoUnreviewedRoleplayAdventureContent();
      expect(find.text('Ẹ kú àárọ̀'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing reviewed scenes show empty or unavailable with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          RoleplayAdventureGame(
            language: 'yoruba',
            reviewedScenesResolver: (_) async => const [],
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(RoleplayAdventureGame.emptyKey));

      expect(find.byKey(RoleplayAdventureGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoUnreviewedRoleplayAdventureContent();

      await _pumpUntil(tester, find.text('Skip'), maxPumps: 20);
      if (find.text('Skip').evaluate().isNotEmpty) {
        await tester.tap(find.text('Skip'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
      }
      await tester.ensureVisible(find.text('Retry'));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await _pumpUntil(tester, find.byKey(RoleplayAdventureGame.emptyKey));
      expect(find.byKey(RoleplayAdventureGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoUnreviewedRoleplayAdventureContent();
      await _unmount(tester);
    },
  );
}
