import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/village/practice_session_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Size _kSurface = Size(390, 844);

class _RecordedCall {
  _RecordedCall({required this.path, required this.data});

  final String path;
  final Map<String, dynamic> data;
}

class _SafetyAdapter implements HttpClientAdapter {
  int statusCode = 200;
  Completer<void>? hold;
  final List<_RecordedCall> calls = <_RecordedCall>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final bytes = <int>[];
    if (requestStream != null) {
      await for (final chunk in requestStream) {
        bytes.addAll(chunk);
      }
    }
    Map<String, dynamic> data = <String, dynamic>{};
    if (bytes.isNotEmpty) {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is Map) {
        data = Map<String, dynamic>.from(decoded);
      }
    }
    calls.add(_RecordedCall(path: options.uri.path, data: data));
    final pending = hold;
    if (pending != null) {
      await pending.future;
    }
    return ResponseBody.fromString(
      '{"ok":true}',
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ProfileModel _learner({int id = 7}) {
  return ProfileModel(
    id: id,
    email: 'learner@example.com',
    username: 'learner',
    first_name: 'Amina',
    last_name: 'Yusuf',
    is_current_user: true,
    rank: null,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: 0,
  );
}

class _SignedInLearner extends UserProvider {
  _SignedInLearner(this.profile);

  final ProfileModel profile;

  @override
  ProfileModel? build() => profile;
}

Widget _host(Widget home, {ProfileModel? signedIn}) {
  return ProviderScope(
    overrides: [
      if (signedIn != null)
        userProvider.overrideWith(() => _SignedInLearner(signedIn)),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: _kSurface),
        child: ScreenUtilInit(
          designSize: _kSurface,
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _prepareSurface(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = _kSurface;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  await ScreenUtil.ensureScreenSize();
}

Future<void> _pumpSession(
  WidgetTester tester, {
  required List<Map<String, dynamic>> participants,
  ProfileModel? signedIn,
}) async {
  await _prepareSurface(tester);
  await tester.pumpWidget(
    _host(
      PracticeSessionScreen(
        sessionLoader: ({routeArgs}) async => <String, dynamic>{
          'participants': participants,
        },
      ),
      signedIn: signedIn,
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _SafetyAdapter adapter;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    adapter = _SafetyAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('blank participant ids stay unavailable', () {
    expect(storedPracticeParticipantId(null), isNull);
    expect(storedPracticeParticipantId(''), isNull);
    expect(storedPracticeParticipantId('  '), isNull);
    expect(storedPracticeParticipantId('42'), '42');
  });

  testWidgets(
    'report and block stay hidden when a named participant has no stored id',
    (tester) async {
      await _pumpSession(
        tester,
        participants: [
          {'name': 'Nia B.', 'isSpeaking': true},
          {'name': 'Kojo D.', 'id': '  '},
        ],
      );

      expect(find.text('Nia B.'), findsOneWidget);
      expect(find.text('Kojo D.'), findsOneWidget);
      expect(find.text('Report'), findsNothing);
      expect(find.text('Block'), findsNothing);

      await _unmount(tester);
    },
  );

  testWidgets(
    'report and block are visible only for another participant with a stored id',
    (tester) async {
      await _pumpSession(
        tester,
        signedIn: _learner(id: 7),
        participants: [
          {'name': 'Amina Yusuf', 'id': '7', 'isSpeaking': false},
          {'name': 'Kojo D.', 'user_id': '42', 'isSpeaking': true},
          {'name': 'Nia B.', 'isSpeaking': false},
        ],
      );

      expect(find.byKey(const Key('practice-session-report-42')), findsOneWidget);
      expect(find.byKey(const Key('practice-session-block-42')), findsOneWidget);
      expect(find.byKey(const Key('practice-session-report-7')), findsNothing);
      expect(find.byKey(const Key('practice-session-block-7')), findsNothing);
      expect(find.text('Report'), findsOneWidget);
      expect(find.text('Block'), findsOneWidget);

      await _unmount(tester);
    },
  );

  testWidgets(
    'failed report shows Retry, not Try again, and does not invent success',
    (tester) async {
      adapter.statusCode = 503;
      await _pumpSession(
        tester,
        participants: [
          {'name': 'Kojo D.', 'id': '42'},
        ],
      );

      await tester.tap(find.byKey(const Key('practice-session-report-42')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Report sent to the server.'), findsNothing);
      expect(
        adapter.calls.any((call) => call.path.contains('safety/reports')),
        isTrue,
      );
      expect(adapter.calls.last.data['targetId'], '42');

      await _unmount(tester);
    },
  );

  testWidgets(
    'failed block shows Retry, not Try again, and does not invent success',
    (tester) async {
      adapter.statusCode = 503;
      await _pumpSession(
        tester,
        participants: [
          {'name': 'Kojo D.', 'id': '42'},
        ],
      );

      await tester.tap(find.byKey(const Key('practice-session-block-42')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 3));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(find.text('Blocked on the server.'), findsNothing);
      expect(
        adapter.calls.any((call) => call.path.contains('connections/block')),
        isTrue,
      );
      expect(adapter.calls.last.data['targetUserId'], '42');
      expect(adapter.calls.last.data.containsKey('userId'), isFalse);

      await _unmount(tester);
    },
  );

  testWidgets(
    'report success is not shown before the server confirms',
    (tester) async {
      adapter.hold = Completer<void>();
      await _pumpSession(
        tester,
        participants: [
          {'name': 'Kojo D.', 'id': '42'},
        ],
      );

      await tester.tap(find.byKey(const Key('practice-session-report-42')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Report sent to the server.'), findsNothing);
      expect(adapter.calls, isNotEmpty);

      adapter.hold!.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Report sent to the server.'), findsOneWidget);

      await _unmount(tester);
    },
  );

  testWidgets(
    'block success is not shown before the server confirms',
    (tester) async {
      adapter.hold = Completer<void>();
      await _pumpSession(
        tester,
        participants: [
          {'name': 'Kojo D.', 'id': '42'},
        ],
      );

      await tester.tap(find.byKey(const Key('practice-session-block-42')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Blocked on the server.'), findsNothing);
      expect(adapter.calls, isNotEmpty);

      adapter.hold!.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Blocked on the server.'), findsOneWidget);

      await _unmount(tester);
    },
  );
}
