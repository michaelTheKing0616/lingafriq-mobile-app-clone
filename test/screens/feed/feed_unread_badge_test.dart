import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/feed/x_feed_home_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.unreadStatus, this.unreadBody);
  final int unreadStatus;
  final String unreadBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.path.contains('/notifications/unread-count')) {
      return _json(unreadBody, unreadStatus);
    }
    return _json('{"data":[]}', 200);
  }

  ResponseBody _json(String body, int status) => ResponseBody.fromString(
        body,
        status,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

Future<void> _pump(WidgetTester tester, _Adapter adapter) async {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
  dio.httpClientAdapter = adapter;
  ApiService.bindSharedDio(dio);
  await tester.pumpWidget(ProviderScope(
    child: MaterialApp(
      home: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const XFeedHomeScreen(),
      ),
    ),
  ));
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  await tester.pumpAndSettle();
}

Badge _badge(WidgetTester tester) =>
    tester.widget<Badge>(find.byKey(const ValueKey<String>('feed-unread-badge')));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('P-200 feed shows the stored unread notification count', (tester) async {
    await _pump(tester, _Adapter(200, '{"success":true,"data":{"unreadCount":3}}'));
    expect(_badge(tester).isLabelVisible, isTrue);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('P-200 stored zero shows no badge', (tester) async {
    await _pump(tester, _Adapter(200, '{"success":true,"data":{"unreadCount":0}}'));
    expect(_badge(tester).isLabelVisible, isFalse);
  });

  testWidgets('P-200 missing or failed count shows no badge', (tester) async {
    await _pump(tester, _Adapter(200, '{"success":true,"data":{}}'));
    expect(_badge(tester).isLabelVisible, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(tester, _Adapter(403, '{"success":false}'));
    expect(_badge(tester).isLabelVisible, isFalse);
  });
}
