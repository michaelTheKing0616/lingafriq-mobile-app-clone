import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/wa_status_model.dart';
import 'package:lingafriq/providers/wa_status_provider.dart';
import 'package:lingafriq/screens/wa/wa_status_create_screen.dart';
import 'package:lingafriq/screens/wa/wa_status_list_screen.dart';
import 'package:lingafriq/utils/api_service.dart';

class _RouteResponse {
  const _RouteResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;
}

class _StatusAdapter implements HttpClientAdapter {
  _StatusAdapter();

  final List<RequestOptions> requests = <RequestOptions>[];
  _RouteResponse mine = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse feed = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse create = const _RouteResponse(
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
    final String path = '${options.method} ${options.path} ${options.uri.path}';
    if (path.contains('/voice-messages')) {
      return ResponseBody.fromString(
        '{"error":"voice-messages must not be requested"}',
        500,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }

    final _RouteResponse response;
    if (path.contains('/api/wa/status/mine')) {
      response = mine;
    } else if (path.contains('/api/wa/status/feed')) {
      response = feed;
    } else if (options.method == 'POST' && path.contains('/api/wa/status')) {
      response = create;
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
late _StatusAdapter _adapter;

Widget _host(Widget home) {
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routes: <String, WidgetBuilder>{
        '/wa-status-create': (_) => const WaStatusCreateScreen(),
      },
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 1600)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 1600));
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

bool _requestedPath(String fragment) {
  return _adapter.requests.any((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains(fragment);
  });
}

bool _requestedVoiceMessages() {
  return _adapter.requests.any((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains('/voice-messages') ||
        (path.contains('/api/villages/') && path.contains('voice-messages'));
  });
}

void _expectNoInventedStatusCopy() {
  expect(find.text('Status update'), findsNothing);
  expect(find.text('Unknown'), findsNothing);
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    _adapter = _StatusAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(_dio);
  });

  test('missing media type is not invented as text', () {
    final WaStatusModel parsed = WaStatusModel.fromJson(<String, dynamic>{
      'id': 'status-1',
      'caption': 'Stored caption',
    });
    expect(parsed.mediaType, isEmpty);
    expect(parsed.mediaType, isNot('text'));
  });

