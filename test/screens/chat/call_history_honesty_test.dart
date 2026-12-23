import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/chat/call_history_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HistoryAdapter implements HttpClientAdapter {
  _HistoryAdapter({
    required this.statusCode,
    required this.body,
  });

  int statusCode;
  String body;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/api/calls/history')) {
      return ResponseBody.fromString(
        body,
        statusCode,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{"ok":false}',
      404,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late SharedPreferences _prefs;

Widget _host(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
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
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

bool _requestedVoiceMessages(_HistoryAdapter adapter) {
  return adapter.requests.any((request) {
    final path = '${request.path} ${request.uri.path}';
    return path.contains('/voice-messages');
  });
}

bool _requestedCallHistory(_HistoryAdapter adapter) {
  return adapter.requests.any((request) {
    final path = '${request.path} ${request.uri.path}';
    return path.contains('/api/calls/history');
  });
}

void _expectNoInventedLearningTakeaways() {
  expect(find.textContaining('minutes'), findsNothing);
  expect(find.textContaining('Minutes'), findsNothing);
  expect(find.textContaining('words learned'), findsNothing);
  expect(find.textContaining('Words learned'), findsNothing);
  expect(find.textContaining('POST /api/calls/log'), findsNothing);
  expect(find.text('Unknown'), findsNothing);
  expect(find.text('Peer'), findsNothing);
  expect(find.text('Caller'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _HistoryAdapter adapter;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    adapter = _HistoryAdapter(
      statusCode: 200,
      body: '{"data":[]}',
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  testWidgets(
    'successful payload shows only stored titles, peer names, and stored duration',
    (tester) async {
      adapter.body = '''
{
  "data": [
    {
      "title": "Evening practice with Ada",
      "session_type": "voice_chat",
      "duration_seconds": 90,
      "started_at": "2026-12-01T18:00:00.000Z",
      "ended_at": "2026-12-01T18:30:00.000Z",
      "peer_user_id": {
        "first_name": "Ada",
        "last_name": "Okoye"
      }
    },
    {
      "title": "Classroom review",
      "session_type": "live_classroom",
      "durationSeconds": 45,
      "peerUserId": {
        "username": "kofi"
      }
    }
  ]
}
''';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CallHistoryScreen()));
      await _pumpUntil(tester, find.text('Evening practice with Ada'));

      expect(_requestedCallHistory(adapter), isTrue);
      expect(_requestedVoiceMessages(adapter), isFalse);
      expect(find.text('Evening practice with Ada'), findsOneWidget);
      expect(find.text('Classroom review'), findsOneWidget);
      expect(find.textContaining('Ada Okoye'), findsOneWidget);
      expect(find.textContaining('@kofi'), findsOneWidget);
      expect(find.textContaining('90s'), findsOneWidget);
      expect(find.textContaining('45s'), findsOneWidget);
      expect(find.textContaining('30m'), findsNothing);
      expect(find.textContaining('1800s'), findsNothing);
      expect(find.text('No call history yet'), findsNothing);
      expect(find.text('Retry'), findsNothing);
      _expectNoInventedLearningTakeaways();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'missing duration is omitted and is not guessed from start and end',
    (tester) async {
      adapter.body = '''
{
  "data": [
    {
      "title": "Untimed session",
      "session_type": "global_chat",
      "started_at": "2026-12-01T18:00:00.000Z",
      "ended_at": "2026-12-01T18:12:00.000Z",
      "peer_user_id": {
        "first_name": "Zola",
        "last_name": "Moyo"
      }
    }
  ]
}
''';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CallHistoryScreen()));
      await _pumpUntil(tester, find.text('Untimed session'));

      expect(find.text('Untimed session'), findsOneWidget);
      expect(find.textContaining('Zola Moyo'), findsOneWidget);
      expect(find.textContaining('720s'), findsNothing);
      expect(find.textContaining('12s'), findsNothing);
      expect(find.textContaining('12m'), findsNothing);
      expect(find.textContaining('0s'), findsNothing);
      _expectNoInventedLearningTakeaways();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'missing target-language minutes and words learned are not invented',
    (tester) async {
      adapter.body = '''
{
  "data": [
    {
      "title": "Stored title only",
      "session_type": "voice_chat",
      "duration_seconds": 120,
      "started_at": "2026-12-01T18:00:00.000Z",
      "ended_at": "2026-12-01T18:02:00.000Z"
    }
  ]
}
''';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CallHistoryScreen()));
      await _pumpUntil(tester, find.text('Stored title only'));

      expect(find.text('Stored title only'), findsOneWidget);
      expect(find.textContaining('120s'), findsOneWidget);
      expect(find.textContaining('2 min'), findsNothing);
      expect(find.text('2'), findsNothing);
      expect(find.textContaining('Unknown'), findsNothing);
      _expectNoInventedLearningTakeaways();
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'failed load shows Retry and does not invent rows',
    (tester) async {
      adapter.statusCode = 401;
      adapter.body = '{"error":"unauthorized"}';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CallHistoryScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Could not load call history.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('No call history yet'), findsNothing);
      expect(find.text('Evening practice with Ada'), findsNothing);
      expect(find.text('Live Classroom'), findsNothing);
      expect(find.byType(ListTile), findsNothing);
      _expectNoInventedLearningTakeaways();
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'empty list does not invent calls',
    (tester) async {
      adapter.body = '{"data":[]}';

      await _setSurface(tester);
      await tester.pumpWidget(_host(const CallHistoryScreen()));
      await _pumpUntil(tester, find.text('No call history yet'));

      expect(find.text('No call history yet'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.byType(ListTile), findsNothing);
      expect(find.text('Live Classroom'), findsNothing);
      expect(find.text('Voice chat'), findsNothing);
      expect(find.text('Global chat'), findsNothing);
      expect(find.text('Call'), findsNothing);
      expect(find.textContaining('POST /api/calls/log'), findsNothing);
      _expectNoInventedLearningTakeaways();
      expect(_requestedCallHistory(adapter), isTrue);
      expect(_requestedVoiceMessages(adapter), isFalse);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets('stored learning telemetry shows labeled takeaway copy', (
    tester,
  ) async {
    adapter.body = '''
{
  "data": [
    {
      "title": "Evening practice with Ada",
      "session_type": "voice_chat",
      "duration_seconds": 90,
      "target_language_minutes": 4,
      "words_learned": 7
    },
    {
      "title": "Classroom review",
      "session_type": "live_classroom",
      "duration_seconds": 45
    }
  ]
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_host(const CallHistoryScreen()));
    await _pumpUntil(tester, find.text('Evening practice with Ada'));

    expect(find.textContaining('4 target-language min'), findsOneWidget);
    expect(find.textContaining('7 words learned'), findsOneWidget);
    expect(find.textContaining('0 target-language min'), findsNothing);
    expect(find.textContaining('0 words learned'), findsNothing);
  });
}
