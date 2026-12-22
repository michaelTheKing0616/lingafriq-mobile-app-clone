import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/navigation/global_search.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/help/stitch_navigation_hub_screen.dart';
import 'package:lingafriq/screens/staff/micro_mentor_reports_screen.dart';
import 'package:lingafriq/services/search_index_service.dart';
import 'package:lingafriq/services/staff/micro_mentor_moderation_service.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:riverpod/misc.dart' show Override;
import 'package:shared_preferences/shared_preferences.dart';

class _RecordingAdapter implements HttpClientAdapter {
  int reportsStatus = 200;
  String reportsBody = '{"data":[],"total":0}';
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
    if (path.contains('/admin/reports')) {
      return ResponseBody.fromString(
        reportsBody,
        reportsStatus,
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

class _FixedUser extends UserProvider {
  _FixedUser(this.initial, {this.afterRefresh});

  final ProfileModel? initial;
  ProfileModel? afterRefresh;

  @override
  ProfileModel? build() => initial;

  @override
  Future<void> refreshUser() async {
    if (afterRefresh != null) {
      state = afterRefresh;
    }
  }
}

ProfileModel _profile({
  bool isStaff = false,
  bool isAdmin = false,
}) {
  return ProfileModel(
    id: 7,
    email: 'learner@example.com',
    username: 'learner',
    first_name: 'Amina',
    last_name: 'Yusuf',
    is_current_user: true,
    rank: null,
    nationality: 'NG',
    agree_to_privacy_terms: true,
    avatar: null,
    completed_point: 0,
    isStaff: isStaff,
    isAdmin: isAdmin,
  );
}

late Dio _dio;
late _RecordingAdapter _adapter;
late SharedPreferences _prefs;

Widget _host(
  Widget home, {
  ProfileModel? user,
  ProfileModel? afterRefresh,
  bool signedIn = true,
}) {
  return ProviderScope(
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      userProvider.overrideWith(
        () => _FixedUser(signedIn ? user : null, afterRefresh: afterRefresh),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateRoute: generateAppRoute,
      builder: (BuildContext context, Widget? child) {
        return ScreenUtilInit(
          designSize: const Size(390, 844),
          builder: (_, __) => child ?? const SizedBox.shrink(),
        );
      },
      home: home,
    ),
  );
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

Future<void> _pumpScreen(
  WidgetTester tester, {
  ProfileModel? user,
  ProfileModel? afterRefresh,
  bool signedIn = true,
}) async {
  tester.view.physicalSize = const Size(390, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    _host(
      const StaffMicroMentorReportsScreen(),
      user: user,
      afterRefresh: afterRefresh,
      signedIn: signedIn,
    ),
  );
  await tester.pump();
}

void _expectNoStaffQueue() {
  expect(find.byKey(StaffMicroMentorReportsScreen.queueKey), findsNothing);
  expect(find.text('Mark reviewed'), findsNothing);
  expect(find.text('Load more'), findsNothing);
  expect(find.text('SECRET REPORT DETAIL'), findsNothing);
  expect(find.byType(FilterChip), findsNothing);
}

bool _requestedReports() {
  return _adapter.requests.any((RequestOptions request) {
    final String path = '${request.path} ${request.uri.path}';
    return path.contains('/admin/reports');
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _prefs = await SharedPreferences.getInstance();
    _adapter = _RecordingAdapter();
    _dio = Dio(BaseOptions(baseUrl: 'https://example.test/'));
    _dio.httpClientAdapter = _adapter;
    ApiService.bindSharedDio(_dio);
  });

  test('missing staff flags are not treated as staff', () {
    final ProfileModel missing = ProfileModel.fromMap(<String, dynamic>{
      'id': 3,
      'email': 'a@example.com',
      'username': 'amina',
      'first_name': 'Amina',
      'last_name': 'Yusuf',
    });
    expect(missing.isAdmin, isFalse);
    expect(missing.isStaff, isFalse);
    expect(missing.isStaffOrAdmin, isFalse);

    final ProfileModel defaults = ProfileModel(
      id: 3,
      email: 'a@example.com',
      username: 'amina',
      first_name: 'Amina',
      last_name: 'Yusuf',
      is_current_user: true,
      rank: null,
      nationality: 'NG',
      agree_to_privacy_terms: true,
      avatar: null,
      completed_point: 0,
    );
    expect(defaults.isAdmin, isFalse);
    expect(defaults.isStaff, isFalse);
    expect(defaults.isStaffOrAdmin, isFalse);
  });

  test('parser keeps stored rows and does not invent reports from a malformed body', () async {
    _adapter.reportsBody = jsonEncode(<String, dynamic>{
      'data': <Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'r1',
          'details': 'Stored details',
        },
      ],
      'total': 1,
    });
    final MicroMentorModerationListResult stored =
        await MicroMentorModerationService().listReports();
    expect(stored.rows, hasLength(1));
    expect(stored.rows.first['_id'], 'r1');
    expect(stored.rows.first.containsKey('status'), isFalse);
    expect(stored.rows.first.containsKey('reporterUserId'), isFalse);

    _adapter.reportsBody = '{"ok":true}';
    await expectLater(
      MicroMentorModerationService().listReports(),
      throwsA(isA<Exception>()),
    );

    _adapter.reportsBody = '{"data":"nope"}';
    await expectLater(
      MicroMentorModerationService().listReports(),
      throwsA(isA<Exception>()),
    );

    _adapter.reportsStatus = 500;
    _adapter.reportsBody = '{"error":"no"}';
    await expectLater(
      MicroMentorModerationService().listReports(),
      throwsA(anything),
    );
  });

  testWidgets('non-staff learner cannot see staff tooling', (tester) async {
    _adapter.reportsBody = jsonEncode(<String, dynamic>{
      'data': <Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'r1',
          'details': 'SECRET REPORT DETAIL',
          'status': 'open',
        },
      ],
    });
    await _pumpScreen(tester, user: _profile());
    await _pumpUntil(tester, find.byKey(StaffMicroMentorReportsScreen.forbiddenKey));

    expect(find.byKey(StaffMicroMentorReportsScreen.forbiddenKey), findsOneWidget);
    expect(find.text('Staff or admin access required.'), findsNothing);
    _expectNoStaffQueue();
    expect(_requestedReports(), isFalse);
  });

