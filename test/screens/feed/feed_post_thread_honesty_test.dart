import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/feed/feed_post_thread_screen.dart';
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

class _ThreadHonestyAdapter implements HttpClientAdapter {
  _RouteResponse post = const _RouteResponse(
    statusCode: 200,
    body: '{"data":{}}',
  );
  _RouteResponse replies = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = '${options.path} ${options.uri.path}';
    final _RouteResponse response;
    if (path.contains('/replies')) {
      response = replies;
    } else if (path.contains('/view')) {
      response = const _RouteResponse(statusCode: 200, body: '{"ok":true}');
    } else if (path.contains('/api/feed/posts')) {
      response = post;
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

late _ThreadHonestyAdapter _adapter;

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _ThreadHonestyAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
  });

  testWidgets(
    'thread header does not invent a reply count from a missing stored count',
    (WidgetTester tester) async {
      _adapter.post = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": {
    "_id": "thread-missing",
    "author_id": "author-1",
    "content": "Root without a stored reply count"
  }
}
''',
      );
      _adapter.replies = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "_id": "reply-1",
      "author_id": "author-2",
      "content": "Loaded reply body"
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(
        _host(const FeedPostThreadScreen(postId: 'thread-missing')),
      );
      await _pumpUntil(
        tester,
        find.text('Root without a stored reply count', findRichText: true),
      );
      await _pumpUntil(
        tester,
        find.text('Loaded reply body', findRichText: true),
      );

      expect(
        find.text('Root without a stored reply count', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Loaded reply body', findRichText: true), findsOneWidget);
      expect(find.text('Replies'), findsOneWidget);
      expect(find.text('Replies (0)'), findsNothing);
      expect(find.text('Replies (1)'), findsNothing);
    },
  );

  testWidgets(
    'thread header shows a stored 0 reply count',
    (WidgetTester tester) async {
      _adapter.post = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": {
    "_id": "thread-zero",
    "author_id": "author-1",
    "content": "Root with a stored zero reply count",
    "reply_count": 0
  }
}
''',
      );
      _adapter.replies = const _RouteResponse(
        statusCode: 200,
        body: '{"data":[]}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(
        _host(const FeedPostThreadScreen(postId: 'thread-zero')),
      );
      await _pumpUntil(
        tester,
        find.text('Root with a stored zero reply count', findRichText: true),
      );

      expect(
        find.text('Root with a stored zero reply count', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Replies (0)'), findsOneWidget);
    },
  );

  testWidgets(
    'failed thread load shows Retry and does not invent Try again',
    (WidgetTester tester) async {
      _adapter.post = const _RouteResponse(
        statusCode: 400,
        body: '{"error":"thread failed"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(
        _host(const FeedPostThreadScreen(postId: 'thread-failed')),
      );
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Could not load this thread.'), findsOneWidget);
    },
  );
}
