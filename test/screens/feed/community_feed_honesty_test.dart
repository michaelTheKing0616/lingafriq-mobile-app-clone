import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/feed_post_model.dart';
import 'package:lingafriq/models/feed_profile_model.dart';
import 'package:lingafriq/screens/feed/x_feed_home_screen.dart';
import 'package:lingafriq/screens/feed/x_lists_screen.dart';
import 'package:lingafriq/screens/feed/x_profile_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  _RouteResponse posts = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse notifications = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse lists = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse profile = const _RouteResponse(
    statusCode: 200,
    body: '{"data":{"username":"adaeze","display_name":"Adaeze"}}',
  );
  _RouteResponse suggestions = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final String path = '${options.path} ${options.uri.path}';
    if (path.contains('/voice-messages')) {
      return _json('{"error":"voice-messages must not be requested"}', 500);
    }
    final _RouteResponse response;
    if (path.contains('/api/feed/posts')) {
      response = posts;
    } else if (path.contains('/api/feed/notifications')) {
      response = notifications;
    } else if (path.contains('/api/feed/lists')) {
      response = lists;
    } else if (path.contains('/api/feed/profile')) {
      response = profile;
    } else if (path.contains('/connections/search')) {
      response = suggestions;
    } else {
      response = const _RouteResponse(statusCode: 404, body: '{"ok":false}');
    }
    return _json(response.body, response.statusCode);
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

late _HonestyAdapter _adapter;

