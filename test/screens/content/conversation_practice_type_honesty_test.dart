import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/ai_chat_provider_groq.dart';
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

class _RouteCapture extends NavigatorObserver {
  final List<Route<dynamic>> pushed = <Route<dynamic>>[];

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    pushed.add(route);
  }
}

Widget _host(Widget child, {NavigatorObserver? observer}) {
  return ProviderScope(
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorObservers: observer == null
              ? const <NavigatorObserver>[]
              : <NavigatorObserver>[observer],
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
  Object? practiceType,
  bool includePracticeType = true,
}) {
  return <String, dynamic>{
    'id': id,
    'title': title,
    'description': 'Stored $title description',
    'difficulty': 'beginner',
    'estimatedTime': 4,
    if (includePracticeType) 'practiceType': practiceType,
    'language': 'hausa',
  };
}

void _expectNoInventedRoleplayChip() {
  expect(find.text('ROLEPLAY'), findsNothing);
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
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.llfbandit.record/messages'),
      (MethodCall call) async => null,
    );
  });

  test('conversation scenarios source does not default missing practiceType to roleplay', () {
    final String source = File(
      'lib/screens/content/conversation_scenarios_screen.dart',
    ).readAsStringSync();
    expect(source, isNot(contains("this.practiceType = 'roleplay'")));
    expect(source, isNot(contains('this.practiceType = "roleplay"')));
    expect(source, isNot(contains("return 'roleplay';\n  }")));
    expect(source, contains('storedContentLanguage'));
  });

  testWidgets(
    'missing, null, or blank practiceType stays unlabeled',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      _adapter.body = jsonEncode(<String, dynamic>{
        'scenarios': <Map<String, dynamic>>[
          _scenario(
            id: 'missing-type',
            title: 'Missing type market',
            includePracticeType: false,
          ),
          _scenario(
            id: 'null-type',
            title: 'Null type clinic',
            practiceType: null,
          ),
          _scenario(
            id: 'blank-type',
            title: 'Blank type station',
            practiceType: '   ',
          ),
        ],
      });

      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(language: 'hausa')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Missing type market'));

      expect(find.text('Missing type market'), findsOneWidget);
      expect(find.text('Null type clinic'), findsOneWidget);
      expect(find.text('Blank type station'), findsOneWidget);
      _expectNoInventedRoleplayChip();
      expect(find.text('CONVERSATION'), findsNothing);
      expect(find.text('DEBATE'), findsNothing);
      expect(find.text('PHOTO'), findsNothing);
      expect(find.text('BEGINNER'), findsNWidgets(3));
      expect(find.text('4 min'), findsNWidgets(3));

      await _dispose(tester);
    },
  );

  testWidgets(
    'stored roleplay still displays ROLEPLAY',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      _adapter.body = jsonEncode(<String, dynamic>{
        'scenarios': <Map<String, dynamic>>[
          _scenario(
            id: 'stored-roleplay',
            title: 'Stored roleplay market',
            practiceType: 'roleplay',
          ),
        ],
      });

      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(language: 'hausa')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Stored roleplay market'));

      expect(find.text('Stored roleplay market'), findsOneWidget);
      expect(find.text('ROLEPLAY'), findsOneWidget);
      expect(find.text('BEGINNER'), findsOneWidget);
      expect(find.text('4 min'), findsOneWidget);

      await _dispose(tester);
    },
  );

  testWidgets(
    'stored debate still displays DEBATE',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      _adapter.body = jsonEncode(<String, dynamic>{
        'scenarios': <Map<String, dynamic>>[
          _scenario(
            id: 'stored-debate',
            title: 'Stored debate interview',
            practiceType: 'debate',
          ),
        ],
      });

      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(language: 'hausa')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Stored debate interview'));

      expect(find.text('Stored debate interview'), findsOneWidget);
      expect(find.text('DEBATE'), findsOneWidget);
      _expectNoInventedRoleplayChip();

      await _dispose(tester);
    },
  );

  testWidgets(
    'stored conversation and photo still display those stored types',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      _adapter.body = jsonEncode(<String, dynamic>{
        'scenarios': <Map<String, dynamic>>[
          _scenario(
            id: 'stored-conversation',
            title: 'Stored conversation greeting',
            practiceType: 'conversation',
          ),
          _scenario(
            id: 'stored-photo',
            title: 'Stored photo market',
            practiceType: 'photo',
          ),
        ],
      });

      await tester.pumpWidget(
        _host(const ConversationScenariosScreen(language: 'hausa')),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Stored conversation greeting'));

      expect(find.text('Stored conversation greeting'), findsOneWidget);
      expect(find.text('Stored photo market'), findsOneWidget);
      expect(find.text('CONVERSATION'), findsOneWidget);
      expect(find.text('PHOTO'), findsOneWidget);
      _expectNoInventedRoleplayChip();

      await _dispose(tester);
    },
  );

  testWidgets(
    'opening a missing practiceType scenario does not start roleplay mode',
    (WidgetTester tester) async {
      await _setLargeSurface(tester);
      final _RouteCapture observer = _RouteCapture();
      _adapter.body = jsonEncode(<String, dynamic>{
        'scenarios': <Map<String, dynamic>>[
          _scenario(
            id: 'unlabeled-open',
            title: 'Unlabeled open market',
            includePracticeType: false,
          ),
        ],
      });

      await tester.pumpWidget(
        _host(
          const ConversationScenariosScreen(language: 'hausa'),
          observer: observer,
        ),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Unlabeled open market'));

      expect(find.text('Unlabeled open market'), findsOneWidget);
      _expectNoInventedRoleplayChip();

      await tester.tap(find.text('Unlabeled open market'));
      await tester.pump();
      for (var i = 0; i < 40; i++) {
        await _flushAsync(tester);
        _drainExceptions(tester);
        if (observer.pushed.any((Route<dynamic> route) {
          final Object? arguments = route.settings.arguments;
          return arguments is Map && arguments['scenarioType'] == 'conversation_scenario';
        })) {
          break;
        }
      }
      _drainExceptions(tester);

      final Iterable<Map<dynamic, dynamic>> scenarioRoutes = observer.pushed
          .map((Route<dynamic> route) => route.settings.arguments)
          .whereType<Map<dynamic, dynamic>>()
          .where(
            (Map<dynamic, dynamic> arguments) =>
                arguments['scenarioType'] == 'conversation_scenario',
          );
      expect(scenarioRoutes, isNotEmpty);
      for (final Map<dynamic, dynamic> arguments in scenarioRoutes) {
        expect(arguments['mode'], PolieMode.conversation.name);
        expect(arguments['mode'], isNot(PolieMode.roleplay.name));
        expect(arguments['practiceType'], isNull);
      }

      await _dispose(tester);
    },
  );
}
