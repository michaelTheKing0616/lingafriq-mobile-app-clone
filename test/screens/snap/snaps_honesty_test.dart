import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/snap_models.dart';
import 'package:lingafriq/providers/snap_provider.dart';
import 'package:lingafriq/screens/snap/snap_camera_screen.dart';
import 'package:lingafriq/screens/snap/snap_inbox_screen.dart';
import 'package:lingafriq/screens/snap/snap_story_feed_screen.dart';
import 'package:lingafriq/screens/snap/snap_streaks_screen.dart';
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
  _RouteResponse stories = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse inbox = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse streaks = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse send = const _RouteResponse(
    statusCode: 200,
    body: '{"ok":true}',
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
    if (options.method == 'POST' && path.contains('/api/snap/messages')) {
      response = send;
    } else if (path.contains('/api/snap/stories')) {
      response = stories;
    } else if (path.contains('/api/snap/messages')) {
      response = inbox;
    } else if (path.contains('/api/snap/streaks')) {
      response = streaks;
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

void _expectNoInventedSnapLabels() {
  expect(find.text('Story update'), findsNothing);
  expect(find.text('Snap message'), findsNothing);
  expect(find.text('Friend'), findsNothing);
  expect(find.text('Unknown'), findsNothing);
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

  test('missing media type is not invented as image', () {
    final SnapStoryModel story = SnapStoryModel.fromJson(
      const <String, dynamic>{
        'id': 'story-blank-type',
        'caption': 'Stored caption',
      },
    );
    final SnapMessageModel snap = SnapMessageModel.fromJson(
      const <String, dynamic>{
        'id': 'snap-blank-type',
        'caption': 'Stored snap',
      },
    );

    expect(story.mediaType, isEmpty);
    expect(snap.mediaType, isEmpty);
    expect(story.mediaType, isNot('image'));
    expect(snap.mediaType, isNot('image'));
  });

  testWidgets('stored story and inbox rows show stored caption and media type',
      (WidgetTester tester) async {
    _adapter.stories = const _RouteResponse(
      statusCode: 200,
      body: '''
{
  "data": [
    {
      "id": "story-1",
      "caption": "Market greetings",
      "media_type": "video"
    }
  ]
}
''',
    );
    _adapter.inbox = const _RouteResponse(
      statusCode: 200,
      body: '''
{
  "data": [
    {
      "id": "snap-1",
      "caption": "Tonight practice",
      "media_type": "audio"
    }
  ]
}
''',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const SnapStoryFeedScreen()));
    await _pumpUntil(tester, find.text('Market greetings'));

    expect(find.text('Market greetings'), findsOneWidget);
    expect(find.text('VIDEO'), findsOneWidget);
    expect(find.text('IMAGE'), findsNothing);
    _expectNoInventedSnapLabels();
    expect(_requestedVoiceMessages(), isFalse);

    await tester.pumpWidget(_host(const SnapInboxScreen()));
    await _pumpUntil(tester, find.text('Tonight practice'));

    expect(find.text('Tonight practice'), findsOneWidget);
    expect(find.text('AUDIO'), findsOneWidget);
    expect(find.text('IMAGE'), findsNothing);
    _expectNoInventedSnapLabels();
    expect(_requestedVoiceMessages(), isFalse);

    await _dispose(tester);
  });

  testWidgets('blank captions stay unlabeled and missing media type stays hidden',
      (WidgetTester tester) async {
    _adapter.stories = const _RouteResponse(
      statusCode: 200,
      body: '''
{
  "data": [
    {
      "id": "story-blank",
      "caption": "",
      "media_type": "video"
    },
    {
      "id": "story-no-type",
      "caption": "Caption only"
    }
  ]
}
''',
    );
    _adapter.inbox = const _RouteResponse(
      statusCode: 200,
      body: '''
{
  "data": [
    {
      "id": "snap-blank",
      "caption": "",
      "media_type": "audio"
    },
    {
      "id": "snap-no-type",
      "caption": "Inbox caption only"
    }
  ]
}
''',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const SnapStoryFeedScreen()));
    await _pumpUntil(tester, find.text('Caption only'));

    expect(find.text('Caption only'), findsOneWidget);
    expect(find.text('VIDEO'), findsOneWidget);
    expect(find.text('IMAGE'), findsNothing);
    expect(find.byType(ListTile), findsNWidgets(2));
    _expectNoInventedSnapLabels();

    await tester.pumpWidget(_host(const SnapInboxScreen()));
    await _pumpUntil(tester, find.text('Inbox caption only'));

    expect(find.text('Inbox caption only'), findsOneWidget);
    expect(find.text('AUDIO'), findsOneWidget);
    expect(find.text('IMAGE'), findsNothing);
    expect(find.byType(ListTile), findsNWidgets(2));
    _expectNoInventedSnapLabels();
    expect(_requestedVoiceMessages(), isFalse);

    await _dispose(tester);
  });

  testWidgets('stored streaks show stored username and count; nameless rows stay hidden',
      (WidgetTester tester) async {
    _adapter.streaks = const _RouteResponse(
      statusCode: 200,
      body: '''
{
  "data": [
    {
      "peer_username": "amina",
      "streak_count": 4
    },
    {
      "streak_count": 9
    },
    {
      "username": "",
      "streak_count": 2
    }
  ]
}
''',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const SnapStreaksScreen()));
    await _pumpUntil(tester, find.text('amina'));

    expect(find.text('amina'), findsOneWidget);
    expect(find.text('4 day streak'), findsOneWidget);
    expect(find.text('9 day streak'), findsNothing);
    expect(find.text('2 day streak'), findsNothing);
    _expectNoInventedSnapLabels();
    expect(_requestedVoiceMessages(), isFalse);

    await _dispose(tester);
  });

  testWidgets('failed story load shows Retry and does not look empty-success',
      (WidgetTester tester) async {
    _adapter.stories = const _RouteResponse(
      statusCode: 401,
      body: '{"error":"unauthorized"}',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const SnapStoryFeedScreen()));
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Could not load stories.'), findsOneWidget);
    expect(find.text('No stories right now'), findsNothing);
    _expectNoInventedSnapLabels();
    expect(_requestedVoiceMessages(), isFalse);

    await _dispose(tester);
  });

  testWidgets('malformed inbox load shows Retry and does not look empty-success',
      (WidgetTester tester) async {
    _adapter.inbox = const _RouteResponse(
      statusCode: 200,
      body: '{"ok":true}',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const SnapInboxScreen()));
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Could not load snap inbox.'), findsOneWidget);
    expect(find.text('No snaps yet'), findsNothing);
    _expectNoInventedSnapLabels();
    expect(_requestedVoiceMessages(), isFalse);

    await _dispose(tester);
  });

  testWidgets('non-2xx streak load shows Retry and does not look empty-success',
      (WidgetTester tester) async {
    _adapter.streaks = const _RouteResponse(
      statusCode: 403,
      body: '{"error":"forbidden"}',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const SnapStreaksScreen()));
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('No active streaks yet.'), findsNothing);
    _expectNoInventedSnapLabels();
    expect(_requestedVoiceMessages(), isFalse);

    await _dispose(tester);
  });

  testWidgets('malformed streak load shows Retry and does not look empty-success',
      (WidgetTester tester) async {
    _adapter.streaks = const _RouteResponse(
      statusCode: 200,
      body: '{"ok":true}',
    );

    await _setSurface(tester);
    await tester.pumpWidget(_host(const SnapStreaksScreen()));
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Could not load streaks.'), findsOneWidget);
    expect(find.text('No active streaks yet.'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);

    await _dispose(tester);
  });

  test('empty send body stays unsuccessful and does not keep a temp snap', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final bool ok = await container.read(snapProvider.notifier).sendSnap(
          recipientId: 'user-2',
          mediaUrl: 'https://example.test/snap.jpg',
          caption: 'Hello',
        );

    expect(ok, isFalse);
    expect(
      container.read(snapProvider).inbox.where(
            (SnapMessageModel snap) => snap.id.startsWith('tmp_'),
          ),
      isEmpty,
    );
    expect(container.read(snapProvider).inbox, isEmpty);
    expect(_requestedVoiceMessages(), isFalse);
  });

  test('failed send stays unsuccessful and does not keep a temp snap', () async {
    _adapter.send = const _RouteResponse(
      statusCode: 500,
      body: '{"error":"nope"}',
    );
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final bool ok = await container.read(snapProvider.notifier).sendSnap(
          recipientId: 'user-2',
          mediaUrl: 'https://example.test/snap.jpg',
        );

    expect(ok, isFalse);
    expect(container.read(snapProvider).inbox, isEmpty);
    expect(_requestedVoiceMessages(), isFalse);
  });

  test('send succeeds only when the server returns a stored created snap', () async {
    _adapter.send = const _RouteResponse(
      statusCode: 201,
      body: '''
{
  "data": {
    "id": "snap-created",
    "caption": "Stored send",
    "media_type": "video",
    "recipient_id": "user-2"
  }
}
''',
    );
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final bool ok = await container.read(snapProvider.notifier).sendSnap(
          recipientId: 'user-2',
          mediaUrl: 'https://example.test/snap.jpg',
          caption: 'Stored send',
        );

    expect(ok, isTrue);
    expect(container.read(snapProvider).inbox, hasLength(1));
    expect(container.read(snapProvider).inbox.first.id, 'snap-created');
    expect(container.read(snapProvider).inbox.first.caption, 'Stored send');
    expect(container.read(snapProvider).inbox.first.mediaType, 'video');
  });

  testWidgets('empty send does not look posted on camera', (WidgetTester tester) async {
    await _setSurface(tester);
    await tester.pumpWidget(_host(const SnapCameraScreen()));
    await tester.pump();

    await tester.tap(
      find.byWidgetPredicate((Widget widget) {
        return widget is Container &&
            widget.constraints?.maxWidth == 78 &&
            widget.constraints?.maxHeight == 78;
      }),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField).first, 'user-2');
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Could not send snap'));

    expect(find.text('Could not send snap'), findsOneWidget);
    expect(find.text('Snap sent'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);

    await _dispose(tester);
  });
}
