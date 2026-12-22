import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/ugc/create_lesson_screen.dart';
import 'package:lingafriq/screens/ugc/ugc_hub_screen.dart';
import 'package:lingafriq/services/user_generated_content_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class _UgcScript {
  List<Map<String, dynamic>> rows = <Map<String, dynamic>>[];
  Object? loadError;
  Map<String, dynamic>? created;
  bool shareOk = false;
  int loadCalls = 0;
  int shareCalls = 0;
  String? lastShareType;
  String? lastCreateLanguage;
}

class _FakeUgcService extends UserGeneratedContentService {
  _FakeUgcService(super.ref, this.script);

  final _UgcScript script;

  @override
  Future<List<Map<String, dynamic>>> getUserContent({
    String? language,
    String? contentType,
    String? authorId,
  }) async {
    script.loadCalls += 1;
    final error = script.loadError;
    if (error != null) {
      throw error;
    }
    return script.rows;
  }

  @override
  Future<Map<String, dynamic>?> createLesson({
    required String language,
    required String title,
    required String content,
    String? description,
    List<String>? tags,
  }) async {
    script.lastCreateLanguage = language;
    return script.created;
  }

  @override
  Future<bool> shareContent({
    required String contentId,
    required String contentType,
    List<String>? userIds,
  }) async {
    script.shareCalls += 1;
    script.lastShareType = contentType;
    return script.shareOk;
  }
}

late SharedPreferences _prefs;
late _RecordingAdapter _adapter;
late _UgcScript _script;

Widget _host(Widget home) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      userGeneratedContentServiceProvider.overrideWith(
        (ref) => _FakeUgcService(ref, _script),
      ),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(home: home),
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
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

void _expectNoVoiceMessages() {
  expect(
    _adapter.requests.where((request) {
      final path = '${request.path} ${request.uri.path}';
      return path.contains('/voice-messages') ||
          (path.contains('/api/villages/') && path.contains('voice-messages'));
    }),
    isEmpty,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    _adapter = _RecordingAdapter();
    _script = _UgcScript();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
  });

  test('stored create helper rejects maps without a persisted id', () {
    expect(storedCreatedUgcItem(null), isNull);
    expect(storedCreatedUgcItem(<String, dynamic>{'title': 'Draft'}), isNull);
    expect(
      storedCreatedUgcItem(<String, dynamic>{'id': 'lesson-1', 'title': 'Stored'}),
      isNotNull,
    );
  });

  test('malformed content payloads are rejected instead of treated as empty', () {
    expect(parseStoredUgcContentPayload(<String, dynamic>{'ok': true}), isNull);
    expect(parseStoredUgcContentPayload('nope'), isNull);
    expect(parseStoredUgcContentPayload(<dynamic>[]), isEmpty);
  });

  testWidgets('hub shows stored titles and types and hides nameless rows',
      (tester) async {
    await _setLargeSurface(tester);

    _script.rows = <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'row-1',
        'title': 'Stored Market Lesson',
        'type': 'lesson',
      },
      <String, dynamic>{
        'id': 'row-2',
        'type': 'quiz',
      },
      <String, dynamic>{
        'id': 'row-3',
        'title': '   ',
        'type': 'story',
      },
    ];

    await tester.pumpWidget(_host(const UGCHubScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Stored Market Lesson'));

    expect(find.text('Stored Market Lesson'), findsOneWidget);
    expect(find.text('lesson'), findsOneWidget);
    expect(find.text('Untitled'), findsNothing);
    expect(find.text('content'), findsNothing);
    expect(find.text('quiz'), findsNothing);
    expect(find.text('story'), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets('failed content load shows Retry and does not look empty',
      (tester) async {
    await _setLargeSurface(tester);

    _script.loadError = Exception('network down');
    await tester.pumpWidget(_host(const UGCHubScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Could not load content'), findsOneWidget);
    expect(find.text('No content created yet. Start creating!'), findsNothing);

    _script.loadError = null;
    _script.rows = <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'row-9',
        'title': 'Recovered Lesson',
        'type': 'lesson',
      },
    ];
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pump();
    await _pumpUntil(tester, find.text('Recovered Lesson'));
    expect(find.text('Recovered Lesson'), findsOneWidget);
    _expectNoVoiceMessages();
  });

  testWidgets('failed share does not say Content shared', (tester) async {
    await _setLargeSurface(tester);

    _script.rows = <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 'row-share',
        'title': 'Shareable Lesson',
        'type': 'lesson',
      },
    ];
    _script.shareOk = false;

    await tester.pumpWidget(_host(const UGCHubScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Shareable Lesson'));

    await tester.ensureVisible(find.byIcon(Icons.share));
    await tester.tap(find.byIcon(Icons.share));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(_script.shareCalls, 1);
    expect(find.text('Content shared!'), findsNothing);
    expect(find.text('Could not share content'), findsOneWidget);
    _expectNoVoiceMessages();
  });

  testWidgets('create lesson does not default to Yoruba', (tester) async {
    await _setLargeSurface(tester);

    await tester.pumpWidget(_host(const CreateLessonScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Select language'));

    expect(find.text('Select language'), findsOneWidget);
    expect(find.text('YORUBA'), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets('create lesson uses stored learner language', (tester) async {
    await _setLargeSurface(tester);

    await _prefs.setString('learning_language', 'hausa');
    await tester.pumpWidget(_host(const CreateLessonScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('HAUSA'));

    expect(find.text('HAUSA'), findsOneWidget);
    expect(find.text('YORUBA'), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets('failed create does not look successful', (tester) async {
    await _setLargeSurface(tester);

    await _prefs.setString('learning_language', 'hausa');
    _script.created = null;
    await tester.pumpWidget(_host(const CreateLessonScreen()));
    await tester.pump();
    await _pumpUntil(tester, find.text('Create Lesson'));

    await tester.enterText(
      find.widgetWithText(TextField, 'Lesson Title'),
      'My Lesson',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Lesson Content'),
      'Stored lesson body',
    );
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Create Lesson'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create Lesson'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Lesson created successfully!'), findsNothing);
    expect(find.text('Create Lesson'), findsWidgets);
    expect(_script.lastCreateLanguage, 'hausa');
    _expectNoVoiceMessages();
  });
}
