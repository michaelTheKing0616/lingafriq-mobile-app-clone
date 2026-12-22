import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/gamification/classroom_dashboard_screen.dart';

class _DashboardAdapter implements HttpClientAdapter {
  _DashboardAdapter({
    required this.statusCode,
    required this.body,
  });

  int statusCode;
  String body;
  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final String path = '${options.path} ${options.uri.path}';
    if (path.contains('/voice-messages')) {
      return ResponseBody.fromString(
        '{"error":"voice-messages must not be requested"}',
        500,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (path.contains('/teacher/dashboard')) {
      return ResponseBody.fromString(
        body,
        statusCode,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{"ok":false}',
      404,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Widget _host(Widget home, {Dio? dio}) {
  return ProviderScope(
    overrides: [
      if (dio != null) client.overrideWithValue(dio),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (BuildContext context, Widget? routed) {
        final MediaQueryData data = MediaQuery.of(context);
        return MediaQuery(
          data: data.copyWith(disableAnimations: true),
          child: routed ?? const SizedBox.shrink(),
        );
      },
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 2400)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => home,
        ),
      ),
    ),
  );
}

Future<void> _setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpUntil(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 40; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (finder.evaluate().isNotEmpty) return;
  }
}

Future<void> _disposeScreen(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(milliseconds: 50));
}

bool _requestedVoiceMessages(_DashboardAdapter adapter) {
  return adapter.requests.any((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains('/voice-messages') ||
        path.contains('/api/villages/') && path.contains('voice-messages');
  });
}

