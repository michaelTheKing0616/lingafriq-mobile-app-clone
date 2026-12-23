import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/tutor/tutor_assess_mode_screen.dart';
import 'package:lingafriq/services/localization/dynamic_localization_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _screenPath = 'lib/screens/tutor/tutor_assess_mode_screen.dart';

const List<String> _inventedLanguageLabels = <String>[
  'English',
  'english',
  'Yoruba',
  'Yorùbá',
  'yoruba',
  'yo',
  'swahili',
  'Swahili',
  'Kiswahili',
  'General',
  'Learner',
  'User',
  'pending',
  'Unknown',
];

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];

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
    final String path = '${options.path} ${options.uri.path}';
    if (path.contains('cefr-assessment')) {
      return ResponseBody.fromString(
        '{"data":{}}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{"content":"{\\"proficiencyLevel\\":\\"B1\\",\\"strengths\\":[],\\"weaknesses\\":[],\\"recommendations\\":[],\\"dimensions\\":{},\\"nextSteps\\":[]}"}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

late _RecordingAdapter _adapter;

void _expectUnlabeled(Object? language) {
  expect(language, anyOf(isNull, isEmpty));
  expect(language, isNot('A1'));
  expect(language, isNot('pending'));
  expect(language, isNot('0'));
  expect(language, isNot('Classroom'));
  expect(language, isNot('Community classroom'));
  expect(language, isNot('General'));
  expect(language, isNot('Learner'));
  expect(language, isNot('User'));
  expect(language, isNot('Yoruba'));
  expect(language, isNot('yo'));
  expect(language, isNot('English'));
  expect(language, isNot('en'));
  expect(language, isNot('swahili'));
  expect(language, isNot('Participant'));
  expect(language, isNot('Unknown'));
}

void _expectNoInventedLanguage() {
  for (final String label in _inventedLanguageLabels) {
    expect(find.text(label), findsNothing);
  }
}

Map<String, dynamic> _requestData({String? sourceLanguage}) {
  return tutorAssessCompletionRequestData(
    messages: <Map<String, String>>[
      <String, String>{'role': 'user', 'content': 'assess'},
    ],
    language: 'hausa',
    languageCode: 'ha',
    sourceLanguage: sourceLanguage,
  );
}

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(1600, 2400),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        );
      },
    ),
  );
}

Future<void> _pumpScreen(WidgetTester tester, Widget screen) async {
  tester.view.physicalSize = const Size(1600, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.binding.setSurfaceSize(const Size(1600, 2400));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(_host(screen));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) {
      return;
    }
  }
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
}

