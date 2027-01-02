import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/models/game/game_session_model.dart';
import 'package:lingafriq/my_app.dart';
import 'package:lingafriq/navigation/hub_village.dart';
import 'package:lingafriq/navigation/minor_gates.dart';
import 'package:lingafriq/navigation/play_game_launch.dart';
import 'package:lingafriq/providers/age_policy_provider.dart';
import 'package:lingafriq/providers/gamification_services_provider.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/classroom/classroom_roster_screen.dart';
import 'package:lingafriq/screens/classroom/classroom_student_requests_screen.dart';
import 'package:lingafriq/screens/classroom/live_classroom_screen.dart';
import 'package:lingafriq/screens/classroom/speaker_queue_screen.dart';
import 'package:lingafriq/screens/home_screen.dart';
import 'package:lingafriq/screens/media/import_media_screen_enhanced.dart';
import 'package:lingafriq/screens/social/challenge_friend_screen.dart';
import 'package:lingafriq/screens/tabs_view/app_drawer/app_drawer.dart';
import 'package:lingafriq/screens/tabs_view/app_drawer/app_drawer_material3.dart';
import 'package:lingafriq/screens/village/matching_pairs_screen.dart';
import 'package:lingafriq/screens/village/villages_hub_screen.dart';
import 'package:lingafriq/services/classroom/classroom_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/adult_age_policy.dart';

class _PendingPolicy extends AgePolicyNotifier {
  @override
  Future<AgePolicyState> build() => Completer<AgePolicyState>().future;
}

class _FailingPolicy extends AgePolicyNotifier {
  @override
  Future<AgePolicyState> build() async => throw StateError('no policy');
}

class _FakeClassroom extends ClassroomService {
  _FakeClassroom() : super(Dio());

  int queueLoads = 0;

  @override
  Future<Map<String, dynamic>> getRosterV2(String tribeId) async =>
      <String, dynamic>{
        'classroom': <String, dynamic>{
          'privacy': <String, dynamic>{'share_roster_emails': false},
        },
        'roster': <Map<String, dynamic>>[],
      };

  @override
  Future<Map<String, dynamic>> getSpeakerQueue(String tribeId) async {
    queueLoads++;
    return <String, dynamic>{
      'is_host': false,
      'waiting': <Map<String, dynamic>>[],
      'queue_total': 0,
    };
  }
}

const List<String> _gatedRoutes = <String>[
  'village-cafe',
  'practice-room-setup',
  'practice-session',
  'practice-room-collaborative',
  'session-summary',
  'village-circles',
  'tribe-hub',
  'tribe-discovery',
  'my-tribe',
  'tribe-selection',
  'tribe_selection',
  'tribe',
  'tribe_vs_tribe',
  'tribal-duel',
  'inter-tribe-leaderboard',
  'challenge-friend',
  'friend-quests',
  'create-friend-quest',
  'friend-profile',
  'social-hub',
  'connections',
  'ancestral_tree',
  'micro-mentor-hub',
  'village/school/teacher',
  'classroom-student-requests-v2',
  'classroom-roster-v2',
  'classroom-assignments-v2',
  'classroom-privacy-v2',
  'village/radio/following',
  'village/radio/scheduled',
  'village/contact-info',
  'village/moderation',
  'village/chat-welcome',
  'wa-status',
  'wa-status-create',
  'wa-status-view',
  'wa-starred',
  'wa-media-gallery',
  'x-compose',
  'x-post-detail',
  'x-notifications',
  'x-explore',
  'x-lists',
  'x-profile',
  'explore-community',
  'search-community',
  'community-profile',
  'ugc',
  'village/verify',
  'village/contribute',
];

const List<String> _openRoutes = <String>[
  'villages',
  'villages-hub',
  'games',
  'matching-pairs',
  'flashcard-focus',
  'curriculum',
  'classroom-lobby',
  'live-classroom',
  'classroom-notes',
  'family-hub',
  'elder-hut',
];

