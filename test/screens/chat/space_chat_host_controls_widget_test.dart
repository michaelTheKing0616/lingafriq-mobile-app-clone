import 'dart:convert';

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

class _Adapter implements HttpClientAdapter {
  _Adapter({required this.role, this.failStatus, this.failMessage});
  final String role;
  final int? failStatus;
  final String? failMessage;
  final List<String> calls = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<List<int>>? s, Future<void>? c) async {
    final path = o.uri.path;
    calls.add(o.method + ' ' + path);
    if (failStatus != null && path.contains('/chat/community/')) {
      return _json(jsonEncode({'success': false, 'message': failMessage}), failStatus!);
    }
    if (path.endsWith('/members')) {
      return _json(jsonEncode({'data': [
        {'_id': 'h1', 'id': 1, 'username': 'hostuser', 'role': 'host'},
        {'_id': 'm2', 'id': 2, 'username': 'memberuser', 'role': 'member'},
      ]}), 200);
    }
    return _json(jsonEncode({
      'data': [
        {'_id': 'msg1', 'message': 'Ẹ káàbọ̀', 'sender_id': {'_id': 'm2', 'id': 2, 'username': 'memberuser'}},
      ],
      'space': {'role': role, 'can_post': true, 'kind': 'tribe'},
    }), 200);
  }

  ResponseBody _json(String body, int status) => ResponseBody.fromString(body, status, headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      });

  @override
  void close({bool force = false}) {}
}

class _FixedUser extends UserProvider {
  _FixedUser(this._user);
  final ProfileModel? _user;
  @override
  ProfileModel? build() => _user;
}

ProfileModel _me() => ProfileModel(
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

Widget _host(Widget home) => ProviderScope(
      overrides: [userProvider.overrideWith(() => _FixedUser(_me()))],
      child: MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: ScreenUtilInit(designSize: const Size(390, 844), builder: (_, __) => home),
        ),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Dio dio;

  setUpAll(() async {
    await ApiService.initialize();
  });

  Future<_Adapter> bind(_Adapter a) async {
    dio = Dio(BaseOptions(baseUrl: 'https://example.test'))..httpClientAdapter = a;
    ApiService.bindSharedDio(dio);
    return a;
  }

  testWidgets('tribe chat shows host invite and mute controls to hosts only', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await bind(_Adapter(role: 'host'));
    await tester.pumpWidget(_host(const TribeChatScreen(tribeId: 't1', tribeName: 'Ìdílé')));
    await _settle(tester);
    expect(find.text('Ẹ káàbọ̀'), findsOneWidget);
    expect(find.byKey(const Key('space-invite-button')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.people));
    await _settle(tester);
    expect(find.byKey(const Key('space-mute-1')), findsOneWidget);
    expect(find.byKey(const Key('space-mute-0')), findsNothing);
  });

  testWidgets('tribe chat hides host controls from members', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await bind(_Adapter(role: 'member'));
    await tester.pumpWidget(_host(const TribeChatScreen(tribeId: 't1', tribeName: 'Ìdílé')));
    await _settle(tester);
    expect(find.text('Ẹ káàbọ̀'), findsOneWidget);
    expect(find.byKey(const Key('space-invite-button')), findsNothing);
    await tester.tap(find.byIcon(Icons.people));
    await _settle(tester);
    expect(find.byKey(const Key('space-mute-1')), findsNothing);
  });

  testWidgets('village chat shows the server safety message to minors', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await bind(_Adapter(
      role: 'member',
      failStatus: 403,
      failMessage: 'Village chat is for adult learners. Ask a guardian about circle chat instead.',
    ));
    await tester.pumpWidget(_host(const CommunityChatScreen(villageId: 'yo', villageName: 'Yoruba')));
    await _settle(tester);
    expect(find.byKey(const Key('village-chat-error')), findsOneWidget);
    expect(find.textContaining('adult learners'), findsOneWidget);
  });
}
