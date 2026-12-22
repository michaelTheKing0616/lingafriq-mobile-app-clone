import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/social/challenge_friend_screen.dart';
import 'package:lingafriq/screens/social/create_friend_quest_screen.dart';
import 'package:lingafriq/screens/social/friend_quests_screen.dart';

class _RouteResponse {
  const _RouteResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;
}

class _HonestyAdapter implements HttpClientAdapter {
  _HonestyAdapter();

  final List<RequestOptions> requests = <RequestOptions>[];
  _RouteResponse quests = const _RouteResponse(
    statusCode: 200,
    body: '{"success":true,"quests":[]}',
  );
  _RouteResponse connections = const _RouteResponse(
    statusCode: 200,
    body: '{"success":true,"data":[]}',
  );
  _RouteResponse friends = const _RouteResponse(
    statusCode: 200,
    body: '{"friends":[]}',
  );
  _RouteResponse createQuest = const _RouteResponse(
    statusCode: 201,
    body: '{"success":true}',
  );
  _RouteResponse sendChallenge = const _RouteResponse(
    statusCode: 201,
    body: '{"success":true}',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = '${options.method} ${options.path} ${options.uri.path}';
    final _RouteResponse response;
    if (path.contains('/api/social/friend-quests') && options.method == 'POST') {
      response = createQuest;
    } else if (path.contains('/api/social/friend-quests')) {
      response = quests;
    } else if (path.contains('/connections')) {
      response = connections;
    } else if (path.contains('/api/social/challenges/create')) {
      response = sendChallenge;
    } else if (path.contains('/api/social/friends')) {
      response = friends;
    } else {
      response = const _RouteResponse(statusCode: 404, body: '{"ok":false}');
    }
    return ResponseBody.fromString(
      response.body,
      response.statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late Dio _dio;
late _HonestyAdapter _adapter;

Widget _host(Widget home) {
  return ProviderScope(
    overrides: [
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
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 50,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

bool _requestedPath(_HonestyAdapter adapter, String fragment) {
  return adapter.requests.any((request) {
    final path = '${request.path} ${request.uri.path}';
    return path.contains(fragment);
  });
}

void _expectNoVoiceMessages() {
  expect(_requestedPath(_adapter, '/voice-messages'), isFalse);
  expect(
    _adapter.requests.where((request) {
      final path = '${request.path} ${request.uri.path}';
      return path.contains('/api/villages/') && path.contains('voice-messages');
    }),
    isEmpty,
  );
}

void _expectNoInventedPeople() {
  expect(find.text('Unknown'), findsNothing);
  expect(find.text('Friend'), findsNothing);
  expect(find.text('User'), findsNothing);
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    _adapter = _HonestyAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
  });

  testWidgets(
    'a stored quest shows stored reward and progress only',
    (tester) async {
      _adapter.quests = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "quests": [
    {
      "id": "q-stored",
      "questType": "complete_lessons",
      "status": "completed",
      "target": 12,
      "totalProgress": 4,
      "rewardXP": 25,
      "participants": [
        {"name": "Amina Yusuf", "username": "amina"},
        {"avatar": "https://example.test/ghost.png"}
      ]
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const FriendQuestsScreen()));
      await _pumpUntil(tester, find.text('Complete Lessons Together'));

      expect(find.text('Target: 12'), findsOneWidget);
      expect(find.text('4 / 12'), findsOneWidget);
      expect(find.text('Reward: +25 XP'), findsOneWidget);
      expect(find.text('Reward: +100 XP'), findsNothing);
      expect(find.text('+100 XP'), findsNothing);
      expect(find.text('0 of 0'), findsNothing);
      expect(find.text('0 / 0'), findsNothing);
      expect(find.text('A'), findsWidgets);
      _expectNoInventedPeople();
      expect(_requestedPath(_adapter, '/api/social/friend-quests'), isTrue);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'missing rewardXP is not shown as +100 XP',
    (tester) async {
      _adapter.quests = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "quests": [
    {
      "id": "q-missing-reward",
      "questType": "earn_xp",
      "status": "completed",
      "participants": [
        {"username": "kofi"}
      ]
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const FriendQuestsScreen()));
      await _pumpUntil(tester, find.text('Earn XP Together'));

      expect(find.text('Earn XP Together'), findsOneWidget);
      expect(find.text('Reward: +100 XP'), findsNothing);
      expect(find.text('+100 XP'), findsNothing);
      expect(find.textContaining('Reward:'), findsNothing);
      expect(find.text('Target: 0'), findsNothing);
      expect(find.text('0 of 0'), findsNothing);
      expect(find.text('0 / 0'), findsNothing);
      expect(find.text('K'), findsWidgets);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'a nameless friend is not shown as Unknown or Friend',
    (tester) async {
      _adapter.connections = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "data": [
    {
      "connected_user_id": {
        "_id": "friend-named",
        "first_name": "Zola",
        "last_name": "Mbeki",
        "username": "zola"
      }
    },
    {
      "connected_user_id": {
        "_id": "",
        "avatar": "https://example.test/ghost.png"
      }
    },
    {
      "connected_user_id": {
        "username": "   ",
        "first_name": "",
        "last_name": ""
      }
    }
  ]
}
''',
      );
      _adapter.friends = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "friends": [
    {"id": "friend-named", "username": "zola", "name": "Zola Mbeki"},
    {"avatar": "https://example.test/ghost.png"},
    {"username": "  ", "name": ""}
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CreateFriendQuestScreen()));
      await _pumpUntil(tester, find.text('Zola Mbeki'));
      await tester.ensureVisible(find.text('Zola Mbeki'));
      await tester.pump();

      expect(find.text('Zola Mbeki'), findsOneWidget);
      expect(find.text('Unknown'), findsNothing);
      expect(find.text('U'), findsNothing);
      expect(find.text('No friends yet'), findsNothing);
      _expectNoVoiceMessages();

      await tester.pumpWidget(_host(const ChallengeFriendScreen()));
      await _pumpUntil(tester, find.text('Zola Mbeki'));

      expect(find.text('Zola Mbeki'), findsOneWidget);
      expect(find.text('Unknown'), findsNothing);
      expect(find.text('Friend'), findsNothing);
      expect(find.text('U'), findsNothing);
      expect(find.text('No friends found'), findsNothing);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'failed quest load shows Retry and does not look like an empty quest list',
    (tester) async {
      _adapter.quests = const _RouteResponse(
        statusCode: 500,
        body: '{"error":"unavailable"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const FriendQuestsScreen()));
      await _pumpUntil(tester, find.text('Try Again'));

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('No quests yet'), findsNothing);
      expect(
        find.text('Create a quest with friends to start learning together!'),
        findsNothing,
      );
      _expectNoVoiceMessages();

      _adapter.quests = const _RouteResponse(
        statusCode: 200,
        body: '{"success":false,"quests":[]}',
      );
      await tester.tap(find.text('Try Again'));
      await _pumpUntil(tester, find.text('Try Again'));

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('No quests yet'), findsNothing);

      _adapter.quests = const _RouteResponse(
        statusCode: 200,
        body: '[]',
      );
      await tester.tap(find.text('Try Again'));
      await _pumpUntil(tester, find.text('Try Again'));

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('No quests yet'), findsNothing);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'failed friend load on create shows Retry and does not look like no friends',
    (tester) async {
      _adapter.connections = const _RouteResponse(
        statusCode: 500,
        body: '{"error":"unavailable"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CreateFriendQuestScreen()));
      await _pumpUntil(tester, find.text('Try Again'));
      await tester.ensureVisible(find.text('Try Again'));
      await tester.pump();

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('No friends yet'), findsNothing);
      expect(find.text('Add friends to invite them to quests'), findsNothing);
      _expectNoVoiceMessages();

      _adapter.connections = const _RouteResponse(
        statusCode: 200,
        body: '{"success":false,"data":[]}',
      );
      await tester.tap(find.text('Try Again'));
      await _pumpUntil(tester, find.text('Try Again'));
      await tester.ensureVisible(find.text('Try Again'));
      await tester.pump();

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('No friends yet'), findsNothing);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'failed friend load on challenge shows Retry and does not look like no friends',
    (tester) async {
      _adapter.friends = const _RouteResponse(
        statusCode: 503,
        body: '{"error":"unavailable"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const ChallengeFriendScreen()));
      await _pumpUntil(tester, find.text('Try Again'));

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('No friends found'), findsNothing);
      _expectNoVoiceMessages();

      _adapter.friends = const _RouteResponse(
        statusCode: 200,
        body: '{}',
      );
      await tester.tap(find.text('Try Again'));
      await _pumpUntil(tester, find.text('Try Again'));

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('No friends found'), findsNothing);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'failed create does not show success',
    (tester) async {
      _adapter.connections = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "data": [
    {
      "connected_user_id": {
        "_id": "friend-named",
        "username": "zola",
        "first_name": "Zola",
        "last_name": "Mbeki"
      }
    }
  ]
}
''',
      );
      _adapter.createQuest = const _RouteResponse(
        statusCode: 500,
        body: '{"success":false,"error":"unavailable"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CreateFriendQuestScreen()));
      await _pumpUntil(tester, find.text('Zola Mbeki'));
      await tester.ensureVisible(find.text('Zola Mbeki'));
      await tester.tap(find.text('Zola Mbeki'));
      await tester.pump();
      await tester.ensureVisible(find.text('Create Quest'));
      await tester.tap(find.text('Create Quest'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();

      expect(find.text('Create Friend Quest'), findsOneWidget);
      expect(find.text('Challenge Sent!'), findsNothing);
      expect(find.text('No quests yet'), findsNothing);
      expect(_requestedPath(_adapter, '/api/social/friend-quests'), isTrue);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'failed send does not show success',
    (tester) async {
      _adapter.friends = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "friends": [
    {"id": "friend-named", "username": "zola", "name": "Zola Mbeki"}
  ]
}
''',
      );
      _adapter.sendChallenge = const _RouteResponse(
        statusCode: 200,
        body: '{"success":false,"error":"unavailable"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const ChallengeFriendScreen()));
      await _pumpUntil(tester, find.text('Zola Mbeki'));
      await tester.tap(find.text('Zola Mbeki'));
      await tester.pump();
      await tester.ensureVisible(find.text('XP Race'));
      await tester.tap(find.text('XP Race'));
      await tester.pump();
      await tester.ensureVisible(find.text('1 Day'));
      await tester.tap(find.text('1 Day'));
      await tester.pump();
      await tester.ensureVisible(find.text('Send Challenge'));
      await tester.tap(find.text('Send Challenge'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();

      expect(find.text('Challenge Sent!'), findsNothing);
      expect(find.text('Your friend will be notified'), findsNothing);
      expect(find.text('Challenge a Friend'), findsOneWidget);
      expect(_requestedPath(_adapter, '/api/social/challenges/create'), isTrue);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'screens do not request village voice-messages',
    (tester) async {
      _adapter.quests = const _RouteResponse(
        statusCode: 200,
        body: '{"success":true,"quests":[]}',
      );
      _adapter.connections = const _RouteResponse(
        statusCode: 200,
        body: '{"success":true,"data":[]}',
      );
      _adapter.friends = const _RouteResponse(
        statusCode: 200,
        body: '{"friends":[]}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const FriendQuestsScreen()));
      await _pumpUntil(tester, find.text('No quests yet'));
      expect(find.text('No quests yet'), findsOneWidget);
      expect(find.text('Try Again'), findsNothing);
      _expectNoVoiceMessages();

      await tester.pumpWidget(_host(const CreateFriendQuestScreen()));
      await _pumpUntil(tester, find.text('No friends yet'));
      expect(find.text('No friends yet'), findsOneWidget);
      expect(find.text('Try Again'), findsNothing);
      _expectNoVoiceMessages();

      await tester.pumpWidget(_host(const ChallengeFriendScreen()));
      await _pumpUntil(tester, find.text('No friends found'));
      expect(find.text('No friends found'), findsOneWidget);
      expect(find.text('Try Again'), findsNothing);
      expect(_requestedPath(_adapter, '/api/social/friends'), isTrue);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );
}
