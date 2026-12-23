import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/feed/x_explore_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.discoverStatus, this.discoverBody);
  final int discoverStatus;
  final String discoverBody;
  final List<String> paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path;
    paths.add(path);
    if (path.contains('/api/v2/square/discover')) {
      return _json(discoverBody, discoverStatus);
    }
    if (path.contains('/api/feed/explore/trending')) {
      return _json('{"data":[]}', 200);
    }
    return _json('{"ok":false}', 404);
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

Widget _host() => ProviderScope(
      child: MaterialApp(
        home: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const XExploreScreen(),
        ),
      ),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  testWidgets('P-201 explore shows stored events and top correctors from discover',
      (tester) async {
    final adapter = _Adapter(
      200,
      '{"ok":true,"trending_phrases":[],"events":[{"id":"e1","name":"Stored Festival","display_status":"scheduled","language":"yo"},{"id":"e2"}],'
      '"top_correctors":[{"display_name":"@stored","reputation":0.8},{"reputation":0.5}]}',
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();

    expect(adapter.paths.any((p) => p.contains('/api/v2/square/discover')), isTrue);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Stored Festival'), findsOneWidget);
    expect(find.text('scheduled'), findsOneWidget);
    expect(find.text('Top correctors'), findsOneWidget);
    expect(find.text('@stored'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    // Nameless rows stay hidden.
    expect(find.text('Learner'), findsNothing);
  });

  testWidgets('P-201 failed discover shows Unavailable with its own retry',
      (tester) async {
    final adapter = _Adapter(500, '{"ok":false}');
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);

    await tester.pumpWidget(_host());
    await tester.pumpAndSettle();
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();

    expect(find.text('Events and top correctors: Unavailable'), findsOneWidget);
    expect(find.text('Retry loading'), findsOneWidget);
    expect(find.text('No events yet.'), findsNothing);
  });
}
