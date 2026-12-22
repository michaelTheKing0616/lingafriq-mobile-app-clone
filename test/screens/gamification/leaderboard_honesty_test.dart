import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/leaderboard_entry_model.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/user_gamification_model.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/gamification_services_provider.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:lingafriq/providers/leaderboard_provider.dart';
import 'package:lingafriq/providers/socket_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/gamification/leaderboard_screen.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart';
import 'package:lingafriq/screens/tabs_view/standings/leader_board_provider.dart'
    as standings;
import 'package:lingafriq/screens/tabs_view/standings/standings_tab_material3.dart';
import 'package:lingafriq/screens/village/inter_tribe_leaderboard_screen.dart';
import 'package:lingafriq/services/age_tier_service.dart';
import 'package:lingafriq/services/gamification/leaderboards_service.dart';
import 'package:lingafriq/services/gamification/socket_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

LeaderboardEntry _entry({
  required String id,
  String? name,
  int? xp,
  int? rank,
  int? streak,
  int? level,
  String? levelTitle,
}) {
  return LeaderboardEntry(
    userId: id,
    username: name,
    xp: xp,
    rank: rank,
    dailyStreak: streak,
    level: level,
    levelTitle: levelTitle,
  );
}

class _FakeBoards extends LeaderboardsService {
  _FakeBoards(this.payload) : super(Dio());
  Map<String, dynamic> payload;
  Object? error;

  @override
  Future<Map<String, dynamic>> getGlobalLeaderboard({
    String period = 'weekly',
    int limit = kLeaderboardPageSize,
    int offset = 0,
  }) async {
    final thrown = error;
    if (thrown != null) throw thrown;
    return payload;
  }
}

class _User extends UserProvider {
  _User(this.user);
  final ProfileModel? user;
  @override
  ProfileModel? build() => user;
}

class _Gam extends GamificationProvider {
  @override
  GamificationState build() =>
      GamificationState(gamification: UserGamificationModel(tribe: 'Yoruba'));
}

class _StandingsAdapter implements HttpClientAdapter {
  _StandingsAdapter(this.body);
  String body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body,
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ProfileModel _ada() => ProfileModel(
      id: 1,
      email: 'ada@example.com',
      username: 'Ada',
      first_name: 'Ada',
      last_name: 'L',
      is_current_user: true,
      rank: null,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 0,
      streak: 5,
    );

List<Override> _boardOverrides({
  required LeaderboardProvider Function() board,
  String? tier,
  ProfileModel? user,
}) {
  return [
    leaderboardProvider.overrideWith(board),
    userProvider.overrideWith(() => _User(user ?? _ada())),
    gamificationProvider.overrideWith(_Gam.new),
    socketServiceProvider.overrideWithValue(GamificationSocketService()),
    leaderboardOnlineProvider.overrideWith((ref) async => true),
    ageTierStatusProvider.overrideWith(
      (ref) async => tier == null
          ? null
          : AgeTierStatus(assigned: true, tier: tier, status: 'active'),
    ),
  ];
}

class _CannedBoard extends LeaderboardProvider {
  _CannedBoard({
    this.global = const [],
    this.error,
  });
  final List<LeaderboardEntry> global;
  final String? error;

  @override
  BaseProviderState build() => BaseProviderState(errorMessage: error);

  @override
  List<LeaderboardEntry> getGlobalLeaderboard() =>
      error != null ? const [] : global;

  @override
  Map<String, dynamic>? get userRanks => null;

  @override
  Future<void> fetchUserRanks(String userId) async {}

  @override
  Future<void> fetchLeaderboards({
    LeaderboardType type = LeaderboardType.global,
    String? tribe,
    String? country,
    String? continent,
  }) async {}
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 400));
}

