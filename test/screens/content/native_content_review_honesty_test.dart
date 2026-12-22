import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/content/native_content_review_screen.dart';
import 'package:lingafriq/services/content/native_review_checklist_service.dart';
import 'package:lingafriq/utils/api_service.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      '{"ok":true}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late Directory _docsDir;
late _RecordingAdapter _adapter;

Widget _host({NativeReviewChecklistService? service}) {
  return ProviderScope(
    overrides: [
      if (service != null)
        nativeReviewChecklistServiceProvider.overrideWithValue(service),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => const NativeContentReviewScreen(),
        ),
      ),
    ),
  );
}

Future<void> _setLargeSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await tester.pump();
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _disposeScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void _expectNoVoiceMessages() {
  expect(
    _adapter.requests.where((request) {
      final path = '${request.path} ${request.uri.path} ${request.uri}';
      return path.contains('/voice-messages') ||
          path.contains('/api/villages/');
    }),
    isEmpty,
  );
}

NativeReviewChecklistService _service({
  Future<String> Function()? readBundledChecklist,
  Future<Directory> Function()? documentsDirectory,
}) {
  return NativeReviewChecklistService(
    readBundledChecklist: readBundledChecklist,
    documentsDirectory: documentsDirectory ?? () async => _docsDir,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    _docsDir = await Directory.systemTemp.createTemp('native-review-honesty-');
    const channel = MethodChannel('plugins.flutter.io/path_provider');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'getApplicationDocumentsDirectory') {
        return _docsDir.path;
      }
      return null;
    });
    _adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      return null;
    });
  });

  tearDown(() async {
    if (await _docsDir.exists()) {
      await _docsDir.delete(recursive: true);
    }
  });

  testWidgets(
    'shows stored checklist rows, stored statuses, and stored reviewer names only',
    (tester) async {
      await _setLargeSurface(tester);
      await tester.pumpWidget(
        _host(
          service: _service(
            readBundledChecklist: () async => jsonEncode(<String, dynamic>{
              'languages': <String, dynamic>{
                'yoruba': <String, dynamic>{
                  'status': 'in_review',
                  'reviewer': 'Stored Reviewer',
                },
                'hausa': <String, dynamic>{
                  'status': 'certified',
                  'reviewer': '',
                },
              },
              'checks': <String>['Stored orthography check'],
            }),
          ),
        ),
      );
      await _pumpUntil(tester, find.text('Yoruba'));

      expect(find.text('Yoruba'), findsOneWidget);
      expect(find.text('Hausa'), findsOneWidget);
      expect(find.text('in_review'), findsOneWidget);
      expect(find.text('certified'), findsOneWidget);
      expect(find.text('Reviewer: Stored Reviewer'), findsOneWidget);
      expect(find.text('Stored orthography check'), findsOneWidget);
      expect(find.text('Igbo'), findsNothing);
      expect(find.text('Swahili'), findsNothing);
      expect(find.text('pending'), findsNothing);
      expect(find.textContaining('Reviewer: '), findsOneWidget);
      _expectNoVoiceMessages();
      await _disposeScreen(tester);
    },
  );

  testWidgets('missing language status stays unlabeled and is not shown as pending',
      (tester) async {
    await _setLargeSurface(tester);
    await tester.pumpWidget(
      _host(
        service: _service(
          readBundledChecklist: () async => jsonEncode(<String, dynamic>{
            'languages': <String, dynamic>{
              'yoruba': <String, dynamic>{
                'reviewer': 'Stored Reviewer',
              },
            },
            'checks': <String>['Stored check'],
          }),
        ),
      ),
    );
    await _pumpUntil(tester, find.text('Yoruba'));

    expect(find.text('Yoruba'), findsOneWidget);
    expect(find.text('Reviewer: Stored Reviewer'), findsOneWidget);
    expect(find.text('pending'), findsNothing);
    expect(find.text('in_review'), findsNothing);
    expect(find.text('certified'), findsNothing);
    expect(find.text('Hausa'), findsNothing);
    _expectNoVoiceMessages();
    await _disposeScreen(tester);
  });

  testWidgets('failed load shows Retry and does not look like an empty checklist',
      (tester) async {
    await _setLargeSurface(tester);
    var attempts = 0;
    await tester.pumpWidget(
      _host(
        service: _service(
          readBundledChecklist: () async {
            attempts += 1;
            if (attempts == 1) {
              throw Exception('checklist disk failed');
            }
            return jsonEncode(<String, dynamic>{
              'languages': <String, dynamic>{
                'yoruba': <String, dynamic>{'status': 'in_review'},
              },
              'checks': <String>['Stored check'],
            });
          },
        ),
      ),
    );
    await _pumpUntil(tester, find.byKey(NativeContentReviewScreen.retryKey));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Could not load the review checklist.'), findsOneWidget);
    expect(find.text('checklist disk failed'), findsNothing);
    expect(find.text('Sign-off checklist'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('pending'), findsNothing);

    await tester.tap(find.byKey(NativeContentReviewScreen.retryKey));
    await _pumpUntil(tester, find.text('Yoruba'));
    expect(find.text('Yoruba'), findsOneWidget);
    expect(find.text('in_review'), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
    _expectNoVoiceMessages();
    await _disposeScreen(tester);
  });

  testWidgets(
    'malformed load shows Retry and does not look like an empty successful checklist',
    (tester) async {
      await _setLargeSurface(tester);
      await tester.pumpWidget(
        _host(
          service: _service(
            readBundledChecklist: () async => '{"languages":"nope"}',
          ),
        ),
      );
      await _pumpUntil(tester, find.byKey(NativeContentReviewScreen.retryKey));

      expect(find.text('Retry'), findsOneWidget);
      expect(find.text('Could not load the review checklist.'), findsOneWidget);
      expect(find.text('Sign-off checklist'), findsNothing);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('pending'), findsNothing);
      _expectNoVoiceMessages();
      await _disposeScreen(tester);
    },
  );

  testWidgets('failed save does not look signed off', (tester) async {
    await _setLargeSurface(tester);
    final blocker = File('${_docsDir.path}/not-a-directory');
    await tester.runAsync(() async {
      await blocker.writeAsString('blocked');
    });
    await tester.pumpWidget(
      _host(
        service: _service(
          readBundledChecklist: () async => jsonEncode(<String, dynamic>{
            'languages': <String, dynamic>{
              'yoruba': <String, dynamic>{
                'status': 'in_review',
                'reviewer': 'Stored Reviewer',
              },
            },
            'checks': <String>['Stored check'],
          }),
          documentsDirectory: () async => Directory(blocker.path),
        ),
      ),
    );
    await _pumpUntil(tester, find.text('Yoruba'));
    expect(find.text('in_review'), findsOneWidget);
    expect(find.text('certified'), findsNothing);

    await tester.tap(find.text('Certify'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Attempted Reviewer');
    await tester.tap(find.text('Save'));
    await tester.pump();
    await _pumpUntil(
      tester,
      find.byKey(NativeContentReviewScreen.saveErrorKey),
    );

    expect(find.text('Could not save the review sign-off.'), findsOneWidget);
    expect(find.text('in_review'), findsOneWidget);
    expect(find.text('certified'), findsNothing);
    expect(find.text('Reviewer: Stored Reviewer'), findsOneWidget);
    expect(find.text('Reviewer: Attempted Reviewer'), findsNothing);
    _expectNoVoiceMessages();
    await _disposeScreen(tester);
  });

  testWidgets(
    'bundled stored rows load without requesting village voice-messages',
    (tester) async {
      await _setLargeSurface(tester);
      await tester.pumpWidget(_host(service: _service()));
      await _pumpUntil(tester, find.text('Yoruba'));

      expect(find.text('Yoruba'), findsOneWidget);
      expect(find.text('Hausa'), findsOneWidget);
      expect(
        find.text('Orthography and diacritics verified by native speaker'),
        findsOneWidget,
      );
      expect(find.text('pending'), findsWidgets);
      _expectNoVoiceMessages();
      await _disposeScreen(tester);
    },
  );
}
