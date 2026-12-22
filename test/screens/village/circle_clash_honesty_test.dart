import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/social/tribe_vs_tribe_screen.dart';
import 'package:lingafriq/screens/village/inter_tribe_leaderboard_screen.dart';
import 'package:lingafriq/widgets/social/tribe_vs_tribe_card.dart';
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
late Dio _dio;

Widget _host(Widget home, {Object? arguments}) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      client.overrideWithValue(_dio),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) {
            if (arguments == null) return home;
            return Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                settings: RouteSettings(arguments: arguments),
                builder: (_) => home,
              ),
            );
          },
        ),
      ),
    ),
  );
}

const _inventedLeaderboard = <String>[
  'Warriors',
  'Scholars',
  'Voices',
  'Traders',
  'Night Owls',
  'Storytellers',
  'Flamekeepers',
  '56800',
  '48200',
  '41600',
  '38900',
  '35400',
  '32100',
  '29800',
  '35,400 XP',
  'Your Tribe — Night Owls',
  '#14',
];

void _expectNone(List<String> values) {
  for (final value in values) {
    expect(find.text(value), findsNothing);
    expect(find.textContaining(value), findsNothing);
  }
}

void _expectNoInventedCircleClash() {
  _expectNone(_inventedLeaderboard);
}

bool _isVillageFeedOrVoice(RequestOptions request) {
  final path = '${request.path} ${request.uri.path}';
  return path.contains('/feed') || path.contains('/voice-messages');
}

Future<void> _pumpLoaded(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    adapter = _RecordingAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = adapter;
  });

  test('default leaderboard loader reads route args only and ignores feed posts',
      () async {
    expect(await defaultInterTribeLeaderboardLoader(), isNull);
    expect(
      await defaultInterTribeLeaderboardLoader(
        routeArgs: <String, dynamic>{
          'posts': [
            {'author': 'Feed Author', 'body': 'Village feed post'},
          ],
          'feed': [
            {'author': 'Feed Author', 'content': 'Village feed post'},
          ],
          'voiceMessages': [
            {'name': 'Voice Author', 'duration': '0:12'},
          ],
        },
      ),
      isNull,
    );
    expect(
      adapter.requests.where(_isVillageFeedOrVoice),
      isEmpty,
    );
  });

  testWidgets(
    'live inter-tribe leaderboard hides Warriors, Scholars, Night Owls, 56800, 48200, and 35,400 XP',
    (tester) async {
      await _setSurface(tester);

      await tester.pumpWidget(_host(const InterTribeLeaderboardScreen()));
      await _pumpLoaded(tester);

      _expectNoInventedCircleClash();
      expect(find.text('Warriors'), findsNothing);
      expect(find.text('Scholars'), findsNothing);
      expect(find.text('Night Owls'), findsNothing);
      expect(find.text('56800'), findsNothing);
      expect(find.text('48200'), findsNothing);
      expect(find.text('35,400 XP'), findsNothing);
      expect(find.textContaining('56800'), findsNothing);
      expect(find.textContaining('48200'), findsNothing);
      expect(find.textContaining('35,400'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'missing ranking shows Unavailable and Retry',
    (tester) async {
      await _setSurface(tester);

      var calls = 0;
      await tester.pumpWidget(
        _host(
          InterTribeLeaderboardScreen(
            leaderboardLoader: ({routeArgs}) async {
              calls += 1;
              return null;
            },
          ),
        ),
      );
      await _pumpLoaded(tester);

      expect(calls, 1);
      _expectNoInventedCircleClash();
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await _pumpLoaded(tester);

      expect(calls, 2);
      expect(find.text('Unavailable'), findsOneWidget);
      _expectNoInventedCircleClash();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'injected real rows are the only rows shown',
    (tester) async {
      await _setSurface(tester);

      await tester.pumpWidget(
        _host(
          InterTribeLeaderboardScreen(
            leaderboardLoader: ({routeArgs}) async => <String, dynamic>{
              'leaderboard': [
                {'name': 'Study Circle A', 'xp': 12},
                {'name': 'Study Circle B'},
                {'name': 'Study Circle C', 'xp': 4},
              ],
              'yourTribe': {'name': 'Study Circle A', 'xp': 12, 'rank': 1},
            },
          ),
        ),
      );
      await _pumpLoaded(tester);

      expect(find.text('Study Circle A'), findsWidgets);
      expect(find.text('Study Circle B'), findsOneWidget);
      expect(find.text('Study Circle C'), findsOneWidget);
      expect(find.text('12 XP'), findsWidgets);
      expect(find.text('4 XP'), findsOneWidget);
      expect(find.text('Your Tribe — Study Circle A'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(find.text('0 XP'), findsNothing);
      _expectNoInventedCircleClash();
      expect(find.text('Village feed post'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live inter-tribe leaderboard does not call village feed or voice-messages',
    (tester) async {
      await _setSurface(tester);

      await tester.pumpWidget(_host(const InterTribeLeaderboardScreen()));
      await _pumpLoaded(tester);

      expect(
        adapter.requests.where(_isVillageFeedOrVoice),
        isEmpty,
      );
      _expectNoInventedCircleClash();
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await _pumpLoaded(tester);

      expect(
        adapter.requests.where(_isVillageFeedOrVoice),
        isEmpty,
      );
      expect(find.text('Unavailable'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'route args with real ranking rows render without invented tribes',
    (tester) async {
      await _setSurface(tester);

      await tester.pumpWidget(
        _host(
          const InterTribeLeaderboardScreen(),
          arguments: <String, dynamic>{
            'rankings': [
              {'name': 'Study Circle A', 'xp': 9},
            ],
          },
        ),
      );
      await _pumpLoaded(tester);

      expect(find.text('Study Circle A'), findsOneWidget);
      expect(find.text('9 XP'), findsOneWidget);
      _expectNoInventedCircleClash();
      expect(
        adapter.requests.where(_isVillageFeedOrVoice),
        isEmpty,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'tribe vs tribe card hides missing scores instead of showing 0',
    (tester) async {
      await _setSurface(tester);

      await tester.pumpWidget(
        _host(
          TribeVsTribeCard(
            eventName: 'Study Circle Clash',
            participatingTribes: const ['Study Circle A', 'Study Circle B'],
            tribeScores: const {'Study Circle A': 12},
            startDate: DateTime(2026, 1, 1),
            endDate: DateTime(2026, 12, 31),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Study Circle Clash'), findsOneWidget);
      expect(find.text('Study Circle A'), findsOneWidget);
      expect(find.text('Study Circle B'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      _expectNoInventedCircleClash();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'live tribe vs tribe screen stays honest when competitions API has no ranking',
    (tester) async {
      await _setSurface(tester);

      await tester.pumpWidget(_host(const TribeVsTribeScreen()));
      await _pumpLoaded(tester);
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Weekend Tribe Battle'), findsNothing);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('Igbo'), findsNothing);
      expect(find.text('Hausa'), findsNothing);
      _expectNoInventedCircleClash();
      expect(
        adapter.requests.where(_isVillageFeedOrVoice),
        isEmpty,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
