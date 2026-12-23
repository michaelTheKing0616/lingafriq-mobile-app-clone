import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/grammar/grammar_hub_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _HonestyAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  String body = '[]';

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

Future<void> _pumpHub(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(const GrammarHubScreen()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  tester.takeException();
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 80,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    tester.takeException();
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  tester.takeException();
}

void _expectUnlabeledDifficulty(String difficulty) {
  expect(difficulty, isEmpty);
  expect(difficulty, isNot('beginner'));
  expect(difficulty, isNot('Beginner'));
}

void _expectUnlabeledCefr(String cefrLevel) {
  expect(cefrLevel, isEmpty);
  expect(cefrLevel, isNot('A1'));
}

void _expectNoInventedBeginnerLabels() {
  expect(find.text('beginner'), findsNothing);
  expect(find.text('Beginner'), findsNothing);
  expect(find.text('BEGINNER'), findsNothing);
}

List<RequestOptions> _topicRequests() {
  return _adapter.requests
      .where((request) => request.uri.path.contains('/api/grammar/topics'))
      .toList();
}

String _topicsBody(List<Map<String, dynamic>> topics) {
  return jsonEncode(topics);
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

  test('missing, null, or blank topic difficulty stays unlabeled', () {
    expect(storedGrammarTopicDifficulty(null), isEmpty);
    expect(storedGrammarTopicDifficulty(''), isEmpty);
    expect(storedGrammarTopicDifficulty('   '), isEmpty);

    _expectUnlabeledDifficulty(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'missing-difficulty',
        'title': 'Stored topic',
      }).difficulty,
    );
    _expectUnlabeledDifficulty(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'null-difficulty',
        'title': 'Stored topic',
        'difficulty': null,
      }).difficulty,
    );
    _expectUnlabeledDifficulty(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'blank-difficulty',
        'title': 'Stored topic',
        'difficulty': '   ',
      }).difficulty,
    );
  });

  test('missing, null, or blank topic CEFR or level stays unlabeled', () {
    expect(storedGrammarTopicCefrLevel(null), isEmpty);
    expect(storedGrammarTopicCefrLevel(''), isEmpty);
    expect(storedGrammarTopicCefrLevel('   '), isEmpty);

    _expectUnlabeledCefr(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'missing-cefr',
        'title': 'Stored topic',
      }).cefrLevel,
    );
    _expectUnlabeledCefr(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'null-cefr',
        'title': 'Stored topic',
        'cefrLevel': null,
        'level': null,
      }).cefrLevel,
    );
    _expectUnlabeledCefr(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'blank-cefr',
        'title': 'Stored topic',
        'cefrLevel': '   ',
        'level': '  ',
      }).cefrLevel,
    );
  });

  test('stored beginner, intermediate, advanced, and CEFR values still display',
      () {
    expect(storedGrammarTopicDifficulty('beginner'), 'beginner');
    expect(storedGrammarTopicDifficulty('intermediate'), 'intermediate');
    expect(storedGrammarTopicDifficulty('advanced'), 'advanced');
    expect(storedGrammarTopicCefrLevel('A1'), 'A1');
    expect(storedGrammarTopicCefrLevel('A2'), 'A2');
    expect(storedGrammarTopicCefrLevel('B1'), 'B1');
    expect(storedGrammarTopicCefrLevel('B2'), 'B2');
    expect(storedGrammarTopicCefrLevel('C1'), 'C1');
    expect(storedGrammarTopicCefrLevel('C2'), 'C2');

    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'beginner-topic',
        'title': 'Stored topic',
        'difficulty': 'beginner',
        'cefrLevel': 'A1',
      }).difficulty,
      'beginner',
    );
    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'beginner-topic',
        'title': 'Stored topic',
        'difficulty': 'beginner',
        'cefrLevel': 'A1',
      }).cefrLevel,
      'A1',
    );
    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'level-fallback',
        'title': 'Stored topic',
        'level': 'B1',
      }).cefrLevel,
      'B1',
    );
    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'advanced-topic',
        'title': 'Stored topic',
        'difficulty': 'advanced',
        'cefrLevel': 'C2',
      }).difficulty,
      'advanced',
    );
  });

  test('grammar hub source does not invent beginner or A1 defaults', () {
    final source = File(
      'lib/screens/grammar/grammar_hub_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("?? 'beginner'")));
    expect(source, isNot(contains('?? "beginner"')));
    expect(source, isNot(contains("?? 'A1'")));
    expect(source, isNot(contains('?? "A1"')));
    expect(source, isNot(contains("useState<String?>('A1')")));
    expect(source, isNot(contains('useState<String?>("A1")')));
  });

  test('missing topic language still stays unlabeled', () {
    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'missing-language',
        'title': 'Stored topic',
      }).language,
      isEmpty,
    );
    expect(
      GrammarTopic.fromJson(<String, dynamic>{
        '_id': 'hausa-topic',
        'title': 'Stored topic',
        'language': 'hausa',
      }).language,
      'hausa',
    );
  });

  testWidgets(
    'hub with missing selected level does not request topics as A1',
    (WidgetTester tester) async {
      _adapter.body = _topicsBody(<Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'topic-1',
          'title': 'Stored tones',
        },
      ]);

      await _pumpHub(tester);
      await _pumpUntil(tester, find.text('Stored tones'));

      expect(find.text('Stored tones'), findsOneWidget);
      _expectNoInventedBeginnerLabels();
      expect(_topicRequests(), isNotEmpty);
      expect(_topicRequests().first.queryParameters['level'], isNull);
      expect(find.text('Try again'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'hub with missing topic difficulty and CEFR stays unlabeled',
    (WidgetTester tester) async {
      _adapter.body = _topicsBody(<Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'topic-blank',
          'title': 'Unlabeled topic',
          'difficulty': '   ',
          'cefrLevel': '',
          'level': '  ',
        },
      ]);

      await _pumpHub(tester);
      await _pumpUntil(tester, find.text('Unlabeled topic'));

      expect(find.text('Unlabeled topic'), findsOneWidget);
      _expectNoInventedBeginnerLabels();
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored beginner difficulty still displays on the hub',
    (WidgetTester tester) async {
      _adapter.body = _topicsBody(<Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'topic-beginner',
          'title': 'Stored beginner topic',
          'difficulty': 'beginner',
          'cefrLevel': 'A1',
        },
      ]);

      await _pumpHub(tester);
      await _pumpUntil(tester, find.text('Stored beginner topic'));

      expect(find.text('Stored beginner topic'), findsOneWidget);
      expect(find.text('BEGINNER'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets(
    'explicit A1 chip selection loads that selected level',
    (WidgetTester tester) async {
      _adapter.body = _topicsBody(<Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'topic-1',
          'title': 'Stored tones',
          'difficulty': 'intermediate',
          'cefrLevel': 'A2',
        },
      ]);

      await _pumpHub(tester);
      await _pumpUntil(tester, find.text('Stored tones'));
      expect(_topicRequests().first.queryParameters['level'], isNull);

      await tester.tap(find.text('A1'));
      await tester.pump();
      await _pumpUntil(tester, find.text('Stored tones'));

      expect(_topicRequests().length, greaterThan(1));
      expect(_topicRequests().last.queryParameters['level'], 'A1');
      expect(find.text('INTERMEDIATE'), findsOneWidget);
      await _unmount(tester);
    },
  );

  testWidgets('failed grammar hub load shows Retry and reruns the load', (
    WidgetTester tester,
  ) async {
    _adapter.statusCode = 500;
    _adapter.body = '{"error":"missing"}';

    await _pumpHub(tester);
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsWidgets);
    expect(find.text('Try again'), findsNothing);
    final firstCount = _topicRequests().length;
    expect(firstCount, greaterThan(0));
    expect(_topicRequests().first.queryParameters['level'], isNull);

    _adapter.statusCode = 200;
    _adapter.body = _topicsBody(<Map<String, dynamic>>[
      <String, dynamic>{
        '_id': 'topic-1',
        'title': 'Stored tones',
        'difficulty': 'beginner',
        'cefrLevel': 'A1',
      },
    ]);

    await tester.tap(find.text('Retry').last);
    await _pumpUntil(tester, find.text('Stored tones'));

    expect(_topicRequests().length, greaterThan(firstCount));
    expect(find.text('Stored tones'), findsOneWidget);
    expect(find.text('BEGINNER'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    await _unmount(tester);
  });
}
