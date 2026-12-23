import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/profile/global_handle_edit_screen.dart';
import 'package:lingafriq/utils/api_service.dart';

class _HandleAdapter implements HttpClientAdapter {
  int meStatus = 200;
  String meBody = '{"id":7,"username":"adaobi","global_id":"stored_ada"}';
  String checkBody = '{"unique":true,"profanity_clear":true}';
  int saveStatus = 200;
  String saveBody = '{"id":7,"global_id":"ada_ok"}';
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final String path = '${options.path} ${options.uri.path}';
    if (path.contains('voice-messages')) {
      return _json('{"detail":"unexpected voice-messages"}', 500);
    }
    if (options.method == 'GET' && path.contains('accounts/auth/users/me')) {
      return _json(meBody, meStatus);
    }
    if (options.method == 'GET' && path.contains('check-handle')) {
      return _json(checkBody, 200);
    }
    if ((options.method == 'PATCH' || options.method == 'PUT') &&
        (path.contains('accounts/auth/users/profile') ||
            path.contains('accounts/auth/users/me'))) {
      return _json(saveBody, saveStatus);
    }
    return _json('{"detail":"unexpected"}', 500);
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

Widget _host(Widget child) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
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

void _expectNoInventedHandle() {
  expect(find.text('username'), findsNothing);
  expect(find.text('@username'), findsNothing);
  expect(find.text('Learner'), findsNothing);
  expect(find.text('adaobi'), findsNothing);
}

void _expectNoVoiceMessages(_HandleAdapter adapter) {
  expect(
    adapter.requests.where(
      (RequestOptions request) =>
          request.path.contains('voice-messages') ||
          request.uri.path.contains('voice-messages'),
    ),
    isEmpty,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _HandleAdapter adapter;

  setUp(() {
    adapter = _HandleAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('named route still opens GlobalHandleEditScreen with no args', () {
    final String app = File('lib/my_app.dart').readAsStringSync();
    expect(app, contains('GlobalHandleEditScreen.routeKey'));
    expect(app, contains('const GlobalHandleEditScreen()'));
  });

  test('a user body without a handle is empty, not a username stand-in', () {
    final HandleView missing = parseHandleLoad(<String, dynamic>{
      'id': 7,
      'username': 'adaobi',
      'email': 'ada@example.com',
    });
    expect(missing.status, HandlePageStatus.empty);
    expect(missing.handle, isNull);

    final HandleView stored = parseHandleLoad(<String, dynamic>{
      'id': 7,
      'username': 'adaobi',
      'global_id': 'stored_ada',
    });
    expect(stored.status, HandlePageStatus.ready);
    expect(stored.handle, 'stored_ada');
  });

  test('a malformed handle load is an error, not an empty success', () {
    expect(parseHandleLoad(null).status, HandlePageStatus.error);
    expect(parseHandleLoad('not-json').status, HandlePageStatus.error);
    expect(
      parseHandleLoad(<String, dynamic>{'ok': true}).status,
      HandlePageStatus.error,
    );
    expect(
      parseHandleLoad(<String, dynamic>{'id': 7, 'global_id': 12}).status,
      HandlePageStatus.error,
    );
  });

  test('ApiHandleClient save requires the stored handle in the body', () async {
    adapter.saveBody = '{"ok":true}';
    await expectLater(
      ApiHandleClient().save('ada_ok'),
      throwsA(isA<HandleSaveException>()),
    );

    adapter.saveBody = '{"id":7,"global_id":"kept_ada"}';
    expect(await ApiHandleClient().save('ada_ok'), 'kept_ada');
  });

  testWidgets('stored handle shows', (WidgetTester tester) async {
    await tester.pumpWidget(_host(const GlobalHandleEditScreen()));
    await tester.pumpAndSettle();

    expect(find.text('stored_ada'), findsWidgets);
    expect(find.byKey(GlobalHandleEditScreen.formKey), findsOneWidget);
    _expectNoInventedHandle();
    _expectNoVoiceMessages(adapter);
  });

  testWidgets('missing handle is not labeled username or Learner', (
    WidgetTester tester,
  ) async {
    adapter.meBody = jsonEncode(<String, dynamic>{
      'id': 7,
      'username': 'adaobi',
      'email': 'ada@example.com',
    });
    await tester.pumpWidget(_host(const GlobalHandleEditScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(GlobalHandleEditScreen.emptyKey), findsOneWidget);
    expect(find.text('No handle is saved.'), findsOneWidget);
    expect(find.text('adaobi'), findsNothing);
    expect(find.text('username'), findsNothing);
    expect(find.text('@username'), findsNothing);
    expect(find.text('Learner'), findsNothing);
    _expectNoVoiceMessages(adapter);
  });

  testWidgets('failed load shows Retry', (WidgetTester tester) async {
    adapter.meStatus = 404;
    adapter.meBody = '{"detail":"unavailable"}';
    await tester.pumpWidget(_host(const GlobalHandleEditScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(GlobalHandleEditScreen.errorKey), findsOneWidget);
    expect(_retryFinder(), findsWidgets);
    expect(find.byKey(GlobalHandleEditScreen.formKey), findsNothing);
    expect(find.byKey(GlobalHandleEditScreen.emptyKey), findsNothing);
    _expectNoInventedHandle();
    _expectNoVoiceMessages(adapter);
  });

  testWidgets('malformed load shows Retry', (WidgetTester tester) async {
    adapter.meBody = '{"ok":true}';
    await tester.pumpWidget(_host(const GlobalHandleEditScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(GlobalHandleEditScreen.errorKey), findsOneWidget);
    expect(_retryFinder(), findsWidgets);
    expect(find.byKey(GlobalHandleEditScreen.emptyKey), findsNothing);
    _expectNoVoiceMessages(adapter);
  });

  testWidgets(
    'save without a stored returned handle does not look successful',
    (WidgetTester tester) async {
      adapter.saveBody = '{"ok":true}';
      await tester.pumpWidget(_host(const GlobalHandleEditScreen()));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(GlobalHandleEditScreen.fieldKey),
        'ada_ok',
      );
      await tester.tap(find.byKey(GlobalHandleEditScreen.saveKey));
      await tester.pumpAndSettle();

      expect(find.byKey(GlobalHandleEditScreen.savedKey), findsNothing);
      expect(find.text('Handle saved.'), findsNothing);
      expect(find.byKey(GlobalHandleEditScreen.saveErrorKey), findsOneWidget);
      _expectNoVoiceMessages(adapter);
    },
  );

  testWidgets(
    'live named-route screen loads the stored handle rather than staying empty',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateRoute: (RouteSettings settings) {
            final String raw = settings.name ?? '';
            final String key = raw.startsWith('/') ? raw.substring(1) : raw;
            if (key == GlobalHandleEditScreen.routeKey) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => const GlobalHandleEditScreen(),
              );
            }
            return null;
          },
          home: Builder(
            builder: (BuildContext context) {
              return TextButton(
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pushNamed(GlobalHandleEditScreen.routePath);
                },
                child: const Text('open-handle'),
              );
            },
          ),
        ),
      );
      await tester.tap(find.text('open-handle'));
      await tester.pumpAndSettle();

      expect(find.byType(GlobalHandleEditScreen), findsOneWidget);
      expect(find.text('stored_ada'), findsWidgets);
      expect(find.byKey(GlobalHandleEditScreen.emptyKey), findsNothing);
      expect(find.byKey(GlobalHandleEditScreen.formKey), findsOneWidget);
      _expectNoInventedHandle();
      expect(
        adapter.requests.where(
          (RequestOptions request) =>
              request.method == 'GET' &&
              (request.path.contains('accounts/auth/users/me') ||
                  request.uri.path.contains('accounts/auth/users/me')),
        ),
        isNotEmpty,
      );
      _expectNoVoiceMessages(adapter);
    },
  );

