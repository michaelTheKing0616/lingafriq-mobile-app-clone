import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/providers/snap_provider.dart';
import 'package:lingafriq/screens/snap/snap_viewer_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int likeStatus = 200;
  String likeBody = '{"success":true,"liked":true}';
  int messageReplyStatus = 201;
  String messageReplyBody = '{"success":true}';
  int storyReplyStatus = 200;
  String storyReplyBody = '{"success":true}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final String path = '${options.path} ${options.uri.path}';
    if (options.method == 'POST' && path.contains('/like')) {
      return _json(likeBody, likeStatus);
    }
    if (options.method == 'POST' && path.contains('/api/snap/messages/') && path.contains('/reply')) {
      return _json(messageReplyBody, messageReplyStatus);
    }
    if (options.method == 'POST' && path.contains('/api/snap/stories/') && path.contains('/reply')) {
      return _json(storyReplyBody, storyReplyStatus);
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

Future<void> _pumpViewer(
  WidgetTester tester, {
  String? snapId,
  String? storyId,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: SnapViewerScreen(snapId: snapId, storyId: storyId),
      ),
    ),
  );
  await tester.pump();
}

bool _postedTo(List<RequestOptions> requests, String path) {
  return requests.any(
    (RequestOptions request) =>
        request.method == 'POST' && request.path == ApiContract.url(path),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    adapter = _RecordingAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('replyToStory posts to the existing snap story reply path', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final bool ok = await container.read(snapProvider.notifier).replyToStory(
          storyId: 'story-1',
          text: 'Sawubona',
        );

    expect(ok, isTrue);
    expect(adapter.requests, isNotEmpty);
    expect(
      adapter.requests.last.path,
      ApiContract.url(ApiContract.snap.replyStory('story-1')),
    );
    expect(adapter.requests.last.method, 'POST');
    expect(adapter.requests.last.data, <String, String>{
      'text': 'Sawubona',
      'message': 'Sawubona',
    });
  });

  test('replyToMessage posts trimmed text to the snap message reply path', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final bool ok = await container.read(snapProvider.notifier).replyToMessage(
          messageId: 'snap-1',
          text: '  Hello snap  ',
        );

    expect(ok, isTrue);
    expect(
      adapter.requests.last.path,
      ApiContract.url(ApiContract.snap.replyMessage('snap-1')),
    );
    expect(adapter.requests.last.method, 'POST');
    expect(adapter.requests.last.data, <String, String>{
      'text': 'Hello snap',
      'message': 'Hello snap',
    });
  });

  test('replyToMessage fails when the server does not return 2xx', () async {
    adapter.messageReplyStatus = 404;
    adapter.messageReplyBody = '{"success":false}';
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final bool ok = await container.read(snapProvider.notifier).replyToMessage(
          messageId: 'snap-1',
          text: 'Hello snap',
        );

    expect(ok, isFalse);
  });

  test('likeMessage posts the snap message like path and keeps missing like_count unlabeled',
      () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final SnapLikeResult? result =
        await container.read(snapProvider.notifier).likeMessage('snap-1');

    expect(result, isNotNull);
    expect(result!.liked, isTrue);
    expect(result.likeCount, isNull);
    expect(
      adapter.requests.last.path,
      ApiContract.url(ApiContract.snap.likeMessage('snap-1')),
    );
    expect(adapter.requests.last.method, 'POST');
  });

  test('likeStory uses stored liked and like_count from the story like path', () async {
    adapter.likeBody = '{"success":true,"liked":false,"like_count":4}';
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final SnapLikeResult? result =
        await container.read(snapProvider.notifier).likeStory('story-1');

    expect(result, isNotNull);
    expect(result!.liked, isFalse);
    expect(result.likeCount, 4);
    expect(
      adapter.requests.last.path,
      ApiContract.url(ApiContract.snap.likeStory('story-1')),
    );
  });

  test('likeMessage fails on 404 and does not invent a stored like', () async {
    adapter.likeStatus = 404;
    adapter.likeBody = '{"success":false}';
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final SnapLikeResult? result =
        await container.read(snapProvider.notifier).likeMessage('snap-1');

    expect(result, isNull);
  });

  test('likeMessage fails when 2xx omits the stored liked value', () async {
    adapter.likeBody = '{"success":true}';
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final SnapLikeResult? result =
        await container.read(snapProvider.notifier).likeMessage('snap-1');

    expect(result, isNull);
  });

  testWidgets('story reply is posted and like uses the stored liked value',
      (WidgetTester tester) async {
    adapter.likeBody = '{"success":true,"liked":true,"like_count":2}';
    await _pumpViewer(tester, storyId: 'story-9');

    await tester.tap(find.byTooltip('Like'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Snap likes are unavailable.'), findsNothing);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(_postedTo(adapter.requests, ApiContract.snap.likeStory('story-9')), isTrue);

    await tester.enterText(find.byType(TextField), 'Hello story');
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Reply sent.'), findsOneWidget);
    expect(_postedTo(adapter.requests, ApiContract.snap.replyStory('story-9')), isTrue);
  });

  testWidgets('successful like omits like_count when the response does not include it',
      (WidgetTester tester) async {
    adapter.likeBody = '{"success":true,"liked":true}';
    await _pumpViewer(tester, snapId: 'snap-8');

    await tester.tap(find.byTooltip('Like'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('0'), findsNothing);
    expect(_postedTo(adapter.requests, ApiContract.snap.likeMessage('snap-8')), isTrue);
  });

  testWidgets('snap message reply posts and clears the field only after success',
      (WidgetTester tester) async {
    await _pumpViewer(tester, snapId: 'snap-3');

    await tester.enterText(find.byType(TextField), 'Hello snap');
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Reply sent.'), findsOneWidget);
    expect(find.text('Hello snap'), findsNothing);
    expect(
      find.text(
        'Replies to snap messages are unavailable. Retry to check again.',
      ),
      findsNothing,
    );
    expect(
      _postedTo(adapter.requests, ApiContract.snap.replyMessage('snap-3')),
      isTrue,
    );
    final RequestOptions replyRequest = adapter.requests.lastWhere(
      (RequestOptions request) =>
          request.path == ApiContract.url(ApiContract.snap.replyMessage('snap-3')),
    );
    expect(replyRequest.data, <String, String>{
      'text': 'Hello snap',
      'message': 'Hello snap',
    });
  });

  testWidgets('failed snap message reply shows Retry and keeps the pending text',
      (WidgetTester tester) async {
    adapter.messageReplyStatus = 404;
    adapter.messageReplyBody = '{"success":false}';
    await _pumpViewer(tester, snapId: 'snap-3');

    await tester.enterText(find.byType(TextField), 'Hello snap');
    await tester.tap(find.byTooltip('Send reply'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Reply sent.'), findsNothing);
    expect(find.text('Could not send snap reply.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Hello snap'), findsOneWidget);

    adapter.messageReplyStatus = 201;
    adapter.messageReplyBody = '{"success":true}';
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Reply sent.'), findsOneWidget);
    expect(find.text('Hello snap'), findsNothing);
  });

  testWidgets('failed like shows Retry and does not look successful',
      (WidgetTester tester) async {
    adapter.likeStatus = 404;
    adapter.likeBody = '{"success":false}';
    await _pumpViewer(tester, snapId: 'snap-5');

    await tester.tap(find.byTooltip('Like'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Could not update this like.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.byIcon(Icons.favorite), findsNothing);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);

    adapter.likeStatus = 200;
    adapter.likeBody = '{"success":true,"liked":true}';
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.text('Could not update this like.'), findsNothing);
  });

  testWidgets('More still offers a real close action', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SnapViewerScreen(snapId: 'snap-4'),
                      ),
                    );
                  },
                  child: const Text('Open viewer'),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open viewer'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Close snap'), findsOneWidget);
    expect(find.text('Replay snap'), findsOneWidget);

    await tester.tap(find.text('Close snap'));
    await tester.pumpAndSettle();
    expect(find.text('Open viewer'), findsOneWidget);
  });
}
