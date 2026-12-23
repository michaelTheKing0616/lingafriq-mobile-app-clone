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

const String _screenPath = 'lib/screens/grammar/grammar_lesson_screen.dart';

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

GrammarTopic _topic({
  String difficulty = '',
  String cefrLevel = '',
  String language = 'hausa',
}) {
  return GrammarTopic(
    id: 'topic-1',
    name: 'Stored tones',
    difficulty: difficulty,
    cefrLevel: cefrLevel,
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

void _expectNoInventedDifficultyOrCefr() {
  expect(find.text('beginner'), findsNothing);
  expect(find.text('Beginner'), findsNothing);
  expect(find.text('BEGINNER'), findsNothing);
  expect(find.text('A1'), findsNothing);
}

void _expectNoDanglingBullet() {
  expect(find.text(' • '), findsNothing);
  expect(find.textContaining(' • '), findsNothing);
  expect(find.text(' •'), findsNothing);
  expect(find.text('• '), findsNothing);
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

  test('blank difficulty and blank CEFR hide the hero line', () {
    expect(storedGrammarLessonHeroLabel('', ''), isNull);
    expect(storedGrammarLessonHeroLabel('  ', '   '), isNull);
    expect(storedGrammarLessonHeroLabel(null, null), isNull);
  });

  test('stored difficulty with blank CEFR shows only the difficulty', () {
    expect(storedGrammarLessonHeroLabel('beginner', ''), 'BEGINNER');
    expect(storedGrammarLessonHeroLabel('beginner', '  '), 'BEGINNER');
    expect(storedGrammarLessonHeroLabel('intermediate', ''), 'INTERMEDIATE');
  });

  test('blank difficulty with stored A1 shows only A1', () {
    expect(storedGrammarLessonHeroLabel('', 'A1'), 'A1');
    expect(storedGrammarLessonHeroLabel('   ', 'A1'), 'A1');
    expect(storedGrammarLessonHeroLabel(null, 'A1'), 'A1');
  });

  test('stored beginner and A1 still show both', () {
    expect(storedGrammarLessonHeroLabel('beginner', 'A1'), 'BEGINNER • A1');
  });

  test('grammar lesson source uses the stored hero label and Retry', () {
    final String source = File(_screenPath).readAsStringSync();
    expect(source, contains('storedGrammarLessonHeroLabel'));
    expect(
      source,
      isNot(contains(r"'${topic.difficulty.toUpperCase()} • ${topic.cefrLevel}'")),
    );
    expect(source, contains("'Retry'"));
    expect(source, isNot(contains("'Try again'")));
    expect(source, isNot(contains("'Try Again'")));
    expect(source, isNot(contains("?? 'beginner'")));
    expect(source, isNot(contains("?? 'BEGINNER'")));
    expect(source, isNot(contains("?? 'A1'")));
    expect(source, isNot(contains("?? 'yoruba'")));
  });

  testWidgets(
    'blank difficulty and blank CEFR hide the hero line',
    (WidgetTester tester) async {
      await _pumpLesson(tester, _topic());
      await _pumpUntil(tester, find.text('Stored explanation'));

      expect(find.text('Stored tones'), findsOneWidget);
      expect(find.text('Stored explanation'), findsOneWidget);
      _expectNoDanglingBullet();
      _expectNoInventedDifficultyOrCefr();
      expect(_explanationRequests(), isNotEmpty);
      expect(_explanationRequests().first.queryParameters['language'], 'hausa');
      expect(find.text('Try again'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored difficulty with blank CEFR shows only the difficulty',
    (WidgetTester tester) async {
      await _pumpLesson(tester, _topic(difficulty: 'beginner'));
      await _pumpUntil(tester, find.text('Stored explanation'));

      expect(find.text('BEGINNER'), findsOneWidget);
      expect(find.text('BEGINNER • '), findsNothing);
      expect(find.text('A1'), findsNothing);
      _expectNoDanglingBullet();
      await _unmount(tester);
    },
  );

  testWidgets(
    'blank difficulty with stored A1 shows only A1',
    (WidgetTester tester) async {
      await _pumpLesson(tester, _topic(cefrLevel: 'A1'));
      await _pumpUntil(tester, find.text('Stored explanation'));

      expect(find.text('A1'), findsOneWidget);
      expect(find.text(' • A1'), findsNothing);
      expect(find.text('BEGINNER'), findsNothing);
      expect(find.text('beginner'), findsNothing);
      _expectNoDanglingBullet();
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored beginner and A1 still show both',
    (WidgetTester tester) async {
      await _pumpLesson(
        tester,
        _topic(difficulty: 'beginner', cefrLevel: 'A1'),
      );
      await _pumpUntil(tester, find.text('Stored explanation'));

      expect(find.text('BEGINNER • A1'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'missing topic language still stays unlabeled and is not requested as yoruba',
    (WidgetTester tester) async {
      await _pumpLesson(tester, _topic(language: ''));
      await tester.pump(const Duration(milliseconds: 100));

      expect(_explanationRequests(), isEmpty);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Yoruba'), findsNothing);
      expect(find.text('yoruba'), findsNothing);
      expect(find.text('yo'), findsNothing);
      expect(find.text('Try again'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets('failed lesson load still shows Retry', (
    WidgetTester tester,
  ) async {
    _adapter.statusCode = 404;
    _adapter.body = '{"error":"missing"}';

    await _pumpLesson(
      tester,
      _topic(difficulty: 'beginner', cefrLevel: 'A1'),
    );
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Unavailable'), findsOneWidget);
    await _unmount(tester);
  });
}
