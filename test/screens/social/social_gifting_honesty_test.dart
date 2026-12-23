import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/user_gamification_model.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/social/social_gifting_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RouteResponse {
  const _RouteResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;
}

class _HonestyAdapter implements HttpClientAdapter {
  _HonestyAdapter();

  final List<RequestOptions> requests = <RequestOptions>[];
  _RouteResponse giftStats = const _RouteResponse(
    statusCode: 200,
    body: '{"success":true,"gifts":[]}',
  );
  _RouteResponse sendGift = const _RouteResponse(
    statusCode: 200,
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
    final _RouteResponse response;
    if (path.contains('/api/social/gifts/stats')) {
      response = giftStats;
    } else if (path.contains('/api/social/gift') && options.method == 'POST') {
      response = sendGift;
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

class _StoredGamification extends GamificationProvider {
  _StoredGamification({
    required this.cowries,
    this.balanceError,
  });

  final int cowries;
  final String? balanceError;

  @override
  GamificationState build() => GamificationState(
        gamification: UserGamificationModel(cowries: cowries),
        serverBalanceError: balanceError,
      );

  @override
  UserGamificationModel get gamification => UserGamificationModel(cowries: cowries);

  @override
  String? get serverBalanceError => balanceError;

  @override
  Future<void> refreshGamification() async {}
}

class _LoggedInUser extends UserProvider {
  @override
  ProfileModel? build() {
    return ProfileModel(
      id: 1,
      email: 'amina@example.com',
      username: 'amina',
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
}

late Dio _dio;
late _HonestyAdapter _adapter;

Widget _host({
  required int cowries,
  String? balanceError,
}) {
  return ProviderScope(
    overrides: [
      gamificationProvider.overrideWith(
        () => _StoredGamification(cowries: cowries, balanceError: balanceError),
      ),
      userProvider.overrideWith(_LoggedInUser.new),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const SocialGiftingScreen(),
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
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

bool _requestedPath(_HonestyAdapter adapter, String fragment) {
  return adapter.requests.any((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains(fragment);
  });
}

void _expectNoVoiceMessages() {
  expect(_requestedPath(_adapter, '/voice-messages'), isFalse);
  expect(
    _adapter.requests.where((RequestOptions request) {
      final String path = '${request.path} ${request.uri.path}';
      return path.contains('/api/villages/') && path.contains('voice-messages');
    }),
    isEmpty,
  );
}

void _expectNoInventedClaims() {
  expect(find.textContaining('premium lesson'), findsNothing);
  expect(find.textContaining('Ancestral Tree'), findsNothing);
  expect(find.text('You earn 25 XP per gift sent'), findsNothing);
  expect(find.text('Cost: 50 Cowries per lesson'), findsNothing);
  expect(find.text('Unknown'), findsNothing);
  expect(find.text('Unknown error'), findsNothing);
}

FilledButton _sendButton(WidgetTester tester) {
  return tester.widget<FilledButton>(
    find.widgetWithText(FilledButton, 'Send Gift'),
  );
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _HonestyAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(_dio);
  });

  test('parseStoredGiftCatalog keeps stored types and costs only', () {
    final StoredGiftCatalog? catalog = parseStoredGiftCatalog(
      200,
      <String, dynamic>{
        'success': true,
        'gifts': <Map<String, Object>>[
          <String, Object>{
            'type': 'hearts',
            'name': 'Hearts',
            'cost': 75,
          },
          <String, Object>{
            'type': 'lesson_pack',
            'name': 'Lesson Pack',
          },
        ],
      },
    );

    expect(catalog, isNotNull);
    expect(catalog!.giftTypes, hasLength(1));
    expect(catalog.giftTypes.single.id, 'hearts');
    expect(catalog.giftTypes.single.cost, 75);
  });

  test('missing stored cost is not parsed as 50 Cowries', () {
    final StoredGiftCatalog? catalog = parseStoredGiftCatalog(
      200,
      <String, dynamic>{
        'success': true,
        'gifts': <Map<String, Object>>[
          <String, Object>{
            'type': 'premium',
            'name': 'Premium',
          },
        ],
      },
    );

    expect(catalog, isNotNull);
    expect(catalog!.giftTypes, isEmpty);
  });

  test('200 without a stored success flag is not a successful send', () {
    expect(isStoredGiftSendSuccess(200, <String, dynamic>{'giftId': 'g1'}), isFalse);
    expect(isStoredGiftSendSuccess(201, <String, dynamic>{'ok': false}), isFalse);
    expect(isStoredGiftSendSuccess(500, <String, dynamic>{'success': true}), isFalse);
    expect(isStoredGiftSendSuccess(200, <String, dynamic>{'success': true}), isTrue);
  });

  testWidgets(
    'failed stored gift catalog load shows Retry, not Try again',
    (tester) async {
      _adapter.giftStats = const _RouteResponse(
        statusCode: 500,
        body: '{"success":false}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(cowries: 275));
      await _pumpUntil(
        tester,
        find.text('Stored gift types could not be loaded.'),
      );

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
      expect(
        find.text('Stored gift types could not be loaded.'),
        findsOneWidget,
      );
      _expectNoInventedClaims();
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'stored cost and stored balance are shown from gamification and catalog',
    (tester) async {
      _adapter.giftStats = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "gifts": [
    {"type": "hearts", "name": "Hearts", "cost": 75}
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(cowries: 275));
      await _pumpUntil(tester, find.text('Hearts'));

      expect(find.text('275'), findsOneWidget);
      expect(find.text('Cost: 75 Cowries'), findsOneWidget);
      expect(find.text('Hearts'), findsWidgets);
      expect(find.text('50'), findsNothing);
      expect(find.text('Cost: 50 Cowries'), findsNothing);
      _expectNoInventedClaims();
      expect(_requestedPath(_adapter, '/api/social/gifts/stats'), isTrue);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'missing stored cost does not default to 50 Cowries and send stays disabled',
    (tester) async {
      _adapter.giftStats = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "gifts": [
    {"type": "premium", "name": "Premium"}
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(cowries: 275));
      await _pumpUntil(tester, find.text('No stored gift types are available.'));

      expect(find.text('275'), findsOneWidget);
      expect(find.text('Gift cost is unavailable'), findsOneWidget);
      expect(find.text('No stored gift types are available.'), findsOneWidget);
      expect(find.text('50'), findsNothing);
      expect(find.textContaining('50 Cowries'), findsNothing);
      expect(find.text('Premium'), findsNothing);
      expect(_sendButton(tester).onPressed, isNull);
      _expectNoInventedClaims();
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'missing stored balance does not invent 50 Cowries and send stays disabled',
    (tester) async {
      _adapter.giftStats = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "gifts": [
    {"type": "hearts", "name": "Hearts", "cost": 75}
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(
        _host(cowries: 0, balanceError: 'balance_unavailable'),
      );
      await _pumpUntil(tester, find.text('Hearts'));

      expect(find.text('Cowrie balance is unavailable'), findsOneWidget);
      expect(find.text('Cost: 75 Cowries'), findsOneWidget);
      expect(find.text('50'), findsNothing);
      expect(_sendButton(tester).onPressed, isNull);
      _expectNoInventedClaims();
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'failed send does not look successful and does not show Unknown error',
    (tester) async {
      _adapter.giftStats = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "gifts": [
    {"type": "hearts", "name": "Hearts", "cost": 75}
  ]
}
''',
      );
      _adapter.sendGift = const _RouteResponse(
        statusCode: 500,
        body: '{"success":false}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(cowries: 275));
      await _pumpUntil(tester, find.text('Hearts'));

      await tester.enterText(find.byType(TextField), 'kofi');
      await tester.pump();
      expect(_sendButton(tester).onPressed, isNotNull);

      await tester.tap(find.widgetWithText(FilledButton, 'Send Gift'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Send'));
      await _pumpUntil(tester, find.text('The gift was not sent.'));

      expect(find.text('Gift sent successfully!'), findsNothing);
      expect(find.text('Unknown error'), findsNothing);
      expect(find.text('The gift was not sent.'), findsOneWidget);
      expect(_requestedPath(_adapter, '/api/social/gift'), isTrue);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    '200 without a stored success flag does not show Gift sent successfully',
    (tester) async {
      _adapter.giftStats = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "gifts": [
    {"type": "hearts", "name": "Hearts", "cost": 75}
  ]
}
''',
      );
      _adapter.sendGift = const _RouteResponse(
        statusCode: 200,
        body: '{"giftId":"g1"}',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(cowries: 275));
      await _pumpUntil(tester, find.text('Hearts'));

      await tester.enterText(find.byType(TextField), 'kofi');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Send Gift'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Send'));
      await _pumpUntil(tester, find.text('The gift was not sent.'));

      expect(find.text('Gift sent successfully!'), findsNothing);
      expect(find.text('The gift was not sent.'), findsOneWidget);
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );

  testWidgets(
    'empty receiver is not labeled Unknown and send stays disabled',
    (tester) async {
      _adapter.giftStats = const _RouteResponse(
        statusCode: 200,
        body: '''
{
  "success": true,
  "gifts": [
    {"type": "hearts", "name": "Hearts", "cost": 75}
  ]
}
''',
      );

      await _setSurface(tester);
      await tester.pumpWidget(_host(cowries: 275));
      await _pumpUntil(tester, find.text('Hearts'));

      expect(find.text('Unknown'), findsNothing);
      expect(_sendButton(tester).onPressed, isNull);
      _expectNoInventedClaims();
      _expectNoVoiceMessages();

      await _dispose(tester);
    },
  );
}