Map<String, dynamic>? _completionPayload() {
  for (final RequestOptions request in _adapter.requests) {
    final String path = '${request.path} ${request.uri.path}';
    if (!path.contains('/api/ai/chat/completion')) {
      continue;
    }
    final Object? data = request.data;
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    if (data is String) {
      return jsonDecode(data) as Map<String, dynamic>;
    }
  }
  return null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _RecordingAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
  });

  test('tutor assess source does not invent yoruba or english defaults', () {
    final String source = File(_screenPath).readAsStringSync();

    expect(source, isNot(contains('AppLanguage.yoruba')));
    expect(source, isNot(contains('AppLanguage.english')));
    expect(source, isNot(contains("?? 'yoruba'")));
    expect(source, isNot(contains("?? 'Yoruba'")));
    expect(source, isNot(contains("?? 'en'")));
    expect(source, isNot(contains("?? 'english'")));
    expect(source, isNot(contains("'sourceLanguage': 'en'")));
    expect(source, contains('storedTutorAssessLanguage'));
    expect(source, contains('storedTutorAssessSourceLanguage'));
    expect(source, contains('NamedRouteStoredLanguageGate'));
    expect(source, contains('resolveNamedRouteStoredLearnerLanguage'));
    expect(source, contains('honestLearnerLanguage'));
    expect(source, contains('lessonRetry'));
    expect(source, isNot(contains("'Try again'")));
    expect(source, isNot(contains("'Try Again'")));
  });

  test('missing, blank, or unknown stored language stays unlabeled', () {
    expect(storedTutorAssessLanguage(null), isNull);
    expect(storedTutorAssessLanguage(''), isNull);
    expect(storedTutorAssessLanguage('   '), isNull);
    expect(storedTutorAssessLanguage('klingon'), isNull);
    _expectUnlabeled(storedTutorAssessSourceLanguage(null));
    _expectUnlabeled(storedTutorAssessSourceLanguage(''));
    _expectUnlabeled(storedTutorAssessSourceLanguage('   '));
  });

  test('stored yoruba, yo, hausa, or english language is kept', () {
    expect(storedTutorAssessLanguage('yoruba'), AppLanguage.yoruba);
    expect(storedTutorAssessLanguage('yo'), AppLanguage.yoruba);
    expect(storedTutorAssessLanguage('hausa'), AppLanguage.hausa);
    expect(storedTutorAssessLanguage('english'), AppLanguage.english);
    expect(storedTutorAssessSourceLanguage('english'), 'english');
    expect(storedTutorAssessSourceLanguage('en'), 'en');
  });

  test('missing source language is omitted and is not sent as en', () {
    final Map<String, dynamic> missing = _requestData();
    expect(missing.containsKey('sourceLanguage'), isFalse);
    expect(missing['sourceLanguage'], isNot('en'));
    expect(missing['sourceLanguage'], isNot('english'));

    final Map<String, dynamic> blank = _requestData(sourceLanguage: '   ');
    expect(blank.containsKey('sourceLanguage'), isFalse);
    expect(blank['sourceLanguage'], isNot('en'));
  });

  test('stored english or en source language is sent', () {
    expect(
      _requestData(sourceLanguage: 'english')['sourceLanguage'],
      'english',
    );
    expect(_requestData(sourceLanguage: 'en')['sourceLanguage'], 'en');
  });

  test('missing known CEFR stays omitted when source language is missing', () {
    final Map<String, dynamic> request = _requestData();
    expect(request.containsKey('cefr'), isFalse);
    expect(request['cefr'], isNot('A1'));
  });

  testWidgets(
    'missing language stays Unavailable and is not assessed as Yoruba',
    (WidgetTester tester) async {
      await _pumpScreen(tester, const TutorAssessModeScreen());
      await _pumpUntil(tester, find.text('Unavailable'));

      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Start Assessment'), findsNothing);
      expect(find.text('Try again'), findsNothing);
      _expectNoInventedLanguage();
      expect(_completionPayload(), isNull);
      await _unmount(tester);
    },
  );

  testWidgets('blank constructor language stays Unavailable', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(tester, const TutorAssessModeScreen(language: '  '));
    await _pumpUntil(tester, find.text('Unavailable'));

    expect(find.text('Unavailable'), findsOneWidget);
    _expectNoInventedLanguage();
    await _unmount(tester);
  });

  testWidgets('stored hausa learner language is used for assess', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'hausa',
    });
    await _pumpScreen(tester, const TutorAssessModeScreen());
    await _pumpUntil(tester, find.text('Hausa'));

    expect(find.text('Hausa'), findsOneWidget);
    expect(find.text('Yorùbá'), findsNothing);
    expect(find.text('Yoruba'), findsNothing);
    expect(find.text('English'), findsNothing);
    expect(find.text('Unavailable'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('stored yoruba learner language is used for assess', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yoruba',
    });
    await _pumpScreen(tester, const TutorAssessModeScreen());
    await _pumpUntil(tester, find.text('Yorùbá'));

    expect(find.text('Yorùbá'), findsOneWidget);
    expect(find.text('English'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('stored yo learner language is used for assess', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'yo',
    });
    await _pumpScreen(tester, const TutorAssessModeScreen());
    await _pumpUntil(tester, find.text('Yorùbá'));

    expect(find.text('Yorùbá'), findsOneWidget);
    expect(find.text('yo'), findsNothing);
    expect(find.text('English'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('stored english learner language is used for assess', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'learning_language': 'english',
    });
    await _pumpScreen(tester, const TutorAssessModeScreen());
    await _pumpUntil(tester, find.text('English'));

    expect(find.text('English'), findsOneWidget);
    expect(find.text('Yorùbá'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('failed stored language load shows Retry', (
    WidgetTester tester,
  ) async {
    var loads = 0;
    await _pumpScreen(
      tester,
      TutorAssessModeScreen(
        loadStoredLanguage: () async {
          loads += 1;
          if (loads == 1) {
            throw StateError('language load failed');
          }
          return 'hausa';
        },
      ),
    );
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Hausa'), findsNothing);
    _expectNoInventedLanguage();

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    await _pumpUntil(tester, find.text('Hausa'));
    expect(loads, 2);
    expect(find.text('Hausa'), findsOneWidget);
    expect(find.text('Yorùbá'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('failed stored source language load shows Retry', (
    WidgetTester tester,
  ) async {
    var loads = 0;
    await _pumpScreen(
      tester,
      TutorAssessModeScreen(
        language: 'hausa',
        loadStoredSourceLanguage: () async {
          loads += 1;
          if (loads == 1) {
            throw StateError('source language load failed');
          }
          return 'en';
        },
      ),
    );
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Start Assessment'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    await tester.pump();
    await _pumpUntil(tester, find.text('Hausa'));
    expect(loads, 2);
    expect(find.text('Hausa'), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('missing source language is omitted from the assess request', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(tester, const TutorAssessModeScreen(language: 'hausa'));
    await _pumpUntil(tester, find.text('Start Assessment'));

    await tester.tap(find.text('Start Assessment'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await _pumpUntil(tester, find.text('Your Results'));
    await tester.pump(const Duration(milliseconds: 400));

    final Map<String, dynamic>? payload = _completionPayload();
    expect(payload, isNotNull);
    expect(payload!.containsKey('sourceLanguage'), isFalse);
    expect(payload['sourceLanguage'], isNot('en'));
    expect(payload.containsKey('cefr'), isFalse);
    await _unmount(tester);
  });

  testWidgets('stored english source language is sent on the assess request', (
    WidgetTester tester,
  ) async {
    await _pumpScreen(
      tester,
      const TutorAssessModeScreen(language: 'hausa', sourceLanguage: 'en'),
    );
    await _pumpUntil(tester, find.text('Start Assessment'));

    await tester.tap(find.text('Start Assessment'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await _pumpUntil(tester, find.text('Your Results'));
    await tester.pump(const Duration(milliseconds: 400));

    final Map<String, dynamic>? payload = _completionPayload();
    expect(payload, isNotNull);
    expect(payload!['sourceLanguage'], 'en');
    await _unmount(tester);
  });

  testWidgets(
    'stored proficiency_language en is sent as the assess source language',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'learning_language': 'hausa',
        'proficiency_language': 'en',
      });
      await _pumpScreen(tester, const TutorAssessModeScreen());
      await _pumpUntil(tester, find.text('Start Assessment'));

      await tester.tap(find.text('Start Assessment'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await _pumpUntil(tester, find.text('Your Results'));
      await tester.pump(const Duration(milliseconds: 400));

      final Map<String, dynamic>? payload = _completionPayload();
      expect(payload, isNotNull);
      expect(payload!['sourceLanguage'], 'en');
      await _unmount(tester);
    },
  );
}
