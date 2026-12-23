import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/chat/community_chat_screen.dart';
import 'package:lingafriq/screens/chat/tribe_chat_screen.dart';
import 'package:lingafriq/utils/api_service.dart';

const List<String> _inventedAvatarLabels = <String>[
  'U',
  '?',
  'Unknown',
  'User',
  'Learner',
  'Participant',
];

class _ChatAdapter implements HttpClientAdapter {
  String tribeMessagesBody = '{"data":[]}';
  String tribeMembersBody = '{"data":[]}';
  String communityMessagesBody = '{"data":[]}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = '${options.path} ${options.uri.path}';
    if (path.contains('/chat/tribe/') && path.contains('/members')) {
      return _json(tribeMembersBody);
    }
    if (path.contains('/chat/tribe/')) {
      return _json(tribeMessagesBody);
    }
    if (path.contains('/chat/community/')) {
      return _json(communityMessagesBody);
    }
    return _json('{"ok":false}', statusCode: 404);
  }

  ResponseBody _json(String body, {int statusCode = 200}) {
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

class _FixedUser extends UserProvider {
  _FixedUser(this._user);
  final ProfileModel? _user;

  @override
  ProfileModel? build() => _user;
}

late Dio _dio;
late _ChatAdapter _adapter;

ProfileModel _me() {
  return ProfileModel(
    id: 5,
    email: 'me@example.com',
    username: 'meuser',
    first_name: 'Me',
    last_name: 'Okeke',
    is_current_user: true,
    rank: null,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: null,
  );
}

Widget _host(Widget home, {ProfileModel? user}) {
  return ProviderScope(
    overrides: [
      if (user != null) userProvider.overrideWith(() => _FixedUser(user)),
    ],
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
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _finishAnimations(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void _expectNoInventedAvatarLabels() {
  for (final label in _inventedAvatarLabels) {
    expect(find.text(label), findsNothing);
  }
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    _adapter = _ChatAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(_dio);
  });

  test('missing, null, or blank tribe sender names stay unlabeled', () {
    expect(storedTribeChatPersonName(null), isNull);
    expect(storedTribeChatPersonName(<String, dynamic>{}), isNull);
    expect(
      storedTribeChatPersonName(<String, dynamic>{'username': ''}),
      isNull,
    );
    expect(
      storedTribeChatPersonName(<String, dynamic>{'username': '   '}),
      isNull,
    );
    expect(
      storedTribeChatPersonName(<String, dynamic>{'first_name': '  '}),
      isNull,
    );
  });

  test('stored tribe sender names are kept', () {
    expect(
      storedTribeChatPersonName(<String, dynamic>{'username': 'Adaobi'}),
      'Adaobi',
    );
    expect(
      storedTribeChatPersonName(<String, dynamic>{'first_name': 'Chidi'}),
      'Chidi',
    );
  });

  test('missing, null, or blank community sender names stay unlabeled', () {
    expect(storedCommunityChatPersonName(null), isNull);
    expect(storedCommunityChatPersonName(<String, dynamic>{}), isNull);
    expect(
      storedCommunityChatPersonName(<String, dynamic>{'username': ''}),
      isNull,
    );
    expect(
      storedCommunityChatPersonName(<String, dynamic>{'username': '   '}),
      isNull,
    );
  });

  test('stored community sender names are kept', () {
    expect(
      storedCommunityChatPersonName(<String, dynamic>{'username': 'Ngozi'}),
      'Ngozi',
    );
    expect(
      storedCommunityChatPersonName(<String, dynamic>{'first_name': 'Kofi'}),
      'Kofi',
    );
  });

  testWidgets(
      'tribe chat leaves a missing sender name unlabeled and does not pass U or ?',
      (tester) async {
    _adapter.tribeMessagesBody = '''
{
  "data": [
    {
      "id": "m1",
      "message": "unsigned hello",
      "sender_id": {"id": 9}
    }
  ]
}
''';

    await _setSurface(tester);
    await tester.pumpWidget(
      _host(const TribeChatScreen(tribeId: 't1', tribeName: 'Igbo Circle')),
    );
    await _pumpUntil(tester, find.text('unsigned hello'));
    await _finishAnimations(tester);

    expect(find.text('unsigned hello'), findsOneWidget);
    _expectNoInventedAvatarLabels();
    await _dispose(tester);
  });

  testWidgets('tribe chat leaves a blank sender name unlabeled', (tester) async {
    _adapter.tribeMessagesBody = '''
{
  "data": [
    {
      "id": "m2",
      "message": "blank sender hello",
      "sender_id": {"id": 9, "username": "   "}
    }
  ]
}
''';

    await _setSurface(tester);
    await tester.pumpWidget(
      _host(const TribeChatScreen(tribeId: 't1', tribeName: 'Igbo Circle')),
    );
    await _pumpUntil(tester, find.text('blank sender hello'));
    await _finishAnimations(tester);

    expect(find.text('blank sender hello'), findsOneWidget);
    _expectNoInventedAvatarLabels();
    await _dispose(tester);
  });

  testWidgets('tribe chat keeps a stored sender name and initial',
      (tester) async {
    _adapter.tribeMessagesBody = '''
{
  "data": [
    {
      "id": "m3",
      "message": "stored hello",
      "sender_id": {"id": 9, "username": "Adaobi"}
    }
  ]
}
''';

    await _setSurface(tester);
    await tester.pumpWidget(
      _host(const TribeChatScreen(tribeId: 't1', tribeName: 'Igbo Circle')),
    );
    await _pumpUntil(tester, find.text('stored hello'));
    await _finishAnimations(tester);

    expect(find.text('stored hello'), findsOneWidget);
    expect(find.text('Adaobi'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    _expectNoInventedAvatarLabels();
    await _dispose(tester);
  });

  testWidgets(
      'tribe members leave a missing name unlabeled and do not pass U',
      (tester) async {
    _adapter.tribeMembersBody = '''
{
  "data": [
    {"id": 11},
    {"id": 12, "username": "Ngozi"}
  ]
}
''';

    await _setSurface(tester);
    await tester.pumpWidget(
      _host(const TribeChatScreen(tribeId: 't1', tribeName: 'Igbo Circle')),
    );
    await _pumpUntil(tester, find.text('No messages yet'));
    await tester.tap(find.byIcon(Icons.people));
    await tester.pump();
    await _pumpUntil(tester, find.text('Ngozi'));
    await _finishAnimations(tester);

    expect(find.text('Ngozi'), findsOneWidget);
    expect(find.text('N'), findsOneWidget);
    _expectNoInventedAvatarLabels();
    await _dispose(tester);
  });

  testWidgets(
      'community chat leaves a missing sender name unlabeled and does not pass ?',
      (tester) async {
    _adapter.communityMessagesBody = '''
{
  "data": [
    {
      "id": "c1",
      "message": "unsigned village hello",
      "sender_id": {"id": 9}
    }
  ]
}
''';

    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        const CommunityChatScreen(
          villageId: 'v1',
          villageName: 'Igbo Village',
        ),
      ),
    );
    await _pumpUntil(tester, find.text('unsigned village hello'));
    await _finishAnimations(tester);

    expect(find.text('unsigned village hello'), findsOneWidget);
    _expectNoInventedAvatarLabels();
    await _dispose(tester);
  });

  testWidgets('community chat leaves a blank sender name unlabeled',
      (tester) async {
    _adapter.communityMessagesBody = '''
{
  "data": [
    {
      "id": "c2",
      "message": "blank village hello",
      "sender_id": {"id": 9, "username": ""}
    }
  ]
}
''';

    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        const CommunityChatScreen(
          villageId: 'v1',
          villageName: 'Igbo Village',
        ),
      ),
    );
    await _pumpUntil(tester, find.text('blank village hello'));
    await _finishAnimations(tester);

    expect(find.text('blank village hello'), findsOneWidget);
    _expectNoInventedAvatarLabels();
    await _dispose(tester);
  });

  testWidgets('community chat keeps a stored sender name and initial',
      (tester) async {
    _adapter.communityMessagesBody = '''
{
  "data": [
    {
      "id": "c3",
      "message": "stored village hello",
      "sender_id": {"id": 9, "username": "Adaobi"}
    }
  ]
}
''';

    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        const CommunityChatScreen(
          villageId: 'v1',
          villageName: 'Igbo Village',
        ),
      ),
    );
    await _pumpUntil(tester, find.text('stored village hello'));
    await _finishAnimations(tester);

    expect(find.text('stored village hello'), findsOneWidget);
    expect(find.text('Adaobi'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    _expectNoInventedAvatarLabels();
    await _dispose(tester);
  });

  testWidgets(
      'community chat current-user avatar leaves a missing sender name unlabeled',
      (tester) async {
    _adapter.communityMessagesBody = '''
{
  "data": [
    {
      "id": "c4",
      "message": "own unsigned hello",
      "sender_id": {"id": 5}
    }
  ]
}
''';

    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        const CommunityChatScreen(
          villageId: 'v1',
          villageName: 'Igbo Village',
        ),
        user: _me(),
      ),
    );
    await _pumpUntil(tester, find.text('own unsigned hello'));
    await _finishAnimations(tester);

    expect(find.text('own unsigned hello'), findsOneWidget);
    _expectNoInventedAvatarLabels();
    await _dispose(tester);
  });
}
