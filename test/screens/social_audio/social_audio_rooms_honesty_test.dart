import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/social_audio/social_audio_room_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/social_audio/room_discovery_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RoomsAdapter implements HttpClientAdapter {
  _RoomsAdapter();

  int roomsStatus = 200;
  String roomsBody = '{"data":[]}';
  int scheduledStatus = 200;
  String scheduledBody = '{"data":[]}';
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
    if (path.contains('/api/social-audio/rooms/scheduled')) {
      return _json(scheduledBody, scheduledStatus);
    }
    if (path.contains('/api/social-audio/rooms/user')) {
      return _json('{"data":[]}', 200);
    }
    if (path.contains('/api/social-audio/rooms')) {
      return _json(roomsBody, roomsStatus);
    }
    return _json('{"ok":false}', 404);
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

late Dio _dio;
late _RoomsAdapter _adapter;

Widget _host() {
  return ProviderScope(
    overrides: [
      client.overrideWithValue(_dio),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const RoomDiscoveryScreen(),
        ),
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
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

void _expectNoInventedCounts() {
  expect(find.text('0/50'), findsNothing);
  expect(find.text('0 / 50'), findsNothing);
}

const String _storedLiveRoom = '''
{
  "data": [
    {
      "id": "room-live-1",
      "name": "Yoruba evening",
      "description": "Talk through greetings",
      "language": "yo",
      "type": "discussion",
      "status": "live",
      "current_participants": 3,
      "max_participants": 12,
      "created_at": "2026-01-01T00:00:00.000Z"
    }
  ]
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _RoomsAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
  });

  test('fromJson keeps stored room names, counts, type, and status', () {
    final SocialAudioRoom room = SocialAudioRoom.fromJson(<String, dynamic>{
      'id': 'room-live-1',
      'name': 'Yoruba evening',
      'description': 'Talk through greetings',
      'language': 'yo',
      'type': 'discussion',
      'status': 'live',
      'current_participants': 3,
      'max_participants': 12,
      'created_at': '2026-01-01T00:00:00.000Z',
    });

    expect(room.name, 'Yoruba evening');
    expect(room.currentParticipants, 3);
    expect(room.maxParticipants, 12);
    expect(room.hasStoredCurrentParticipants, isTrue);
    expect(room.hasStoredMaxParticipants, isTrue);
    expect(room.hasStoredType, isTrue);
    expect(room.type, RoomType.discussion);
    expect(room.hasStoredStatus, isTrue);
    expect(room.status, RoomStatus.live);
  });

  test('fromJson does not invent missing counts, type, or status', () {
    final SocialAudioRoom room = SocialAudioRoom.fromJson(<String, dynamic>{
      'id': 'room-missing',
      'name': 'Open circle',
      'description': 'No stored counts',
      'language': 'yo',
      'created_at': '2026-01-01T00:00:00.000Z',
    });

    expect(room.hasStoredCurrentParticipants, isFalse);
    expect(room.hasStoredMaxParticipants, isFalse);
    expect(room.hasStoredType, isFalse);
    expect(room.hasStoredStatus, isFalse);
    expect(room.isLive, isFalse);
    expect(room.isScheduled, isFalse);
  });

  test('stored zero and fifty stay stored values', () {
    final SocialAudioRoom room = SocialAudioRoom.fromJson(<String, dynamic>{
      'id': 'room-zero',
      'name': 'Quiet start',
      'description': 'Stored counts',
      'language': 'yo',
      'type': 'lesson',
      'status': 'live',
      'current_participants': 0,
      'max_participants': 50,
      'created_at': '2026-01-01T00:00:00.000Z',
    });

    expect(room.hasStoredCurrentParticipants, isTrue);
    expect(room.hasStoredMaxParticipants, isTrue);
    expect(room.currentParticipants, 0);
    expect(room.maxParticipants, 50);
  });

  testWidgets('discovery shows stored room names and stored participant counts',
      (tester) async {
    _adapter.roomsBody = _storedLiveRoom;
    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await tester.pump();
    await _pumpUntil(tester, find.text('Yoruba evening'));

    expect(find.text('Yoruba evening'), findsOneWidget);
    expect(find.text('3/12'), findsOneWidget);
    expect(find.text('Unknown'), findsNothing);
    _expectNoInventedCounts();
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('missing participant counts stay unlabeled and are not shown as 0 or 50',
      (tester) async {
    _adapter.roomsBody = '''
{
  "data": [
    {
      "id": "room-missing-counts",
      "name": "Open circle",
      "description": "Counts were not stored",
      "language": "yo",
      "type": "cultural",
      "status": "live",
      "created_at": "2026-01-01T00:00:00.000Z"
    }
  ]
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await tester.pump();
    await _pumpUntil(tester, find.text('Open circle'));

    expect(find.text('Open circle'), findsOneWidget);
    expect(find.text('0/50'), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(find.text('50'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('nameless rooms stay hidden and are not labeled Unknown',
      (tester) async {
    _adapter.roomsBody = '''
{
  "data": [
    {
      "id": "room-blank",
      "name": "   ",
      "description": "No stored name",
      "language": "yo",
      "type": "practice",
      "status": "live",
      "current_participants": 4,
      "max_participants": 8,
      "created_at": "2026-01-01T00:00:00.000Z"
    },
    {
      "id": "room-named",
      "name": "Folktale night",
      "description": "Stored name",
      "language": "yo",
      "type": "storytelling",
      "status": "live",
      "current_participants": 2,
      "max_participants": 9,
      "created_at": "2026-01-01T00:00:00.000Z"
    }
  ]
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await tester.pump();
    await _pumpUntil(tester, find.text('Folktale night'));

    expect(find.text('Folktale night'), findsOneWidget);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('No stored name'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('a failed load shows Retry and does not look like an empty room list',
      (tester) async {
    _adapter.roomsStatus = 500;
    _adapter.roomsBody = '{"error":"unavailable"}';
    _adapter.scheduledStatus = 500;
    _adapter.scheduledBody = '{"error":"unavailable"}';
    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsWidgets);
    expect(find.text('No rooms available'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('a malformed load shows Retry and does not look like an empty room list',
      (tester) async {
    _adapter.roomsBody = '{"ok":true}';
    await _setSurface(tester);
    await tester.pumpWidget(_host());
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsWidgets);
    expect(find.text('No rooms available'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });
}
