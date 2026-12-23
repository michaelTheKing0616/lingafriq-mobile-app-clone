import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/private_chat_contact.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/chat/private_chat_list_screen.dart';
import 'package:lingafriq/screens/chat/private_chat_screen.dart';
import 'package:lingafriq/services/chat/wa_private_chat_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/widgets/chat/voice_note_recorder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RouteResponse {
  const _RouteResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;
}

class _PrivateChatAdapter implements HttpClientAdapter {
  _PrivateChatAdapter();

  final List<RequestOptions> requests = <RequestOptions>[];
  final List<String> uploadedFilenames = <String>[];
  final List<String> postedVoiceLabels = <String>[];
  _RouteResponse conversations = const _RouteResponse(
    statusCode: 200,
    body: '{"data":[]}',
  );
  _RouteResponse messages = const _RouteResponse(
    statusCode: 200,
    body: '{"data":{"docs":[]}}',
  );
  _RouteResponse mediaUpload = const _RouteResponse(
    statusCode: 500,
    body: '{"error":"upload failed"}',
  );
  _RouteResponse voicePost = const _RouteResponse(
    statusCode: 200,
    body: '{"data":{"_id":"vn-1"}}',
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
      return _json('{"error":"voice-messages must not be requested"}', 500);
    }
    if (path.contains('api/wa/conversations')) {
      return _json(conversations.body, conversations.statusCode);
    }
    if (path.contains('/api/wa/status/')) {
      return _json('{"data":[]}', 200);
    }
    if (path.contains('chat/private/')) {
      return _json(messages.body, messages.statusCode);
    }
    if (path.contains('api/v2/first-dm/state')) {
      return _json('{"state":{"kind":"accepted"}}', 200);
    }
    if (path.contains('api/v2/age-assurance/status')) {
      return _json('{"assigned":false}', 200);
    }
    if (path.contains('api/v2/capabilities/matrix')) {
      return _json('{"ok":false}', 200);
    }
    if (path.contains('chat/typing')) {
      return _json('{"ok":true}', 200);
    }
    if (path.contains('media/upload')) {
      final Object? data = options.data;
      if (data is FormData) {
        for (final MapEntry<String, MultipartFile> file in data.files) {
          final String? filename = file.value.filename;
          if (filename != null && filename.isNotEmpty) {
            uploadedFilenames.add(filename);
          }
        }
      }
      return _json(mediaUpload.body, mediaUpload.statusCode);
    }
    if (path.contains('api/wa/messages') && options.method == 'POST') {
      final Object? data = options.data;
      if (data is Map && data['message_type'] == 'audio') {
        postedVoiceLabels.add(data['message']?.toString() ?? '');
      }
      return _json(voicePost.body, voicePost.statusCode);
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

class _FixedUser extends UserProvider {
  _FixedUser(this._user);
  final ProfileModel? _user;

  @override
  ProfileModel? build() => _user;
}

class _FixedAgePolicy extends AgePolicyNotifier {
  @override
  Future<AgePolicyState> build() async {
    return const AgePolicyState(
      ageBand: 'adult',
      socialSurfacesBlocked: false,
    );
  }
}

late Dio _dio;
late _PrivateChatAdapter _adapter;
late SharedPreferences _prefs;

Widget _host(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      userProvider.overrideWith(() => _FixedUser(_me())),
      agePolicyProvider.overrideWith(_FixedAgePolicy.new),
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
  int maxPumps = 50,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

void _expectNoInventedPrivateChatName() {
  expect(find.text('Learner'), findsNothing);
  expect(find.text('User'), findsNothing);
  expect(find.text('Contact'), findsNothing);
}

String _conversationBody({
  String? username,
  String? firstName,
  String preview = 'Stored preview',
}) {
  final Map<String, Object?> peer = <String, Object?>{
    'id': 20,
    if (username != null) 'username': username,
    if (firstName != null) 'first_name': firstName,
  };
  return jsonEncode(<String, Object?>{
    'data': <Object?>[
      <String, Object?>{
        '_id': 'private_5_20',
        'participants': <Object?>[
          <String, Object?>{'id': 5, 'username': 'meuser'},
          peer,
        ],
        'lastMessage': <String, Object?>{
          'message': preview,
          'timestamp': '2026-12-01T18:00:00.000Z',
        },
        'unreadCount': 0,
      },
    ],
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    FlutterSecureStorage.setMockInitialValues(<String, String>{});
    _prefs = await SharedPreferences.getInstance();
    _adapter = _PrivateChatAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(_dio);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.llfbandit.record/messages'),
      (MethodCall call) async => null,
    );
  });

  test('missing or blank online-map name is not labeled Learner or User', () {
    expect(
      PrivateChatContact.fromOnlineMap(<String, dynamic>{'id': 20}).username,
      isEmpty,
    );
    expect(
      PrivateChatContact.fromOnlineMap(<String, dynamic>{
        'id': 20,
        'username': '',
      }).username,
      isEmpty,
    );
    expect(
      PrivateChatContact.fromOnlineMap(<String, dynamic>{
        'id': 20,
        'username': '   ',
        'first_name': '  ',
      }).username,
      isEmpty,
    );
    expect(
      PrivateChatContact.fromOnlineMap(<String, dynamic>{'id': 20}).username,
      isNot('Learner'),
    );
    expect(
      PrivateChatContact.fromOnlineMap(<String, dynamic>{'id': 20}).username,
      isNot('User'),
    );
  });

  test('stored online-map username or first name still shows', () {
    expect(
      PrivateChatContact.fromOnlineMap(<String, dynamic>{
        'id': 20,
        'username': 'kofi',
      }).username,
      'kofi',
    );
    expect(
      PrivateChatContact.fromOnlineMap(<String, dynamic>{
        'id': 20,
        'first_name': 'Ada',
      }).username,
      'Ada',
    );
  });

  test('missing profile username uses stored first name and stays unlabeled otherwise', () {
    final ProfileModel blank = ProfileModel(
      id: 20,
      email: 'peer@example.com',
      username: '',
      first_name: '',
      last_name: '',
      is_current_user: false,
      rank: null,
      nationality: '',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: null,
    );
    expect(PrivateChatContact.fromProfile(blank).username, isEmpty);

    final ProfileModel named = ProfileModel(
      id: 21,
      email: 'ada@example.com',
      username: '',
      first_name: 'Ada',
      last_name: 'Okoye',
      is_current_user: false,
      rank: null,
      nationality: '',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: null,
    );
    expect(PrivateChatContact.fromProfile(named).username, 'Ada Okoye');
  });

  test('missing conversation name is not labeled Learner', () async {
    _adapter.conversations = _RouteResponse(
      statusCode: 200,
      body: _conversationBody(),
    );
    final List<WaPrivateConversationRow> rows =
        await WaPrivateChatService.fetchConversations(myNumericUserId: 5);
    expect(rows, hasLength(1));
    expect(rows.single.displayName, isEmpty);
    expect(rows.single.displayName, isNot('Learner'));
    expect(rows.single.displayName, isNot('User'));
  });

  test('blank conversation name is not labeled Learner or User', () async {
    _adapter.conversations = _RouteResponse(
      statusCode: 200,
      body: _conversationBody(username: '  ', firstName: ''),
    );
    final List<WaPrivateConversationRow> rows =
        await WaPrivateChatService.fetchConversations(myNumericUserId: 5);
    expect(rows.single.displayName, isEmpty);
  });

  test('stored conversation username or first name still shows', () async {
    _adapter.conversations = _RouteResponse(
      statusCode: 200,
      body: _conversationBody(username: 'kofi'),
    );
    final List<WaPrivateConversationRow> usernameRows =
        await WaPrivateChatService.fetchConversations(myNumericUserId: 5);
    expect(usernameRows.single.displayName, 'kofi');

    _adapter.conversations = _RouteResponse(
      statusCode: 200,
      body: _conversationBody(firstName: 'Ada'),
    );
    final List<WaPrivateConversationRow> firstNameRows =
        await WaPrivateChatService.fetchConversations(myNumericUserId: 5);
    expect(firstNameRows.single.displayName, 'Ada');
  });

  testWidgets(
    'private chat list leaves a missing name unlabeled',
    (tester) async {
      _adapter.conversations = _RouteResponse(
        statusCode: 200,
        body: _conversationBody(preview: 'Hello unlabeled'),
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const PrivateChatListScreen()));
      await _pumpUntil(tester, find.text('Hello unlabeled'));

      expect(find.text('Hello unlabeled'), findsOneWidget);
      _expectNoInventedPrivateChatName();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'private chat list still shows a stored username',
    (tester) async {
      _adapter.conversations = _RouteResponse(
        statusCode: 200,
        body: _conversationBody(username: 'kofi', preview: 'Hello stored'),
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const PrivateChatListScreen()));
      await _pumpUntil(tester, find.text('kofi'));

      expect(find.text('kofi'), findsOneWidget);
      expect(find.text('Hello stored'), findsOneWidget);
      _expectNoInventedPrivateChatName();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'private chat list still shows a stored first name',
    (tester) async {
      _adapter.conversations = _RouteResponse(
        statusCode: 200,
        body: _conversationBody(firstName: 'Ada', preview: 'Hello Ada'),
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const PrivateChatListScreen()));
      await _pumpUntil(tester, find.text('Ada'));

      expect(find.text('Ada'), findsOneWidget);
      expect(find.text('Hello Ada'), findsOneWidget);
      _expectNoInventedPrivateChatName();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'private chat list failed load shows Retry',
    (tester) async {
      _adapter.conversations = const _RouteResponse(
        statusCode: 500,
        body: '{"error":"unavailable"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(const PrivateChatListScreen()));
      await _pumpUntil(tester, find.text('Retry'));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      _expectNoInventedPrivateChatName();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets(
    'failed voice-note send shows Retry, not Try again, and Retry resubmits the same file',
    (tester) async {
      late final Directory tempDir;
      late final File voiceFile;
      const String voiceFileName = 'vn_same_path.m4a';
      const int durationMs = 1500;
      await tester.runAsync(() async {
        tempDir = await Directory.systemTemp.createTemp('vn-retry-');
        voiceFile = File('${tempDir.path}/$voiceFileName');
        await voiceFile.writeAsBytes(<int>[1, 2, 3, 4]);
      });
      addTearDown(() async {
        await tester.runAsync(() async {
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        });
      });

      await _setSurface(tester);
      await tester.pumpWidget(
        _host(
          const PrivateChatScreen(
            otherUserId: 20,
            contact: <String, Object?>{
              'id': 20,
              'age_band': 'adult',
            },
          ),
        ),
      );
      await _pumpUntil(tester, find.byType(VoiceNoteRecorder));

      expect(find.byType(VoiceNoteRecorder), findsOneWidget);
      _expectNoInventedPrivateChatName();
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('yo'), findsNothing);

      final VoiceNoteRecorder recorder = tester.widget<VoiceNoteRecorder>(
        find.byType(VoiceNoteRecorder),
      );
      await tester.runAsync(() => recorder.onCompleted(voiceFile.path, durationMs));
      await tester.pump();
      await _pumpUntil(tester, find.text('Retry'));
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Voice note could not be sent.'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Try Again'), findsNothing);
      expect(find.textContaining('Try again'), findsNothing);
      expect(_adapter.uploadedFilenames, <String>[voiceFileName]);
      _expectNoInventedPrivateChatName();

      _adapter.mediaUpload = const _RouteResponse(
        statusCode: 200,
        body: '{"data":{"url":"https://cdn.example.test/vn_same_path.m4a"}}',
      );

      await tester.tap(find.text('Retry'));
      await tester.runAsync(() async {
        final DateTime deadline =
            DateTime.now().add(const Duration(seconds: 3));
        while (DateTime.now().isBefore(deadline)) {
          if (_adapter.uploadedFilenames.length >= 2 &&
              _adapter.postedVoiceLabels.isNotEmpty) {
            return;
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(_adapter.uploadedFilenames, <String>[voiceFileName, voiceFileName]);
      expect(_adapter.postedVoiceLabels, <String>['Voice message (2s)']);
      expect(find.text('Try again'), findsNothing);
      expect(find.textContaining('Try again'), findsNothing);
      _expectNoInventedPrivateChatName();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
}
