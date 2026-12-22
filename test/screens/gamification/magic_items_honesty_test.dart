import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/user_gamification_model.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/gamification/magic_items_screen.dart';
import 'package:lingafriq/services/gamification/items_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

const List<String> _localCatalogNames = <String>[
  "Ancestor's Wisdom",
  'Talking Drum',
  'Kente Cloak',
  'Rainmaker',
  'Streak Freeze',
];

class _RouteResponse {
  const _RouteResponse({
    required this.statusCode,
    required this.body,
  });

  final int statusCode;
  final String body;
}

class _ItemsAdapter implements HttpClientAdapter {
  _ItemsAdapter();

  final List<RequestOptions> requests = <RequestOptions>[];
  _RouteResponse catalog = const _RouteResponse(
    statusCode: 500,
    body: '{"ok":false}',
  );
  _RouteResponse inventory = const _RouteResponse(
    statusCode: 200,
    body: '[]',
  );
  _RouteResponse claim = const _RouteResponse(
    statusCode: 500,
    body: '{"ok":false}',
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
    if (path.contains('/items/claim') && options.method == 'POST') {
      response = claim;
    } else if (path.contains('/inventory')) {
      response = inventory;
    } else if (path.contains('/api/items') && options.method == 'GET') {
      response = catalog;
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
    this.model,
    this.balanceError,
  });

  final UserGamificationModel? model;
  final String? balanceError;
  int awardCurrencyCalls = 0;
  int activateBoosterCalls = 0;

  @override
  GamificationState build() => GamificationState(
        gamification: model ?? UserGamificationModel(),
        serverBalanceError: balanceError,
      );

  @override
  UserGamificationModel get gamification => model ?? UserGamificationModel();

  @override
  String? get serverBalanceError => balanceError;

  @override
  Future<void> refreshGamification() async {}

  @override
  Future<void> awardCurrency({
    int? cowries,
    int? ngwenya,
    int? ancestralBeads,
  }) async {
    awardCurrencyCalls += 1;
  }

  @override
  Future<bool> activateBooster(String boosterId, [int durationHours = 0]) async {
    activateBoosterCalls += 1;
    return true;
  }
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
late _ItemsAdapter _adapter;
late _StoredGamification _gamification;
late SharedPreferences _prefs;

Widget _host({List<Override> overrides = const <Override>[]}) {
  return ProviderScope(
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      ...overrides,
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MagicItemsScreen(),
        ),
      ),
    ),
  );
}

List<Override> _overrides({
  bool signedIn = true,
  UserGamificationModel? model,
  String? balanceError,
}) {
  _gamification = _StoredGamification(model: model, balanceError: balanceError);
  return <Override>[
    gamificationProvider.overrideWith(() => _gamification),
    client.overrideWithValue(_dio),
    if (signedIn) userProvider.overrideWith(_LoggedInUser.new),
  ];
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(390, 844));
  await ScreenUtil.ensureScreenSize();
}

Future<void> _pump(
  WidgetTester tester, {
  List<Override> overrides = const <Override>[],
}) async {
  await _setSurface(tester);
  _prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(_host(overrides: overrides));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await tester.pump(const Duration(milliseconds: 400));
  tester.takeException();
}

Finder _retryFinder() {
  return find.byWidgetPredicate((Widget widget) {
    if (widget is Text) {
      final String value = widget.data ?? '';
      return value == 'Retry' || value == 'Try again' || value == 'Try Again';
    }
    return false;
  });
}

void _expectNoLocalCatalog() {
  for (final String name in _localCatalogNames) {
    expect(find.text(name), findsNothing);
  }
}