  testWidgets('signed-out user cannot see staff tooling', (tester) async {
    await _pumpScreen(tester, signedIn: false);
    await _pumpUntil(tester, find.byKey(StaffMicroMentorReportsScreen.forbiddenKey));

    expect(find.byKey(StaffMicroMentorReportsScreen.forbiddenKey), findsOneWidget);
    _expectNoStaffQueue();
    expect(_requestedReports(), isFalse);
  });

  testWidgets('direct named route stays forbidden for a non-staff user', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(const SizedBox.shrink(), user: _profile()),
    );
    await tester.pump();
    final NavigatorState nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('staff-micro-mentor-reports');
    await tester.pump();
    await _pumpUntil(tester, find.byKey(StaffMicroMentorReportsScreen.forbiddenKey));

    expect(find.byType(StaffMicroMentorReportsScreen), findsOneWidget);
    expect(find.byKey(StaffMicroMentorReportsScreen.forbiddenKey), findsOneWidget);
    _expectNoStaffQueue();
    expect(_requestedReports(), isFalse);
  });

  testWidgets('direct named route stays forbidden for a signed-out user', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(const SizedBox.shrink(), signedIn: false),
    );
    await tester.pump();
    final NavigatorState nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed('staff-micro-mentor-reports');
    await tester.pump();
    await _pumpUntil(tester, find.byKey(StaffMicroMentorReportsScreen.forbiddenKey));

    expect(find.byKey(StaffMicroMentorReportsScreen.forbiddenKey), findsOneWidget);
    _expectNoStaffQueue();
    expect(_requestedReports(), isFalse);
  });

  testWidgets('staff queue loads stored API rows and leaves missing fields unlabeled', (tester) async {
    _adapter.reportsBody = jsonEncode(<String, dynamic>{
      'data': <Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'r-missing',
          'details': 'Stored details only',
        },
      ],
      'total': 1,
    });
    await _pumpScreen(tester, user: _profile(isStaff: true));
    await _pumpUntil(tester, find.text('Stored details only'));

    expect(find.text('Stored details only'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'open'), findsNothing);
    expect(find.textContaining('null'), findsNothing);
    expect(find.textContaining('Category:'), findsNothing);
    expect(find.textContaining('Reporter:'), findsNothing);
    expect(_requestedReports(), isTrue);

    await tester.tap(find.text('Stored details only'));
    await tester.pumpAndSettle();
    expect(find.text('Report'), findsOneWidget);
    expect(find.textContaining('Category:'), findsNothing);
    expect(find.textContaining('Status:'), findsNothing);
    expect(find.textContaining('Reporter:'), findsNothing);
    expect(find.textContaining('Session:'), findsNothing);
    expect(find.text('null'), findsNothing);
    expect(find.widgetWithText(Chip, 'open'), findsNothing);
  });

  testWidgets('failed load with nothing stored shows Retry and invents no rows', (tester) async {
    _adapter.reportsStatus = 500;
    _adapter.reportsBody = '{"error":"unavailable"}';
    await _pumpScreen(tester, user: _profile(isAdmin: true));
    await _pumpUntil(tester, find.byKey(StaffMicroMentorReportsScreen.retryKey));

    expect(find.byKey(StaffMicroMentorReportsScreen.retryKey), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byKey(StaffMicroMentorReportsScreen.queueKey), findsNothing);
    expect(find.text('SECRET REPORT DETAIL'), findsNothing);
    expect(find.textContaining('placeholder'), findsNothing);
  });

  testWidgets('failed reload keeps stored report rows visible', (tester) async {
    _adapter.reportsBody = jsonEncode(<String, dynamic>{
      'data': <Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'r1',
          'category': 'safety',
          'status': 'reviewed',
          'details': 'Stored queue row',
        },
      ],
      'total': 1,
    });
    await _pumpScreen(tester, user: _profile(isStaff: true));
    await _pumpUntil(tester, find.text('Stored queue row'));
    expect(find.text('Stored queue row'), findsOneWidget);

    _adapter.reportsStatus = 500;
    _adapter.reportsBody = '{"error":"unavailable"}';
    await tester.tap(find.byTooltip('Refresh'));
    await _pumpUntil(tester, find.byKey(StaffMicroMentorReportsScreen.retryKey));

    expect(find.text('Stored queue row'), findsOneWidget);
    expect(find.byKey(StaffMicroMentorReportsScreen.retryKey), findsOneWidget);
  });

  testWidgets('malformed success body does not invent report rows', (tester) async {
    _adapter.reportsBody = '{"data":{"id":"fake"}}';
    await _pumpScreen(tester, user: _profile(isStaff: true));
    await _pumpUntil(tester, find.byKey(StaffMicroMentorReportsScreen.retryKey));

    expect(find.byKey(StaffMicroMentorReportsScreen.retryKey), findsOneWidget);
    expect(find.text('fake'), findsNothing);
    expect(find.byKey(StaffMicroMentorReportsScreen.queueKey), findsNothing);
  });

  testWidgets('role revoked on refresh removes staff access', (tester) async {
    _adapter.reportsBody = jsonEncode(<String, dynamic>{
      'data': <Map<String, dynamic>>[
        <String, dynamic>{
          '_id': 'r1',
          'details': 'SECRET REPORT DETAIL',
          'status': 'reviewed',
        },
      ],
      'total': 1,
    });
    await _pumpScreen(
      tester,
      user: _profile(isStaff: true),
      afterRefresh: _profile(),
    );
    await _pumpUntil(tester, find.byKey(StaffMicroMentorReportsScreen.forbiddenKey));

    expect(find.byKey(StaffMicroMentorReportsScreen.forbiddenKey), findsOneWidget);
    _expectNoStaffQueue();
  });

  test('non-staff catalog hides Staff Micro Mentor Reports', () {
    final SearchIndexService learner = SearchIndexService.routeMapCatalog();
    expect(
      learner.features.any(
        (SearchFeature feature) => feature.label == 'Staff Micro Mentor Reports',
      ),
      isFalse,
    );
    expect(
      learner.search('Staff Micro Mentor Reports').features,
      isEmpty,
    );

    final SearchIndexService staff = SearchIndexService.routeMapCatalog(
      staffOrAdmin: true,
    );
    expect(
      staff.features.any(
        (SearchFeature feature) => feature.label == 'Staff Micro Mentor Reports',
      ),
      isTrue,
    );
    expect(
      staff
          .search('Staff Micro Mentor Reports')
          .features
          .map((SearchFeatureHit hit) => hit.feature.key),
      contains('staff-micro-mentor-reports'),
    );
  });

  testWidgets('non-staff search does not show Staff Micro Mentor Reports', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(const GlobalSearchPage(), user: _profile()),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Staff Micro Mentor Reports');
    await tester.pumpAndSettle();

    expect(
      find.byKey(GlobalSearchPage.hitKey('staff-micro-mentor-reports')),
      findsNothing,
    );
    expect(
      find.byKey(GlobalSearchPage.hitKey('shellMicroMentorReports')),
      findsNothing,
    );
  });

  testWidgets('staff search still can show Staff Micro Mentor Reports', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(const GlobalSearchPage(), user: _profile(isStaff: true)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Staff Micro Mentor Reports');
    await tester.pumpAndSettle();

    expect(
      find.byKey(GlobalSearchPage.hitKey('staff-micro-mentor-reports')),
      findsOneWidget,
    );
  });

  testWidgets('non-staff stitch hub hides Staff mentor reports', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(const StitchNavigationHubScreen(), user: _profile()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Passport · micro-mentors'));
    await tester.pumpAndSettle();

    expect(find.text('Micro-mentor hub'), findsOneWidget);
    expect(find.text('Staff mentor reports'), findsNothing);
    expect(find.text('/staff-micro-mentor-reports'), findsNothing);
  });

  testWidgets('staff stitch hub still lists Staff mentor reports', (tester) async {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(const StitchNavigationHubScreen(), user: _profile(isStaff: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Passport · micro-mentors'));
    await tester.pumpAndSettle();

    expect(find.text('Staff mentor reports'), findsOneWidget);
  });
}
