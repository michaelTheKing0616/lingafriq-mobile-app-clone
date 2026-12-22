import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/social_audio/social_audio_room_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/social_audio/create_room_screen.dart';
import 'package:lingafriq/screens/social_audio/room_detail_screen.dart';
import 'package:lingafriq/screens/social_audio/room_discovery_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RoomsAdapter implements HttpClientAdapter {
  _RoomsAdapter();

  int roomsStatus = 200;
  String roomsBody = '{"data":[]}';
  int scheduledStatus = 200;
  String scheduledBody = '{"data":[]}';
  int roomDetailStatus = 200;
  String roomDetailBody = '{}';
  int joinStatus = 500;
  String joinBody = '{"error":"unavailable"}';
  int createStatus = 500;
  String createBody = '{"error":"unavailable"}';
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
    if (path.contains('/join')) {
      return _json(joinBody, joinStatus);
    }
    final Match? roomDetailMatch =
        RegExp(r'/api/social-audio/rooms/([^/?\s]+)').firstMatch(path);
    if (roomDetailMatch != null) {
      final String roomId = roomDetailMatch.group(1)!;
      if (roomId != 'scheduled' && roomId != 'user') {
        return _json(roomDetailBody, roomDetailStatus);
      }
    }
    if (options.method.toUpperCase() == 'POST' &&
        path.contains('/api/social-audio/rooms')) {
      return _json(createBody, createStatus);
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

class _FakeUserProvider extends UserProvider {
  @override
  ProfileModel? build() {
    return ProfileModel(
      id: 7,
      email: 'listener@example.com',
      username: 'listener',
      first_name: 'Lis',
      last_name: 'Tener',
      is_current_user: true,
      rank: null,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 0,
    );
  }
}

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

Widget _createHost({bool signedIn = false}) {
  return ProviderScope(
    overrides: [
      client.overrideWithValue(_dio),
      if (signedIn) userProvider.overrideWith(_FakeUserProvider.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const CreateRoomScreen(),
        ),
      ),
    ),
  );
}