void _expectNoVoiceMessages() {
  expect(
    _adapter.requests.where((RequestOptions request) {
      final String path = '${request.path} ${request.uri.path}';
      return path.contains('/voice-messages') ||
          (path.contains('/api/villages/') && path.contains('voice-messages'));
    }),
    isEmpty,
  );
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    _adapter = _ItemsAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
  });

  test('live magic_items route opens MagicItemsScreen', () {
    final String source = File('lib/my_app.dart').readAsStringSync();
    expect(source, contains("'magic_items': (_) => const MagicItemsScreen()"));
  });

  test('screen source does not mint currency or activate a client booster', () {
    final String source =
        File('lib/screens/gamification/magic_items_screen.dart')
            .readAsStringSync();
    expect(source, isNot(contains('awardCurrency')));
    expect(source, isNot(contains('activateBooster')));
    expect(source, isNot(contains('MagicItemDefinitions.allItems')));
    expect(source, contains('claimItem'));
  });

  test('empty 200 claim body is not a stored receipt', () {
    expect(
      storedItemClaimReceipt(
        statusCode: 200,
        data: <String, dynamic>{},
        itemCode: 'stored_hint',
      ),
      isNull,
    );
    expect(
      storedItemClaimReceipt(
        statusCode: 200,
        data: <String, dynamic>{'success': true},
        itemCode: 'stored_hint',
      ),
      isNotNull,
    );
  });

  testWidgets('failed item load shows Retry and no local catalog', (
    tester,
  ) async {
    _adapter.catalog = const _RouteResponse(
      statusCode: 500,
      body: '{"ok":false}',
    );

    await _pump(tester, overrides: _overrides());

    expect(_retryFinder(), findsWidgets);
    _expectNoLocalCatalog();
    expect(find.textContaining('activated'), findsNothing);
    _expectNoVoiceMessages();
    await _dispose(tester);
  });

  testWidgets('missing signed-in user does not fall back to local catalog', (
    tester,
  ) async {
    _adapter.catalog = const _RouteResponse(
      statusCode: 500,
      body: '{"ok":false}',
    );

    await _pump(tester, overrides: _overrides(signedIn: false));

    expect(_retryFinder(), findsWidgets);
    _expectNoLocalCatalog();
    _expectNoVoiceMessages();
    await _dispose(tester);
  });

  testWidgets('empty stored catalog does not paint local shop rows', (
    tester,
  ) async {
    _adapter.catalog = const _RouteResponse(
      statusCode: 200,
      body: '[]',
    );

    await _pump(tester, overrides: _overrides());

    _expectNoLocalCatalog();
    expect(find.text('Available Items'), findsOneWidget);
    expect(_retryFinder(), findsNothing);
    await _dispose(tester);
  });

  testWidgets('unknown stored code is not replaced with the first local item', (
    tester,
  ) async {
    _adapter.catalog = const _RouteResponse(
      statusCode: 200,
      body: '''
[
  {
    "code": "unknown_shell_token",
    "name": "Stored Shell Token",
    "description": "Server catalog row",
    "cost_cowries": 12
  }
]
''',
    );

    await _pump(tester, overrides: _overrides());

    expect(find.text('Stored Shell Token'), findsOneWidget);
    expect(find.text("Ancestor's Wisdom"), findsNothing);
    _expectNoLocalCatalog();
    await _dispose(tester);
  });

  testWidgets('stored catalog rows render from the server payload', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'user_gamification': jsonEncode(<String, dynamic>{
        'cowries': 17,
        'ancestralBeads': 2,
      }),
    });
    _adapter.catalog = const _RouteResponse(
      statusCode: 200,
      body: '''
{
  "items": [
    {
      "code": "stored_hint",
      "name": "Stored Hint Token",
      "description": "From the items API",
      "cost_cowries": 9
    }
  ]
}
''',
    );

    await _pump(
      tester,
      overrides: _overrides(
        model: UserGamificationModel(cowries: 17, ancestralBeads: 2),
      ),
    );

    expect(find.text('Stored Hint Token'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    _expectNoLocalCatalog();
    await _dispose(tester);
  });

  testWidgets('missing cowries and beads stay unlabeled', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'user_gamification': jsonEncode(<String, dynamic>{}),
    });
    _adapter.catalog = const _RouteResponse(
      statusCode: 200,
      body: '[]',
    );

    await _pump(
      tester,
      overrides: _overrides(model: UserGamificationModel()),
    );

    expect(find.text('0'), findsNothing);
    expect(find.text('Cowries'), findsOneWidget);
    expect(find.text('Beads'), findsOneWidget);
    await _dispose(tester);
  });

  testWidgets('stored zero balances still show', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'user_gamification': jsonEncode(<String, dynamic>{
        'cowries': 0,
        'ancestralBeads': 0,
      }),
    });
    _adapter.catalog = const _RouteResponse(
      statusCode: 200,
      body: '[]',
    );

    await _pump(
      tester,
      overrides: _overrides(
        model: UserGamificationModel(cowries: 0, ancestralBeads: 0),
      ),
    );

    expect(find.text('0'), findsNWidgets(2));
    await _dispose(tester);
  });

  testWidgets('purchase without a stored receipt is not a successful activation',
      (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'user_gamification': jsonEncode(<String, dynamic>{
        'cowries': 40,
      }),
    });
    _adapter.catalog = const _RouteResponse(
      statusCode: 200,
      body: '''
[
  {
    "code": "stored_hint",
    "name": "Stored Hint Token",
    "cost_cowries": 9
  }
]
''',
    );
    _adapter.claim = const _RouteResponse(
      statusCode: 200,
      body: '{}',
    );

    await _pump(
      tester,
      overrides: _overrides(model: UserGamificationModel(cowries: 40)),
    );

    await tester.tap(find.text('Buy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Purchase'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();

    expect(find.textContaining('activated'), findsNothing);
    expect(find.text('Stored Hint Token purchased.'), findsNothing);
    expect(find.text('Purchase was not recorded.'), findsOneWidget);
    expect(_gamification.awardCurrencyCalls, 0);
    expect(_gamification.activateBoosterCalls, 0);
    expect(
      _adapter.requests.any((RequestOptions request) {
        final String path = '${request.path} ${request.uri.path}';
        return request.method == 'POST' && path.contains('/items/claim');
      }),
      isTrue,
    );
    await _dispose(tester);
  });

  testWidgets('purchase succeeds only after a stored server receipt', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'user_gamification': jsonEncode(<String, dynamic>{
        'cowries': 40,
      }),
    });
    _adapter.catalog = const _RouteResponse(
      statusCode: 200,
      body: '''
[
  {
    "code": "stored_hint",
    "name": "Stored Hint Token",
    "cost_cowries": 9
  }
]
''',
    );
    _adapter.claim = const _RouteResponse(
      statusCode: 200,
      body: '{"success":true,"item_code":"stored_hint"}',
    );

    await _pump(
      tester,
      overrides: _overrides(model: UserGamificationModel(cowries: 40)),
    );

    await tester.tap(find.text('Buy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Purchase'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    tester.takeException();

    expect(find.text('Stored Hint Token purchased.'), findsOneWidget);
    expect(find.textContaining('activated'), findsNothing);
    expect(_gamification.awardCurrencyCalls, 0);
    expect(_gamification.activateBoosterCalls, 0);
    await _dispose(tester);
  });
}
