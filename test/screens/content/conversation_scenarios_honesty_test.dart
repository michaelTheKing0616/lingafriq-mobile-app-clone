import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/content/conversation_scenarios_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int statusCode = 200;
  String body = '{"scenarios":[]}';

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

Widget _host(Widget child) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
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

Future<void> _setLargeSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _drainExceptions(WidgetTester tester) {
  Object? exception = tester.takeException();
  while (exception != null) {
    exception = tester.takeException();
  }
}

Future<void> _flushAsync(WidgetTester tester) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  _drainExceptions(tester);
}

Future<void> _pumpUntil(
  WidgetTester tester,
  Finder finder, {
  int maxPumps = 40,
}) async {
  for (var i = 0; i < maxPumps; i++) {
    await _flushAsync(tester);
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _dispose(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  _drainExceptions(tester);
}

Map<String, dynamic> _scenario({
  required String id,
  required String title,
  Object? difficulty,
  Object? estimatedTime,
  bool includeDifficulty = true,
  bool includeEstimatedTime = true,
}) {
  return <String, dynamic>{
    'id': id,
    'title': title,
    'description': 'Stored $title description',
    if (includeDifficulty) 'difficulty': difficulty,
    if (includeEstimatedTime) 'estimatedTime': estimatedTime,
    'practiceType': 'conversation',
    'language': 'hausa',
  };
}

void _expectNoInventedDifficultyOrTime() {
  expect(find.text('BEGINNER'), findsNothing);
  expect(find.text('beginner'), findsNothing);
  expect(find.text('Beginner'), findsNothing);
  expect(find.text('6 min'), findsNothing);
  expect(find.text('0 min'), findsNothing);
}

late _RecordingAdapter _adapter;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _RecordingAdapter();
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(dio);
  });

  test('conversation scenarios source does not invent beginner or 6 min', () {
    final String source = File(
      'lib/screens/content/conversation_scenarios_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("?? 'beginner'")));
    expect(source, isNot(contains('?? "beginner"')));
    expect(source, isNot(contains('?? 6')));
    expect(source, isNot(contains("?? 'sw'")));
    expect(source, contains('storedContentLanguage'));
    expect(source, contains('lessonRetry'));
  });

  testWidgets(
    'missing, null, or blank difficulty and missing estimatedTime stay unlabeled',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      _adapter.body = jsonEncode(<String, dynamic>{
        'scenarios': <Map<String, dynamic>>[
          _scenario(
            id: 'missing-fields',
            title: 'Missing fields market',
            includeDifficulty: false,
            includeEstimatedTime: false,
          ),
          _scenario(
            id: 'null-fields',
            title: 'Null fields clinic',
            difficulty: null,
            estimatedTime: null,
          ),
          _scenario(
            id: 'blank-difficulty',
            title: 'Blank difficulty station',
            difficulty: '   ',
            includeEstimatedTime: false,
          ),
        ],
      });

      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(language: 'hausa')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Missing fields market'));

      expect(find.text('Missing fields market'), findsOneWidget);
      expect(find.text('Null fields clinic'), findsOneWidget);
      expect(find.text('Blank difficulty station'), findsOneWidget);
      _expectNoInventedDifficultyOrTime();
      expect(find.text('INTERMEDIATE'), findsNothing);
      expect(find.text('ADVANCED'), findsNothing);
      expect(find.text('Try again'), findsNothing);

      await _dispose(tester);
    },
  );

  const List<(String, String, String, int)> storedDifficulties =
      <(String, String, String, int)>[
    ('beginner', 'Stored beginner greeting', 'BEGINNER', 4),
    ('intermediate', 'Stored intermediate market', 'INTERMEDIATE', 8),
    ('advanced', 'Stored advanced debate', 'ADVANCED', 12),
    ('easy', 'Stored easy clinic', 'BEGINNER', 5),
    ('medium', 'Stored medium travel', 'INTERMEDIATE', 9),
    ('hard', 'Stored hard interview', 'ADVANCED', 15),
  ];

  for (final (String stored, String title, String label, int minutes)
      in storedDifficulties) {
    testWidgets(
      'stored $stored difficulty still displays as $label with $minutes min',
      (WidgetTester tester) async {
        await _setLargeSurface(tester);
        _adapter.body = jsonEncode(<String, dynamic>{
          'scenarios': <Map<String, dynamic>>[
            _scenario(
              id: 'stored-$stored',
              title: title,
              difficulty: stored,
              estimatedTime: minutes,
            ),
          ],
        });

        await tester.pumpWidget(
          _host(const ConversationScenariosScreen(language: 'hausa')),
        );
        await tester.pump();
        await _pumpUntil(tester, find.text(title));

        expect(find.text(title), findsOneWidget);
        expect(find.text(label), findsOneWidget);
        expect(find.text('$minutes min'), findsOneWidget);
        expect(find.text('6 min'), findsNothing);
        expect(find.text('Try again'), findsNothing);

        await _dispose(tester);
      },
    );
  }

  testWidgets(
    'stored estimatedTime including 0 still shows that stored number',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      _adapter.body = jsonEncode(<String, dynamic>{
        'scenarios': <Map<String, dynamic>>[
          _scenario(
            id: 'stored-zero',
            title: 'Stored zero minute drill',
            difficulty: 'beginner',
            estimatedTime: 0,
          ),
          _scenario(
            id: 'stored-seven',
            title: 'Stored seven minute market',
            includeDifficulty: false,
            estimatedTime: 7,
          ),
        ],
      });

      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(language: 'hausa')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Stored zero minute drill'));

      expect(find.text('Stored zero minute drill'), findsOneWidget);
      expect(find.text('Stored seven minute market'), findsOneWidget);
      expect(find.text('0 min'), findsOneWidget);
      expect(find.text('7 min'), findsOneWidget);
      expect(find.text('6 min'), findsNothing);
      expect(find.text('BEGINNER'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);

      await _dispose(tester);
    },
  );

  testWidgets('failed conversation load shows Retry', (WidgetTester tester) async {
    await _setLargeSurface(tester);
    _adapter.statusCode = 400;
    _adapter.body = '{"error":"failed"}';

    await tester.pumpWidget(
      _host(const ConversationScenariosScreen(language: 'hausa')),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsWidgets);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('BEGINNER'), findsNothing);
    expect(find.text('6 min'), findsNothing);

    await _dispose(tester);
  });

  testWidgets(
    'missing language still loads stored languageName or stays Unavailable',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(languageName: 'hausa')),
      );
      await tester.pump();
      for (var i = 0; i < 40; i++) {
        await _flushAsync(tester);
        if (_adapter.requests.any(
          (RequestOptions request) =>
              request.queryParameters['language']?.toString() == 'hausa' ||
              request.uri.queryParameters['language'] == 'hausa',
        )) {
          break;
        }
      }

      expect(
        _adapter.requests.any(
          (RequestOptions request) =>
              request.queryParameters['language']?.toString() == 'hausa' ||
              request.uri.queryParameters['language'] == 'hausa',
        ),
        isTrue,
      );
      expect(
        _adapter.requests.any(
          (RequestOptions request) =>
              request.queryParameters['language']?.toString() == 'sw' ||
              request.uri.queryParameters['language'] == 'sw',
        ),
        isFalse,
      );

      await _dispose(tester);

      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(languageName: '   ')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Unavailable'));

      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Swahili'), findsNothing);
      expect(find.text('swahili'), findsNothing);
      expect(find.text('Try again'), findsNothing);

      await _dispose(tester);
    },
  );
}