Widget _detailHost(String roomId, {bool signedIn = false}) {
  return ProviderScope(
    overrides: [
      client.overrideWithValue(_dio),
      if (signedIn) userProvider.overrideWith(_FakeUserProvider.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => RoomDetailScreen(roomId: roomId),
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

void _expectRetryWithoutTryAgainCopy() {
  expect(find.text('Retry'), findsWidgets);
  expect(find.text('Try again'), findsNothing);
  expect(find.textContaining('Try again'), findsNothing);
  expect(find.textContaining('try again'), findsNothing);
  expect(find.textContaining('Please try again'), findsNothing);
}

Future<void> _fillCreateRoomForm(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'Evening circle');
  await tester.enterText(find.byType(TextFormField).at(1), 'Talk through greetings');
  await tester.tap(find.byType(DropdownButtonFormField<String>).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Hausa').last);
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextFormField).at(2), 'Market greetings');
  await tester.tap(find.byType(DropdownButtonFormField<String>).at(1));
  await tester.pumpAndSettle();
  await tester.tap(find.text('A1').last);
  await tester.pumpAndSettle();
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

  testWidgets('room detail shows stored name, counts, language, and live status',
      (tester) async {
    _adapter.roomDetailBody = '''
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
''';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-live-1'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Yoruba evening'));

    expect(find.text('Yoruba evening'), findsWidgets);
    expect(find.text('3/12'), findsOneWidget);
    expect(find.text('yo'), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
    expect(find.text('Unknown'), findsNothing);
    _expectNoInventedCounts();
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('room detail stored zero and fifty still show as 0/50',
      (tester) async {
    _adapter.roomDetailBody = '''
{
  "id": "room-zero",
  "name": "Quiet start",
  "description": "Stored counts",
  "language": "yo",
  "type": "lesson",
  "status": "live",
  "current_participants": 0,
  "max_participants": 50,
  "created_at": "2026-01-01T00:00:00.000Z"
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-zero'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Quiet start'));

    expect(find.text('0/50'), findsOneWidget);
    expect(find.text('Unknown'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets(
      'room detail missing counts stay unlabeled and are not shown as 0/50',
      (tester) async {
    _adapter.roomDetailBody = '''
{
  "id": "room-missing-counts",
  "name": "Open circle",
  "description": "Counts were not stored",
  "language": "yo",
  "type": "cultural",
  "status": "live",
  "created_at": "2026-01-01T00:00:00.000Z"
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-missing-counts'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Open circle'));

    expect(find.text('Open circle'), findsWidgets);
    expect(find.text('0/50'), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(find.text('50'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('room detail shows a stored current count without inventing max',
      (tester) async {
    _adapter.roomDetailBody = '''
{
  "id": "room-current-only",
  "name": "Partial count",
  "description": "Only current stored",
  "language": "yo",
  "type": "practice",
  "status": "live",
  "current_participants": 4,
  "created_at": "2026-01-01T00:00:00.000Z"
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-current-only'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Partial count'));

    expect(find.text('4'), findsOneWidget);
    expect(find.text('4/50'), findsNothing);
    expect(find.text('0/50'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('room detail missing language stays unlabeled', (tester) async {
    _adapter.roomDetailBody = '''
{
  "id": "room-no-language",
  "name": "Open circle",
  "description": "Language was not stored",
  "type": "cultural",
  "status": "live",
  "current_participants": 2,
  "max_participants": 8,
  "created_at": "2026-01-01T00:00:00.000Z"
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-no-language'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Open circle'));

    expect(find.text('Open circle'), findsWidgets);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('yo'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('room detail missing status is not painted as LIVE SCHEDULED or ENDED',
      (tester) async {
    _adapter.roomDetailBody = '''
{
  "id": "room-no-status",
  "name": "Open circle",
  "description": "Status was not stored",
  "language": "yo",
  "type": "cultural",
  "current_participants": 2,
  "max_participants": 8,
  "created_at": "2026-01-01T00:00:00.000Z"
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-no-status'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Open circle'));

    expect(find.text('LIVE'), findsNothing);
    expect(find.text('SCHEDULED'), findsNothing);
    expect(find.text('ENDED'), findsNothing);
    expect(find.text('Room Ended'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('room detail missing name stays unlabeled', (tester) async {
    _adapter.roomDetailBody = '''
{
  "id": "room-blank-name",
  "name": "   ",
  "description": "Name was not stored",
  "language": "yo",
  "type": "practice",
  "status": "live",
  "current_participants": 1,
  "max_participants": 6,
  "created_at": "2026-01-01T00:00:00.000Z"
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-blank-name'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Name was not stored'));

    expect(find.text('Unknown'), findsNothing);
    expect(find.text('Room'), findsNothing);
    expect(find.text('Name was not stored'), findsOneWidget);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('a failed room detail load shows Retry and does not look like a room',
      (tester) async {
    _adapter.roomDetailStatus = 500;
    _adapter.roomDetailBody = '{"error":"unavailable"}';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-live-1'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Join Room'), findsNothing);
    expect(find.text('Room not found'), findsNothing);
    expect(find.text('Yoruba evening'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('a missing room detail load shows Retry and does not look like a room',
      (tester) async {
    _adapter.roomDetailStatus = 404;
    _adapter.roomDetailBody = '{"error":"missing"}';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-missing'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Join Room'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets(
      'missing counts do not claim the room is full from invented capacity',
      (tester) async {
    _adapter.roomDetailBody = '''
{
  "id": "room-missing-counts",
  "name": "Open circle",
  "description": "Counts were not stored",
  "language": "yo",
  "type": "cultural",
  "status": "live",
  "created_at": "2026-01-01T00:00:00.000Z"
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-missing-counts', signedIn: true));
    await tester.pump();
    await _pumpUntil(tester, find.text('Join Room'));

    await tester.tap(find.text('Join Room'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Room is full'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets('stored full counts can still claim the room is full',
      (tester) async {
    _adapter.roomDetailBody = '''
{
  "id": "room-full",
  "name": "Packed circle",
  "description": "Stored full counts",
  "language": "yo",
  "type": "discussion",
  "status": "live",
  "current_participants": 12,
  "max_participants": 12,
  "created_at": "2026-01-01T00:00:00.000Z"
}
''';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-full', signedIn: true));
    await tester.pump();
    await _pumpUntil(tester, find.text('Join Room'));

    await tester.tap(find.text('Join Room'));
    await tester.pump();

    expect(find.text('Room is full'), findsOneWidget);
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets(
      'a failed join shows Retry and keeps stored room fields',
      (tester) async {
    _adapter.roomDetailBody = '''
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
''';
    _adapter.joinStatus = 500;
    _adapter.joinBody = '{"error":"unavailable"}';
    await _setSurface(tester);
    await tester.pumpWidget(_detailHost('room-live-1', signedIn: true));
    await tester.pump();
    await _pumpUntil(tester, find.text('Join Room'));

    await tester.tap(find.text('Join Room'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Failed to join room.'), findsOneWidget);
    _expectRetryWithoutTryAgainCopy();
    expect(find.text('Yoruba evening'), findsWidgets);
    expect(find.text('3/12'), findsOneWidget);
    expect(find.text('yo'), findsOneWidget);
    expect(find.text('LIVE'), findsOneWidget);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('Room created! You can invite others to join.'), findsNothing);
    _expectNoInventedCounts();
    expect(_requestedVoiceMessages(), isFalse);
  });

  testWidgets(
      'a failed create shows Retry and does not claim the room was created',
      (tester) async {
    _adapter.createStatus = 500;
    _adapter.createBody = '{"error":"unavailable"}';
    await _setSurface(tester);
    await tester.pumpWidget(_createHost(signedIn: true));
    await tester.pump();
    await _pumpUntil(tester, find.text('Create Room'));

    await _fillCreateRoomForm(tester);
    await tester.ensureVisible(find.text('Create Room'));
    await tester.tap(find.text('Create Room'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Couldn\'t create room.'), findsOneWidget);
    _expectRetryWithoutTryAgainCopy();
    expect(find.text('Room created! You can invite others to join.'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(_requestedVoiceMessages(), isFalse);
  });
}
