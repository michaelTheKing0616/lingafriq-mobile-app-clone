import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/wa/wa_media_gallery_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _PagedAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = options.uri.path;
    if (path.contains('/api/wa/conversations')) {
      return _json({
        'data': [
          {
            '_id': 'private_1_2',
            'participants': [
              {'id': 1, 'username': 'ada'},
              {'id': 2, 'username': 'kofi'},
            ],
          },
        ],
      });
    }
    if (path.contains('/chat/private/')) {
      final page = int.tryParse('${options.uri.queryParameters['page']}') ?? 1;
      if (page == 1) {
        return _json({
          'data': {
            'docs': [
              {
                '_id': 'm-new-doc',
                'message_type': 'document',
                'file_name': 'Newest Notes.pdf',
                'file_url': 'https://cdn.example.test/new.pdf',
                'file_size': 12,
              },
            ],
            'totalPages': 2,
            'hasNextPage': true,
          },
        });
      }
      return _json({
        'data': {
          'docs': [
            {
              '_id': 'm-old-doc',
              'message_type': 'document',
              'file_name': 'Older Notes.pdf',
              'file_url': 'https://cdn.example.test/old.pdf',
              'file_size': 20,
            },
          ],
          'totalPages': 2,
          'hasNextPage': false,
        },
      });
    }
    return _json({'ok': false}, 404);
  }

  ResponseBody _json(Object body, [int status = 200]) => ResponseBody.fromString(
        jsonEncode(body),
        status,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('P-198 media gallery loads older pages of each thread',
      (tester) async {
    const MethodChannel channel =
        MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      if (call.method == 'getApplicationDocumentsDirectory') {
        return Directory.systemTemp.path;
      }
      return null;
    });
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final adapter = _PagedAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);

    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      home: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => const WaMediaGalleryScreen(),
      ),
    ));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      tester.takeException();
      if (find.text('Docs').evaluate().isNotEmpty) break;
    }
    await tester.tap(find.text('Docs'));
    await tester.pumpAndSettle();

    expect(find.text('Newest Notes.pdf'), findsOneWidget);
    expect(find.text('Older Notes.pdf'), findsOneWidget);
    final pages = adapter.requests
        .where((r) => r.uri.path.contains('/chat/private/'))
        .map((r) => r.uri.queryParameters['page'])
        .toList();
    expect(pages.toSet(), <String>{'1', '2'});
    expect(pages.where((p) => p == '2').length, pages.where((p) => p == '1').length);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
