import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/gamification/tribe_selection_screen.dart';
import 'package:lingafriq/screens/village/my_tribe_screen.dart';
import 'package:lingafriq/screens/village/tribe_discovery_screen.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/gamification_services_provider.dart';
import 'package:lingafriq/screens/village/tribe_hub_screen.dart';
import 'package:lingafriq/services/gamification/tribes_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{"ok":true,"posts":[{"author":"Feed Author","body":"Village feed post"}],'
      '"data":[{"name":"Voice Author","duration":"0:12"}]}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late SharedPreferences _prefs;

class _FakeTribesService extends TribesService {
  _FakeTribesService({
    this.memberships = const <Map<String, dynamic>>[],
    this.details = const <String, dynamic>{},
    this.activities = const <dynamic>[],
  }) : super(Dio());

  final List<Map<String, dynamic>> memberships;
  final Map<String, dynamic> details;
  final List<dynamic> activities;

  @override
  Future<List<Map<String, dynamic>>> getUserTribes(String userId) async {
    return memberships;
  }

  @override
  Future<Map<String, dynamic>> getTribe(String tribeId) async {
    return details;
  }

  @override
  Future<List<dynamic>> getTribeActivity(String tribeId) async {
    return activities;
  }
}

Widget _host(Widget home, {TribesService? tribesService}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      if (tribesService != null)
        tribesServiceProvider.overrideWithValue(tribesService),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

const _inventedHub = <String>[
  '18 Active Seekers',
  '32 Members',
  'Night Owls',
  '10 Day Streak',
  '100 Words',
  'Village Level Elder',
];

const _inventedDiscovery = <String>[
  'Warriors',
  '1284',
  'Scholars',
  '968',
  'Traders',
  '756',
  'Voices',
  '642',
  '48200',
];

const _inventedMyTribe = <String>[
  'Amina K.',
  'Kwame O.',
  'Lila S.',
  'Juma M.',
  'Kwame completed Lesson 14',
  'Lila shared a proverb',
  'Amina earned "Fire Starter" badge',
  'Tribe duel won vs Scholars!',
];

void _expectNone(List<String> values) {
  for (final value in values) {
    expect(find.text(value), findsNothing);
    expect(find.textContaining(value), findsNothing);
  }
}

void _expectNoInventedTribeActivity() {
  _expectNone(_inventedHub);
  _expectNone(_inventedDiscovery);
  _expectNone(_inventedMyTribe);
  expect(find.text('18'), findsNothing);
  expect(find.text('32 Members'), findsNothing);
  expect(find.textContaining('Active Seekers'), findsNothing);
}

Future<void> _pumpLoaded(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('default tribe loaders read route args only and skip village APIs',
      () async {
    expect(await defaultTribeHubLoader(), isNull);
    expect(await defaultTribeDiscoveryLoader(), isNull);
    expect(await defaultMyTribeLoader(), isNull);
    expect(
      await defaultTribeHubLoader(
        routeArgs: <String, dynamic>{
          'posts': [
            {'author': 'Feed Author', 'body': 'Village feed post'},
          ],
          'feed': [
            {'author': 'Feed Author', 'content': 'Village feed post'},
          ],
        },
      ),
      isNull,
    );
    expect(
      await defaultMyTribeLoader(
        routeArgs: <String, dynamic>{
          'posts': [
            {'author': 'Feed Author', 'body': 'Village feed post'},
          ],
        },
      ),
      isNull,
    );
    expect(adapter.requests, isEmpty);
    expect(
      adapter.requests.where(
        (request) =>
            request.path.contains('/feed') ||
            request.uri.path.contains('/feed') ||
            request.path.contains('/voice-messages') ||
            request.uri.path.contains('/voice-messages'),
      ),
      isEmpty,
    );
  });

  testWidgets(
    'live tribe hub stays unavailable and hides invented seekers and members',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(_host(const TribeHubScreen()));
      await _pumpLoaded(tester);

      _expectNoInventedTribeActivity();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('This content is not available yet.'), findsOneWidget);
      expect(adapter.requests, isEmpty);

      await tester.tap(find.text('Retry'));
      await _pumpLoaded(tester);

      expect(find.text('Unavailable'), findsOneWidget);
      _expectNoInventedTribeActivity();
      expect(adapter.requests, isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live tribe discovery stays unavailable and hides invented tribe counts',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          TribeDiscoveryScreen(
            discoveryLoader: ({routeArgs}) async => null,
          ),
        ),
      );
      await _pumpLoaded(tester);

      _expectNoInventedTribeActivity();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await _pumpLoaded(tester);
      expect(find.text('Unavailable'), findsOneWidget);
      _expectNoInventedTribeActivity();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live my tribe stays unavailable and hides invented feed and leaderboard',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      var calls = 0;
      await tester.pumpWidget(
        _host(
          MyTribeScreen(
            tribeLoader: ({routeArgs}) async {
              calls += 1;
              return null;
            },
          ),
        ),
      );
      await _pumpLoaded(tester);

      expect(calls, 1);
      _expectNoInventedTribeActivity();
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await _pumpLoaded(tester);

      expect(calls, 2);
      _expectNoInventedTribeActivity();
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'tribe selection hides invented counts when members_count is missing',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          TribeSelectionScreen(
            tribesLoader: () async => <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 'circle-1',
                'name': 'Study Circle A',
              },
            ],
          ),
        ),
      );
      await _pumpLoaded(tester);
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Study Circle A'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      _expectNoInventedTribeActivity();
      expect(find.text('1284'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'tribe selection missing loader data shows Unavailable and Retry',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      var calls = 0;
      await tester.pumpWidget(
        _host(
          TribeSelectionScreen(
            tribesLoader: () async {
              calls += 1;
              return null;
            },
          ),
        ),
      );
      await _pumpLoaded(tester);
      await tester.pump(const Duration(milliseconds: 50));

      expect(calls, 1);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedTribeActivity();

      await tester.tap(find.text('Retry'));
      await _pumpLoaded(tester);
      await tester.pump(const Duration(milliseconds: 50));

      expect(calls, 2);
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live tribe screens render only injected tribe roster feed and leaderboard',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          TribeHubScreen(
            hubLoader: ({routeArgs}) async => <String, dynamic>{
              'name': 'Study Circle A',
              'members_count': 2,
              'members': [
                {'name': 'Nia B.'},
                {'name': 'Kojo D.'},
              ],
            },
          ),
        ),
      );
      await _pumpLoaded(tester);

      expect(find.text('Study Circle A'), findsOneWidget);
      expect(find.text('2 Members'), findsOneWidget);
      expect(find.text('Nia B.'), findsOneWidget);
      expect(find.text('Kojo D.'), findsOneWidget);
      _expectNoInventedTribeActivity();

      await tester.pumpWidget(
        _host(
          TribeDiscoveryScreen(
            discoveryLoader: ({routeArgs}) async => <String, dynamic>{
              'tribes': [
                {'name': 'Study Circle A', 'members_count': 2},
              ],
              'leaderboard': [
                {'name': 'Study Circle A', 'xp': 12},
              ],
            },
          ),
        ),
      );
      await _pumpLoaded(tester);

      expect(find.text('Study Circle A'), findsWidgets);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('12 XP'), findsOneWidget);
      _expectNoInventedTribeActivity();

      await tester.pumpWidget(
        _host(
          MyTribeScreen(
            tribeLoader: ({routeArgs}) async => <String, dynamic>{
              'name': 'Study Circle A',
              'feed': [
                {'text': 'Nia finished a review set', 'name': 'Nia B.'},
              ],
              'leaderboard': [
                {'name': 'Nia B.', 'xp': 12},
              ],
            },
          ),
        ),
      );
      await _pumpLoaded(tester);

      expect(find.text('Study Circle A'), findsOneWidget);
      expect(find.text('Nia finished a review set'), findsOneWidget);
      expect(find.text('Nia B.'), findsOneWidget);
      _expectNoInventedTribeActivity();
      expect(find.text('Village feed post'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'no-argument my tribe renders the authenticated tribe and hides invented rows',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          const MyTribeScreen(),
          tribesService: _FakeTribesService(
            memberships: <Map<String, dynamic>>[
              <String, dynamic>{
                'tribe_id': 'circle-1',
                'tribe': <String, dynamic>{
                  'id': 'circle-1',
                  'name': 'Study Circle A',
                },
              },
            ],
            details: <String, dynamic>{
              'success': true,
              'data': <String, dynamic>{
                'id': 'circle-1',
                'name': 'Study Circle A',
                'members': [
                  <String, dynamic>{'name': 'Nia B.'},
                ],
              },
            },
            activities: <dynamic>[
              <String, dynamic>{
                'name': 'Nia B.',
                'text': 'Nia finished a review set',
              },
            ],
          ),
        ),
      );
      await _pumpLoaded(tester);
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Study Circle A'), findsOneWidget);
      expect(find.text('Nia B.'), findsWidgets);
      expect(find.text('Nia finished a review set'), findsOneWidget);
      expect(find.text('Village feed post'), findsNothing);
      _expectNoInventedTribeActivity();
      expect(adapter.requests, isEmpty);
      expect(
        adapter.requests.where(
          (request) =>
              request.path.contains('/feed') ||
              request.uri.path.contains('voice-messages'),
        ),
        isEmpty,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'no-argument my tribe stays unavailable when the learner has no tribe',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          const MyTribeScreen(),
          tribesService: _FakeTribesService(),
        ),
      );
      await _pumpLoaded(tester);
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoInventedTribeActivity();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
