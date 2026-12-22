import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/quiz_chef_screen.dart';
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
      sessionId: 'sess_quiz_chef_test',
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

void _expectNoUnreviewedQuizChefContent() {
  expect(find.text('Which word means "to cook"?'), findsNothing);
  expect(find.text('Se ounjẹ'), findsNothing);
  expect(find.text('Simmer'), findsNothing);
  expect(find.text('Plantain'), findsNothing);
  expect(find.text('Greeting pot'), findsNothing);
  expect(find.text('Which is afternoon greeting?'), findsNothing);
  expect(find.text('Ẹ kú ọ̀sán'), findsNothing);
  expect(find.text('Respect pot'), findsNothing);
  expect(find.textContaining('(alt)'), findsNothing);
  expect(find.text("Chef's Proverb"), findsNothing);
  expect(find.text('Recipe Progress'), findsNothing);
  expect(find.text('Verbs'), findsNothing);
  expect(find.text('Nouns'), findsNothing);
  expect(find.text('Adjectives'), findsNothing);
  expect(find.text('Add to Recipe'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('parser skips unreviewed QuizChef-like rows and keeps expert_reviewed recipes',
      () {
    const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "recipe",
      "label": "draft",
      "instruction": "Unreviewed simmer step",
      "choices": ["A", "B"],
      "correct": "A"
    },
    {
      "id": "yo.recipe.reviewed",
      "kind": "recipe",
      "label": "expert_reviewed",
      "instruction": "Reviewed wash step",
      "choices": ["Wash the leaves", "Skip the wash"],
      "correct": "Wash the leaves"
    }
  ]
}
''';
    final items = parseQuizChefReviewedItemsFromJson(raw, language: 'yoruba');
    expect(items, hasLength(1));
    expect(items.single.stepText, 'Reviewed wash step');
    expect(items.single.choices, ['Wash the leaves', 'Skip the wash']);
  });

  testWidgets(
    'opening Quiz Chef does not show hardcoded templates or unreviewed bundled scenarios',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const QuizChefGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(QuizChefGame.emptyKey));

      expect(find.byKey(QuizChefGame.emptyKey), findsOneWidget);
      _expectNoUnreviewedQuizChefContent();
      expect(find.text('Ẹ kú àárọ̀'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing reviewed recipes show empty or unavailable with Retry',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          QuizChefGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => const [],
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(QuizChefGame.emptyKey));

      expect(find.byKey(QuizChefGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoUnreviewedQuizChefContent();

      if (find.text('Skip').evaluate().isNotEmpty) {
        await tester.tap(find.text('Skip'));
        await tester.pump();
      }
      await tester.ensureVisible(find.text('Retry'));
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await _pumpUntil(tester, find.byKey(QuizChefGame.emptyKey));
      expect(find.byKey(QuizChefGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoUnreviewedQuizChefContent();
      await _unmount(tester);
    },
  );
}
