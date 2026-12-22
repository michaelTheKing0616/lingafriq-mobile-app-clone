import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/profile/privacy_settings_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MinorAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final String path = '${options.path} ${options.uri.path}';
    if (options.method == 'GET' && path.contains('user/preferences')) {
      return ResponseBody.fromString(
        jsonEncode(<String, dynamic>{
          'minor_privacy_locked': true,
          'minor_privacy_reason': 'Your profile stays private while you learn.',
          'profile_visibility': 'public',
          'location_tracking': true,
        }),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (path.contains('voice-storage') || path.contains('training-contribution')) {
      return ResponseBody.fromString(
        '{"consent":{"store_enabled":false}}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{"detail":"unexpected"}',
      500,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _MinorAdapter();
    ApiService.bindSharedDio(dio);
  });

  testWidgets('minor lock banner shows when server marks minor_privacy_locked', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _MinorAdapter();
    ApiService.bindSharedDio(dio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [client.overrideWithValue(dio)],
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PrivacySettingsScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 3));

    expect(find.text('Profile Visibility'), findsOneWidget);
    expect(find.text('Location Tracking'), findsOneWidget);
    expect(find.text('Your profile stays private while you learn.'), findsWidgets);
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
            widget.properties.label == 'Public. Selected.';
      }),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate((Widget widget) {
        return widget is Semantics &&
            widget.properties.label == 'Location Tracking. Off.';
      }),
      findsOneWidget,
    );
  });
}
