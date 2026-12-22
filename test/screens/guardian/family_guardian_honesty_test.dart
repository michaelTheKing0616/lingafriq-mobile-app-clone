import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/navigation/hub_me.dart';
import 'package:lingafriq/screens/guardian/approvals_screen.dart';
import 'package:lingafriq/screens/guardian/child_messages_screen.dart';
import 'package:lingafriq/screens/guardian/family_tools_section.dart';
import 'package:lingafriq/screens/guardian/guardian_link_screen.dart';
import 'package:lingafriq/screens/guardian/limits_progress_screen.dart';
import 'package:lingafriq/screens/social/revived_social_screens.dart';
import 'package:lingafriq/screens/subscription/family_dashboard_screen.dart';
import 'package:lingafriq/services/guarded_messaging_service.dart';
import 'package:lingafriq/services/guardian_link_service.dart';
import 'package:lingafriq/services/social/revived_social.dart';

Widget _app(Widget home) {
  return ScreenUtilInit(
    designSize: const Size(390, 844),
    builder: (_, __) => ProviderScope(
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(390, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.binding.setSurfaceSize(const Size(390, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await ScreenUtil.ensureScreenSize();
  await tester.pumpWidget(_app(home));
  await tester.pumpAndSettle();
}

class _Hub extends GuardianLinkService {
  _Hub({this.links = const [], this.error});

  final List<GuardianHubLink> links;
  final Object? error;

  @override
  Future<void> flushPending() async {}

  @override
  Future<List<GuardianHubLink>> fetchHubLinks() async {
    if (error != null) throw error!;
    return links;
  }
}

class _Approvals extends GuardianApprovalService {
  _Approvals(this.rows, {this.error});

  final List<GuardianGroupJoinRequestRow> rows;
  final Object? error;

  @override
  Future<List<GuardianGroupJoinRequestRow>> fetchApprovals() async {
    if (error != null) throw error!;
    return rows;
  }
}

class _Limits extends GuardianLimitsService {
  _Limits(this.rows, {this.error});

  final List<GuardianChildProgressRow> rows;
  final Object? error;

  @override
  Future<List<GuardianChildProgressRow>> fetchProgress() async {
    if (error != null) throw error!;
    return rows;
  }
}

class _Threads extends GuardedMessagingService {
  _Threads(this.threads);

  final List<ChildDmThread> threads;

  @override
  Future<List<ChildDmThread>> childThreads(int childUserId) async => threads;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('live Family and guardian routes stay mounted', () {
    expect(
      generateAppRoute(const RouteSettings(name: 'me/family')),
      isNotNull,
    );
    expect(
      generateAppRoute(const RouteSettings(name: 'family-hub')),
      isNotNull,
    );
    expect(
      generateAppRoute(const RouteSettings(name: 'guardian-approvals')),
      isNotNull,
    );
    expect(
      generateAppRoute(
        const RouteSettings(
          name: 'guardian-child-messages',
          arguments: <String, Object>{'childUserId': 7},
        ),
      ),
      isNotNull,
    );
    expect(MeRoutes.family, '/me/family');
    expect(FamilyToolsSection.routeApprovals, '/guardian-approvals');
    expect(FamilyToolsSection.routeChildMessages, '/guardian-child-messages');
  });

  testWidgets('FamilyDashboardScreen stays unrouted', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        onGenerateRoute: generateAppRoute,
        initialRoute: 'family-dashboard',
      ),
    );
    await tester.pump();
    expect(find.byType(FamilyDashboardScreen), findsNothing);
  });

  testWidgets('GuardianLimitsProgressScreen is not a named route', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        onGenerateRoute: generateAppRoute,
        initialRoute: 'guardian-limits-progress',
      ),
    );
    await tester.pump();
    expect(find.byType(GuardianLimitsProgressScreen), findsNothing);
  });

  test('familyFromJson keeps denial honest and rejects a malformed hub', () {
    final FamilyDashboardData denied = familyFromJson(
      const <String, dynamic>{'ok': false, 'message': 'not a guardian'},
    );
    expect(denied.isGuardian, isFalse);
    expect(denied.denial, 'not a guardian');
    final FamilyDashboardData notGuardian = familyFromJson(
      const <String, dynamic>{'guardian': false, 'message': 'not a guardian'},
    );
    expect(notGuardian.isGuardian, isFalse);
    expect(notGuardian.denial, 'not a guardian');
    expect(
      () => familyFromJson(const <String, dynamic>{'ok': true, 'guardian': true}),
      throwsA(isA<SocialRequestException>()),
    );
    expect(
      () => familyFromJson(const <String, dynamic>{}),
      throwsA(isA<SocialRequestException>()),
    );
  });

  test('approval and progress parsers keep stored zeros and omit missing values', () {
    final GuardianGroupJoinRequestRow approval =
        GuardianGroupJoinRequestRow.fromJson(const <String, dynamic>{
          'request_id': 'r1',
          'member_count': 0,
          'adult_member_count': 0,
        });
    expect(approval.memberCount, 0);
    expect(approval.adultMemberCount, 0);
    expect(approval.childUserId, isNull);
    expect(approval.childName, isNull);
    expect(approval.groupName, isNull);

    final GuardianGroupJoinRequestRow omitted =
        GuardianGroupJoinRequestRow.fromJson(const <String, dynamic>{
          'request_id': 'r2',
        });
    expect(omitted.memberCount, isNull);
    expect(omitted.adultMemberCount, isNull);

    final GuardianChildProgressRow progress =
        GuardianChildProgressRow.fromJson(const <String, dynamic>{
          'child_user_id': 42,
          'minutes_learned_today': 0,
          'can_do_verified_count': 0,
          'daily_minutes_limit': 0,
        });
    expect(progress.minutesLearnedToday, 0);
    expect(progress.canDoVerifiedCount, 0);
    expect(progress.dailyMinutesLimit, 0);
    expect(progress.displayName(), isNull);

    final GuardianChildProgressRow missing =
        GuardianChildProgressRow.fromJson(const <String, dynamic>{
          'child_user_id': 7,
        });
    expect(missing.minutesLearnedToday, isNull);
    expect(missing.canDoVerifiedCount, isNull);
    expect(missing.dailyMinutesLimit, isNull);

    final GuardianApprovedGroupRow group = GuardianApprovedGroupRow.fromJson(
      const <String, dynamic>{'group_id': 'g1'},
    );
    expect(group.groupKind, isNull);
    expect(group.groupName, isNull);

    final GuardianChildLimitStatus storedZero =
        GuardianChildLimitStatus.fromJson(const <String, dynamic>{
          'minutes_used_today': 0,
        });
    expect(storedZero.minutesUsedToday, 0);
    final GuardianChildLimitStatus omittedMinutes =
        GuardianChildLimitStatus.fromJson(const <String, dynamic>{});
    expect(omittedMinutes.minutesUsedToday, isNull);
  });

  test('malformed guardian hub links are not an empty list', () async {
    final GuardianLinkService service = GuardianLinkService(
      isOnline: () async => true,
      get: (String path) async => <String, dynamic>{'ok': true},
    );
    expect(service.fetchHubLinks(), throwsA(isA<GuardianApiException>()));
  });

  testWidgets('family hub leaves a missing child name unlabeled', (tester) async {
    await _pump(
      tester,
      GuardianLinkScreen(
        guardianLinkService: _Hub(
          links: [
            GuardianHubLink(childUserId: 42, status: 'active'),
            GuardianHubLink(
              childUserId: 7,
              status: 'active',
              childName: 'Ada',
            ),
          ],
        ),
      ),
    );
    expect(find.text('Ada'), findsWidgets);
    expect(find.text('Your learner'), findsNothing);
    expect(find.textContaining('Learner #'), findsNothing);
    expect(find.byType(FamilyToolsSection), findsOneWidget);
  });

  testWidgets('failed family hub load with nothing stored shows Retry', (
    tester,
  ) async {
    await _pump(
      tester,
      GuardianLinkScreen(
        guardianLinkService: _Hub(error: GuardianApiException(message: null)),
      ),
    );
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('approvals leave missing names and counts unlabeled', (
    tester,
  ) async {
    await _pump(
      tester,
      GuardianApprovalsScreen(
        approvalService: _Approvals([
          GuardianGroupJoinRequestRow(
            requestId: 'r1',
            moderationStatus: 'open',
            status: 'pending',
            groupName: 'Study circle',
            memberCount: 0,
            adultMemberCount: 0,
          ),
        ]),
      ),
    );
    expect(find.text('Study circle'), findsWidgets);
    expect(find.text('Your learner'), findsNothing);
    expect(find.textContaining('0 members'), findsOneWidget);
    expect(find.textContaining('0 adults'), findsOneWidget);
  });

  testWidgets('approvals omit missing member counts', (tester) async {
    await _pump(
      tester,
      GuardianApprovalsScreen(
        approvalService: _Approvals([
          GuardianGroupJoinRequestRow(
            requestId: 'r2',
            moderationStatus: 'open',
            status: 'pending',
            childName: 'Ada',
            groupName: 'Yoruba 201',
            groupKind: 'classroom',
          ),
        ]),
      ),
    );
    expect(find.text('Ada wants to join the class Yoruba 201'), findsOneWidget);
    expect(find.textContaining('members'), findsNothing);
    expect(find.textContaining('adult'), findsNothing);
  });

  testWidgets('failed approvals load with nothing stored shows Retry', (
    tester,
  ) async {
    await _pump(
      tester,
      GuardianApprovalsScreen(
        approvalService: _Approvals(
          const [],
          error: GuardianApiException(message: null),
        ),
      ),
    );
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('child messages leave a missing peer name unlabeled', (
    tester,
  ) async {
    await _pump(
      tester,
      GuardianChildMessagesScreen(
        childUserId: 7,
        service: _Threads([
          const ChildDmThread(
            peerUserId: 13,
            peerName: null,
            role: PeerRole.contact,
            lastActivityAt: null,
            messageCount: 1,
            reportCount: 0,
            blockedMessageCount: 0,
            heldMediaCount: 0,
            revoked: false,
          ),
        ]),
      ),
    );
    expect(find.text('Unknown user'), findsNothing);
    expect(find.text('Contact'), findsOneWidget);
  });

  testWidgets('limits leave missing names, minutes, and counts unlabeled', (
    tester,
  ) async {
    await _pump(
      tester,
      GuardianLimitsProgressScreen(
        limitsService: _Limits([
          GuardianChildProgressRow(
            childUserId: 42,
            approvedGroups: [
              GuardianApprovedGroupRow(groupId: 'g1'),
            ],
          ),
        ]),
      ),
    );
    expect(find.text('Learner #42'), findsNothing);
    expect(find.textContaining('Learner #'), findsNothing);
    expect(find.text('Group'), findsNothing);
    expect(find.textContaining('0 min'), findsNothing);
    expect(find.textContaining('0 can-dos'), findsNothing);
    expect(find.text('45 min'), findsNothing);
  });

  testWidgets('limits still show a stored zero', (tester) async {
    await _pump(
      tester,
      GuardianLimitsProgressScreen(
        limitsService: _Limits([
          GuardianChildProgressRow(
            childUserId: 42,
            childDisplayName: 'Ada',
            minutesLearnedToday: 0,
            canDoVerifiedCount: 0,
            dailyMinutesLimit: 30,
            approvedGroups: const [],
          ),
        ]),
      ),
    );
    expect(find.text('Ada'), findsOneWidget);
    expect(find.textContaining('0 of 30 min today'), findsOneWidget);
    expect(find.textContaining('0 can-dos verified'), findsOneWidget);
  });

  testWidgets('failed limits load with nothing stored shows Retry', (
    tester,
  ) async {
    await _pump(
      tester,
      GuardianLimitsProgressScreen(
        limitsService: _Limits(
          const [],
          error: GuardianApiException(message: null),
        ),
      ),
    );
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('live Family dashboard paints stored names and Retry on failure', (
    tester,
  ) async {
    final RevivedSocialClient named = RevivedSocialClient(
      get: (String path) async => const <String, dynamic>{
        'ok': true,
        'links': <Object>[
          <String, Object>{'child_user_id': 42, 'child_name': 'Ada'},
          <String, Object>{'child_user_id': 7},
        ],
      },
      post: (String path, Map<String, dynamic> body) async =>
          const <String, dynamic>{'ok': false},
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RevivedFamilyDashboardScreen(
          key: const ValueKey('family-named'),
          client: named,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ada'), findsOneWidget);
    expect(find.text('Your learner'), findsNothing);
    expect(find.textContaining('Learner #'), findsNothing);

    final RevivedSocialClient failed = RevivedSocialClient(
      get: (String path) async {
        throw const SocialRequestException('The server did not return a result.');
      },
      post: (String path, Map<String, dynamic> body) async =>
          const <String, dynamic>{'ok': false},
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RevivedFamilyDashboardScreen(
          key: const ValueKey('family-failed'),
          client: failed,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(RevivedFamilyDashboardScreen.errorKey), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
    expect(find.byKey(RevivedFamilyDashboardScreen.emptyKey), findsNothing);
  });

  testWidgets('malformed Family hub payload is not an empty linked-children list', (
    tester,
  ) async {
    final RevivedSocialClient client = RevivedSocialClient(
      get: (String path) async => const <String, dynamic>{'ok': true},
      post: (String path, Map<String, dynamic> body) async =>
          const <String, dynamic>{'ok': false},
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: RevivedFamilyDashboardScreen(client: client),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(RevivedFamilyDashboardScreen.errorKey), findsOneWidget);
    expect(find.byKey(RevivedFamilyDashboardScreen.emptyKey), findsNothing);
    expect(find.text('Try again'), findsOneWidget);
  });
}
