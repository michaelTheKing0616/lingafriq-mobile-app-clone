import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/chat_socket_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/social_feed_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/chat/user_search_global_id_screen.dart';
import 'package:lingafriq/screens/social/friend_profile_screen.dart';
import 'package:lingafriq/screens/social/global_people_search_screen.dart';
import 'package:lingafriq/screens/social/social_hub_screen.dart';
import 'package:lingafriq/screens/social/user_connections_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SocialAdapter implements HttpClientAdapter {
  _SocialAdapter();

  int friendsStatus = 200;
  String friendsBody = '{"friends":[]}';
  int connectionsStatus = 200;
  String connectionsBody = '{"connections":[]}';
  int profileStatus = 200;
  String profileBody = '{"username":"adaeze"}';
  int searchStatus = 200;
  String searchBody = '{"data":[]}';
  int challengesStatus = 200;
  String challengesBody = '{"active":[],"results":[]}';
  int tribesStatus = 200;
  String tribesBody = '{"data":[]}';
  int feedStatus = 200;
  String feedBody = '{"feed":[]}';
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/voice-messages')) {
      return _json('{"error":"voice-messages must not be requested"}', 500);
    }
    if (path.contains('/api/social/friends')) {
      return _json(friendsBody, friendsStatus);
    }
    if (path.contains('/connections') && !path.contains('/search')) {
      return _json(connectionsBody, connectionsStatus);
    }
    if (path.contains('/profile')) {
      return _json(profileBody, profileStatus);
    }
    if (path.contains('/users/search') || path.contains('/accounts/auth/users/search')) {
      return _json(searchBody, searchStatus);
    }
    if (path.contains('/api/social/challenges')) {
      return _json(challengesBody, challengesStatus);
    }
    if (path.contains('/api/tribes/me')) {
      return _json(tribesBody, tribesStatus);
    }
    if (path.contains('/api/social/feed')) {
      return _json(feedBody, feedStatus);
    }
    return _json('{"ok":true}', 200);
  }

  ResponseBody _json(String body, int statusCode) {
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _ConnectedSocketNotifier extends ChatSocketNotifier {
  @override
  ChatSocketState build() {
    return ChatSocketState(
      isConnected: true,
      messages: const <Map<String, dynamic>>[],
      onlineUsers: const <Map<String, dynamic>>[],
    );
  }

  @override
  bool get isConnected => true;

  @override
  void connect(String userId, String username, {String? globalId}) {}
}

class _FakeUserProvider extends UserProvider {
  @override
  ProfileModel? build() {
    return ProfileModel(
      id: 1,
      email: 'viewer@example.com',
      username: 'viewer',
      first_name: 'Vie',
      last_name: 'Wer',
      is_current_user: true,
      rank: null,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 0,
    );
  }
}

late SharedPreferences _prefs;
late Dio _dio;
late _SocialAdapter _adapter;

Widget hostSocialHonestyApp(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      userProvider.overrideWith(_FakeUserProvider.new),
      socketProvider.overrideWith(_ConnectedSocketNotifier.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(800, 1400)),
        child: ScreenUtilInit(
          designSize: const Size(800, 1400),
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(800, 1400));
  await ScreenUtil.ensureScreenSize();
  addTearDown(() => _unmount(tester));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  tester.takeException();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  tester.takeException();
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

Future<void> _openFriendsTab(WidgetTester tester) async {
  await tester.tap(find.text('Friends'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

bool _requestedVoiceMessages() {
  return _adapter.requests.any((request) {
    final path = '${request.path} ${request.uri.path}';
    return path.contains('voice-messages');
  });
}

void _expectNoInventedIdentity() {
  expect(find.text('User'), findsNothing);
  expect(find.text('Unknown'), findsNothing);
  expect(find.text('Anonymous'), findsNothing);
  expect(find.text('Learner'), findsNothing);
  expect(find.text('Friend'), findsNothing);
}

void _expectRetryInsteadOfEmpty(String emptyCopy) {
  expect(find.text('Try Again'), findsOneWidget);
  expect(find.text(emptyCopy), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    _adapter = _SocialAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(_dio);
    kSocialFeedSkipApi = true;
  });

  tearDown(() {
    kSocialFeedSkipApi = false;
  });

  testWidgets(
    'stored friend username and stored language render',
    (tester) async {
      await _setSurface(tester);
      _adapter.friendsBody = '''
{
  "friends": [
    {
      "id": "f1",
      "username": "kofi",
      "learningLanguage": "Twi",
      "streak": 4,
      "xp": 120,
      "isOnline": true
    }
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Friends'));
      await _openFriendsTab(tester);
      await _pumpUntil(tester, find.text('kofi'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('kofi'), findsOneWidget);
      expect(find.text('Learning Twi'), findsOneWidget);
      expect(find.text('120 XP'), findsOneWidget);
      _expectNoInventedIdentity();
      expect(_requestedVoiceMessages(), isFalse);
    },
  );

  testWidgets(
    'missing friend username is not shown as User Unknown or Anonymous',
    (tester) async {
      await _setSurface(tester);
      _adapter.friendsBody = '''
{
  "friends": [
    {
      "id": "ghost",
      "learningLanguage": "Twi",
      "xp": 9
    },
    {
      "id": "f2",
      "username": "ama"
    }
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Friends'));
      await _openFriendsTab(tester);
      await _pumpUntil(tester, find.text('ama'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('ama'), findsOneWidget);
      _expectNoInventedIdentity();
      expect(find.text('Learning Yoruba'), findsNothing);
      expect(find.text('Yoruba'), findsNothing);
    },
  );

  testWidgets(
    'missing language is not shown as Yoruba',
    (tester) async {
      await _setSurface(tester);
      _adapter.friendsBody = '''
{
  "friends": [
    {"id": "f3", "username": "zola"}
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Friends'));
      await _openFriendsTab(tester);
      await _pumpUntil(tester, find.text('zola'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('zola'), findsOneWidget);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.textContaining('Yoruba'), findsNothing);
      expect(find.textContaining('Learning '), findsNothing);
    },
  );

  testWidgets(
    'missing XP or score is not shown as 0 XP',
    (tester) async {
      await _setSurface(tester);
      _adapter.friendsBody = '''
{
  "friends": [
    {"id": "f4", "username": "nuru"}
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Friends'));
      await _openFriendsTab(tester);
      await _pumpUntil(tester, find.text('nuru'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('nuru'), findsOneWidget);
      expect(find.text('0 XP'), findsNothing);
      expect(find.textContaining('0 XP'), findsNothing);
    },
  );

  testWidgets(
    'missing online flag is not shown as online',
    (tester) async {
      await _setSurface(tester);
      _adapter.friendsBody = '''
{
  "friends": [
    {"id": "f5", "username": "sade"}
  ]
}
''';
      _adapter.connectionsBody = '''
{
  "connections": [
    {"id": 22, "username": "sade"}
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Friends'));
      await _openFriendsTab(tester);
      await _pumpUntil(tester, find.text('sade'));
      expect(find.text('sade'), findsOneWidget);
      expect(find.text('Online'), findsNothing);

      await tester.pumpWidget(hostSocialHonestyApp(const UserConnectionsScreen()));
      await _pumpUntil(tester, find.text('sade'));
      expect(find.text('sade'), findsOneWidget);
      expect(find.text('Online'), findsNothing);
      expect(find.text('Anonymous'), findsNothing);
      expect(find.textContaining('users online'), findsNothing);
      expect(find.text('No users online'), findsNothing);
    },
  );

  testWidgets(
    'empty connections list does not claim that nobody is online',
    (tester) async {
      await _setSurface(tester);
      _adapter.connectionsBody = '{"connections":[]}';
      await tester.pumpWidget(hostSocialHonestyApp(const UserConnectionsScreen()));
      await _pumpUntil(tester, find.text('No connections yet'));

      expect(find.text('No connections yet'), findsOneWidget);
      expect(find.textContaining('users online'), findsNothing);
      expect(find.text('No users online'), findsNothing);
      expect(find.text('Anonymous'), findsNothing);
    },
  );

  testWidgets(
    'failed friends load shows Retry and does not look empty-success',
    (tester) async {
      await _setSurface(tester);
      _adapter.friendsStatus = 403;
      _adapter.friendsBody = '{"error":"nope"}';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Friends'));
      await _openFriendsTab(tester);
      await _pumpUntil(tester, find.text('Try Again'));

      _expectRetryInsteadOfEmpty('No friends yet');
      expect(find.text('Add friends to see them here'), findsNothing);
      _expectNoInventedIdentity();
      expect(_requestedVoiceMessages(), isFalse);
    },
  );

  testWidgets(
    'failed connections load shows Retry and does not look empty-success',
    (tester) async {
      await _setSurface(tester);
      _adapter.connectionsStatus = 403;
      _adapter.connectionsBody = '{"error":"nope"}';
      await tester.pumpWidget(hostSocialHonestyApp(const UserConnectionsScreen()));
      await _pumpUntil(tester, find.text('Try Again'));

      _expectRetryInsteadOfEmpty('No connections yet');
      expect(find.text('No users online'), findsNothing);
      expect(find.textContaining('users online'), findsNothing);
      expect(find.text('Anonymous'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
    },
  );

  testWidgets(
    'failed search load shows Retry and does not look empty-success',
    (tester) async {
      await _setSurface(tester);
      _adapter.searchStatus = 403;
      _adapter.searchBody = '{"error":"nope"}';
      await tester.pumpWidget(
        hostSocialHonestyApp(
          UserSearchGlobalIdScreen(
            onUserSelected: (_) {},
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'ko');
      await tester.tap(find.text('Search'));
      await _pumpUntil(tester, find.text('Try Again'));

      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('No contacts found'), findsNothing);
      _expectNoInventedIdentity();

      await tester.pumpWidget(hostSocialHonestyApp(const GlobalPeopleSearchScreen()));
      await tester.enterText(find.byType(TextField), 'ko');
      await tester.pump(const Duration(milliseconds: 400));
      await _pumpUntil(tester, find.text('Try Again'));
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.text('No contacts found'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
    },
  );

  testWidgets(
    'nameless search hits stay hidden',
    (tester) async {
      await _setSurface(tester);
      _adapter.searchBody = '''
{
  "data": [
    {"id": 9, "age_band": "adult"},
    {
      "id": 10,
      "username": "chidi",
      "age_band": "adult",
      "learningLanguage": "Igbo"
    },
    {
      "id": 11,
      "global_id": "nne.ng",
      "age_band": "adult"
    }
  ]
}
''';
      await tester.pumpWidget(
        hostSocialHonestyApp(
          UserSearchGlobalIdScreen(
            onUserSelected: (_) {},
          ),
        ),
      );
      await tester.enterText(find.byType(TextField), 'ch');
      await tester.tap(find.text('Search'));
      await _pumpUntil(tester, find.text('chidi'));

      expect(find.text('chidi'), findsOneWidget);
      expect(find.text('nne.ng'), findsWidgets);
      _expectNoInventedIdentity();
      expect(find.text('?'), findsNothing);

      await tester.pumpWidget(hostSocialHonestyApp(const GlobalPeopleSearchScreen()));
      await tester.enterText(find.byType(TextField), 'ch');
      await tester.pump(const Duration(milliseconds: 400));
      await _pumpUntil(tester, find.text('chidi'));
      expect(find.text('chidi'), findsOneWidget);
      expect(find.text('nne.ng'), findsOneWidget);
      expect(find.text('Unknown'), findsNothing);
      expect(find.text('?'), findsNothing);
      expect(find.text('Yoruba'), findsNothing);
    },
  );

  testWidgets(
    'friend profile keeps stored username and hides invented badge labels',
    (tester) async {
      await _setSurface(tester);
      _adapter.profileBody = '''
{
  "username": "amara",
  "learningLanguage": "Hausa",
  "badges": [
    {"id": "b1"}
  ]
}
''';
      await tester.pumpWidget(
        hostSocialHonestyApp(const FriendProfileScreen(friendId: 'amara')),
      );
      await _pumpUntil(tester, find.text('amara'));

      expect(find.text('amara'), findsOneWidget);
      expect(find.text('User'), findsNothing);
      expect(find.text('Badge'), findsNothing);
      expect(find.text('0'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
    },
  );

  testWidgets(
    'no request to voice-messages from live social screens',
    (tester) async {
      await _setSurface(tester);
      _adapter.friendsBody = '{"friends":[{"id":"f1","username":"kofi"}]}';
      _adapter.connectionsBody = '{"connections":[{"id":2,"username":"kofi"}]}';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Social Hub'));
      await tester.pumpWidget(hostSocialHonestyApp(const UserConnectionsScreen()));
      await _pumpUntil(tester, find.text('Connect with Learners'));
      await tester.pumpWidget(
        hostSocialHonestyApp(const FriendProfileScreen(friendId: 'kofi')),
      );
      await _pumpUntil(tester, find.text('kofi'));

      expect(_requestedVoiceMessages(), isFalse);
      expect(
        _adapter.requests.where(
          (request) =>
              request.path.contains('/voice-messages') ||
              request.uri.path.contains('/voice-messages'),
        ),
        isEmpty,
      );
    },
  );

  testWidgets(
    'stored feed actor name and details render',
    (tester) async {
      await _setSurface(tester);
      kSocialFeedSkipApi = false;
      _adapter.feedBody = '''
{
  "feed": [
    {
      "id": "feed-stored",
      "type": "lesson_complete",
      "userId": "u-kofi",
      "userName": "kofi",
      "details": "Completed Greetings",
      "timestamp": "2025-01-15T12:00:00.000Z"
    }
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('kofi completed a lesson'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('kofi completed a lesson'), findsOneWidget);
      expect(find.text('Completed Greetings'), findsOneWidget);
      _expectNoInventedIdentity();
      expect(find.text('Great progress!'), findsNothing);
    },
  );

  testWidgets(
    'nameless feed rows stay unlabeled and are not shown as User',
    (tester) async {
      await _setSurface(tester);
      kSocialFeedSkipApi = false;
      _adapter.feedBody = '''
{
  "feed": [
    {
      "id": "feed-nameless",
      "type": "badge_earned",
      "userId": "ghost",
      "timestamp": "2025-01-15T12:00:00.000Z"
    },
    {
      "id": "feed-named",
      "type": "quest_progress",
      "userId": "u-ama",
      "username": "ama",
      "details": "Village quest",
      "timestamp": "2025-01-16T10:00:00.000Z"
    }
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('ama made quest progress'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('ama made quest progress'), findsOneWidget);
      expect(find.text('earned a badge'), findsOneWidget);
      expect(find.text('User earned a badge'), findsNothing);
      expect(find.textContaining('User'), findsNothing);
      _expectNoInventedIdentity();
      expect(find.text('Achievement unlocked!'), findsNothing);
      expect(find.text('Quest update'), findsNothing);
    },
  );

  testWidgets(
    'stored empty-looking feed name is kept',
    (tester) async {
      await _setSurface(tester);
      kSocialFeedSkipApi = false;
      _adapter.feedBody = '''
{
  "feed": [
    {
      "id": "feed-zero",
      "type": "streak_milestone",
      "userId": "u-zero",
      "userName": "0",
      "timestamp": "2025-01-15T12:00:00.000Z"
    }
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('0 reached a streak milestone'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('0 reached a streak milestone'), findsOneWidget);
      expect(find.text('Keep it up!'), findsNothing);
      _expectNoInventedIdentity();
    },
  );

  testWidgets(
    'missing feed details stay blank and do not invent encouragement copy',
    (tester) async {
      await _setSurface(tester);
      kSocialFeedSkipApi = false;
      _adapter.feedBody = '''
{
  "feed": [
    {
      "id": "feed-lesson",
      "type": "lesson_complete",
      "userId": "u1",
      "userName": "zola",
      "timestamp": "2025-01-15T12:00:00.000Z"
    },
    {
      "id": "feed-badge",
      "type": "badge_earned",
      "userId": "u2",
      "userName": "nuru",
      "timestamp": "2025-01-15T12:00:00.000Z"
    },
    {
      "id": "feed-streak",
      "type": "streak_milestone",
      "userId": "u3",
      "userName": "sade",
      "timestamp": "2025-01-15T12:00:00.000Z"
    },
    {
      "id": "feed-quest",
      "type": "quest_progress",
      "userId": "u4",
      "userName": "chidi",
      "timestamp": "2025-01-15T12:00:00.000Z"
    }
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('zola completed a lesson'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('zola completed a lesson'), findsOneWidget);
      expect(find.text('Great progress!'), findsNothing);
      expect(find.text('Achievement unlocked!'), findsNothing);
      expect(find.text('Keep it up!'), findsNothing);
      expect(find.text('Quest update'), findsNothing);
    },
  );

  testWidgets(
    'missing feed type is not treated as a completed lesson',
    (tester) async {
      await _setSurface(tester);
      kSocialFeedSkipApi = false;
      _adapter.feedBody = '''
{
  "feed": [
    {
      "id": "feed-no-type",
      "userId": "u-amina",
      "userName": "Amina",
      "details": "Stored note",
      "timestamp": "2025-01-15T12:00:00.000Z"
    }
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Amina'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Amina'), findsOneWidget);
      expect(find.text('Stored note'), findsOneWidget);
      expect(find.text('Amina completed a lesson'), findsNothing);
      expect(find.textContaining('completed a lesson'), findsNothing);
      expect(find.text('Great progress!'), findsNothing);
    },
  );

  testWidgets(
    'missing feed timestamp is not painted as Just now',
    (tester) async {
      await _setSurface(tester);
      kSocialFeedSkipApi = false;
      _adapter.feedBody = '''
{
  "feed": [
    {
      "id": "feed-no-time",
      "type": "lesson_complete",
      "userId": "u-kojo",
      "userName": "Kojo"
    }
  ]
}
''';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Kojo completed a lesson'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Kojo completed a lesson'), findsOneWidget);
      expect(find.text('Just now'), findsNothing);
      expect(find.textContaining('ago'), findsNothing);
    },
  );

  testWidgets(
    'failed feed load shows Retry and does not look empty-success',
    (tester) async {
      await _setSurface(tester);
      kSocialFeedSkipApi = false;
      _adapter.feedStatus = 403;
      _adapter.feedBody = '{"error":"nope"}';
      await tester.pumpWidget(hostSocialHonestyApp(const SocialHubScreen()));
      await _pumpUntil(tester, find.text('Retry'));
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      expect(find.text('No activity yet'), findsNothing);
      _expectNoInventedIdentity();
    },
  );
}
