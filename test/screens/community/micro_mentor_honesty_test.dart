import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/providers/base_provider.dart';
import 'package:lingafriq/providers/curriculum_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/community/micro_mentor_hub_screen.dart';
import 'package:lingafriq/screens/community/micro_mentor_session_detail_screen.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int mentorStatus = 200;
  List<Map<String, dynamic>> mentors = const <Map<String, dynamic>>[];
  int sessionStatus = 200;
  Map<String, dynamic>? session;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = '${options.uri}';
    if (path.contains('/micro-mentors/mentors') &&
        !path.contains('/micro-mentors/mentors/me')) {
      if (mentorStatus != 200) {
        return ResponseBody.fromString(
          '{"error":"mentor load failed"}',
          mentorStatus,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        jsonEncode(<String, dynamic>{'data': mentors}),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (path.contains('/micro-mentors/sessions/') &&
        !path.contains('/respond') &&
        !path.contains('/join') &&
        !path.contains('/consent') &&
        !path.contains('/recording') &&
        !path.contains('/rubric') &&
        !path.contains('/report')) {
      if (sessionStatus != 200 || session == null) {
        return ResponseBody.fromString(
          '{"error":"session load failed"}',
          sessionStatus == 200 ? 404 : sessionStatus,
          headers: <String, List<String>>{
            Headers.contentTypeHeader: <String>[Headers.jsonContentType],
          },
        );
      }
      return ResponseBody.fromString(
        jsonEncode(<String, dynamic>{'data': session}),
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (path.contains('/micro-mentors/sessions')) {
      return ResponseBody.fromString(
        '{"data":[]}',
        200,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      '{"ok":true,"data":[]}',
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _StoredLanguageCurriculumProvider extends CurriculumProvider {
  _StoredLanguageCurriculumProvider(this.language);

  final String? language;

  @override
  String? get selectedLanguage => language;

  @override
  BaseProviderState build() => BaseProviderState();
}

Widget _host(
  Widget home, {
  List<Override> overrides = const <Override>[],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => home,
        ),
      ),
    ),
  );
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
  await tester.pump(const Duration(seconds: 2));
  tester.takeException();
}

bool _requestMentionsYoruba(RequestOptions request) {
  final haystack = '${request.uri} ${request.path} ${request.queryParameters}';
  return haystack.toLowerCase().contains('yoruba');
}

bool _isMentorSearch(RequestOptions request) {
  final path = '${request.uri}';
  return path.contains('/micro-mentors/mentors') &&
      !path.contains('/micro-mentors/mentors/me');
}

void _expectNoYorubaDefault(List<RequestOptions> requests) {
  expect(find.text('yoruba'), findsNothing);
  expect(find.text('Yoruba'), findsNothing);
  expect(find.textContaining('yoruba'), findsNothing);
  expect(find.textContaining('Yoruba'), findsNothing);
  expect(requests.where(_requestMentionsYoruba), isEmpty);
}

void _expectNoVoiceMessages(List<RequestOptions> requests) {
  expect(
    requests.where(
      (request) =>
          request.path.contains('voice-messages') ||
          request.uri.path.contains('voice-messages'),
    ),
    isEmpty,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingAdapter adapter;

  Future<List<Override>> baseOverrides({String? curriculumLanguage}) async {
    final prefs = await SharedPreferences.getInstance();
    return <Override>[
      curriculumProvider.overrideWith(
        () => _StoredLanguageCurriculumProvider(curriculumLanguage),
      ),
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(prefs),
      ),
    ];
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    adapter = _RecordingAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    dio.httpClientAdapter = adapter;
    ApiService.bindSharedDio(dio);
  });

  test('stored mentor helpers hide invented names, ratings, and verification', () {
    expect(microMentorStoredDisplayName(<String, dynamic>{}), isNull);
    expect(
      microMentorStoredDisplayName(<String, dynamic>{'displayName': '  '}),
      isNull,
    );
    expect(
      microMentorStoredDisplayName(<String, dynamic>{'displayName': 'Amina'}),
      'Amina',
    );
    expect(microMentorStoredVerified(<String, dynamic>{}), isFalse);
    expect(
      microMentorStoredVerified(<String, dynamic>{'verified': false}),
      isFalse,
    );
    expect(
      microMentorStoredVerified(<String, dynamic>{'verified': true}),
      isTrue,
    );
    expect(microMentorStoredRating(<String, dynamic>{}), isNull);
    expect(microMentorStoredRating(<String, dynamic>{'rating': 4.5}), 4.5);
  });

  testWidgets('live hub does not default to yoruba', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      _host(
        const MicroMentorHubScreen(),
        overrides: await baseOverrides(),
      ),
    );
    await _pumpUntil(tester, find.text('Unavailable'));

    _expectNoYorubaDefault(adapter.requests);
    _expectNoVoiceMessages(adapter.requests);
    expect(find.text('Unavailable'), findsOneWidget);
    expect(adapter.requests.where(_isMentorSearch), isEmpty);

    await tester.tap(find.text('Become a mentor'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    _expectNoYorubaDefault(adapter.requests);

    await _unmount(tester);
  });

  testWidgets('stored learner language is used when present', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    adapter.mentors = <Map<String, dynamic>>[
      <String, dynamic>{
        'userId': 'mentor-1',
        'displayName': 'Amina Okonkwo',
        'languages': <String>['swahili'],
      },
    ];

    await tester.pumpWidget(
      _host(
        const MicroMentorHubScreen(),
        overrides: await baseOverrides(curriculumLanguage: 'Swahili'),
      ),
    );
    await _pumpUntil(tester, find.text('Amina Okonkwo'));

    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, 'Swahili');
    expect(find.text('Amina Okonkwo'), findsOneWidget);
    expect(find.text('Unavailable'), findsNothing);
    _expectNoYorubaDefault(adapter.requests);
    _expectNoVoiceMessages(adapter.requests);
    expect(
      adapter.requests.where(_isMentorSearch).any(
            (request) =>
                '${request.uri}'.toLowerCase().contains('language=swahili'),
          ),
      isTrue,
    );

    await _unmount(tester);
  });

  testWidgets(
    'missing language stays Unavailable and does not search yoruba',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(
        _host(
          const MicroMentorHubScreen(),
          overrides: await baseOverrides(),
        ),
      );
      await _pumpUntil(tester, find.text('Unavailable'));

      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
      _expectNoYorubaDefault(adapter.requests);
      expect(adapter.requests.where(_isMentorSearch), isEmpty);
      _expectNoVoiceMessages(adapter.requests);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Unavailable'), findsOneWidget);
      expect(adapter.requests.where(_isMentorSearch), isEmpty);
      _expectNoYorubaDefault(adapter.requests);

      await _unmount(tester);
    },
  );

  testWidgets(
    'a mentor row without a stored display name is not shown as Mentor',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await ScreenUtil.ensureScreenSize();
      adapter.mentors = <Map<String, dynamic>>[
        <String, dynamic>{
          'userId': 'nameless-1',
          'languages': <String>['swahili'],
        },
        <String, dynamic>{
          'userId': 'mentor-2',
          'displayName': 'Amina Okonkwo',
          'languages': <String>['swahili'],
        },
      ];

      await tester.pumpWidget(
        _host(
          const MicroMentorHubScreen(),
          overrides: await baseOverrides(curriculumLanguage: 'Swahili'),
        ),
      );
      await _pumpUntil(tester, find.text('Amina Okonkwo'));

      expect(find.text('Amina Okonkwo'), findsOneWidget);
      expect(find.text('Mentor'), findsNothing);
      expect(find.text('nameless-1'), findsNothing);

      await _unmount(tester);
    },
  );

  testWidgets('missing rating and missing verified flag stay hidden',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    adapter.mentors = <Map<String, dynamic>>[
      <String, dynamic>{
        'userId': 'mentor-3',
        'displayName': 'Amina Okonkwo',
        'languages': <String>['swahili'],
      },
    ];

    await tester.pumpWidget(
      _host(
        const MicroMentorHubScreen(),
        overrides: await baseOverrides(curriculumLanguage: 'Swahili'),
      ),
    );
    await _pumpUntil(tester, find.text('Amina Okonkwo'));

    expect(find.text('Amina Okonkwo'), findsOneWidget);
    expect(find.text('Verified'), findsNothing);
    expect(find.textContaining('Rating'), findsNothing);
    expect(find.text('0'), findsNothing);
    expect(find.text('3'), findsNothing);
    expect(find.text('Rating 0'), findsNothing);
    expect(find.text('Rating 3'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('load failure shows Retry', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    adapter.mentorStatus = 404;

    await tester.pumpWidget(
      _host(
        const MicroMentorHubScreen(),
        overrides: await baseOverrides(curriculumLanguage: 'Swahili'),
      ),
    );
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('Mentors could not be loaded.'), findsOneWidget);
    expect(find.textContaining('Failed to load mentors'), findsNothing);
    expect(find.textContaining('Exception'), findsNothing);

    adapter.mentorStatus = 200;
    adapter.mentors = <Map<String, dynamic>>[
      <String, dynamic>{
        'userId': 'mentor-4',
        'displayName': 'Amina Okonkwo',
        'languages': <String>['swahili'],
      },
    ];
    await tester.tap(find.text('Retry'));
    await _pumpUntil(tester, find.text('Amina Okonkwo'));
    expect(find.text('Amina Okonkwo'), findsOneWidget);

    await _unmount(tester);
  });

  testWidgets('session load failure shows Retry and hides raw exception',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    adapter.sessionStatus = 404;

    await tester.pumpWidget(
      _host(
        const MicroMentorSessionDetailScreen(sessionId: 'session-1'),
        overrides: await baseOverrides(),
      ),
    );
    await _pumpUntil(tester, find.text('Retry'));

    expect(find.text('Retry'), findsOneWidget);
    expect(find.text('This session could not be loaded.'), findsOneWidget);
    expect(find.textContaining('Failed to load session'), findsNothing);
    expect(find.textContaining('Exception'), findsNothing);

    await _unmount(tester);
  });

  testWidgets('session rubric ratings stay unchosen instead of starting at 3',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await ScreenUtil.ensureScreenSize();
    adapter.session = <String, dynamic>{
      'status': 'completed',
      'language': 'swahili',
      'mentorUserId': '42',
      'scheduledStartTime': '2026-12-22T18:00:00Z',
    };

    await tester.pumpWidget(
      _host(
        const MicroMentorSessionDetailScreen(sessionId: 'session-2'),
        overrides: await baseOverrides(),
      ),
    );
    await _pumpUntil(tester, find.text('Status: completed'));

    expect(find.text('Comprehensibility: 3'), findsNothing);
    expect(find.text('Confidence: 3'), findsNothing);
    expect(find.text('Politeness/register: 3'), findsNothing);

    await _unmount(tester);
  });
}
