import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/games/gamekit/game_result.dart';
import 'package:lingafriq/games/gamekit/play_shelves.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/learning/learner_model/learner_model_service.dart';
import 'package:lingafriq/navigation/hub_play.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _host(PlayShelfId shelf, {double scale = 1, bool dark = false}) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      theme: dark ? ThemeData.dark() : ThemeData.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: PlayHub(initialRoute: shelf.path),
    ),
  );
}

void _size(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Finder _shelfList() => find.descendant(
  of: find.byType(PlayShelfPage),
  matching: find.byType(ListView),
);

Finder _row(PlayShelfGame game) =>
    find.byKey(PlayHub.gameKey(game.key), skipOffstage: false);

/// Rows the shelf has handed to its list, built or not.
int _listedRows(WidgetTester tester) =>
    tester.widget<ListView>(_shelfList()).childrenDelegate.estimatedChildCount!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(<String, Object>{
    'learning_language': 'yoruba',
    'first_use_tip_dismissed_tip.games': true,
  });

  final List<PlayShelfGame> games = playGamesOnShelf(PlayShelfId.culture);

  testWidgets('a long shelf builds only its first games when it opens', (
    tester,
  ) async {
    _size(tester, const Size(390, 320));
    await tester.pumpWidget(_host(PlayShelfId.culture));
    await tester.pumpAndSettle();

    expect(_row(games.first), findsOneWidget);
    expect(_row(games.last), findsNothing);
    expect(
      tester.widget<ListView>(_shelfList()).childrenDelegate,
      isA<SliverChildBuilderDelegate>(),
    );
    expect(_listedRows(tester), lessThan(games.length));
  });

  testWidgets('scrolling a shelf loads the remaining games in pages', (
    tester,
  ) async {
    _size(tester, const Size(390, 320));
    await tester.pumpWidget(_host(PlayShelfId.culture));
    await tester.pumpAndSettle();
    final int firstPage = _listedRows(tester);

    await tester.drag(_shelfList(), const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(_listedRows(tester), greaterThan(firstPage));

    await tester.scrollUntilVisible(
      find.byKey(PlayHub.gameKey(games.last.key)),
      200,
      scrollable: find.descendant(
        of: _shelfList(),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Back to Play'),
      200,
      scrollable: find.descendant(
        of: _shelfList(),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Back to Play'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayHubPage), findsOneWidget);
  });

  testWidgets('a tall screen fills itself without a scroll', (tester) async {
    _size(tester, const Size(390, 2400));
    await tester.pumpWidget(_host(PlayShelfId.culture));
    await tester.pumpAndSettle();
    for (final PlayShelfGame game in games) {
      expect(_row(game), findsOneWidget, reason: game.key);
    }
    expect(find.text('Back to Play'), findsOneWidget);
  });

  testWidgets('paged rows fit at 200 percent text in dark mode', (
    tester,
  ) async {
    _size(tester, const Size(390, 640));
    await tester.pumpWidget(_host(PlayShelfId.culture, scale: 2, dark: true));
    await tester.pumpAndSettle();
    await tester.drag(_shelfList(), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('each page adds a fixed number of games and stops at the end', () {
    const int total = kPlayShelfPageSize + 3;
    expect(nextPlayShelfLoadedCount(0, total), kPlayShelfPageSize);
    expect(nextPlayShelfLoadedCount(kPlayShelfPageSize, total), total);
    expect(nextPlayShelfLoadedCount(0, 0), 0);
  });

  test('mastery chips are read only for the games on a page', () {
    GameMasterySessionRecord record(String gameId) => GameMasterySessionRecord(
      sessionId: gameId,
      gameId: gameId,
      learnerId: '7',
      language: 'yoruba',
      completedAt: DateTime.utc(2026, 1, 2),
      practiceNotScored: false,
      skillIdsTouched: const <String>[],
      skillDeltas: const <GameMasterySkillDelta>[
        GameMasterySkillDelta(
          skillId: 'yo_paging_skill',
          masteryBefore: 0.2,
          masteryAfter: 0.4,
        ),
      ],
    );
    final Map<String, List<ArcadeMasteryChip>> chips = arcadeMasteryChipsByGame(
      learnerId: '7',
      records: <GameMasterySessionRecord>[
        record('flashcard_focus'),
        record('matching_pairs'),
      ],
      learnerModel: LearnerModelService.instance,
      onlyGames: const <String>['flashcard-focus'],
    );
    expect(arcadeMasteryChipsFor(chips, 'flashcard-focus'), hasLength(1));
    expect(arcadeMasteryChipsFor(chips, 'matching-pairs'), isEmpty);
  });
}
