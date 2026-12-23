import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/settings/change_password_screen.dart'
    as settings_password;
import 'package:lingafriq/screens/settings/data_export_screen.dart';
import 'package:lingafriq/screens/safety/community_guidelines_screen.dart';
import 'package:lingafriq/screens/settings/privacy_settings_screen.dart';
import 'package:lingafriq/screens/tabs_view/profile/change_password_screen.dart'
    as profile_password;
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HonestyAdapter implements HttpClientAdapter {
  int preferencesStatus = 200;
  String preferencesBody = '{}';
  int exportStatusCode = 200;
  String exportStatusBody = '{"status":"idle"}';
  int exportRequestStatus = 200;
  String exportRequestBody = '{}';
  int deletionStatusCode = 200;
  String deletionStatusBody = '{"status":"idle"}';
  int deletionRequestStatus = 200;
  String deletionRequestBody = '{}';
  int passwordStatus = 204;
  String passwordBody = '{}';
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final String path = '${options.path} ${options.uri.path}';
    if (options.method == 'GET' && path.contains('user/preferences')) {
      return _json(preferencesBody, preferencesStatus);
    }
    if (path.contains('voice-storage') || path.contains('training-contribution')) {
      return _json('{"consent":{"store_enabled":false,"contribute_enabled":false}}', 200);
    }
    if (options.method == 'GET' && path.contains('data-subject/export/status')) {
      return _json(exportStatusBody, exportStatusCode);
    }
    if (options.method == 'POST' && path.contains('data-subject/export/request')) {
      return _json(exportRequestBody, exportRequestStatus);
    }
    if (options.method == 'GET' && path.contains('data-subject/deletion/status')) {
      return _json(deletionStatusBody, deletionStatusCode);
    }
    if (options.method == 'POST' && path.contains('data-subject/deletion/request')) {
      return _json(deletionRequestBody, deletionRequestStatus);
    }
    if (options.method == 'POST' && path.contains('set_password')) {
      return _json(passwordBody, passwordStatus);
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

late Dio _dio;
late _HonestyAdapter _adapter;

Widget _host(Widget child) {
  return ProviderScope(
    overrides: [client.overrideWithValue(_dio)],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    ),
  );
}

Finder _analyticsSemantics({required bool on}) {
  return find.byWidgetPredicate((Widget widget) {
    if (widget is Semantics) {
      return widget.properties.label == 'Analytics. ${on ? 'On' : 'Off'}.';
    }
    return false;
  });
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

  test('named settings route still opens SettingsScreenMaterial3', () {
    final String app = File('lib/my_app.dart').readAsStringSync();
    expect(app, contains("'settings': (_) => const SettingsScreenMaterial3()"));
  });

  test('live profile password screen does not prefill debug credentials', () {
    final String source = File(
      'lib/screens/tabs_view/profile/change_password_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains('Atif@1234')));
    expect(source, isNot(contains('atif@1234')));
  });

  test('export and deletion receipts require stored status or job id', () {
    expect(hasStoredExportReceipt('not-json'), isFalse);
    expect(hasStoredExportReceipt(<String, dynamic>{}), isFalse);
    expect(hasStoredExportReceipt(<String, dynamic>{'ok': true}), isFalse);
    expect(
      hasStoredExportReceipt(<String, dynamic>{'status': 'requested'}),
      isTrue,
    );
    expect(
      hasStoredExportReceipt(<String, dynamic>{'job_id': 'job-9'}),
      isTrue,
    );
    expect(hasStoredDeletionReceipt(<String, dynamic>{}), isFalse);
    expect(
      hasStoredDeletionReceipt(<String, dynamic>{'status': 'pending'}),
      isTrue,
    );
    expect(
      hasStoredDeletionReceipt(<String, dynamic>{'status': 'completed'}),
      isTrue,
    );
  });

  testWidgets('omitted privacy flags stay unlabeled', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    _adapter.preferencesBody = jsonEncode(<String, dynamic>{
      'data_sharing': false,
    });

    await tester.pumpWidget(_host(const PrivacySettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Analytics'), findsOneWidget);
    expect(_analyticsSemantics(on: true), findsNothing);
    expect(_analyticsSemantics(on: false), findsNothing);
    expect(find.text('Public. Selected.'), findsNothing);
    expect(
      find.byWidgetPredicate((Widget widget) {
        return widget is Semantics &&
            widget.properties.label == 'Public. Selected.';
      }),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate((Widget widget) {
        return widget is Semantics &&
            widget.properties.label == 'Show Activity Status. On.';
      }),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate((Widget widget) {
        return widget is Semantics &&
            widget.properties.label == 'Data Sharing. Off.';
      }),
      findsOneWidget,
    );
  });

  testWidgets('stored false and stored private still show', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    _adapter.preferencesBody = jsonEncode(<String, dynamic>{
      'analytics': false,
      'activity_status': false,
      'profile_visibility': 'private',
    });

    await tester.pumpWidget(_host(const PrivacySettingsScreen()));
    await tester.pumpAndSettle();

    expect(_analyticsSemantics(on: false), findsOneWidget);
    expect(
      find.byWidgetPredicate((Widget widget) {
        return widget is Semantics &&
            widget.properties.label == 'Private. Selected.';
      }),
      findsOneWidget,
    );
    expect(
      find.byWidgetPredicate((Widget widget) {
        return widget is Semantics &&
            widget.properties.label == 'Show Activity Status. Off.';
      }),
      findsOneWidget,
    );
  });

  testWidgets('failed privacy load shows Retry, not default toggles', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    _adapter.preferencesStatus = 500;
    _adapter.preferencesBody = '{"detail":"offline"}';

    await tester.pumpWidget(_host(const PrivacySettingsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Analytics'), findsNothing);
    expect(_analyticsSemantics(on: true), findsNothing);
    expect(find.text('Public'), findsNothing);
  });

  testWidgets('export POST without a stored receipt does not look requested', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    _adapter.exportStatusBody = '{"status":"idle"}';
    _adapter.exportRequestBody = '{"ok":true}';

    await tester.pumpWidget(_host(const DataExportScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Export my data'));
    await tester.pumpAndSettle();

    expect(find.text('We are preparing your file (up to 7 days)'), findsNothing);
    expect(find.text('Your download is ready'), findsNothing);
  });

  testWidgets('malformed export status with nothing stored is not idle success', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    _adapter.exportStatusBody = '"not-a-map"';

    await tester.pumpWidget(_host(const DataExportScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Request a copy of your learning data'), findsNothing);
    expect(find.text('Something went wrong — try again'), findsOneWidget);
  });

  testWidgets('stored export receipt can show requested', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    _adapter.exportStatusBody = '{"status":"idle"}';
    _adapter.exportRequestBody = '{"status":"requested","job_id":"job-22"}';

    await tester.pumpWidget(_host(const DataExportScreen()));
    await tester.pumpAndSettle();
    _adapter.exportStatusBody = '{"status":"requested","job_id":"job-22"}';

    await tester.tap(find.widgetWithText(FilledButton, 'Export my data'));
    await tester.pumpAndSettle();

    expect(find.text('We are preparing your file (up to 7 days)'), findsOneWidget);
  });

  testWidgets('deletion POST without pending or completed is not success', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    _adapter.deletionRequestBody = '{"ok":true}';
    _adapter.deletionStatusBody = '{"status":"idle"}';

    await tester.pumpWidget(_host(const DataExportScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'CorrectHorse1');
    await tester.ensureVisible(find.widgetWithText(TextButton, 'Delete account'));
    await tester.tap(find.widgetWithText(TextButton, 'Delete account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete forever'));
    await tester.pumpAndSettle();

    expect(find.text('Your account has been deleted.'), findsNothing);
    expect(
      find.text('Deletion is in progress. We will email you when it finishes.'),
      findsNothing,
    );
  });

  testWidgets('deletion says deleted only when stored status is completed', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    _adapter.deletionRequestBody = '{"status":"completed"}';
    _adapter.deletionStatusBody = '{"status":"completed"}';

    await tester.pumpWidget(_host(const DataExportScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'CorrectHorse1');
    await tester.ensureVisible(find.widgetWithText(TextButton, 'Delete account'));
    await tester.tap(find.widgetWithText(TextButton, 'Delete account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete forever'));
    await tester.pumpAndSettle();

    expect(find.text('Your account has been deleted.'), findsOneWidget);
  });

  testWidgets('settings password success requires HTTP 204', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1800));
    await ScreenUtil.ensureScreenSize();
    _adapter.passwordStatus = 200;
    _adapter.passwordBody = '{"ok":true}';

    await tester.pumpWidget(
      _host(const settings_password.ChangePasswordScreen()),
    );
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'OldPass12');
    await tester.enterText(fields.at(1), 'NewPass12');
    await tester.enterText(fields.at(2), 'NewPass12');
    final Finder submit = find.descendant(
      of: find.byType(InkWell),
      matching: find.text('Change Password'),
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(find.text('Password changed successfully!'), findsNothing);
    expect(
      _adapter.requests.where(
        (RequestOptions request) =>
            request.method == 'POST' &&
            '${request.path} ${request.uri.path}'.contains('set_password'),
      ),
      isNotEmpty,
    );
  });

  testWidgets('settings password shows success after stored 204', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1800));
    await ScreenUtil.ensureScreenSize();
    _adapter.passwordStatus = 204;
    _adapter.passwordBody = '{}';

    await tester.pumpWidget(
      _host(
        Builder(
          builder: (BuildContext context) {
            return Scaffold(
              body: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          const settings_password.ChangePasswordScreen(),
                    ),
                  );
                },
                child: const Text('open-password'),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open-password'));
    await tester.pumpAndSettle();

    final Finder fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'OldPass12');
    await tester.enterText(fields.at(1), 'NewPass12');
    await tester.enterText(fields.at(2), 'NewPass12');
    final Finder submit = find.descendant(
      of: find.byType(InkWell),
      matching: find.text('Change Password'),
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Password changed successfully!'), findsWidgets);
  });

  testWidgets('live profile password fields start empty', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1800));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      _host(const profile_password.ChangePasswordScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Atif@1234'), findsNothing);
    expect(find.text('atif@1234'), findsNothing);
    final Iterable<TextField> fields = tester.widgetList<TextField>(
      find.byType(TextField),
    );
    for (final TextField field in fields) {
      expect(field.controller?.text ?? '', isEmpty);
    }
  });

  testWidgets('privacy settings offer a community guidelines revisit link',
      (WidgetTester tester) async {
    await tester.pumpWidget(_host(const PrivacySettingsScreen()));
    await tester.pumpAndSettle();

    final Finder link = find.byKey(const Key('privacy-community-guidelines'));
    expect(link, findsOneWidget);
    expect(find.text('Community guidelines'), findsOneWidget);
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.byType(CommunityGuidelinesScreen), findsOneWidget);
  });
}