Finder _retryFinder() {
  return find.byWidgetPredicate((Widget widget) {
    if (widget is Text) {
      final value = widget.data ?? '';
      return value == 'Retry' ||
          value == 'Try again' ||
          value == 'Try Again';
    }
    return false;
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('missing XP, rank, username, streak, and level stay unlabeled', () {
    final rows = parseLeaderboardEntries([
      {
        'user_id': '9',
      },
    ]);
    expect(rows, hasLength(1));
    expect(rows.single.xp, isNull);
    expect(rows.single.rank, isNull);
    expect(rows.single.username, isNull);
    expect(rows.single.dailyStreak, isNull);
    expect(rows.single.level, isNull);
    expect(rows.single.levelTitle, isNull);
  });

  test('stored 0 XP is kept and is not treated as missing', () {
    final rows = parseLeaderboardEntries([
      {
        'user_id': '9',
        'username': 'Amina',
        'xp': 0,
        'rank': 4,
        'daily_streak': 0,
        'level': 1,
      },
    ]);
    expect(rows.single.xp, 0);
    expect(rows.single.dailyStreak, 0);
    expect(rows.single.rank, 4);
    expect(rows.single.username, 'Amina');
    expect(rows.single.level, 1);
  });

  test('level is not calculated from XP when the server omitted level', () {
    final rows = parseLeaderboardEntries([
      {
        'user_id': '9',
        'username': 'Amina',
        'xp': 1840,
        'rank': 1,
      },
    ]);
    expect(rows.single.xp, 1840);
    expect(rows.single.level, isNull);
    expect(rows.single.levelTitle, isNull);
  });

  test('malformed leaderboard payload is not treated as an empty board', () {
    expect(
      () => extractLeaderboardEntriesList({'oops': true}),
      throwsA(isA<FormatException>()),
    );
    expect(extractLeaderboardEntriesList({'entries': []}), isEmpty);
  });

  test('standings parse keeps missing points and rank unlabeled', () {
    final page = standings.parseStandingsPayload({
      'results': [
        {'id': 2, 'username': 'Kwame', 'nationality': 'GH'},
        {
          'id': 3,
          'username': 'Amina',
          'nationality': 'NG',
          'completed_point': 0,
          'rank': 2,
        },
      ],
    });
    expect(page.facts[2]!.points, isNull);
    expect(page.facts[2]!.rank, isNull);
    expect(page.facts[3]!.points, 0);
    expect(page.facts[3]!.rank, 2);
  });

  test('malformed standings payload is not treated as an empty board', () {
    expect(
      () => standings.parseStandingsPayload({'oops': true}),
      throwsA(isA<FormatException>()),
    );
  });

  test('getUserRank stays null when the learner is absent', () async {
    final service = _FakeBoards({
      'entries': [
        {'user_id': '8', 'username': 'Kwame', 'xp': 10, 'rank': 1},
      ],
    });
    final container = ProviderContainer(
      overrides: [
        leaderboardsServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    final rank = await container
        .read(leaderboardProvider.notifier)
        .getUserRank('1');
    expect(rank, isNull);
  });

  test('failed leaderboard load with nothing stored sets an error', () async {
    final service = _FakeBoards({'entries': []})..error = Exception('offline');
    final container = ProviderContainer(
      overrides: [
        leaderboardsServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);
    await container.read(leaderboardProvider.notifier).fetchLeaderboards();
    expect(container.read(leaderboardProvider).errorMessage, isNotNull);
    expect(
      container.read(leaderboardProvider.notifier).getGlobalLeaderboard(),
      isEmpty,
    );
  });

  testWidgets('live board leaves missing XP and rank unlabeled', (tester) async {
    await _pump(
      tester,
      const LeaderboardScreen(),
      overrides: _boardOverrides(
        board: () => _CannedBoard(
          global: [
            _entry(id: '8', name: 'Kwame'),
            _entry(id: '1', name: 'Ada', xp: 0, rank: 2),
          ],
        ),
      ),
    );
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('0 XP'), findsWidgets);
    expect(find.textContaining('Kwame'), findsWidgets);
    expect(find.text('Rank 0'), findsNothing);
    expect(find.byKey(const Key('lb-champion')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('lb-row-8')),
        matching: find.textContaining('XP'),
      ),
      findsNothing,
    );
    expect(find.byKey(const Key('lb-retry')), findsNothing);
  });

  testWidgets('failed load with nothing stored shows Retry', (tester) async {
    await _pump(
      tester,
      const LeaderboardScreen(),
      overrides: _boardOverrides(
        board: () => _CannedBoard(error: 'Unable to load leaderboard'),
      ),
    );
    expect(find.byKey(const Key('lb-error')), findsOneWidget);
    expect(find.byKey(const Key('lb-retry')), findsOneWidget);
    expect(find.byKey(const Key('lb-empty')), findsNothing);
    expect(_retryFinder(), findsWidgets);
  });

  testWidgets('malformed load with nothing stored shows Retry', (tester) async {
    final service = _FakeBoards({'oops': true});
    await _pump(
      tester,
      const LeaderboardScreen(),
      overrides: [
        ..._boardOverrides(board: LeaderboardProvider.new),
        leaderboardsServiceProvider.overrideWithValue(service),
      ],
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('lb-error')), findsOneWidget);
    expect(find.byKey(const Key('lb-retry')), findsOneWidget);
    expect(find.byKey(const Key('lb-empty')), findsNothing);
  });

  testWidgets('child and teen boards hide other learner names', (tester) async {
    final board = [
      _entry(id: '8', name: 'Kwame', xp: 20, rank: 1),
      _entry(id: '1', name: 'Ada', xp: 10, rank: 2),
    ];
    await _pump(
      tester,
      const LeaderboardScreen(),
      overrides: _boardOverrides(
        board: () => _CannedBoard(global: board),
        tier: 'child',
      ),
    );
    expect(find.text('Kwame'), findsNothing);
    expect(find.text('Learner 1'), findsWidgets);

    await _pump(
      tester,
      const LeaderboardScreen(),
      overrides: _boardOverrides(
        board: () => _CannedBoard(global: board),
        tier: 'teen',
      ),
    );
    expect(find.text('Kwame'), findsNothing);
    expect(find.text('Learner 1'), findsWidgets);
  });

  testWidgets('missing username does not invent Y or Unknown', (tester) async {
    await _pump(
      tester,
      const LeaderboardScreen(),
      overrides: _boardOverrides(
        board: () => _CannedBoard(
          global: [
            _entry(id: '1', xp: 12, rank: 1),
          ],
        ),
        user: ProfileModel(
          id: 1,
          email: 'ada@example.com',
          username: '',
          first_name: 'Ada',
          last_name: 'L',
          is_current_user: true,
          rank: null,
          nationality: 'NG',
          agree_to_privacy_terms: true,
          avatar: null,
          completed_point: 0,
        ),
      ),
    );
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('?'), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('lb-me')),
        matching: find.text('Y'),
      ),
      findsNothing,
    );
  });

  testWidgets('standings leave missing points unlabeled and do not rank by list order',
      (tester) async {
    final dio = Dio()
      ..httpClientAdapter = _StandingsAdapter(
        '{"results":[{"id":2,"username":"Kwame","nationality":"GH"},{"id":3,"username":"Amina","nationality":"NG","completed_point":0,"rank":2}]}',
      );
    await _pump(
      tester,
      const StandingsTabMaterial3(),
      overrides: [
        client.overrideWithValue(dio),
        userProvider.overrideWith(() => _User(_ada())),
      ],
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Kwame'), findsOneWidget);
    expect(find.text('Amina'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1st'), findsNothing);
    expect(find.text('2nd'), findsOneWidget);
  });

  testWidgets('malformed standings load shows Retry', (tester) async {
    final dio = Dio()..httpClientAdapter = _StandingsAdapter('{"oops":true}');
    await _pump(
      tester,
      const StandingsTabMaterial3(),
      overrides: [
        client.overrideWithValue(dio),
        userProvider.overrideWith(() => _User(_ada())),
      ],
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(_retryFinder(), findsOneWidget);
    expect(find.text('Kwame'), findsNothing);
  });

  test('inter-tribe missing XP stays unlabeled and ranks are not invented', () {
    final rows = interTribeLeaderboardRows([
      {'name': 'Yoruba'},
      {'name': 'Igbo', 'xp': 0, 'rank': 2},
    ]);
    expect(rows[0].containsKey('xp'), isFalse);
    expect(rows[0].containsKey('rank'), isFalse);
    expect(rows[1]['xp'], 0);
    expect(rows[1]['rank'], 2);

    final payload = interTribeLeaderboardPayloadFromMap({
      'leaderboard': [
        {'name': 'Yoruba'},
        {'name': 'Igbo', 'xp': 4},
      ],
      'yourTribe': {'name': 'Yoruba'},
    });
    expect(payload, isNotNull);
    final your = payload!['yourTribe'] as Map<String, dynamic>;
    expect(your.containsKey('rank'), isFalse);
    expect(your.containsKey('xp'), isFalse);
  });
}