  testWidgets(
    'status list shows stored caption or stored text only',
    (tester) async {
      _adapter.mine = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "id": "mine-1",
      "caption": "My stored caption",
      "text": "My stored text",
      "media_type": "image"
    }
  ]
}
''',
      );
      _adapter.feed = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "id": "feed-1",
      "caption": "Ada stored caption",
      "text": "",
      "media_type": "video"
    },
    {
      "id": "feed-2",
      "caption": "",
      "text": "Kofi stored text"
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStatusListScreen()));
      await _pumpUntil(tester, find.text('Ada stored caption'));

      expect(find.text('My stored caption'), findsOneWidget);
      expect(find.text('Ada stored caption'), findsOneWidget);
      expect(find.text('Kofi stored text'), findsOneWidget);
      expect(find.text('image'), findsOneWidget);
      expect(find.text('VIDEO'), findsOneWidget);
      expect(find.text('TEXT'), findsNothing);
      _expectNoInventedStatusCopy();
      expect(find.text('Retry'), findsNothing);
      expect(_requestedPath('/api/wa/status/mine'), isTrue);
      expect(_requestedPath('/api/wa/status/feed'), isTrue);
      expect(_requestedVoiceMessages(), isFalse);

      await _dispose(tester);
    },
  );

  testWidgets(
    'blank caption and blank text rows stay hidden',
    (tester) async {
      _adapter.mine = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "id": "mine-blank",
      "caption": "",
      "text": "",
      "media_type": "image",
      "media_url": "https://cdn.example.test/blank.jpg"
    }
  ]
}
''',
      );
      _adapter.feed = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "data": [
    {
      "id": "feed-blank",
      "caption": "   ",
      "text": ""
    },
    {
      "id": "feed-kept",
      "text": "Visible stored text",
      "media_type": "text"
    }
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStatusListScreen()));
      await _pumpUntil(tester, find.text('Visible stored text'));

      expect(find.text('Visible stored text'), findsOneWidget);
      expect(find.text('No active status yet.'), findsOneWidget);
      _expectNoInventedStatusCopy();
      expect(find.byType(ListTile), findsNothing);
      expect(_requestedVoiceMessages(), isFalse);

      await _dispose(tester);
    },
  );

  testWidgets(
    'failed load shows Retry and does not look like an empty successful list',
    (tester) async {
      _adapter.mine = const _RouteResponse(
        statusCode: 401,
        body: '{"error":"unauthorized"}',
      );
      _adapter.feed = const _RouteResponse(
        statusCode: 403,
        body: '{"error":"forbidden"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStatusListScreen()));
      await _pumpUntil(tester, find.text('Retry'), maxPumps: 80);

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('No active status yet.'), findsNothing);
      expect(find.text('No updates from contacts right now.'), findsNothing);
      _expectNoInventedStatusCopy();
      expect(_requestedVoiceMessages(), isFalse);

      await _dispose(tester);
    },
  );

  testWidgets(
    'malformed load shows Retry and does not look like an empty successful list',
    (tester) async {
      _adapter.mine = const _RouteResponse(
        statusCode: 200,
        body: '{"ok":true}',
      );
      _adapter.feed = const _RouteResponse(
        statusCode: 200,
        body: '"not-a-status-list"',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStatusListScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('No active status yet.'), findsNothing);
      expect(find.text('No updates from contacts right now.'), findsNothing);
      _expectNoInventedStatusCopy();
      expect(_requestedVoiceMessages(), isFalse);

      await _dispose(tester);
    },
  );

  testWidgets(
    'failed create does not look posted',
    (tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStatusListScreen()));
      await _pumpUntil(tester, find.text('No active status yet.'));

      _adapter.create = const _RouteResponse(
        statusCode: 400,
        body: '{"error":"rejected"}',
      );

      await tester.tap(find.text('Create status'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      tester.takeException();
      await tester.enterText(find.byType(TextField), 'Draft that must not post');
      await tester.tap(find.text('Post status'));
      await _pumpUntil(tester, find.text('Could not create status.'));

      expect(find.text('Status posted'), findsNothing);
      expect(find.text('Could not create status.'), findsWidgets);
      expect(find.text('Draft that must not post'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      tester.takeException();
      await _pumpUntil(tester, find.text('No active status yet.'));

      expect(find.text('Draft that must not post'), findsNothing);
      expect(find.text('No active status yet.'), findsOneWidget);
      _expectNoInventedStatusCopy();
      expect(_requestedVoiceMessages(), isFalse);

      await _dispose(tester);
    },
  );

  testWidgets(
    '2xx create with no stored created status does not look posted',
    (tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStatusListScreen()));
      await _pumpUntil(tester, find.text('No active status yet.'));

      _adapter.create = const _RouteResponse(
        statusCode: 201,
        body: '{"success":true}',
      );

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(WaStatusListScreen)),
      );
      final Future<bool> createFuture =
          container.read(waStatusProvider.notifier).createStatus(
                mediaType: 'text',
                text: 'Unstored optimistic text',
                caption: 'Unstored optimistic text',
              );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final bool posted = await createFuture;
      await tester.pump();

      expect(posted, isFalse);
      expect(container.read(waStatusProvider).mine, isEmpty);
      expect(find.text('Unstored optimistic text'), findsNothing);
      expect(find.text('No active status yet.'), findsOneWidget);
      expect(find.text('Status posted'), findsNothing);
      _expectNoInventedStatusCopy();
      expect(_requestedVoiceMessages(), isFalse);

      await _dispose(tester);
    },
  );

  testWidgets(
    'stored create appears only after the server returns a stored status',
    (tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStatusListScreen()));
      await _pumpUntil(tester, find.text('No active status yet.'));

      _adapter.create = const _RouteResponse(
        statusCode: 201,
        body: '''
{
  "data": {
    "id": "created-1",
    "caption": "Stored posted caption",
    "text": "Stored posted caption",
    "media_type": "text"
  }
}
''',
      );

      await tester.tap(find.text('Create status'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      tester.takeException();
      await tester.enterText(find.byType(TextField), 'Stored posted caption');
      await tester.tap(find.text('Post status'));
      for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        tester.takeException();
        if (find.byType(WaStatusCreateScreen).evaluate().isEmpty) break;
      }

      expect(find.byType(WaStatusCreateScreen), findsNothing);
      expect(find.text('Stored posted caption'), findsOneWidget);
      expect(find.text('No active status yet.'), findsNothing);
      _expectNoInventedStatusCopy();
      expect(_requestedVoiceMessages(), isFalse);

      await _dispose(tester);
    },
  );

  testWidgets(
    'status screens do not request village voice-messages',
    (tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(_host(const WaStatusListScreen()));
      await _pumpUntil(tester, find.text('No updates from contacts right now.'));

      expect(_requestedPath('/api/wa/status/mine'), isTrue);
      expect(_requestedPath('/api/wa/status/feed'), isTrue);
      expect(_requestedVoiceMessages(), isFalse);
      expect(
        _adapter.requests.where((RequestOptions request) {
          final String path = '${request.path} ${request.uri.path}';
          return path.contains('voice-messages');
        }),
        isEmpty,
      );

      await _dispose(tester);
    },
  );
}