Widget _host(Widget home) {
  return ProviderScope(
    child: MaterialApp(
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
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

bool _requestedVoiceMessages() {
  return _adapter.requests.any((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains('/voice-messages') ||
        path.contains('voice-messages') ||
        (path.contains('/api/villages/') && path.contains('voice-messages'));
  });
}

void _expectNoInventedFeedLabels() {
  expect(find.text('Learner', findRichText: true), findsNothing);
  expect(find.textContaining('Learner ', findRichText: true), findsNothing);
  expect(find.text('Someone', findRichText: true), findsNothing);
  expect(find.text('Unknown', findRichText: true), findsNothing);
  expect(find.text('Untitled list', findRichText: true), findsNothing);
  expect(find.text('@user', findRichText: true), findsNothing);
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _HonestyAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
  });

  test('nameless posts stay unlabeled and stored names are kept', () {
    final FeedPostModel nameless = FeedPostModel.fromJson(
      const <String, dynamic>{
        '_id': 'post-nameless',
        'author_id': 'author-123456789',
        'content': 'Stored nameless body',
      },
    );
    final FeedPostModel named = FeedPostModel.fromJson(
      const <String, dynamic>{
        '_id': 'post-named',
        'author_id': <String, dynamic>{
          '_id': 'author-2',
          'first_name': 'Amina',
          'last_name': 'Bello',
          'username': 'amina',
        },
        'content': 'Stored named body',
      },
    );

    expect(nameless.displayName, isEmpty);
    expect(nameless.handle, isEmpty);
    expect(nameless.displayName, isNot(contains('Learner')));
    expect(named.displayName, 'Amina Bello');
    expect(named.handle, '@amina');
  });

  test('missing engagement counts stay null and stored counts are kept', () {
    final FeedPostModel missing = FeedPostModel.fromJson(
      const <String, dynamic>{
        '_id': 'post-missing-counts',
        'author_id': 'author-1',
        'content': 'No stored engagement',
      },
    );
    final FeedPostModel storedZero = FeedPostModel.fromJson(
      const <String, dynamic>{
        '_id': 'post-zero-counts',
        'author_id': 'author-1',
        'content': 'Stored zero engagement',
        'like_count': 0,
        'reply_count': 0,
        'repost_count': 0,
        'view_count': 0,
      },
    );
    final FeedPostModel stored = FeedPostModel.fromJson(
      const <String, dynamic>{
        '_id': 'post-stored-counts',
        'author_id': 'author-1',
        'content': 'Stored engagement',
        'like_count': 3,
        'reply_count': 2,
        'repost_count': 1,
        'view_count': 9,
      },
    );

    expect(missing.storedLikeCount, isNull);
    expect(missing.storedReplyCount, isNull);
    expect(missing.storedRepostCount, isNull);
    expect(missing.storedViewCount, isNull);
    expect(missing.likeCount, isNull);
    expect(missing.replyCount, isNull);
    expect(missing.repostCount, isNull);
    expect(missing.viewCount, isNull);
    expect(storedZero.storedLikeCount, 0);
    expect(storedZero.storedReplyCount, 0);
    expect(storedZero.storedRepostCount, 0);
    expect(storedZero.storedViewCount, 0);
    expect(stored.storedLikeCount, 3);
    expect(stored.storedReplyCount, 2);
    expect(stored.storedRepostCount, 1);
    expect(stored.storedViewCount, 9);
  });

  test('missing language stays unlabeled and stored language is kept', () {
    final FeedPostModel missing = FeedPostModel.fromJson(
      const <String, dynamic>{
        '_id': 'post-no-language',
        'author_id': 'author-1',
        'content': 'No stored language',
      },
    );
    final FeedPostModel stored = FeedPostModel.fromJson(
      const <String, dynamic>{
        '_id': 'post-yoruba',
        'author_id': 'author-1',
        'content': 'Stored language',
        'language_code': 'yoruba',
      },
    );

    expect(missing.languageChipLabel, isEmpty);
    expect(missing.hasStoredLanguage, isFalse);
    expect(missing.languageChipLabel, isNot('General'));
    expect(stored.languageChipLabel, 'Yoruba');
    expect(stored.hasStoredLanguage, isTrue);
  });

  test('copyWith keeps missing engagement counts unlabeled', () {
    final FeedPostModel missing = FeedPostModel.fromJson(
      const <String, dynamic>{
        '_id': 'post-copy',
        'author_id': 'author-1',
        'content': 'Bookmark should not invent counts',
      },
    );

    final FeedPostModel copied = missing.copyWith(isBookmarked: true);
    expect(copied.storedLikeCount, isNull);
    expect(copied.storedReplyCount, isNull);
    expect(copied.storedRepostCount, isNull);
    expect(copied.storedViewCount, isNull);
    expect(copied.isBookmarked, isTrue);
  });

  test('missing profile counts stay null and stored counts are kept', () {
    final FeedProfileModel missing = FeedProfileModel.fromJson(
      const <String, dynamic>{
        'username': 'kofi',
        'display_name': 'Kofi Mensah',
      },
    );
    final FeedProfileModel stored = FeedProfileModel.fromJson(
      const <String, dynamic>{
        'username': 'kofi',
        'display_name': 'Kofi Mensah',
        'posts_count': 4,
        'followers_count': 12,
        'following_count': 7,
        'unread_notifications': 5,
      },
    );

    expect(missing.postsCount, isNull);
    expect(missing.followersCount, isNull);
    expect(missing.followingCount, isNull);
    expect(missing.unreadNotifications, isNull);
    expect(stored.postsCount, 4);
    expect(stored.followersCount, 12);
    expect(stored.followingCount, 7);
    expect(stored.unreadNotifications, 5);
  });

  test(
    'missing or unreadable unread notifications stay null and stored 0 is kept',
    () {
      final FeedProfileModel missing = FeedProfileModel.fromJson(
        const <String, dynamic>{
          'username': 'kofi',
          'display_name': 'Kofi Mensah',
        },
      );
      final FeedProfileModel blank = FeedProfileModel.fromJson(
        const <String, dynamic>{
          'username': 'kofi',
          'display_name': 'Kofi Mensah',
          'unread_notifications': '  ',
        },
      );
      final FeedProfileModel unreadable = FeedProfileModel.fromJson(
        const <String, dynamic>{
          'username': 'kofi',
          'display_name': 'Kofi Mensah',
          'unread_notifications': 'many',
        },
      );
      final FeedProfileModel storedZero = FeedProfileModel.fromJson(
        const <String, dynamic>{
          'username': 'kofi',
          'display_name': 'Kofi Mensah',
          'unread_notifications': 0,
        },
      );
      final FeedProfileModel storedCamel = FeedProfileModel.fromJson(
        const <String, dynamic>{
          'username': 'kofi',
          'display_name': 'Kofi Mensah',
          'unreadNotifications': 0,
        },
      );

      expect(missing.unreadNotifications, isNull);
      expect(missing.unreadNotifications, isNot(0));
      expect(blank.unreadNotifications, isNull);
      expect(unreadable.unreadNotifications, isNull);
      expect(storedZero.unreadNotifications, 0);
      expect(storedCamel.unreadNotifications, 0);
    },
  );

  testWidgets('stored feed rows show stored names', (WidgetTester tester) async {
    _adapter.posts = const _RouteResponse(
      statusCode: 200,
      body: '''
{
  "data": [
    {
      "_id": "post-1",
      "content": "Stored Yoruba greeting",
      "author_id": {
        "_id": "author-1",
        "first_name": "Amina",
        "last_name": "Bello",
        "username": "amina"
      }
    }
  ]
}
''',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const XFeedHomeScreen()));
    await _pumpUntil(
      tester,
      find.text('Stored Yoruba greeting', findRichText: true),
    );

    expect(find.text('Stored Yoruba greeting', findRichText: true), findsOneWidget);
    expect(find.text('Amina Bello'), findsOneWidget);
    expect(find.text('@amina'), findsOneWidget);
    expect(find.text('General'), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(find.text('No posts yet. Tap + to share something with the community.'), findsNothing);
    _expectNoInventedFeedLabels();
    expect(_requestedVoiceMessages(), isFalse);
    await _dispose(tester);
  });

  testWidgets(
    'nameless posts stay unlabeled and are not labeled Learner',
    (WidgetTester tester) async {
      _adapter.posts = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "post-nameless",
      "content": "Stored nameless body",
      "author_id": "author-123456789"
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XFeedHomeScreen()));
      await _pumpUntil(
        tester,
        find.text('Stored nameless body', findRichText: true),
      );

      expect(find.text('Stored nameless body', findRichText: true), findsOneWidget);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'missing engagement counts stay unlabeled and stored zero still shows',
    (WidgetTester tester) async {
      _adapter.posts = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "post-missing-counts",
      "content": "Stored body without counts",
      "author_id": {
        "_id": "author-1",
        "display_name": "Amina Bello",
        "username": "amina"
      }
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XFeedHomeScreen()));
      await _pumpUntil(
        tester,
        find.text('Stored body without counts', findRichText: true),
      );

      expect(find.text('Stored body without counts', findRichText: true), findsOneWidget);
      expect(find.text('0'), findsNothing);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);

      _adapter.posts = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "post-zero-counts",
      "content": "Stored body with zero counts",
      "like_count": 0,
      "reply_count": 0,
      "repost_count": 0,
      "view_count": 0,
      "author_id": {
        "_id": "author-1",
        "display_name": "Amina Bello",
        "username": "amina"
      }
    }
  ]
}
''',
      );

      await tester.pumpWidget(_host(const XFeedHomeScreen()));
      await _pumpUntil(
        tester,
        find.text('Stored body with zero counts', findRichText: true),
      );

      expect(find.text('Stored body with zero counts', findRichText: true), findsOneWidget);
      expect(find.text('0'), findsNWidgets(4));
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'missing language stays unlabeled and stored language is shown',
    (WidgetTester tester) async {
      _adapter.posts = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "post-no-language",
      "content": "Stored body without language",
      "author_id": {
        "_id": "author-1",
        "display_name": "Amina Bello",
        "username": "amina"
      }
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XFeedHomeScreen()));
      await _pumpUntil(
        tester,
        find.text('Stored body without language', findRichText: true),
      );

      expect(find.text('Stored body without language', findRichText: true), findsOneWidget);
      expect(find.text('General'), findsNothing);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);

      _adapter.posts = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "post-yoruba",
      "content": "Stored body with language",
      "language_code": "yoruba",
      "author_id": {
        "_id": "author-1",
        "display_name": "Amina Bello",
        "username": "amina"
      }
    }
  ]
}
''',
      );

      await tester.pumpWidget(_host(const XFeedHomeScreen()));
      await _pumpUntil(
        tester,
        find.text('Stored body with language', findRichText: true),
      );

      expect(find.text('Stored body with language', findRichText: true), findsOneWidget);
      expect(find.text('Yoruba'), findsOneWidget);
      expect(find.text('General'), findsNothing);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'failed timeline load shows Retry and does not look empty',
    (WidgetTester tester) async {
      _adapter.posts = const _RouteResponse(
        statusCode: 400,
        body: '{"error":"timeline failed"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XFeedHomeScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Could not load your timeline.'), findsOneWidget);
      expect(
        find.text('No posts yet. Tap + to share something with the community.'),
        findsNothing,
      );
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'malformed timeline load shows Retry and does not look empty',
    (WidgetTester tester) async {
      _adapter.posts = const _RouteResponse(
        statusCode: 200,
        body: '{"ok":true}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XFeedHomeScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Could not load your timeline.'), findsOneWidget);
      expect(
        find.text('No posts yet. Tap + to share something with the community.'),
        findsNothing,
      );
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'stored notifications and suggested users show stored names',
    (WidgetTester tester) async {
      _adapter.notifications = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "n1",
      "type": "like",
      "actor_id": {
        "username": "chioma",
        "first_name": "Chioma",
        "last_name": "Okeke"
      }
    }
  ]
}
''',
      );
      _adapter.suggestions = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "u1",
      "first_name": "Tunde",
      "last_name": "Ade",
      "username": "tunde"
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XNotificationsScreen()));
      await _pumpUntil(
        tester,
        find.textContaining('Chioma Okeke', findRichText: true),
      );
      await _pumpUntil(tester, find.text('Tunde Ade'));

      expect(find.textContaining('Chioma Okeke', findRichText: true), findsOneWidget);
      expect(find.text('Tunde Ade'), findsOneWidget);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'nameless notification actors and suggested users stay hidden',
    (WidgetTester tester) async {
      _adapter.notifications = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "n-nameless",
      "type": "like",
      "actor_id": "actor-9"
    }
  ]
}
''',
      );
      _adapter.suggestions = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "u-nameless"
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XNotificationsScreen()));
      await _pumpUntil(tester, find.text('Grow Your Tribe'));
      await _pumpUntil(tester, find.text('No suggestions right now. Try search from Chats.'));

      expect(find.text('liked your post', findRichText: true), findsNothing);
      expect(find.text('No suggestions right now. Try search from Chats.'), findsOneWidget);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'failed notifications load shows Retry',
    (WidgetTester tester) async {
      _adapter.notifications = const _RouteResponse(
        statusCode: 400,
        body: '{"error":"notifications failed"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XNotificationsScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Could not load notifications.'), findsOneWidget);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'malformed notifications load shows Retry',
    (WidgetTester tester) async {
      _adapter.notifications = const _RouteResponse(
        statusCode: 200,
        body: '{"ok":true}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XNotificationsScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Could not load notifications.'), findsOneWidget);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets('stored lists show stored names', (WidgetTester tester) async {
    _adapter.lists = const _RouteResponse(
      statusCode: 200,
      body: '''
{
  "data": [
    {
      "_id": "list-1",
      "name": "Market Yoruba",
      "description": "Practice phrases",
      "follower_ids": ["a", "b"]
    }
  ]
}
''',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const XListsScreen()));
    await _pumpUntil(tester, find.text('Market Yoruba'));

    expect(find.text('Market Yoruba'), findsOneWidget);
    expect(find.text('Practice phrases'), findsOneWidget);
    expect(find.text('2 followers'), findsOneWidget);
    expect(find.text('No description yet.'), findsNothing);
    _expectNoInventedFeedLabels();
    expect(_requestedVoiceMessages(), isFalse);
    await _dispose(tester);
  });

  testWidgets(
    'lists with no stored name stay unlabeled',
    (WidgetTester tester) async {
      _adapter.lists = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "list-nameless",
      "description": "Stored description only"
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XListsScreen()));
      await _pumpUntil(tester, find.text('Stored description only'));

      expect(find.text('Stored description only'), findsOneWidget);
      expect(find.text('Untitled list'), findsNothing);
      expect(find.text('0 followers'), findsNothing);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'lists with no stored description stay unlabeled',
    (WidgetTester tester) async {
      _adapter.lists = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "list-no-description",
      "name": "Market Yoruba"
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XListsScreen()));
      await _pumpUntil(tester, find.text('Market Yoruba'));

      expect(find.text('Market Yoruba'), findsOneWidget);
      expect(find.text('No description yet.'), findsNothing);
      expect(find.text('0 followers'), findsNothing);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'failed lists load shows Retry and does not look empty',
    (WidgetTester tester) async {
      _adapter.lists = const _RouteResponse(
        statusCode: 400,
        body: '{"error":"lists failed"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XListsScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Could not load lists.'), findsOneWidget);
      expect(
        find.text('No lists yet. Create one from the backend to see it here.'),
        findsNothing,
      );
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'malformed lists load shows Retry and does not look empty',
    (WidgetTester tester) async {
      _adapter.lists = const _RouteResponse(
        statusCode: 200,
        body: '{"ok":true}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XListsScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Could not load lists.'), findsOneWidget);
      expect(
        find.text('No lists yet. Create one from the backend to see it here.'),
        findsNothing,
      );
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'stored profile shows stored name and stored counts',
    (WidgetTester tester) async {
      _adapter.profile = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": {
    "username": "kofi",
    "display_name": "Kofi Mensah",
    "posts_count": 4,
    "followers_count": 12,
    "following_count": 7
  }
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XProfileScreen()));
      await _pumpUntil(tester, find.text('Kofi Mensah'));

      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.text('@kofi'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'missing profile counts stay unlabeled and are not shown as 0',
    (WidgetTester tester) async {
      _adapter.profile = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": {
    "username": "kofi",
    "display_name": "Kofi Mensah"
  }
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XProfileScreen()));
      await _pumpUntil(tester, find.text('Kofi Mensah'));

      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.text('Posts'), findsOneWidget);
      expect(find.text('Followers'), findsOneWidget);
      expect(find.text('Following'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      _expectNoInventedFeedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'own profile shows a stored unread notification count',
    (WidgetTester tester) async {
      _adapter.profile = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": {
    "username": "kofi",
    "display_name": "Kofi Mensah",
    "unread_notifications": 3
  }
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XProfileScreen()));
      await _pumpUntil(tester, find.text('Kofi Mensah'));

      expect(find.text('Unread notifications'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      await _dispose(tester);
    },
  );

  testWidgets(
    'profile without a stored unread count shows no unread metric',
    (WidgetTester tester) async {
      _adapter.profile = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": {
    "username": "kofi",
    "display_name": "Kofi Mensah"
  }
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XProfileScreen()));
      await _pumpUntil(tester, find.text('Kofi Mensah'));

      expect(find.text('Unread notifications'), findsNothing);
      await _dispose(tester);
    },
  );

  testWidgets(
    'failed profile load shows Retry',
    (WidgetTester tester) async {
      _adapter.profile = const _RouteResponse(
        statusCode: 400,
        body: '{"error":"profile failed"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XProfileScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Could not load profile.'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'malformed profile load shows Retry',
    (WidgetTester tester) async {
      _adapter.profile = const _RouteResponse(
        statusCode: 200,
        body: '"not-a-profile"',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XProfileScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Could not load profile.'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'live community feed does not request village voice-messages',
    (WidgetTester tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(_host(const XFeedHomeScreen()));
      await _pumpUntil(
        tester,
        find.text('No posts yet. Tap + to share something with the community.'),
      );

      expect(_adapter.requests, isNotEmpty);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );
}