const List<String> _gatedVillagePaths = <String>[
  VillageRoutes.circles,
  VillageRoutes.square,
  VillageRoutes.chats,
  VillageRoutes.chatSearch,
  VillageRoutes.contactInfo,
  VillageRoutes.moderation,
  VillageRoutes.chatWelcome,
  VillageRoutes.status,
  VillageRoutes.clips,
  VillageRoutes.radio,
  VillageRoutes.radioFollowing,
  VillageRoutes.radioScheduled,
  VillageRoutes.corrections,
  VillageRoutes.create,
  VillageRoutes.verify,
  VillageRoutes.contribute,
  VillageRoutes.teacher,
];

const Key _content = ValueKey<String>('gated-content');

late SharedPreferences _prefs;

Widget _host(
  Widget child,
  AgePolicyNotifier Function() policy, {
  double scale = 1,
  Brightness brightness = Brightness.light,
  RouteFactory? onGenerateRoute,
  ClassroomService? classroom,
}) {
  return ProviderScope(
    key: UniqueKey(),
    retry: (_, _) => null,
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        SharedPreferencesProvider(_prefs),
      ),
      agePolicyProvider.overrideWith(policy),
      if (classroom != null)
        classroomServiceProvider.overrideWithValue(classroom),
    ],
    child: ScreenUtilInit(
      designSize: const Size(390, 844),
      builder: (_, _) => MaterialApp(
        theme: ThemeData(brightness: brightness),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        onGenerateRoute: onGenerateRoute,
        builder: (BuildContext context, Widget? routed) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: routed!,
        ),
        home: child,
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _store(String? band) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'registration_age_band': ?band,
  });
  _prefs = await SharedPreferences.getInstance();
}

Widget _gate([MinorGateSurface surface = MinorGateSurface.publicFeed]) =>
    MinorGate(
      surface: surface,
      child: const SizedBox(key: _content),
    );

VillageAudience _hubAudience(WidgetTester tester) =>
    tester.widget<VillageHub>(find.byType(VillageHub)).audience;

