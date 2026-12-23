import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/grammar_progress_provider.dart';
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

void _expectUnlabeledMastery(double? masteryPercentage) {
  expect(masteryPercentage, isNull);
  expect(masteryPercentage, isNot(0));
}

Finder _topicCardSemantics(String label) {
  return find.byWidgetPredicate(
    (widget) => widget is Semantics && widget.properties.label == label,
  );
}

void _expectNoInventedZeroMastery() {
  expect(find.text('0% mastered'), findsNothing);
  expect(find.text('0%'), findsNothing);
  expect(find.textContaining('0 percent mastered'), findsNothing);
  expect(
    find.byWidgetPredicate(
      (widget) =>
          widget is Semantics &&
          (widget.properties.label ?? '').contains('0 percent mastered'),
    ),
    findsNothing,
  );
  expect(find.text('Try again'), findsNothing);
}

void _expectExistingGrammarHubHonesty() {
  expect(find.text('yoruba'), findsNothing);
  expect(find.text('Yoruba'), findsNothing);
  expect(find.text('yo'), findsNothing);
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

Map<String, Object> _storedProgress(Map<String, dynamic> progress) {
  return <String, Object>{
    'grammar_progress': jsonEncode(progress),
  };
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

  test('missing, null, or omitted mastery fields stay unlabeled', () {
    expect(storedGrammarMasteryPercentage(null), isNull);
    expect(storedGrammarExercisesCompleted(null), isNull);
    expect(storedGrammarAverageScore(null), isNull);
    expect(storedGrammarHubMasteryPercentage(null), isNull);
    expect(storedGrammarHubMasteryLabel(null), isNull);

    final missing = GrammarMastery.fromJson(<String, dynamic>{
      'topicId': 'missing-mastery',
    });
    _expectUnlabeledMastery(missing.masteryPercentage);
    expect(missing.exercisesCompleted, isNull);
    expect(missing.averageScore, isNull);

    final nullFields = GrammarMastery.fromJson(<String, dynamic>{
      'topicId': 'null-mastery',
      'masteryPercentage': null,
      'exercisesCompleted': null,
      'averageScore': null,
    });
    _expectUnlabeledMastery(nullFields.masteryPercentage);
    expect(nullFields.exercisesCompleted, isNull);
    expect(nullFields.averageScore, isNull);
    expect(storedGrammarHubMasteryLabel(nullFields.masteryPercentage), isNull);
  });

  test('stored 0 and stored positive mastery still keep those values', () {
    expect(storedGrammarMasteryPercentage(0), 0);
    expect(storedGrammarMasteryPercentage(0.0), 0);
    expect(storedGrammarMasteryPercentage(75), 75);
    expect(storedGrammarExercisesCompleted(0), 0);
    expect(storedGrammarAverageScore(0), 0);
    expect(storedGrammarHubMasteryLabel(0), '0% mastered');
    expect(storedGrammarHubMasteryLabel(75), '75% mastered');

    final storedZero = GrammarMastery.fromJson(<String, dynamic>{
      'topicId': 'zero-mastery',
      'masteryPercentage': 0,
      'exercisesCompleted': 0,
      'averageScore': 0,
    });
    expect(storedZero.masteryPercentage, 0);
    expect(storedZero.exercisesCompleted, 0);
    expect(storedZero.averageScore, 0);
    expect(storedGrammarHubMasteryPercentage(storedZero), 0);
    expect(storedGrammarHubMasteryLabel(storedZero.masteryPercentage), '0% mastered');

    final storedPositive = GrammarMastery.fromJson(<String, dynamic>{
      'topicId': 'positive-mastery',
      'masteryPercentage': 75.4,
      'exercisesCompleted': 12,
      'averageScore': 80,
    });
    expect(storedPositive.masteryPercentage, 75.4);
    expect(storedPositive.exercisesCompleted, 12);
    expect(storedPositive.averageScore, 80);
    expect(
      storedGrammarHubMasteryLabel(storedPositive.masteryPercentage),
      '75% mastered',
    );
  });

  test('grammar hub and progress sources do not invent 0 mastery defaults', () {
    final hubSource = File(
      'lib/screens/grammar/grammar_hub_screen.dart',
    ).readAsStringSync();
    final progressSource = File(
      'lib/providers/grammar_progress_provider.dart',
    ).readAsStringSync();

    expect(hubSource, isNot(contains('masteryPercentage: 0')));
    expect(hubSource, isNot(contains("?? GrammarMastery")));
    expect(progressSource, isNot(contains("masteryPercentage'] ?? 0")));
    expect(progressSource, isNot(contains("exercisesCompleted'] ?? 0")));
    expect(progressSource, isNot(contains("averageScore'] ?? 0")));
    expect(hubSource, contains('lessonRetry'));
    expect(hubSource, isNot(contains("'Try again'")));
    expect(hubSource, isNot(contains("?? 'yoruba'")));
    expect(hubSource, isNot(contains("?? 'beginner'")));
    expect(hubSource, isNot(contains("?? 'A1'")));
  });

  test('missing topic language, difficulty, and CEFR still stay unlabeled', () {
    final topic = GrammarTopic.fromJson(<String, dynamic>{
      '_id': 'missing-fields',
      'title': 'Stored topic',
    });
    expect(topic.language, isEmpty);
    expect(topic.difficulty, isEmpty);
    expect(topic.cefrLevel, isEmpty);
    expect(topic.language, isNot('yoruba'));
    expect(topic.difficulty, isNot('beginner'));
    expect(topic.cefrLevel, isNot('A1'));
  });

  testWidgets(
    'hub with missing progress stays unlabeled and is not shown as 0% mastered',
    (WidgetTester tester) async {
      _adapter.body = _topicsBody(<Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'topic-missing-mastery',
          'title': 'Unlabeled mastery topic',
        },
      ]);

      await _pumpHub(tester);
      await _pumpUntil(tester, find.text('Unlabeled mastery topic'));

      expect(find.text('Unlabeled mastery topic'), findsOneWidget);
      _expectNoInventedZeroMastery();
      _expectExistingGrammarHubHonesty();
      expect(
        _topicCardSemantics(
          'Grammar topic: Unlabeled mastery topic. Tap to open.',
        ),
        findsOneWidget,
      );
      expect(
        _topicCardSemantics(
          'Grammar topic: Unlabeled mastery topic. 0 percent mastered. Tap to open.',
        ),
        findsNothing,
      );
      await _unmount(tester);
    },
  );

  testWidgets(
    'hub with stored progress missing mastery fields stays unlabeled',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(
        _storedProgress(<String, dynamic>{
          'topic-null-mastery': <String, dynamic>{
            'topicId': 'topic-null-mastery',
            'masteryPercentage': null,
            'exercisesCompleted': null,
            'averageScore': null,
          },
        }),
      );
      _adapter.body = _topicsBody(<Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'topic-null-mastery',
          'title': 'Null mastery topic',
        },
      ]);

      await _pumpHub(tester);
      await _pumpUntil(tester, find.text('Null mastery topic'));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Null mastery topic'), findsOneWidget);
      _expectNoInventedZeroMastery();
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored 0 mastery still shows 0% mastered',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(
        _storedProgress(<String, dynamic>{
          'topic-zero-mastery': <String, dynamic>{
            'topicId': 'topic-zero-mastery',
            'masteryPercentage': 0,
            'exercisesCompleted': 0,
            'averageScore': 0,
          },
        }),
      );
      _adapter.body = _topicsBody(<Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'topic-zero-mastery',
          'title': 'Stored zero topic',
        },
      ]);

      await _pumpHub(tester);
      await _pumpUntil(tester, find.text('0% mastered'));

      expect(find.text('Stored zero topic'), findsOneWidget);
      expect(find.text('0% mastered'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
      expect(
        _topicCardSemantics(
          'Grammar topic: Stored zero topic. 0 percent mastered. Tap to open.',
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsNothing);
      await _unmount(tester);
    },
  );

  testWidgets(
    'stored positive mastery still shows that percent',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(
        _storedProgress(<String, dynamic>{
          'topic-positive-mastery': <String, dynamic>{
            'topicId': 'topic-positive-mastery',
            'masteryPercentage': 75,
            'exercisesCompleted': 8,
            'averageScore': 75,
          },
        }),
      );
      _adapter.body = _topicsBody(<Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'topic-positive-mastery',
          'title': 'Stored positive topic',
        },
      ]);

      await _pumpHub(tester);
      await _pumpUntil(tester, find.text('75% mastered'));

      expect(find.text('Stored positive topic'), findsOneWidget);
      expect(find.text('75% mastered'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);
      expect(find.text('0% mastered'), findsNothing);
      expect(
        _topicCardSemantics(
          'Grammar topic: Stored positive topic. 75 percent mastered. Tap to open.',
        ),
        findsOneWidget,
      );
      expect(find.text('Try again'), findsNothing);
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

    _adapter.statusCode = 200;
    _adapter.body = _topicsBody(<Map<String, dynamic>>[
      <String, dynamic>{
        '_id': 'topic-1',
        'title': 'Stored tones',
      },
    ]);

    await tester.tap(find.text('Retry').last);
    await _pumpUntil(tester, find.text('Stored tones'));

    expect(_topicRequests().length, greaterThan(firstCount));
    expect(find.text('Stored tones'), findsOneWidget);
    _expectNoInventedZeroMastery();
    expect(find.text('Try again'), findsNothing);
    await _unmount(tester);
  });
}
