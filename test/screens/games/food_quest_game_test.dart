import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/cultural/food_quest_game.dart';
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
      sessionId: 'sess_food_quest_test',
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

void _expectNoFallbackFoods() {
  expect(find.text('Jollof Rice'), findsNothing);
  expect(find.text('Egusi Soup'), findsNothing);
  expect(find.text('Pounded Yam'), findsNothing);
  expect(find.text('Suya'), findsNothing);
  expect(find.text('Pilau'), findsNothing);
  expect(find.text('Ugali'), findsNothing);
  expect(find.text('Nyama Choma'), findsNothing);
  expect(find.text('Samosas'), findsNothing);
  expect(find.text('Tuwo Shinkafa'), findsNothing);
  expect(find.text('Miyan Kuka'), findsNothing);
  expect(find.text('Fura'), findsNothing);
  expect(find.text('Kilishi'), findsNothing);
  expect(find.text('Ofe Onugbu'), findsNothing);
  expect(find.text('Abacha'), findsNothing);
  expect(find.text('Nkwobi'), findsNothing);
  expect(find.text('Isi Ewu'), findsNothing);
  expect(find.text('Traditional African food'), findsNothing);
}

void _expectNoUnreviewedBundledFoods() {
  expect(find.text('Ẹ kú àárọ̀'), findsNothing);
  expect(find.text('Ẹ kú ọ̀sán'), findsNothing);
  expect(find.text('Good morning (to elders/group)'), findsNothing);
  expect(find.text('Good afternoon'), findsNothing);
}

void _expectNoPaddedOptions() {
  expect(find.text('—'), findsNothing);
}

void _expectNoAccuracyPercents() {
  expect(find.text('Quest Complete!'), findsNothing);
  expect(find.text('Game Complete!'), findsNothing);
  expect(find.textContaining('Accuracy:'), findsNothing);
  expect(find.textContaining('You discovered'), findsNothing);
  expect(find.textContaining('Score:'), findsNothing);
  expect(find.textContaining('%'), findsNothing);
}

void _expectNoInventedPlay() {
  _expectNoFallbackFoods();
  _expectNoUnreviewedBundledFoods();
  _expectNoPaddedOptions();
  _expectNoAccuracyPercents();
}

FoodQuestReviewedItem _reviewedFixture() {
  return const FoodQuestReviewedItem(
    id: 'yo.food.reviewed',
    foodName: 'Stored food',
    description: 'Stored description',
    options: ['Stored food', 'Stored option B'],
    correctAnswer: 'Stored food',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'game_tutorial_v1_foodQuest': true,
    });
  });

  test(
    'parser skips unreviewed FoodQuest rows and keeps expert_reviewed packs',
    () {
      const raw = '''
{
  "language": "yoruba",
  "items": [
    {
      "id": "bundled.unreviewed",
      "kind": "food_quest",
      "label": "draft",
      "food_name": "Jollof Rice",
      "description": "Traditional African food",
      "options": ["Jollof Rice", "Egusi Soup", "Pounded Yam", "—"],
      "correct_answer": "Jollof Rice"
    },
    {
      "id": "yo.food.reviewed",
      "kind": "food_quest",
      "label": "expert_reviewed",
      "food_name": "Stored food",
      "description": "Stored description",
      "options": ["Stored food", "Stored option B"],
      "correct_answer": "Stored food"
    }
  ]
}
''';
      final items = parseFoodQuestReviewedItemsFromJson(
        raw,
        language: 'yoruba',
      );
      expect(items, hasLength(1));
      expect(items.single.foodName, 'Stored food');
      expect(items.single.description, 'Stored description');
      expect(items.single.options, ['Stored food', 'Stored option B']);
      expect(items.single.correctAnswer, 'Stored food');
    },
  );

  testWidgets(
    'fallback foods, unreviewed bundled FoodQuest rows, padded options, and accuracy percents are not shown',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(const FoodQuestGame(language: 'yoruba')),
      );
      await _pumpUntil(tester, find.byKey(FoodQuestGame.emptyKey));

      expect(find.byKey(FoodQuestGame.emptyKey), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);

      await tester.pumpWidget(
        _host(const FoodQuestGame(language: 'swahili')),
      );
      await _pumpUntil(tester, find.byKey(FoodQuestGame.emptyKey));
      expect(find.byKey(FoodQuestGame.emptyKey), findsOneWidget);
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
          FoodQuestGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              loads += 1;
              return const [];
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(FoodQuestGame.emptyKey));

      expect(find.byKey(FoodQuestGame.emptyKey), findsOneWidget);
      expect(find.text('Content under review'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();

      tester
          .widget<LingEmptyState>(find.byKey(FoodQuestGame.emptyKey))
          .onAction();
      await tester.pump();
      await _pumpUntil(tester, find.byKey(FoodQuestGame.emptyKey));
      expect(loads, greaterThan(1));
      expect(find.byKey(FoodQuestGame.emptyKey), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedPlay();
      await _unmount(tester);
    },
  );

  testWidgets(
    'load failure shows LingErrorState with Retry and no fallback foods',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _host(
          FoodQuestGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async {
              throw StateError('pack closed');
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(FoodQuestGame.unavailableKey));

      expect(find.byKey(FoodQuestGame.unavailableKey), findsOneWidget);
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
          FoodQuestGame(
            language: 'yoruba',
            reviewedItemsResolver: (_) async => [_reviewedFixture()],
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Stored description'));

      expect(find.text('Stored description'), findsOneWidget);
      expect(find.text('Stored food'), findsOneWidget);
      expect(find.text('Stored option B'), findsOneWidget);
      _expectNoFallbackFoods();
      _expectNoAccuracyPercents();

      tester
          .widget<InkWell>(
            find.descendant(
              of: find.byKey(FoodQuestGame.optionKey('Stored food')),
              matching: find.byType(InkWell),
            ),
          )
          .onTap!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byKey(FoodQuestGame.finishKey));
      tester.widget<FilledButton>(find.byKey(FoodQuestGame.finishKey)).onPressed!();
      await tester.pump();
      tester.takeException();
      await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

      expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
      expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
      expect(find.text('Quest Complete!'), findsNothing);
      expect(find.textContaining('Accuracy:'), findsNothing);
      expect(find.textContaining('You discovered'), findsNothing);
      await _unmount(tester);
    },
  );
}