MinorGateAudience _audience(String? band, {bool blocked = false}) =>
    MinorGates.audienceFor(
      AgePolicyState(ageBand: band, socialSurfacesBlocked: blocked),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final AppLocalizations l10n = l10nEn();

  setUp(() => _store(null));

  group('age band rules', () {
    test('only a confirmed adult band is adult', () {
      expect(_audience('adult'), MinorGateAudience.adult);
      expect(_audience(' Adult '), MinorGateAudience.adult);
      expect(_audience('teen', blocked: true), MinorGateAudience.teen);
      expect(_audience('teen'), MinorGateAudience.teen);
      expect(_audience('child', blocked: true), MinorGateAudience.child);
      expect(_audience('under_13'), MinorGateAudience.child);
    });

    test('missing, unknown and unrecognised bands are unknown', () {
      for (final String? band in <String?>[null, '', 'unknown', 'grown-up']) {
        expect(_audience(band), MinorGateAudience.unknown, reason: '$band');
      }
      expect(MinorGates.audienceFor(null), MinorGateAudience.unknown);
    });

    test('an adult band the server blocks is not adult', () {
      expect(_audience('adult', blocked: true), MinorGateAudience.unknown);
    });

    test('loading and failed policies are unknown', () {
      expect(
        MinorGates.audienceOf(const AsyncLoading<AgePolicyState>()),
        MinorGateAudience.unknown,
      );
      expect(
        MinorGates.audienceOf(
          AsyncError<AgePolicyState>(StateError('x'), StackTrace.empty),
        ),
        MinorGateAudience.unknown,
      );
    });

    test('social surfaces open for adults only', () {
      for (final MinorGateSurface surface in MinorGateSurface.values) {
        if (!surface.isSocial) continue;
        for (final MinorGateAudience audience in MinorGateAudience.values) {
          expect(
            MinorGates.decide(surface, audience),
            audience == MinorGateAudience.adult
                ? MinorGateDecision.open
                : MinorGateDecision.locked,
            reason: '$surface $audience',
          );
        }
      }
    });

    test('School opens for teens and keeps the under-13 guardian path', () {
      MinorGateDecision school(MinorGateAudience a) =>
          MinorGates.decide(MinorGateSurface.school, a);
      expect(school(MinorGateAudience.adult), MinorGateDecision.open);
      expect(school(MinorGateAudience.teen), MinorGateDecision.open);
      expect(
        school(MinorGateAudience.child),
        MinorGateDecision.guardianConsent,
      );
      expect(school(MinorGateAudience.unknown), MinorGateDecision.locked);
    });

    test('solo games open for everyone', () {
      for (final MinorGateAudience audience in MinorGateAudience.values) {
        expect(
          MinorGates.decide(MinorGateSurface.soloGame, audience),
          MinorGateDecision.open,
        );
      }
      for (final GameType type in <GameType>[
        GameType.conversationRelay,
        GameType.liarLiar,
        GameType.multilingualRelayRace,
        GameType.snakesAndLaddersCultural,
        GameType.ludoLanguage,
        GameType.whotCardGame,
      ]) {
        expect(
          MinorGates.surfaceForRoute(type.name),
          MinorGateSurface.soloGame,
          reason: type.name,
        );
      }
    });

    test('a caller can narrow the audience but never widen it', () {
      expect(
        MinorGates.narrower(MinorGateAudience.teen, MinorGateAudience.adult),
        MinorGateAudience.teen,
      );
      expect(
        MinorGates.narrower(MinorGateAudience.adult, MinorGateAudience.child),
        MinorGateAudience.child,
      );
      expect(
        MinorGates.narrower(MinorGateAudience.unknown, MinorGateAudience.child),
        MinorGateAudience.unknown,
      );
    });
  });

  group('named routes', () {
    Future<BuildContext> context(WidgetTester tester) async {
      late BuildContext captured;
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (BuildContext c) {
              captured = c;
              return const SizedBox.shrink();
            },
          ),
          () => FixedAgePolicy('teen'),
        ),
      );
      return captured;
    }

    Widget build(BuildContext c, String name) {
      final Route<dynamic>? route = generateAppRoute(RouteSettings(name: name));
      return (route! as MaterialPageRoute<dynamic>).builder(c);
    }

    testWidgets('every social route is wrapped in the gate', (tester) async {
      final BuildContext c = await context(tester);
      for (final String name in _gatedRoutes) {
        expect(build(c, name), isA<MinorGate>(), reason: name);
        expect(build(c, '/$name'), isA<MinorGate>(), reason: '/$name');
      }
    });

    testWidgets('a push notification route is locked for a teen', (
      tester,
    ) async {
      await _pump(
        tester,
        _host(
          Builder(builder: (BuildContext c) => build(c, '/tribe_vs_tribe')),
          () => FixedAgePolicy('teen'),
        ),
      );
      expect(find.byKey(MinorGateLockedPage.pageKey), findsOneWidget);
    });

    testWidgets('learning, School and solo game routes stay open', (
      tester,
    ) async {
      final BuildContext c = await context(tester);
      for (final String name in _openRoutes) {
        expect(build(c, name), isNot(isA<MinorGate>()), reason: name);
      }
    });
  });

  group('MinorGate', () {
    testWidgets('shows the content to an adult', (tester) async {
      await _pump(tester, _host(_gate(), () => FixedAgePolicy('adult')));
      expect(find.byKey(_content), findsOneWidget);
    });

    testWidgets('never builds the content while loading or on error', (
      tester,
    ) async {
      await _pump(tester, _host(_gate(), _PendingPolicy.new));
      expect(find.byKey(_content), findsNothing);
      expect(find.byKey(MinorGate.checkingKey), findsOneWidget);

      await _pump(tester, _host(_gate(), _FailingPolicy.new));
      expect(find.byKey(_content), findsNothing);
      expect(find.byKey(MinorGateLockedPage.pageKey), findsOneWidget);
    });

    testWidgets('explains the lock to minors and to unknown age', (
      tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await _pump(tester, _host(_gate(), () => FixedAgePolicy('teen')));
      expect(find.byKey(_content), findsNothing);
      expect(find.text(l10n.p3052GateMinorBody), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          '${l10n.p3052GateTitle}. ${l10n.p3052GateMinorBody}',
        ),
        findsOneWidget,
      );
      await _pump(tester, _host(_gate(), () => FixedAgePolicy(null)));
      expect(find.text(l10n.p3052GateUnknownBody), findsOneWidget);
      handle.dispose();
    });

    testWidgets('closes again when the policy turns restrictive', (
      tester,
    ) async {
      await _pump(tester, _host(_gate(), () => FixedAgePolicy('adult')));
      expect(find.byKey(_content), findsOneWidget);
      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byKey(_content)),
      );
      container.read(agePolicyProvider.notifier).state = const AsyncData(
        AgePolicyState(ageBand: 'teen', socialSurfacesBlocked: true),
      );
      await tester.pump();
      expect(find.byKey(_content), findsNothing);
    });

    testWidgets('goes back and opens Family hub', (tester) async {
      final List<String?> opened = <String?>[];
      await _pump(
        tester,
        _host(
          Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => _gate())),
              child: const Text('open'),
            ),
          ),
          () => FixedAgePolicy('child'),
          onGenerateRoute: (RouteSettings settings) {
            opened.add(settings.name);
            return MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const Text('family'),
            );
          },
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MinorGateLockedPage.familyKey));
      await tester.pumpAndSettle();
      expect(opened, <String>['/family-hub']);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(MinorGateLockedPage.backKey));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });

    for (final Brightness brightness in Brightness.values) {
      testWidgets('fits 200% text in ${brightness.name} mode', (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await _pump(
          tester,
          _host(
            _gate(),
            () => FixedAgePolicy('teen'),
            scale: 2,
            brightness: brightness,
          ),
        );
        expect(tester.takeException(), isNull);
        for (final Key key in <Key>[
          MinorGateLockedPage.backKey,
          MinorGateLockedPage.familyKey,
        ]) {
          await tester.ensureVisible(find.byKey(key));
          await tester.pumpAndSettle();
          expect(
            tester.getSize(find.byKey(key)).height,
            greaterThanOrEqualTo(48),
          );
        }
      });
    }
  });

  group('Village hub', () {
    testWidgets('derives the audience from the age policy', (tester) async {
      const Map<String?, VillageAudience> expected = <String?, VillageAudience>{
        'adult': VillageAudience.adult,
        'teen': VillageAudience.teen,
        'child': VillageAudience.minor,
        null: VillageAudience.unknown,
      };
      for (final MapEntry<String?, VillageAudience> e in expected.entries) {
        await _pump(
          tester,
          _host(const VillagesHubScreen(), () => FixedAgePolicy(e.key)),
        );
        expect(_hubAudience(tester), e.value, reason: '${e.key}');
      }
    });

    testWidgets('fails closed while loading and on error', (tester) async {
      for (final AgePolicyNotifier Function() policy
          in <AgePolicyNotifier Function()>[
            _PendingPolicy.new,
            _FailingPolicy.new,
          ]) {
        await _pump(tester, _host(const VillagesHubScreen(), policy));
        expect(_hubAudience(tester), VillageAudience.unknown);
      }
    });

    testWidgets('an adult argument cannot widen a teen audience', (
      tester,
    ) async {
      await _pump(
        tester,
        _host(
          const VillagesHubScreen(audience: VillageAudience.adult),
          () => FixedAgePolicy('teen'),
        ),
      );
      expect(_hubAudience(tester), VillageAudience.teen);
    });

    test('every registered social place is gated for non-adults', () {
      for (final VillagePlace place in VillageRoutes.places) {
        final bool gated = _gatedVillagePaths.contains(place.path);
        expect(place.guardianGated, gated, reason: place.id);
        for (final VillageAudience audience in VillageAudience.values) {
          if (audience == VillageAudience.adult) continue;
          expect(
            villageGate(place, audience) == VillageGateKind.guardian,
            gated,
            reason: '${place.id} $audience',
          );
        }
      }
    });

    for (final String? band in <String?>['teen', 'child', null]) {
      testWidgets('deep links stay locked for ${band ?? 'unknown'}', (
        tester,
      ) async {
        await _pump(
          tester,
          _host(const VillagesHubScreen(), () => FixedAgePolicy(band)),
        );
        final NavigatorState nav = tester.state<NavigatorState>(
          find.descendant(
            of: find.byType(VillageHub),
            matching: find.byType(Navigator),
          ),
        );
        for (final String path in _gatedVillagePaths) {
          unawaited(
            nav.pushNamed<void>(
              path,
              arguments: const VillageOpen(anyway: true),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(VillageHub.lockedKey),
            findsOneWidget,
            reason: path,
          );
          nav.pop();
          await tester.pumpAndSettle();
        }
      });
    }

    testWidgets('a teen opens School without the teacher dashboard', (
      tester,
    ) async {
      await _store('teen');
      await _pump(
        tester,
        _host(
          const VillagesHubScreen(initialRoute: VillageRoutes.school),
          () => FixedAgePolicy('teen'),
        ),
      );
      expect(find.byKey(VillageSchoolPage.pageKey), findsOneWidget);
      expect(find.byType(LiveClassroomScreen), findsOneWidget);
      expect(find.byKey(VillageHub.teacherKey), findsNothing);
      expect(find.byType(ClassroomGuardianConsentPage), findsNothing);
    });

    testWidgets('under 13 keeps the School guardian path', (tester) async {
      await _pump(
        tester,
        _host(
          const VillagesHubScreen(initialRoute: VillageRoutes.school),
          () => FixedAgePolicy('child'),
        ),
      );
      expect(find.byType(ClassroomGuardianConsentPage), findsOneWidget);
    });

    testWidgets('unknown age does not open School', (tester) async {
      await _store('adult');
      await _pump(
        tester,
        _host(
          const VillagesHubScreen(initialRoute: VillageRoutes.school),
          () => FixedAgePolicy('adult', blocked: true),
        ),
      );
      expect(find.byType(LiveClassroomScreen), findsNothing);
      expect(find.byKey(MinorGateLockedPage.pageKey), findsOneWidget);
    });
  });

  group('classroom and content entry points', () {
    const Key requestsButton = ValueKey<String>('roster-student-requests');

    Future<void> openRequests(WidgetTester tester, String? band) async {
      await _pump(
        tester,
        _host(
          const ClassroomRosterScreen(tribeId: 'tribe-1', tribeName: 'Igbo'),
          () => FixedAgePolicy(band),
          classroom: _FakeClassroom(),
        ),
      );
      await tester.tap(find.byKey(requestsButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    for (final String? band in <String?>['teen', 'child', null]) {
      testWidgets('roster requests button is locked for $band', (tester) async {
        await openRequests(tester, band);
        expect(find.byKey(MinorGateLockedPage.pageKey), findsOneWidget);
        expect(find.byType(ClassroomStudentRequestsScreen), findsNothing);
      });
    }

    testWidgets('roster requests button opens for an adult', (tester) async {
      await openRequests(tester, 'adult');
      expect(find.byType(ClassroomStudentRequestsScreen), findsOneWidget);
      // Let the screen's own request timers run out.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(minutes: 1));
    });

    test('classroom teacher routes map to teacher tools', () {
      for (final String name in <String>[
        'classroom-roster-v2',
        'classroom-assignments-v2',
        'classroom-privacy-v2',
      ]) {
        expect(
          MinorGates.surfaceForRoute(name),
          MinorGateSurface.teacherTools,
          reason: name,
        );
      }
    });

    Future<_FakeClassroom> openQueue(WidgetTester tester, String? band) async {
      await _store(band);
      final _FakeClassroom classroom = _FakeClassroom();
      final Route<dynamic> route = generateAppRoute(
        const RouteSettings(
          name: '/speaker-queue',
          arguments: <String, dynamic>{'tribeId': 'tribe-1'},
        ),
      )!;
      await _pump(
        tester,
        _host(
          Builder(builder: (route as MaterialPageRoute<dynamic>).builder),
          () => FixedAgePolicy(band),
          classroom: classroom,
        ),
      );
      return classroom;
    }

    testWidgets('speaker queue sends a child to guardian consent', (
      tester,
    ) async {
      final _FakeClassroom classroom = await openQueue(tester, 'child');
      expect(find.byType(ClassroomGuardianConsentPage), findsOneWidget);
      expect(find.byType(SpeakerQueueScreen), findsNothing);
      expect(classroom.queueLoads, 0);
    });

    testWidgets('speaker queue stays closed for unknown age', (tester) async {
      final _FakeClassroom classroom = await openQueue(tester, null);
      expect(find.byType(AgeRestrictedSurfaceScreen), findsOneWidget);
      expect(find.byType(SpeakerQueueScreen), findsNothing);
      expect(classroom.queueLoads, 0);
    });

    for (final String band in <String>['teen', 'adult']) {
      testWidgets('speaker queue opens for $band', (tester) async {
        final _FakeClassroom classroom = await openQueue(tester, band);
        expect(find.byType(SpeakerQueueScreen), findsOneWidget);
        expect(classroom.queueLoads, 1);
      });
    }

    for (final String? band in <String?>['adult', 'teen', 'child', null]) {
      testWidgets('saving an imported lesson as content for $band', (
        tester,
      ) async {
        var saved = 0;
        await _pump(
          tester,
          _host(
            Scaffold(
              body: Center(
                child: ImportMediaSaveLessonButton(onSave: () => saved++),
              ),
            ),
            () => FixedAgePolicy(band),
          ),
        );
        if (band == 'adult') {
          await tester.tap(find.text('Save Lesson'));
          await tester.pump(const Duration(seconds: 1));
          expect(saved, 1);
        } else {
          expect(find.text('Save Lesson'), findsNothing);
        }
      });
    }
  });

  group('Play and drawer', () {
    testWidgets('Challenge a Friend from Play is locked for a teen', (
      tester,
    ) async {
      var back = 0;
      await _pump(
        tester,
        _host(
          PlayGameLaunchPage(gameKey: 'challenge-friend', onBack: () => back++),
          () => FixedAgePolicy('teen'),
        ),
      );
      expect(find.byType(ChallengeFriendScreen), findsNothing);
      await tester.tap(find.byKey(MinorGateLockedPage.backKey));
      expect(back, 1);
    });

    testWidgets('a solo game from Play stays open for a child', (tester) async {
      await _pump(
        tester,
        _host(
          PlayGameLaunchPage(gameKey: 'matching-pairs', onBack: () {}),
          () => FixedAgePolicy('child'),
        ),
      );
      expect(find.byType(MatchingPairsScreen), findsOneWidget);
    });

    for (final (String name, Widget drawer, List<String> social)
        in <(String, Widget, List<String>)>[
          (
            'live drawer',
            const AppDrawerMaterial3(),
            <String>[
              l10n.shellCreateContent,
              'Micro‑Mentors',
              l10n.shellMyTribes,
              l10n.shellPracticeRooms,
            ],
          ),
          (
            'classic drawer',
            const AppDrawer(),
            <String>[
              l10n.shellCreateContent,
              l10n.shellCommunityFeed,
              'Micro‑Mentors',
              l10n.shellMyTribes,
              l10n.shellSocialHub,
              l10n.shellFriendQuests,
            ],
          ),
        ]) {
      for (final String band in <String>['adult', 'teen', 'unknown']) {
        testWidgets('$name social entries for $band', (tester) async {
          tester.view.physicalSize = const Size(390, 6000);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await _pump(
            tester,
            _host(Scaffold(body: drawer), () => FixedAgePolicy(band)),
          );
          for (final String label in social) {
            expect(
              find.text(label, skipOffstage: false),
              band == 'adult' ? findsOneWidget : findsNothing,
              reason: label,
            );
          }
          expect(
            find.text(l10n.shellLanguageVillages, skipOffstage: false),
            findsOneWidget,
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        });
      }
    }
  });
}
