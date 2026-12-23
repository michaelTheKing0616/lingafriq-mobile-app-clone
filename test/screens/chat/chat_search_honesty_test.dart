import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/chat/chat_search_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SearchAdapter implements HttpClientAdapter {
  int statusCode = 200;
  String body = '[]';
  final List<RequestOptions> requests = <RequestOptions>[];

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
    if (path.contains('/api/chat/search')) {
      return _json(body, statusCode);
    }
    return _json('{"ok":false}', 404);
  }

  ResponseBody _json(String responseBody, int code) {
    return ResponseBody.fromString(
      responseBody,
      code,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late Dio _dio;
late _SearchAdapter _adapter;

Widget _host() {
  return ProviderScope(
    overrides: [
      client.overrideWithValue(_dio),
    ],
    child: MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const ChatSearchScreen(),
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
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _search(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField), query);
  await tester.pump(const Duration(milliseconds: 400));
}

bool _requestedChatSearch() {
  return _adapter.requests.any((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains('/api/chat/search');
  });
}

int _chatSearchRequestCount() {
  return _adapter.requests.where((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains('/api/chat/search');
  }).length;
}

bool _requestedVoiceMessages() {
  return _adapter.requests.any((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains('/voice-messages');
  });
}

void _expectNoInventedSender() {
  expect(find.text('User'), findsNothing);
  expect(find.text('@User'), findsNothing);
  expect(find.textContaining('@User'), findsNothing);
  expect(find.text('Learner'), findsNothing);
  expect(find.text('yo'), findsNothing);
  expect(find.text('Try again'), findsNothing);
  expect(find.text('Try Again'), findsNothing);
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await SharedPreferences.getInstance();
    _adapter = _SearchAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
  });

  testWidgets('stored sender username still shows', (tester) async {
    _adapter.body = '''
[
  {
    "message": "stored hello",
    "sender_username": "adaeze",
    "room_id": "yoruba-room",
    "timestamp": "2026-12-01T18:05:00.000Z"
  }
]
''';

    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await _search(tester, 'hello');
    await _pumpUntil(tester, find.text('stored hello'));

    expect(_requestedChatSearch(), isTrue);
    expect(_requestedVoiceMessages(), isFalse);
    expect(find.text('stored hello'), findsOneWidget);
    expect(find.textContaining('@adaeze'), findsOneWidget);
    _expectNoInventedSender();

    await _dispose(tester);
  });

  testWidgets('missing sender username is not labeled User', (tester) async {
    _adapter.body = '''
[
  {
    "message": "unsigned hello",
    "room_id": "yoruba-room",
    "timestamp": "2026-12-01T18:05:00.000Z"
  }
]
''';

    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await _search(tester, 'hello');
    await _pumpUntil(tester, find.text('unsigned hello'));

    expect(find.text('unsigned hello'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
    _expectNoInventedSender();

    await _dispose(tester);
  });

  testWidgets('blank sender username is not labeled User', (tester) async {
    _adapter.body = '''
[
  {
    "message": "blank sender hello",
    "sender_username": "   ",
    "room_id": "yoruba-room",
    "timestamp": "2026-12-01T18:05:00.000Z"
  },
  {
    "message": "empty sender hello",
    "sender_username": "",
    "room_id": "yoruba-room",
    "timestamp": "2026-12-01T18:06:00.000Z"
  }
]
''';

    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await _search(tester, 'hello');
    await _pumpUntil(tester, find.text('blank sender hello'));

    expect(find.text('blank sender hello'), findsOneWidget);
    expect(find.text('empty sender hello'), findsOneWidget);
    expect(find.textContaining('@'), findsNothing);
    _expectNoInventedSender();

    await _dispose(tester);
  });

  testWidgets('successful empty search may show no matches', (tester) async {
    _adapter.statusCode = 200;
    _adapter.body = '[]';

    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await _search(tester, 'hello');
    await _pumpUntil(tester, find.textContaining('No messages found'));

    expect(_requestedChatSearch(), isTrue);
    expect(find.textContaining('No messages found'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Try Again'), findsNothing);
    _expectNoInventedSender();

    await _dispose(tester);
  });

  testWidgets(
    'failed search shows Retry, not Try again, and does not look like an empty success',
    (tester) async {
      _adapter.statusCode = 500;
      _adapter.body = '{"error":"search failed"}';

      await _setSurface(tester);
      await tester.pumpWidget(_host());
      await _search(tester, 'hello');
      await _pumpUntil(tester, find.text('Retry'));

      expect(_requestedChatSearch(), isTrue);
      expect(_requestedVoiceMessages(), isFalse);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      expect(find.textContaining('No messages found'), findsNothing);
      expect(find.byType(ListTile), findsNothing);
      _expectNoInventedSender();

      await _dispose(tester);
    },
  );

  testWidgets('tapping Retry searches again', (tester) async {
    _adapter.statusCode = 500;
    _adapter.body = '{"error":"search failed"}';

    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await _search(tester, 'hello');
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(_chatSearchRequestCount(), 1);

    _adapter.statusCode = 200;
    _adapter.body = '''
[
  {
    "message": "retried hello",
    "sender_username": "adaeze",
    "room_id": "yoruba-room",
    "timestamp": "2026-12-01T18:05:00.000Z"
  }
]
''';

    await tester.tap(find.text('Retry'));
    await _pumpUntil(tester, find.text('retried hello'));

    expect(_chatSearchRequestCount(), 2);
    expect(find.text('retried hello'), findsOneWidget);
    expect(find.textContaining('@adaeze'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    expect(find.textContaining('No messages found'), findsNothing);
    _expectNoInventedSender();

    await _dispose(tester);
  });
}
