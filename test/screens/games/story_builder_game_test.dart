import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/models/game/phrase_card_model.dart';
import 'package:lingafriq/models/offline/local_lesson.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:lingafriq/providers/game_provider.dart';
import 'package:lingafriq/screens/games/story_builder_circle_share.dart';
import 'package:lingafriq/screens/games/game_mastery_results_screen.dart';
import 'package:lingafriq/screens/games/story_builder_game.dart';
import 'package:lingafriq/services/lazy_game_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

StoryBuilderItem _item({
  required String id,
  required String prompt,
  required String expectedResponse,
  String? audioPath,
}) {
  return StoryBuilderItem(
    id: id,
    prompt: prompt,
    expectedResponse: expectedResponse,
    audioPath: audioPath,
  );
}

LocalLesson _unreviewedLesson() {
  return LocalLesson(
    id: 'lesson_story_1',
    title: 'Market day',
    content: 'Start: Ẹ kú ọ̀sán at ọjà…',
    language: 'Yoruba',
    level: 'A1',
    downloadedAt: DateTime.utc(2026, 1, 1),
    metadata: const {
      'type': 'story',
      'expected_response': 'Continue with Mo fẹ́ and Ẹ ṣé',
    },
  );
}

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
      sessionId: 'sess_story_builder_test',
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

class _FixedAge extends AgePolicyNotifier {
  _FixedAge(this.policy);
  final AgePolicyState? policy;
  @override
  Future<AgePolicyState> build() async {
    final p = policy;
    if (p == null) throw StateError('no policy');
    return p;
  }
}