void _expectNoInventedDashboardCopy() {
  expect(find.text('Learner'), findsNothing);
  expect(find.text('Unknown'), findsNothing);
  expect(find.text('A1'), findsNothing);
  expect(find.text('Assignment'), findsNothing);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('teacher view shows stored roster names and stored metrics', (
    tester,
  ) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        ClassroomDashboardScreen(
          tribeId: 'tribe-9',
          tribeName: 'Ada class',
          languageTag: 'yo',
          isTeacher: true,
          dashboardLoad: () async => <String, dynamic>{
            'classroom': <Map<String, dynamic>>[
              <String, dynamic>{
                'username': 'Kojo Mensah',
                'globalId': 'kojo.m',
                'summary': <String, dynamic>{
                  'totalMinutes': 18,
                  'totalSessions': 4,
                },
                'languages': <Map<String, dynamic>>[
                  <String, dynamic>{'language': 'Yoruba', 'level': 'B1'},
                ],
              },
            ],
            'aggregate': <String, dynamic>{
              'totalMinutes': 18,
              'totalSessions': 4,
              'classSize': 1,
              'languagesStudied': <String>['Yoruba'],
            },
            'analytics': <String, dynamic>{
              'recentAssignments': <Map<String, dynamic>>[
                <String, dynamic>{
                  'title': 'Market greetings',
                  'completionRate': 50,
                  'submittedCount': 1,
                  'classSize': 2,
                },
              ],
            },
          },
        ),
      ),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Kojo Mensah'));

    expect(find.text('Kojo Mensah'), findsOneWidget);
    expect(find.text('@kojo.m'), findsOneWidget);
    expect(find.text('18 min'), findsOneWidget);
    expect(find.text('4 sessions'), findsOneWidget);
    expect(find.text('Yoruba • B1'), findsOneWidget);
    expect(find.text('18'), findsWidgets);
    expect(find.text('4'), findsWidgets);
    expect(find.text('1'), findsWidgets);
    expect(find.text('Market greetings — 50% (1/2)'), findsOneWidget);
    _expectNoInventedDashboardCopy();
    expect(find.byKey(ClassroomDashboardScreen.deniedKey), findsNothing);
    await _disposeScreen(tester);
  });

  testWidgets('nameless members stay hidden and are not labeled Learner', (
    tester,
  ) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        ClassroomDashboardScreen(
          tribeId: 'tribe-9',
          tribeName: 'Ada class',
          languageTag: 'yo',
          isTeacher: true,
          dashboardLoad: () async => <String, dynamic>{
            'classroom': <Map<String, dynamic>>[
              <String, dynamic>{'username': 'Amina Yusuf'},
              <String, dynamic>{'globalId': 'ghost.row'},
              <String, dynamic>{'username': '   '},
              <String, dynamic>{'username': null},
            ],
            'aggregate': <String, dynamic>{},
          },
        ),
      ),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Amina Yusuf'));

    expect(find.text('Amina Yusuf'), findsOneWidget);
    expect(find.text('@ghost.row'), findsNothing);
    expect(find.text('Learner'), findsNothing);
    expect(find.text('Unknown'), findsNothing);
    expect(find.text('?'), findsNothing);
    await _disposeScreen(tester);
  });

  testWidgets(
    'missing counts stay unlabeled and are not shown as 0 unless stored',
    (tester) async {
      await _setSurface(tester);
      await tester.pumpWidget(
        _host(
          ClassroomDashboardScreen(
            tribeId: 'tribe-9',
            tribeName: 'Ada class',
            languageTag: 'yo',
            isTeacher: true,
            dashboardLoad: () async => <String, dynamic>{
              'classroom': <Map<String, dynamic>>[
                <String, dynamic>{
                  'username': 'Nia Okonkwo',
                  'languages': <Map<String, dynamic>>[
                    <String, dynamic>{'language': 'Igbo'},
                  ],
                },
              ],
              'aggregate': <String, dynamic>{},
              'analytics': <String, dynamic>{
                'recentAssignments': <Map<String, dynamic>>[
                  <String, dynamic>{},
                ],
              },
            },
          ),
        ),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Nia Okonkwo'));

      expect(find.text('Nia Okonkwo'), findsOneWidget);
      expect(find.text('Igbo'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(find.text('0 min'), findsNothing);
      expect(find.text('0 sessions'), findsNothing);
      expect(find.textContaining('0%'), findsNothing);
      expect(find.text('A1'), findsNothing);
      expect(find.text('Assignment'), findsNothing);
      expect(find.text('Study Minutes'), findsNothing);
      expect(find.text('Sessions'), findsNothing);

      await tester.pumpWidget(
        _host(
          ClassroomDashboardScreen(
            tribeId: 'tribe-9',
            tribeName: 'Ada class',
            languageTag: 'yo',
            isTeacher: true,
            dashboardLoad: () async => <String, dynamic>{
              'classroom': <Map<String, dynamic>>[
                <String, dynamic>{
                  'username': 'Zero Stored',
                  'summary': <String, dynamic>{
                    'totalMinutes': 0,
                    'totalSessions': 0,
                  },
                },
              ],
              'aggregate': <String, dynamic>{
                'totalMinutes': 0,
                'totalSessions': 0,
                'classSize': 0,
              },
            },
          ),
        ),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Zero Stored'));

      expect(find.text('Zero Stored'), findsOneWidget);
      expect(find.text('0 min'), findsOneWidget);
      expect(find.text('0 sessions'), findsOneWidget);
      expect(find.text('0'), findsWidgets);
      await _disposeScreen(tester);
    },
  );

  testWidgets('failed teacher load shows Retry and does not look empty', (
    tester,
  ) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        ClassroomDashboardScreen(
          tribeId: 'tribe-9',
          tribeName: 'Ada class',
          languageTag: 'yo',
          isTeacher: true,
          dashboardLoad: () async => throw Exception('dashboard unavailable'),
        ),
      ),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(
      find.text('Unable to load classroom progress right now.'),
      findsOneWidget,
    );
    expect(find.text('Class Overview'), findsNothing);
    expect(find.text('Learners'), findsNothing);
    expect(find.text('Learner'), findsNothing);
    await _disposeScreen(tester);
  });

  testWidgets('malformed teacher load shows Retry and does not look empty', (
    tester,
  ) async {
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        ClassroomDashboardScreen(
          tribeId: 'tribe-9',
          tribeName: 'Ada class',
          languageTag: 'yo',
          isTeacher: true,
          dashboardLoad: () async => <String, dynamic>{},
        ),
      ),
    );
    await tester.pump();
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Class Overview'), findsNothing);
    expect(find.text('Learners'), findsNothing);
    expect(find.text('0'), findsNothing);
    await _disposeScreen(tester);
  });

  testWidgets('non-teacher denial stays in place and hides class content', (
    tester,
  ) async {
    var loads = 0;
    await _setSurface(tester);
    await tester.pumpWidget(
      _host(
        ClassroomDashboardScreen(
          tribeId: 'tribe-9',
          tribeName: 'Ada class',
          languageTag: 'yo',
          dashboardLoad: () async {
            loads += 1;
            return <String, dynamic>{
              'classroom': <Map<String, dynamic>>[
                <String, dynamic>{'username': 'Secret Learner'},
              ],
              'aggregate': <String, dynamic>{'classSize': 1},
            };
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(loads, 0);
    expect(find.byKey(ClassroomDashboardScreen.deniedKey), findsOneWidget);
    expect(find.text('This account is not a teacher.'), findsOneWidget);
    expect(find.text('This dashboard is closed.'), findsOneWidget);
    expect(find.text('Secret Learner'), findsNothing);
    expect(find.text('Class Overview'), findsNothing);
    expect(find.text('Learners'), findsNothing);
    expect(find.textContaining('Ada class'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    await _disposeScreen(tester);
  });

  testWidgets(
    'live teacher dashboard does not request village voice-messages',
    (tester) async {
      final _DashboardAdapter adapter = _DashboardAdapter(
        statusCode: 200,
        body:
            '{"success":true,"classroom":[{"username":"Stored Teacher Row"}],'
            '"aggregate":{"classSize":1}}',
      );
      final Dio dio = Dio();
      dio.httpClientAdapter = adapter;

      await _setSurface(tester);
      await tester.pumpWidget(
        _host(
          const ClassroomDashboardScreen(
            tribeId: 'tribe-9',
            tribeName: 'Ada class',
            languageTag: 'yo',
            isTeacher: true,
          ),
          dio: dio,
        ),
      );
      await tester.pump();
      await _pumpUntil(tester, find.text('Stored Teacher Row'));

      expect(find.text('Stored Teacher Row'), findsOneWidget);
      expect(
        adapter.requests.any((RequestOptions request) {
          final String path = '${request.path} ${request.uri.path}';
          return path.contains('/teacher/dashboard');
        }),
        isTrue,
      );
      expect(_requestedVoiceMessages(adapter), isFalse);
      expect(
        adapter.requests.where((RequestOptions request) {
          final String path = '${request.path} ${request.uri.path}';
          return path.contains('/api/villages/') &&
              path.contains('voice-messages');
        }),
        isEmpty,
      );
      await _disposeScreen(tester);
    },
  );
}
