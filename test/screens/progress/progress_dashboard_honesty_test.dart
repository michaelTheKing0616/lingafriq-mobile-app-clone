import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/models/progress_metrics_model.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/screens/global/global_progress_screen.dart';
import 'package:lingafriq/screens/tabs_view/standings/leader_board_provider.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_data.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_screen.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

import '../../compliance/golden_kit.dart';

class _RecordingAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = <RequestOptions>[];
  int progressStatus = 200;
  String progressBody = '{}';
  String profilesBody = '{"results":[]}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final path = '${options.path} ${options.uri.path}';
    if (path.contains('/api/gamification/progress')) {
      return ResponseBody.fromString(
        progressBody,
        progressStatus,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );
    }
    if (path.contains('account/all_users') || path.contains('/profiles')) {
      return ResponseBody.fromString(
        profilesBody,
        200,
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

class _LoadedLeaderboard extends LeaderBoardProvider {
  _LoadedLeaderboard(this.profiles);
  final List<ProfileModel> profiles;

  @override
  LeaderboardState build() =>
      LeaderboardState(profiles: AsyncValue.data(profiles));

  @override
  Future<void> getProfiles() async {}
}

late Dio _dio;
late _RecordingAdapter _adapter;

List<Override> _liveOverrides() => [
  client.overrideWithValue(_dio),
  progressOnlineProvider.overrideWith((ref) async => true),
  ageTierStatusProvider.overrideWith((ref) async => null),
  progressClockProvider.overrideWith((ref) => () => DateTime(2026, 10, 29, 18)),
];

Future<void> _pumpLive(
  WidgetTester tester,
  Widget home,
) async {
  tester.view.devicePixelRatio = 1;
  await pumpVariant(
    tester,
    goldenVariants.first,
    home,
    overrides: _liveOverrides(),
  );
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(ProgressDashboardScreen)))!;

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

String _metricsJson(Map<String, dynamic> values) => jsonEncode(values);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(
    () => loadComplianceFonts(
      'test/screens/progress/progress_dashboard_honesty_test.dart',
    ),
  );

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _adapter = _RecordingAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
  });

  test('fromMap keeps stored zeros and does not invent missing counts or now', () {
    final missing = ProgressMetrics.fromMap(<String, dynamic>{
      'timeSpentMinutes': 12,
    });
    expect(missing.hasWordsLearned, isFalse);
    expect(missing.hasKnownWords, isFalse);
    expect(missing.hasListeningHours, isFalse);
    expect(missing.hasSpeakingHours, isFalse);
    expect(missing.hasTimeSpentMinutes, isTrue);
    expect(missing.timeSpentMinutes, 12);
    expect(missing.lastUpdated, isNull);

    final storedZero = ProgressMetrics.fromMap(<String, dynamic>{
      'wordsLearned': 0,
      'knownWords': 0,
      'listeningHours': 0,
      'speakingHours': 0,
      'timeSpentMinutes': 0,
      'lastUpdated': '2026-10-29T18:00:00.000',
    });
    expect(storedZero.hasWordsLearned, isTrue);
    expect(storedZero.wordsLearned, 0);
    expect(storedZero.hasListeningHours, isTrue);
    expect(storedZero.listeningHours, 0);
    expect(storedZero.lastUpdated, DateTime(2026, 10, 29, 18));
  });

  testWidgets('stored words and hours show on live Progress', (tester) async {
    SharedPreferences.setMockInitialValues({
      'progress_metrics': _metricsJson({
        'wordsLearned': 214,
        'knownWords': 156,
        'listeningHours': 3.5,
        'speakingHours': 1.5,
        'timeSpentMinutes': 90,
        'lastUpdated': '2026-10-29T18:00:00.000',
      }),
    });

    await _pumpLive(tester, const ProgressDashboardScreen());
    final l = _l10n(tester);

    expect(find.text('214'), findsOneWidget);
    expect(find.text('156'), findsOneWidget);
    expect(find.text(l.pgHours('3.5')), findsOneWidget);
    expect(find.text(l.pgHours('1.5')), findsOneWidget);
    expect(find.text(l.pgWordsLearned), findsOneWidget);
    expect(find.text(l.pgListening), findsOneWidget);
    _expectNoVoiceMessages();
  });

  testWidgets('missing words or hours are not shown as 0', (tester) async {
    SharedPreferences.setMockInitialValues({
      'progress_metrics': _metricsJson({
        'timeSpentMinutes': 20,
        'lastUpdated': '2026-10-29T18:00:00.000',
      }),
    });

    await _pumpLive(tester, const ProgressDashboardScreen());
    final l = _l10n(tester);

    expect(find.text(l.pgWordsLearned), findsNothing);
    expect(find.text(l.pgKnownWords), findsNothing);
    expect(find.text(l.pgListening), findsNothing);
    expect(find.text(l.pgSpeaking), findsNothing);
    expect(find.text(l.pgHours('0')), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets('a stored 0 still shows', (tester) async {
    SharedPreferences.setMockInitialValues({
      'progress_metrics': _metricsJson({
        'wordsLearned': 0,
        'knownWords': 0,
        'listeningHours': 0,
        'speakingHours': 0,
        'timeSpentMinutes': 0,
        'lastUpdated': '2026-10-29T18:00:00.000',
      }),
    });

    await _pumpLive(tester, const ProgressDashboardScreen());
    final l = _l10n(tester);

    expect(find.text(l.pgWordsLearned), findsOneWidget);
    expect(find.text(l.pgKnownWords), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    expect(find.text(l.pgHours('0')), findsNWidgets(2));
    _expectNoVoiceMessages();
  });

  testWidgets('failed load with nothing stored shows Retry', (tester) async {
    SharedPreferences.setMockInitialValues({
      'progress_metrics': '{not-json',
    });
    _adapter.progressStatus = 500;
    _adapter.progressBody = '{"error":"unavailable"}';

    await _pumpLive(tester, const ProgressDashboardScreen());
    final l = _l10n(tester);

    expect(find.byKey(const Key('pg-error')), findsOneWidget);
    expect(find.byKey(const Key('pg-retry')), findsOneWidget);
    expect(find.text(l.pgRetry), findsOneWidget);
    expect(find.text(l.pgWordsLearned), findsNothing);
    expect(find.byKey(const Key('pg-empty')), findsNothing);
    _expectNoVoiceMessages();
  });

  testWidgets('live progress route does not request village voice-messages', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'progress_metrics': _metricsJson({
        'wordsLearned': 4,
        'listeningHours': 1,
        'timeSpentMinutes': 10,
        'lastUpdated': '2026-10-29T18:00:00.000',
      }),
    });

    tester.view.devicePixelRatio = 1;
    await pumpVariant(
      tester,
      goldenVariants.first,
      const SizedBox.shrink(),
      overrides: _liveOverrides(),
    );
    final route = generateAppRoute(const RouteSettings(name: 'progress'));
    expect(route, isA<MaterialPageRoute<dynamic>>());
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.push(route!);
    await tester.pumpAndSettle();

    expect(find.byType(ProgressDashboardScreen), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    _expectNoVoiceMessages();
  });

  testWidgets(
    'GlobalProgressScreen does not invent words as points times 10 or hours as points divided by 100',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      await pumpVariant(
        tester,
        goldenVariants.first,
        const GlobalProgressScreen(),
        overrides: [
          ..._liveOverrides(),
          leaderboardProvider.overrideWith(
            () => _LoadedLeaderboard([
              ProfileModel(
                id: 1,
                email: 'a@example.test',
                username: 'ada',
                first_name: 'Ada',
                last_name: 'Lovelace',
                is_current_user: false,
                rank: 1,
                nationality: 'NG',
                agree_to_privacy_terms: true,
                avatar: null,
                completed_point: 50,
                learningLanguage: 'yoruba',
              ),
            ]),
          ),
        ],
      );

      expect(find.text('Words Learned'), findsNothing);
      expect(find.text('Learning Hours'), findsNothing);
      expect(find.text('500'), findsNothing);
      expect(find.text('0.5'), findsNothing);
      expect(find.text('0.0M'), findsNothing);
      expect(find.text('0.0K'), findsNothing);
      _expectNoVoiceMessages();
    },
  );
}