  testWidgets('a taken handle does not look available or saved', (
    WidgetTester tester,
  ) async {
    adapter.checkBody =
        '{"unique":false,"profanity_clear":true,"reason":"This handle is already taken"}';
    await tester.pumpWidget(_host(const GlobalHandleEditScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(GlobalHandleEditScreen.fieldKey),
      'taken_name',
    );
    await tester.tap(find.byKey(GlobalHandleEditScreen.saveKey));
    await tester.pumpAndSettle();

    expect(find.text('This handle is already taken'), findsOneWidget);
    expect(find.text('This handle is available'), findsNothing);
    expect(find.byKey(GlobalHandleEditScreen.savedKey), findsNothing);
    expect(
      adapter.requests.where(
        (RequestOptions request) => request.method == 'PATCH',
      ),
      isEmpty,
    );
    _expectNoVoiceMessages(adapter);
  });

  testWidgets('typing a taken handle shows unavailable inline before submit', (
    WidgetTester tester,
  ) async {
    adapter.checkBody =
        '{"unique":false,"profanity_clear":true,"reason":"This handle is already taken"}';
    await tester.pumpWidget(_host(const GlobalHandleEditScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(GlobalHandleEditScreen.fieldKey),
      'taken_name',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(
      find.byKey(GlobalHandleEditScreen.inlineUnavailableKey),
      findsOneWidget,
    );
    expect(find.text('This handle is already taken'), findsOneWidget);
    expect(
      adapter.requests.where(
        (RequestOptions request) => request.method == 'PATCH',
      ),
      isEmpty,
    );
  });

  testWidgets('typing a free handle shows available inline from the server', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(const GlobalHandleEditScreen()));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(GlobalHandleEditScreen.fieldKey),
      'free_name',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(
      find.byKey(GlobalHandleEditScreen.inlineAvailableKey),
      findsOneWidget,
    );
    expect(
      find.byKey(GlobalHandleEditScreen.inlineUnavailableKey),
      findsNothing,
    );
  });
}
