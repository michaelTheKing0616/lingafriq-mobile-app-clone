import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/x_feed_provider.dart';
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

class _FeedHonestyAdapter implements HttpClientAdapter {
  _RouteResponse posts = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse like = const _RouteResponse(
    statusCode: 200,
    body: '{"data":{"liked":true}}',
  );
  _RouteResponse repost = const _RouteResponse(
    statusCode: 200,
    body: '{"data":{"reposted":true}}',
  );
  _RouteResponse compose = const _RouteResponse(
    statusCode: 200,
    body: '{"data":{"_id":"created-1","author_id":"me","content":"New post"}}',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = '${options.path} ${options.uri.path}';
    final _RouteResponse response;
    if (path.contains('/like')) {
      response = like;
    } else if (path.contains('/repost')) {
      response = repost;
    } else if (options.method.toUpperCase() == 'POST' &&
        path.contains('/api/feed/posts')) {
      response = compose;
    } else if (path.contains('/api/feed/posts')) {
      response = posts;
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

late _FeedHonestyAdapter _adapter;

const String _missingCountsPost = '''
{
  "data": [
    {
      "_id": "post-missing",
      "author_id": "author-1",
      "content": "No stored engagement"
    }
  ]
}
''';

const String _zeroCountsPost = '''
{
  "data": [
    {
      "_id": "post-zero",
      "author_id": "author-1",
      "content": "Stored zero engagement",
      "like_count": 0,
      "reply_count": 0,
      "repost_count": 0,
      "view_count": 0
    }
  ]
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _FeedHonestyAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
  });

  test(
    'like with an omitted settled count does not write 0 when the previous count was missing',
    () async {
      _adapter.posts = const _RouteResponse(
        statusCode: 200,
        body: _missingCountsPost,
      );
      _adapter.like = const _RouteResponse(
        statusCode: 200,
        body: '{"data":{"liked":true}}',
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(xFeedProvider.notifier);

      await notifier.loadTimeline();
      expect(container.read(xFeedProvider).posts.single.storedLikeCount, isNull);

      await notifier.toggleLike('post-missing');

      final settled = container.read(xFeedProvider).posts.single;
      expect(settled.storedLikeCount, isNull);
      expect(settled.likeCount, isNull);
      expect(settled.storedLikeCount, isNot(0));
    },
  );

  test(
    'repost with an omitted settled count does not write 0 when the previous count was missing',
    () async {
      _adapter.posts = const _RouteResponse(
        statusCode: 200,
        body: _missingCountsPost,
      );
      _adapter.repost = const _RouteResponse(
        statusCode: 200,
        body: '{"data":{"reposted":true}}',
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(xFeedProvider.notifier);

      await notifier.loadTimeline();
      expect(
        container.read(xFeedProvider).posts.single.storedRepostCount,
        isNull,
      );

      await notifier.toggleRepost('post-missing');

      final settled = container.read(xFeedProvider).posts.single;
      expect(settled.storedRepostCount, isNull);
      expect(settled.repostCount, isNull);
      expect(settled.storedRepostCount, isNot(0));
    },
  );

  test('stored 0 like count still shows after a like that returns 0', () async {
    _adapter.posts = const _RouteResponse(
      statusCode: 200,
      body: _zeroCountsPost,
    );
    _adapter.like = const _RouteResponse(
      statusCode: 200,
      body: '{"data":{"liked":false,"like_count":0}}',
    );

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(xFeedProvider.notifier);

    await notifier.loadTimeline();
    expect(container.read(xFeedProvider).posts.single.storedLikeCount, 0);

    await notifier.toggleLike('post-zero');

    expect(container.read(xFeedProvider).posts.single.storedLikeCount, 0);
  });

  test(
    'stored 0 repost count still shows after a repost that returns 0',
    () async {
      _adapter.posts = const _RouteResponse(
        statusCode: 200,
        body: _zeroCountsPost,
      );
      _adapter.repost = const _RouteResponse(
        statusCode: 200,
        body: '{"data":{"reposted":false,"repost_count":0}}',
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(xFeedProvider.notifier);

      await notifier.loadTimeline();
      expect(container.read(xFeedProvider).posts.single.storedRepostCount, 0);

      await notifier.toggleRepost('post-zero');

      expect(container.read(xFeedProvider).posts.single.storedRepostCount, 0);
    },
  );

  test('compose does not seed missing engagement counts as 0', () async {
    _adapter.compose = const _RouteResponse(
      statusCode: 200,
      body:
          '{"data":{"_id":"created-1","author_id":"me","content":"New post"}}',
    );

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(xFeedProvider.notifier);

    final published = await notifier.composePost(content: 'New post');
    expect(published, isTrue);

    final created = container.read(xFeedProvider).posts.single;
    expect(created.storedLikeCount, isNull);
    expect(created.storedReplyCount, isNull);
    expect(created.storedRepostCount, isNull);
    expect(created.storedViewCount, isNull);
  });
}
