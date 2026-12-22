import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/feed/community_profile_screen.dart';
import 'package:lingafriq/screens/feed/explore_community_screen.dart';
import 'package:lingafriq/screens/feed/search_community_screen.dart';
import 'package:lingafriq/screens/feed/x_explore_screen.dart';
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
  _RouteResponse trending = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse searchPosts = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse searchUsers = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse searchHashtags = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse profile = const _RouteResponse(
    statusCode: 200,
    body: '{"data":{"username":"adaeze","display_name":"Adaeze"}}',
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
    if (path.contains('/api/feed/explore/trending')) {
      response = trending;
    } else if (path.contains('/api/feed/explore/search')) {
      final String type = (options.queryParameters['type'] ?? 'posts').toString();
      if (type == 'users') {
        response = searchUsers;
      } else if (type == 'hashtags') {
        response = searchHashtags;
      } else {
        response = searchPosts;
      }
    } else if (path.contains('/api/feed/profile')) {
      response = profile;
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

void _expectNoInventedLabels() {
  expect(find.text('Learner', findRichText: true), findsNothing);
  expect(find.textContaining('Learner ', findRichText: true), findsNothing);
  expect(find.text('Unknown', findRichText: true), findsNothing);
  expect(find.text('?', findRichText: true), findsNothing);
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

Future<void> _search(
  WidgetTester tester, {
  required String query,
  String? tab,
}) async {
  if (tab != null) {
    await tester.tap(find.text(tab));
    await tester.pump();
  }
  await tester.enterText(find.byType(TextField), query);
  await tester.pump(const Duration(milliseconds: 400));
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

  testWidgets('stored explore rows show stored tags and stored scores',
      (WidgetTester tester) async {
    _adapter.trending = const _RouteResponse(
      statusCode: 200,
      body: '''
{
  "data": [
    {"tag": "yoruba", "score": 12},
    {"tag": "igbo", "score": 0}
  ]
}
''',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const XExploreScreen()));
    await _pumpUntil(tester, find.text('#yoruba'));

    expect(find.text('#yoruba'), findsOneWidget);
    expect(find.text('12 score'), findsOneWidget);
    expect(find.text('#igbo'), findsOneWidget);
    expect(find.text('0 score'), findsOneWidget);
    expect(find.text('No trends yet.'), findsNothing);
    _expectNoInventedLabels();
    expect(_requestedVoiceMessages(), isFalse);
    await _dispose(tester);
  });

  testWidgets(
    'missing explore scores stay unlabeled and are not shown as 0',
    (WidgetTester tester) async {
      _adapter.trending = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {"tag": "yoruba"}
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const ExploreCommunityScreen()));
      await _pumpUntil(tester, find.text('#yoruba'));

      expect(find.text('#yoruba'), findsOneWidget);
      expect(find.text('0 score'), findsNothing);
      expect(find.text('0'), findsNothing);
      _expectNoInventedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'failed explore load shows Retry and does not look empty',
    (WidgetTester tester) async {
      _adapter.trending = const _RouteResponse(
        statusCode: 400,
        body: '{"error":"trending failed"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const XExploreScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Could not load trending topics. Pull to retry.'), findsOneWidget);
      expect(find.text('No trends yet.'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'malformed explore load shows Retry and does not look empty',
    (WidgetTester tester) async {
      _adapter.trending = const _RouteResponse(
        statusCode: 200,
        body: '{"ok":true}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const ExploreCommunityScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Could not load trending topics. Pull to retry.'), findsOneWidget);
      expect(find.text('No trends yet.'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets('stored search posts show stored names', (WidgetTester tester) async {
    _adapter.searchPosts = const _RouteResponse(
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
    await tester.pumpWidget(_host(const SearchCommunityScreen()));
    await _search(tester, query: 'yoruba');
    await _pumpUntil(
      tester,
      find.text('Stored Yoruba greeting', findRichText: true),
    );

    expect(find.text('Stored Yoruba greeting', findRichText: true), findsOneWidget);
    expect(find.text('Amina Bello'), findsOneWidget);
    expect(find.text('@amina'), findsOneWidget);
    _expectNoInventedLabels();
    expect(_requestedVoiceMessages(), isFalse);
    await _dispose(tester);
  });

  testWidgets('stored search people show stored names', (WidgetTester tester) async {
    _adapter.searchUsers = const _RouteResponse(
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
    await tester.pumpWidget(_host(const SearchCommunityScreen()));
    await _search(tester, query: 'tunde', tab: 'People');
    await _pumpUntil(tester, find.text('Tunde Ade'));

    expect(find.text('Tunde Ade'), findsOneWidget);
    expect(find.text('@tunde'), findsOneWidget);
    _expectNoInventedLabels();
    expect(_requestedVoiceMessages(), isFalse);
    await _dispose(tester);
  });

  testWidgets(
    'nameless search people stay hidden and are not labeled Learner or ?',
    (WidgetTester tester) async {
      _adapter.searchUsers = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {"_id": "u-nameless"},
    {
      "_id": "u-named",
      "first_name": "Chioma",
      "last_name": "Okeke",
      "username": "chioma"
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const SearchCommunityScreen()));
      await _search(tester, query: 'chioma', tab: 'People');
      await _pumpUntil(tester, find.text('Chioma Okeke'));

      expect(find.text('Chioma Okeke'), findsOneWidget);
      expect(find.text('@chioma'), findsOneWidget);
      expect(find.text('No people found.'), findsNothing);
      _expectNoInventedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'only nameless search people stay hidden',
    (WidgetTester tester) async {
      _adapter.searchUsers = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {"_id": "u-nameless"}
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const SearchCommunityScreen()));
      await _search(tester, query: 'ghost', tab: 'People');
      await _pumpUntil(tester, find.text('No people found.'));

      expect(find.text('No people found.'), findsOneWidget);
      _expectNoInventedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'stored search hashtags show stored tags and stored scores',
    (WidgetTester tester) async {
      _adapter.searchHashtags = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {"tag": "market", "score": 9}
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const SearchCommunityScreen()));
      await _search(tester, query: 'market', tab: 'Tags');
      await _pumpUntil(tester, find.text('#market'));

      expect(find.text('#market'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      _expectNoInventedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'missing search hashtag scores stay unlabeled and are not shown as 0',
    (WidgetTester tester) async {
      _adapter.searchHashtags = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {"tag": "market"}
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const SearchCommunityScreen()));
      await _search(tester, query: 'market', tab: 'Tags');
      await _pumpUntil(tester, find.text('#market'));

      expect(find.text('#market'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      _expectNoInventedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'failed search load shows Retry and does not look empty',
    (WidgetTester tester) async {
      _adapter.searchPosts = const _RouteResponse(
        statusCode: 400,
        body: '{"error":"search failed"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const SearchCommunityScreen()));
      await _search(tester, query: 'yoruba');
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Could not search.'), findsOneWidget);
      expect(find.text('No posts found.'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'malformed search load shows Retry and does not look empty',
    (WidgetTester tester) async {
      _adapter.searchHashtags = const _RouteResponse(
        statusCode: 200,
        body: '{"ok":true}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const SearchCommunityScreen()));
      await _search(tester, query: 'market', tab: 'Tags');
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Could not search.'), findsOneWidget);
      expect(find.text('No hashtags found.'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'stored community profile shows stored name and stored counts',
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
      await tester.pumpWidget(_host(const CommunityProfileScreen()));
      await _pumpUntil(tester, find.text('Kofi Mensah'));

      expect(find.text('Community profile'), findsOneWidget);
      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.text('@kofi'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('12'), findsOneWidget);
      expect(find.text('7'), findsOneWidget);
      _expectNoInventedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'missing community profile counts stay unlabeled and are not shown as 0',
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
      await tester.pumpWidget(_host(const CommunityProfileScreen()));
      await _pumpUntil(tester, find.text('Kofi Mensah'));

      expect(find.text('Kofi Mensah'), findsOneWidget);
      expect(find.text('Posts'), findsOneWidget);
      expect(find.text('Followers'), findsOneWidget);
      expect(find.text('Following'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      _expectNoInventedLabels();
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'failed community profile load shows Retry',
    (WidgetTester tester) async {
      _adapter.profile = const _RouteResponse(
        statusCode: 400,
        body: '{"error":"profile failed"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CommunityProfileScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Could not load profile.'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'malformed community profile load shows Retry',
    (WidgetTester tester) async {
      _adapter.profile = const _RouteResponse(
        statusCode: 200,
        body: '"not-a-profile"',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CommunityProfileScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Could not load profile.'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );

  testWidgets(
    'live explore and search do not request village voice-messages',
    (WidgetTester tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(_host(const XExploreScreen()));
      await _pumpUntil(tester, find.text('No trends yet.'));

      expect(_adapter.requests, isNotEmpty);
      expect(_requestedVoiceMessages(), isFalse);
      await _dispose(tester);
    },
  );
}
