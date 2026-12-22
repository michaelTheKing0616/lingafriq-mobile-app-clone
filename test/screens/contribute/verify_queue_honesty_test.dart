import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/states/error_state.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/navigation/hub_village.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/contribute/lesson_item_verification_screen.dart';
import 'package:lingafriq/services/lesson_item_verification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RouteResponse {
  const _RouteResponse({required this.statusCode, required this.body});

  final int statusCode;
  final String body;
}

class _HonestyAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  _RouteResponse pending = const _RouteResponse(
    statusCode: 200,
    body: '{"success":true,"data":[]}',
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
    final String path = '${options.method} ${options.path} ${options.uri.path}';
    final _RouteResponse response;
    if (path.contains('/api/v1/lesson-items/pending-verification')) {
      response = pending;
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

class _SignedInLearner extends UserProvider {
  _SignedInLearner({this.language});

  final String? language;

  @override
  ProfileModel? build() {
    return ProfileModel(
      id: 7,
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
      learningLanguage: language,
    );
  }
}

late Dio _dio;
late _HonestyAdapter _adapter;
late SharedPreferences _prefs;

Widget _host(
  Widget home, {
  String? language,
  bool signedIn = false,
}) {
  return ProviderScope(
    overrides: [
      client.overrideWithValue(_dio),
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      if (signedIn)
        userProvider.overrideWith(() => _SignedInLearner(language: language)),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

void _wide(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openVillageVerify(
  WidgetTester tester, {
  required bool verified,
}) async {
  await tester.pumpWidget(
    _host(VillageHub(verifiedNativeSpeaker: verified)),
  );
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(VillageHub.openAnywayKey('create')));
  await tester.tap(find.byKey(VillageHub.openAnywayKey('create')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(VillageHub.verifyKey));
  await tester.pumpAndSettle();
}

List<RequestOptions> _pendingRequests() {
  return _adapter.requests
      .where(
        (RequestOptions options) =>
            '${options.path} ${options.uri.path}'.contains(
              '/api/v1/lesson-items/pending-verification',
            ),
      )
      .toList();
}

void _expectNoVoiceMessages() {
  expect(
    _adapter.requests.where(
      (RequestOptions options) =>
          '${options.path} ${options.uri.path}'.contains('/voice-messages'),
    ),
    isEmpty,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    _adapter = _HonestyAdapter();
    _dio = Dio()..httpClientAdapter = _adapter;
  });

  test('a blank lesson row is dropped', () {
    final items = verificationItemsFromRows(<Map<String, dynamic>>[
      <String, dynamic>{'id': '1', 'text': 'Sannu', 'translation': 'Hello'},
      <String, dynamic>{'id': '2', 'text': '   ', 'translation': 'skip me'},
      <String, dynamic>{'id': '3', 'translation': 'no text'},
    ]);
    expect(items.map((item) => item.text), <String>['Sannu']);
    expect(items.single.translation, 'Hello');
  });

  test('malformed pending payloads are errors, not an empty queue', () async {
    final LessonItemVerificationService service = LessonItemVerificationService(
      _dio,
    );

    _adapter.pending = const _RouteResponse(statusCode: 200, body: 'not-json');
    expect((await service.loadPending()).status, VerificationQueueStatus.error);

    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body: '{"success":false,"data":[]}',
    );
    expect((await service.loadPending()).status, VerificationQueueStatus.error);

    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body: '{"success":true,"data":{"id":"1"}}',
    );
    expect((await service.loadPending()).status, VerificationQueueStatus.error);

    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body: '{"success":true,"data":["skip", 3]}',
    );
    expect((await service.loadPending()).status, VerificationQueueStatus.error);

    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body: '{"success":true,"data":[]}',
    );
    expect((await service.loadPending()).status, VerificationQueueStatus.empty);
  });

  testWidgets('live Village Verify for a verified speaker is not stuck empty', (
    tester,
  ) async {
    _wide(tester);
    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body:
          '{"success":true,"data":[{"id":"1","text":"Sannu","translation":"Hello"}]}',
    );
    await _openVillageVerify(tester, verified: true);
    expect(
      tester
          .widget<LessonItemVerificationScreen>(
            find.byType(LessonItemVerificationScreen),
          )
          .live,
      isTrue,
    );
    expect(find.byKey(LessonItemVerificationScreen.listKey), findsOneWidget);
    expect(find.text('Sannu'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('No lesson item is waiting.'), findsNothing);
    expect(find.byType(LingEmptyState), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets('default constructor with no loader stays empty', (tester) async {
    _wide(tester);
    await tester.pumpWidget(
      _host(const LessonItemVerificationScreen(verifiedNativeSpeaker: true)),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(LessonItemVerificationScreen.emptyKey), findsOneWidget);
    expect(find.text('No lesson item is waiting.'), findsOneWidget);
    expect(find.byKey(LessonItemVerificationScreen.listKey), findsNothing);
    expect(_pendingRequests(), isEmpty);
  });

  testWidgets('unverified speaker stays limited', (tester) async {
    _wide(tester);
    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body:
          '{"success":true,"data":[{"id":"1","text":"Sannu","translation":"Hello"}]}',
    );
    await _openVillageVerify(tester, verified: false);
    expect(find.byKey(LessonItemVerificationScreen.limitedKey), findsOneWidget);
    expect(
      find.text('This account is not a verified native speaker.'),
      findsOneWidget,
    );
    expect(find.text('Sannu'), findsNothing);
    expect(find.byKey(LessonItemVerificationScreen.listKey), findsNothing);
    expect(_pendingRequests(), isEmpty);
  });

  testWidgets('stored rows show stored text only', (tester) async {
    _wide(tester);
    await tester.pumpWidget(
      _host(
        LessonItemVerificationScreen(
          verifiedNativeSpeaker: true,
          load: () async => const VerificationQueue.ready(<Map<String, dynamic>>[
            <String, dynamic>{
              'id': '1',
              'text': 'Sannu',
              'translation': 'Hello',
            },
            <String, dynamic>{'id': '2', 'text': 'Nagode'},
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sannu'), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Nagode'), findsOneWidget);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Thank you'), findsNothing);
    expect(find.text('No lesson item is waiting.'), findsNothing);
  });

  testWidgets('a blank row is dropped from the live list', (tester) async {
    _wide(tester);
    await tester.pumpWidget(
      _host(
        LessonItemVerificationScreen(
          verifiedNativeSpeaker: true,
          load: () async => const VerificationQueue.ready(<Map<String, dynamic>>[
            <String, dynamic>{'id': '1', 'text': 'Sannu'},
            <String, dynamic>{
              'id': '2',
              'text': '  ',
              'translation': 'stand-in',
            },
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sannu'), findsOneWidget);
    expect(find.text('stand-in'), findsNothing);
    expect(find.byKey(LessonItemVerificationScreen.listKey), findsOneWidget);
  });

  testWidgets('failed or malformed load shows Retry and does not look empty', (
    tester,
  ) async {
    _wide(tester);
    var loads = 0;
    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body: '{"success":true,"data":{"id":"1"}}',
    );
    await tester.pumpWidget(
      _host(
        const LessonItemVerificationScreen.live(verifiedNativeSpeaker: true),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LingErrorState), findsOneWidget);
    expect(find.byKey(LessonItemVerificationScreen.errorKey), findsOneWidget);
    expect(find.text('The queue did not open.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('No lesson item is waiting.'), findsNothing);
    expect(find.byType(LingEmptyState), findsNothing);

    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body:
          '{"success":true,"data":[{"id":"1","text":"Sannu","translation":"Hello"}]}',
    );
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Sannu'), findsOneWidget);
    expect(find.byKey(LessonItemVerificationScreen.listKey), findsOneWidget);

    await tester.pumpWidget(
      _host(
        LessonItemVerificationScreen(
          verifiedNativeSpeaker: true,
          load: () async {
            loads += 1;
            if (loads == 1) return const VerificationQueue.error();
            return const VerificationQueue.ready(<Map<String, dynamic>>[
              <String, dynamic>{'id': '1', 'text': 'Sannu'},
            ]);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(LessonItemVerificationScreen.errorKey), findsOneWidget);
    expect(find.text('No lesson item is waiting.'), findsNothing);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pumpAndSettle();
    expect(loads, 2);
    expect(find.text('Sannu'), findsOneWidget);
  });

  testWidgets('missing language does not default to Yoruba', (tester) async {
    _wide(tester);
    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body: '{"success":true,"data":[]}',
    );
    await tester.pumpWidget(
      _host(const LessonItemVerificationScreen.live(verifiedNativeSpeaker: true)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('yoruba'), findsNothing);
    final List<RequestOptions> pending = _pendingRequests();
    expect(pending, isNotEmpty);
    for (final RequestOptions request in pending) {
      final Object? language = request.queryParameters['language_code'];
      expect(language, isNot('yoruba'));
      expect(language, isNot('yo'));
      expect(language, isNot('Yoruba'));
    }
    _expectNoVoiceMessages();
  });

  testWidgets('stored learner language is sent when route language is missing', (
    tester,
  ) async {
    _wide(tester);
    _adapter.pending = const _RouteResponse(
      statusCode: 200,
      body: '{"success":true,"data":[]}',
    );
    await tester.pumpWidget(
      _host(
        const LessonItemVerificationScreen.live(verifiedNativeSpeaker: true),
        signedIn: true,
        language: 'hausa',
      ),
    );
    await tester.pumpAndSettle();
    final List<RequestOptions> pending = _pendingRequests();
    expect(pending, isNotEmpty);
    expect(pending.last.queryParameters['language_code'], 'hausa');
    expect(find.text('Yoruba'), findsNothing);
  });

  testWidgets('live screen without ProviderScope is an error, not empty', (
    tester,
  ) async {
    _wide(tester);
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: LessonItemVerificationScreen.live(verifiedNativeSpeaker: true),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(LessonItemVerificationScreen.errorKey), findsOneWidget);
    expect(find.text('The queue did not open.'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('No lesson item is waiting.'), findsNothing);
  });
}