Widget _host(Widget child, {AgePolicyState? age, bool fixAge = false}) {
  return ProviderScope(
    overrides: [
      if (fixAge) agePolicyProvider.overrideWith(() => _FixedAge(age)),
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('missing reviewed stories stay empty and ignore unreviewed lessons', () {
    final result = selectStoryBuilderItems(reviewed: const []);
    expect(result.kind, StoryBuilderLoadKind.empty);
    expect(result.items, isEmpty);

    final fromLessons = storyBuilderItemsFromLessons(
      lessons: [_unreviewedLesson()],
      language: 'Yoruba',
    );
    expect(fromLessons, isEmpty);
    expect(storyBuilderHasRealAudio(null), isFalse);
    expect(storyBuilderHasRealAudio(''), isFalse);
  });

  testWidgets('empty reviewed stories show retry and no sample pool', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        StoryBuilderGame(
          language: 'Yoruba',
          reviewedItemsResolver: (_) => const [],
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(StoryBuilderGame.emptyKey));

    expect(find.byKey(StoryBuilderGame.emptyKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Xhosa Village'), findsNothing);
    expect(find.text('Skip this beat'), findsNothing);
    expect(find.text('Ẹ kú àárọ̀'), findsNothing);
    expect(find.text('Market day'), findsNothing);
    expect(find.text('Score'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('store failure shows unavailable with retry', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        StoryBuilderGame(
          language: 'Yoruba',
          reviewedItemsResolver: (_) => throw StateError('store closed'),
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(StoryBuilderGame.unavailableKey));

    expect(find.byKey(StoryBuilderGame.unavailableKey), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Xhosa Village'), findsNothing);
    expect(find.text('Skip this beat'), findsNothing);
    expect(find.text('Score'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('ending a real round opens shared mastery results without a score',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _host(
        StoryBuilderGame(
          language: 'Yoruba',
          reviewedItemsResolver: (_) => [
            _item(
              id: '1',
              prompt: 'Mo wà ní ọjà.',
              expectedResponse: 'Mo fẹ́ ra ẹja.',
            ),
          ],
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(StoryBuilderGame.choiceKey));

    expect(find.text('Mo wà ní ọjà.'), findsOneWidget);
    expect(find.text('Score'), findsNothing);
    expect(find.text('Xhosa Village'), findsNothing);

    tester
        .widget<GestureDetector>(find.byKey(StoryBuilderGame.readAloudKey))
        .onTap!();
    await tester.pump();
    tester.takeException();
    expect(find.byKey(StoryBuilderGame.audioMissingKey), findsOneWidget);

    tester
        .widget<GestureDetector>(find.byKey(StoryBuilderGame.choiceKey))
        .onTap!();
    await tester.pump();
    tester.takeException();
    await tester.pump(const Duration(milliseconds: 1600));
    await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));

    expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
    expect(find.textContaining('Final Score'), findsNothing);
    expect(find.byKey(GameMasteryResultsScreen.scoreKey), findsNothing);
    await _unmount(tester);
  });

  test('circle share age gate blocks everyone who is not a confirmed adult', () {
    for (final band in ['teen', 'child', 'unknown', '', null]) {
      expect(
        storyShareBlockedForAge(ageBand: band, socialSurfacesBlocked: false),
        isTrue,
        reason: 'band=$band',
      );
    }
    expect(
      storyShareBlockedForAge(ageBand: 'adult', socialSurfacesBlocked: true),
      isTrue,
    );
    expect(
      storyShareBlockedForAge(ageBand: 'Adult', socialSurfacesBlocked: false),
      isFalse,
    );
  });

  test('circle share offers joined circles only and keeps missing names unlabeled', () {
    final sectioned = storyShareJoinedCircles({
      'ok': true,
      'joined': [
        {'id': 'c1', 'name': 'Ìdílé'},
        {'id': 'c2'},
        {'name': 'no id'},
      ],
      'suggested': [
        {'id': 's1', 'name': 'Suggested'},
      ],
    });
    expect(sectioned.map((c) => c.id), ['c1', 'c2']);
    expect(sectioned[0].name, 'Ìdílé');
    expect(sectioned[1].name, isNull);
    final legacy = storyShareJoinedCircles({
      'ok': true,
      'circles': [
        {'id': 'c9', 'name': 'Mine'},
      ],
    });
    expect(legacy.single.id, 'c9');
    expect(storyShareJoinedCircles({'ok': false}), isEmpty);
  });

  Future<void> finishStory(WidgetTester tester) async {
    await _pumpUntil(tester, find.byKey(StoryBuilderGame.choiceKey));
    tester
        .widget<GestureDetector>(find.byKey(StoryBuilderGame.choiceKey))
        .onTap!();
    await tester.pump();
    tester.takeException();
    await tester.pump(const Duration(milliseconds: 1600));
    await _pumpUntil(tester, find.byType(GameMasteryResultsScreen));
    await _pumpUntil(
      tester,
      find.byKey(StoryBuilderCircleShareButton.buttonKey),
    );
  }

  StoryBuilderGame oneBeatStory({
    StoryShareCirclesLoader? loader,
    StorySharePoster? poster,
  }) {
    return StoryBuilderGame(
      language: 'Yoruba',
      reviewedItemsResolver: (_) => [
        _item(
          id: '1',
          prompt: 'Mo wà ní ọjà.',
          expectedResponse: 'Mo fẹ́ ra ẹja.',
        ),
      ],
      shareCirclesLoader: loader,
      sharePoster: poster,
    );
  }

  testWidgets('teen share to a circle is blocked with the policy message and nothing is sent',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var loads = 0;
    final posts = <String>[];

    await tester.pumpWidget(
      _host(
        oneBeatStory(
          loader: () async {
            loads++;
            return {'ok': true, 'joined': []};
          },
          poster: (id, story) async => posts.add(id),
        ),
        fixAge: true,
        age: const AgePolicyState(
          ageBand: 'teen',
          socialSurfacesBlocked: true,
        ),
      ),
    );
    await finishStory(tester);
    expect(find.byType(GameMasteryResultsScreen), findsOneWidget);
    await tester.tap(find.byKey(StoryBuilderCircleShareButton.buttonKey));
    await _pumpUntil(
      tester,
      find.byKey(StoryBuilderCircleShareButton.blockedKey),
    );

    expect(find.byKey(StoryBuilderCircleShareButton.blockedKey), findsOneWidget);
    expect(
      find.text(
        'Sharing stories to a circle is not available for learners under 18, so nothing was sent. Your story stays private.',
      ),
      findsOneWidget,
    );
    expect(loads, 0);
    expect(posts, isEmpty);
    await _unmount(tester);
  });

  testWidgets('adult shares the finished story to a joined circle; failed send offers Retry',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final posts = <(String, String)>[];
    var failNext = true;

    await tester.pumpWidget(
      _host(
        oneBeatStory(
          loader: () async => {
            'ok': true,
            'joined': [
              {'id': 'c1', 'name': 'Ìdílé'},
            ],
            'suggested': [
              {'id': 's1', 'name': 'Suggested'},
            ],
          },
          poster: (id, story) async {
            posts.add((id, story));
            if (failNext) {
              failNext = false;
              throw StateError('offline');
            }
          },
        ),
        fixAge: true,
        age: const AgePolicyState(
          ageBand: 'adult',
          socialSurfacesBlocked: false,
        ),
      ),
    );
    await finishStory(tester);
    await tester.tap(find.byKey(StoryBuilderCircleShareButton.buttonKey));
    await _pumpUntil(
      tester,
      find.byKey(StoryBuilderCircleShareButton.circleKey('c1')),
    );
    expect(
      find.byKey(StoryBuilderCircleShareButton.circleKey('s1')),
      findsNothing,
    );

    final circleTile = find.byKey(StoryBuilderCircleShareButton.circleKey('c1'));
    await tester.ensureVisible(circleTile);
    await tester.pump();
    tester.widget<ListTile>(circleTile).onTap!();
    await _pumpUntil(
      tester,
      find.byKey(StoryBuilderCircleShareButton.sendFailedKey),
    );
    final retry = find.descendant(
      of: find.byKey(StoryBuilderCircleShareButton.sendFailedKey),
      matching: find.byType(LingButton),
    );
    expect(tester.widget<LingButton>(retry).label, 'Retry');
    expect(posts, [('c1', 'Mo wà ní ọjà.')]);

    tester.widget<LingButton>(retry).onPressed!();
    await _pumpUntil(
      tester,
      find.byKey(StoryBuilderCircleShareButton.sentKey),
    );
    expect(find.byKey(StoryBuilderCircleShareButton.sentKey), findsOneWidget);
    expect(posts.length, 2);
    await _unmount(tester);
  });
}
