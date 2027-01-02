import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/features/global_chat/global_chat_policy.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/screens/help/stitch_navigation_hub_screen.dart';
import 'package:lingafriq/screens/passport/passport_availability.dart';
import 'package:lingafriq/screens/passport/passport_credential_screen.dart';
import 'package:lingafriq/services/passport/passport_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _args = {'verifyToken': 'demo-token', 'level': 'L2', 'score': 88};

class _Service extends PassportService {
  var checks = 0;
  var blocked = false;
  var offline = false;
  Completer<void>? hold;

  @override
  Future<PassportPortfolioResult> fetchPortfolio() async {
    checks++;
    await hold?.future;
    if (offline) throw StateError('offline');
    return PassportPortfolioResult(prereqBlocked: blocked, entries: const []);
  }
}

class _Server implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({'success': true, 'entries': <Object>[]}),
    200,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

late _Service _service;
final _nav = GlobalKey<NavigatorState>();

Future<void> _pump(
  WidgetTester t, {
  bool? enabled = true,
  Widget home = const SizedBox.shrink(),
}) async {
  t.view.physicalSize = const Size(400, 2400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        passportServiceProvider.overrideWithValue(_service),
        globalChatEntryVisibleProvider.overrideWithValue(false),
        if (enabled != null) passportEnabledProvider.overrideWithValue(enabled),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, _) => MaterialApp(
          navigatorKey: _nav,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateRoute: generateAppRoute,
          home: home,
        ),
      ),
    ),
  );
}

Future<void> _push(
  WidgetTester t, {
  Object? args = _args,
  String route = '/passport-credential',
}) async {
  unawaited(_nav.currentState!.pushNamed(route, arguments: args));
  await t.pumpAndSettle();
}

void _expectNoCredential() {
  expect(find.byType(PassportCredentialScreen), findsNothing);
  expect(find.byType(QrImageView), findsNothing);
  expect(find.text('Your credential'), findsNothing);
  expect(find.textContaining('score 88'), findsNothing);
}

void _expectClosed() {
  _expectNoCredential();
  expect(find.byKey(const Key('passport-unavailable')), findsOneWidget);
  expect(find.text('Passport is not available yet'), findsOneWidget);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _service = _Service();
    ApiService.bindSharedDio(
      Dio(BaseOptions(baseUrl: 'https://passport.test/'))
        ..httpClientAdapter = _Server(),
    );
  });

  for (final route in ['/passport-credential', 'passport-credential']) {
    testWidgets('$route shows no credential while Passport is off', (t) async {
      await _pump(t, enabled: null);
      await _push(t, route: route);
      _expectClosed();
      expect(_service.checks, 0);
    });
  }

  testWidgets('the route without arguments is closed too', (t) async {
    await _pump(t, enabled: null);
    await _push(t, args: null);
    _expectClosed();
  });

  testWidgets('unmet server prerequisites hide the credential', (t) async {
    _service.blocked = true;
    await _pump(t);
    await _push(t);
    _expectClosed();
  });

  testWidgets('an unknown answer hides the credential', (t) async {
    _service.offline = true;
    await _pump(t);
    await _push(t);
    _expectClosed();
    _service.offline = false;
    await t.tap(find.byKey(const Key('passport-retry')));
    await t.pumpAndSettle();
    expect(find.byType(PassportCredentialScreen), findsOneWidget);
  });

  testWidgets('the credential waits for the server check', (t) async {
    final hold = _service.hold = Completer<void>();
    await _pump(t);
    unawaited(
      _nav.currentState!.pushNamed('/passport-credential', arguments: _args),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    _expectNoCredential();
    hold.complete();
    await t.pumpAndSettle();
    expect(find.text('Your credential'), findsOneWidget);
  });

  testWidgets('the hub has no made-up credential', (t) async {
    await _pump(t, home: const StitchNavigationHubScreen());
    await t.tap(find.text('Passport · micro-mentors'));
    await t.pumpAndSettle();
    expect(find.text('Passport proctored session'), findsOneWidget);
    expect(find.text('/passport-credential'), findsNothing);
    expect(find.textContaining('verify demo'), findsNothing);
  });

  test('every credential screen in the app sits behind the gate', () {
    final built = RegExp(r'PassportCredentialScreen\(');
    final gated = RegExp(
      r'PassportCredentialGate\(\s*child: PassportCredentialScreen\(',
    );
    var count = 0;
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File ||
          !f.path.endsWith('.dart') ||
          f.path.endsWith('passport_credential_screen.dart')) {
        continue;
      }
      final source = f.readAsStringSync();
      final n = built.allMatches(source).length;
      expect(gated.allMatches(source).length, n, reason: f.path);
      count += n;
    }
    expect(count, greaterThan(0));
  });
}
