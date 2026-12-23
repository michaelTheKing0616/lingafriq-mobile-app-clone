import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/grammar/grammar_hub_screen.dart';
import 'package:lingafriq/screens/grammar/grammar_lesson_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HonestyAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  String body = '{"description":"Stored explanation"}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (requestStream != null) {
      await requestStream.drain<void>();
    }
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

late _HonestyAdapter _adapter;

Widget _host(Widget home) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, __) => MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            disableAnimations: true,
          ),
          child: home,
        ),
      ),
    ),
  );
}

GrammarTopic _topic({String language = ''}) {
  return GrammarTopic(
    id: 'topic-1',
    name: 'Stored tones',
    difficulty: 'beginner',
    cefrLevel: 'A1',
    language: language,
  );
}

Future<void> _pumpLesson(WidgetTester tester, GrammarTopic topic) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(GrammarLessonScreen(topic: topic)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  tester.takeException();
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

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  tester.takeException();
}

void _expectNoInventedYoruba() {
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('yoruba'), findsNothing);
  expect(find.text('yo'), findsNothing);
  expect(find.text('Try again'), findsNothing);
}

List<RequestOptions> _explanationRequests() {
  return _adapter.requests
      .where((request) => request.uri.path.contains('/api/grammar/explanations'))
      .toList();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _HonestyAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
  });

  test('missing or blank grammar topic language stays unlabeled', () {
    expect(storedGrammarTopicLanguage(null), isEmpty);
    expect(storedGrammarTopicLanguage(''), isEmpty);
    expect(storedGrammarTopicLanguage('   '), isEmpty);

    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'missing-language',
        'title': 'Stored topic',
      }).language,
      isEmpty,
    );
    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'blank-language',
        'title': 'Stored topic',
        'language': '   ',
      }).language,
      isEmpty,
    );
  });

  test('stored hausa, yoruba, and yo still use that language', () {
    expect(storedGrammarTopicLanguage('hausa'), 'hausa');
    expect(storedGrammarTopicLanguage('yoruba'), 'yoruba');
    expect(storedGrammarTopicLanguage('yo'), 'yo');
    expect(storedGrammarTopicLanguage('Yoruba'), 'Yoruba');

    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'hausa-topic',
        'title': 'Stored topic',
        'language': 'hausa',
      }).language,
      'hausa',
    );
    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'yoruba-topic',
        'title': 'Stored topic',
        'language': 'yoruba',
      }).language,
      'yoruba',
    );
    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'yo-topic',
        'title': 'Stored topic',
        'language': 'yo',
      }).language,
      'yo',
    );
  });

  test('grammar hub fromJson does not invent yoruba', () {
    final source = File(
      'lib/screens/grammar/grammar_hub_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("?? 'yoruba'")));
    expect(source, isNot(contains('?? "yoruba"')));
    expect(source, isNot(contains("?? 'yo'")));
  });

  testWidgets(
    'lesson with missing topic language does not request explanations as yoruba',
    (WidgetTester tester) async {
      final topic = GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'topic-1',
        'title': 'Stored tones',
      });
      expect(topic.language, isEmpty);

      await _pumpLesson(tester, topic);
      await tester.pump(const Duration(milliseconds: 100));

      expect(_explanationRequests(), isEmpty);
      expect(find.text('Unavailable'), findsOneWidget);
      _expectNoInventedYoruba();
      await _unmount(tester);
    },
  );

  testWidgets(
    'lesson with blank topic language stays unlabeled',
    (WidgetTester tester) async {
      await _pumpLesson(tester, _topic(language: '   '));
      await tester.pump(const Duration(milliseconds: 100));

      expect(_explanationRequests(), isEmpty);
      expect(find.text('Unavailable'), findsOneWidget);
      _expectNoInventedYoruba();
      await _unmount(tester);
    },
  );

  testWidgets('lesson with stored yoruba still requests yoruba', (
    WidgetTester tester,
  ) async {
    await _pumpLesson(tester, _topic(language: 'yoruba'));
    await _pumpUntil(tester, find.text('Stored explanation'));

    final requests = _explanationRequests();
    expect(requests, isNotEmpty);
    expect(requests.first.queryParameters['language'], 'yoruba');
    expect(find.text('Stored explanation'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('lesson with stored yo still requests yo', (
    WidgetTester tester,
  ) async {
    await _pumpLesson(tester, _topic(language: 'yo'));
    await _pumpUntil(tester, find.text('Stored explanation'));

    final requests = _explanationRequests();
    expect(requests, isNotEmpty);
    expect(requests.first.queryParameters['language'], 'yo');
    expect(find.text('Stored explanation'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('lesson with stored hausa still requests hausa', (
    WidgetTester tester,
  ) async {
    await _pumpLesson(tester, _topic(language: 'hausa'));
    await _pumpUntil(tester, find.text('Stored explanation'));

    final requests = _explanationRequests();
    expect(requests, isNotEmpty);
    expect(requests.first.queryParameters['language'], 'hausa');
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('Stored explanation'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('failed lesson language load shows Retry and reruns the load', (
    WidgetTester tester,
  ) async {
    _adapter.statusCode = 404;
    _adapter.body = '{"error":"missing"}';

    await _pumpLesson(tester, _topic(language: 'hausa'));
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Unavailable'), findsOneWidget);
    final firstCount = _explanationRequests().length;
    expect(firstCount, greaterThan(0));
    expect(_explanationRequests().first.queryParameters['language'], 'hausa');

    _adapter.statusCode = 200;
    _adapter.body = jsonEncode(<String, dynamic>{
      'description': 'Stored explanation',
    });

    await tester.tap(find.text('Retry'));
    await _pumpUntil(tester, find.text('Stored explanation'));

    expect(_explanationRequests().length, greaterThan(firstCount));
    expect(_explanationRequests().last.queryParameters['language'], 'hausa');
    expect(find.text('Stored explanation'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    await _unmount(tester);
  });
}
