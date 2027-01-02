import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/navigation/hub_learn.dart';
import 'package:lingafriq/screens/learning/learn_hub_pages.dart';
import 'package:lingafriq/screens/onboarding/placement_quiz_screen.dart';
import 'package:lingafriq/screens/onboarding/placement_test_screen.dart';
import 'package:lingafriq/screens/onboarding/steps/avatar_step.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/screens/onboarding/unified_onboarding_screen.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_app_exits.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_in_app.dart';
import 'package:lingafriq/screens/onboarding/v2/onboarding_entry.dart';
import 'package:lingafriq/screens/onboarding/v2/onboarding_journey.dart';
import 'package:lingafriq/services/notification_permission_service.dart';
import 'package:lingafriq/services/placement/cat_engine.dart';

import 'harness.dart';

Future<Rig> _member({List<String> lessons = const ['yo:family']}) async {
  final rig = await Rig.create(
    at: JourneyStep.home,
    profile: adult.copyWith(minutes: 10),
    progress: JourneyRecord(joined: true, lessons: lessons),
    prefs: {NotificationPermissionService.decisionKey: 'granted'},
  );
  rig.link.isSignedIn = true;
  return rig;
}

Widget _menu([VoidCallback? open]) => JourneyFrame(
  child: JourneyPage(
    children: [
      JourneyProfileMenu(openFeatures: open ?? () {}),
      const PathRetakeCard(language: 'yoruba'),
    ],
  ),
);

const _shell = JourneyAppHost(child: Scaffold(body: Text('shell')));

Future<void> _wait(WidgetTester t) async {
  await t.pump(JourneyAppHost.settle * 2);
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/wiring_test.dart'));

  group('entry', () {
    test('v2 by default, v1 behind the rollback switch', () async {
      final rig = await Rig.create();
      expect(onboardingEntry(rig.prefs), isA<OnboardingJourney>());
      await rig.prefs.setBool(onboardingForceV1Key, true);
      expect(onboardingEntry(rig.prefs), isA<UnifiedOnboardingScreen>());
    });

    test('existing users go home, guests pass through v2', () async {
      const home = SizedBox();
      final rig = await Rig.create();
      expect(afterSignIn(rig.prefs, seen: true, home: home), same(home));
      await JourneyProgressStore(
        rig.prefs,
      ).update((g) => g.copyWith(joined: true, guest: true));
      expect(
        afterSignIn(rig.prefs, seen: true, home: home),
        isA<OnboardingJourney>(),
      );
    });

    testWidgets('a guest who signed in elsewhere merges and enters', (t) async {
      final rig = await Rig.create(
        at: JourneyStep.home,
        progress: const JourneyRecord(joined: true, guest: true),
      );
      rig.link.isSignedIn = true;
      await rig.pump(t);
      await t.pumpAndSettle();
      expect(rig.outbox, hasLength(1));
      expect(rig.entered, 1);
      expect(hasGuestJourney(rig.prefs), isFalse);
    });

    testWidgets('sign-in has a way back', (t) async {
      final rig = await Rig.create();
      await rig.pump(
        t,
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () => Navigator.of(c).push(
              MaterialPageRoute<void>(
                builder: (_) => const JourneySignInHost(child: Text('login')),
              ),
            ),
            child: const Text('go'),
          ),
        ),
      );
      await t.tap(find.text('go'));
      await t.pumpAndSettle();
      await tapKey(t, 'journey-back');
      expect(find.text('login'), findsNothing);
    });
  });

  group('inside the app', () {
    testWidgets('lesson 2 offers the avatar once', (t) async {
      final rig = await _member();
      await rig.pump(t, home: _shell);
      await _wait(t);
      expect(find.byType(AvatarStep), findsNothing);

      await JourneyProgressStore.noteCompletedEndpoint(
        '/lessons/7/lessons/1/quiz_detail',
      );
      await _wait(t);
      expect(find.byType(AvatarStep), findsOneWidget);
      await tapKey(t, 'journey-skip');
      await _wait(t);
      expect(find.byType(AvatarStep), findsNothing);
      expect(rig.entered, 0);
      expect(JourneyProgressStore(rig.prefs).read().avatarOffered, isTrue);
    });

    testWidgets('the reminder waits for the first lesson', (t) async {
      final rig = await _member(lessons: []);
      await rig.prefs.remove(NotificationPermissionService.decisionKey);
      await rig.pump(t, home: _shell);
      await _wait(t);
      expect(key('journey-skip'), findsNothing);
      await JourneyProgressStore.noteAppLesson('a');
      await _wait(t);
      await tapKey(t, 'journey-skip');
      await _wait(t);
      expect(
        rig.prefs.getString(NotificationPermissionService.decisionKey),
        'declined',
      );
    });

    testWidgets('profile menu locks the avatar and opens the plan', (t) async {
      final rig = await _member();
      var opened = 0;
      await rig.pump(t, home: _menu(() => opened++));
      expect(find.text('Unlocks after lesson 2'), findsOneWidget);
      await tapKey(t, 'me-features');
      expect(opened, 1);
      await tapKey(t, 'me-plan');
      expect(find.byType(PlanSettingsScreen), findsOneWidget);
    });

    testWidgets('learners from v1 only get the features row', (t) async {
      final rig = await Rig.create();
      await rig.pump(t, home: _menu());
      expect(key('me-features'), findsOneWidget);
      expect(key('avatar-entry'), findsNothing);
    });
  });

  group('F-012 retake', () {
    Future<void> retake(WidgetTester t, Map<String, dynamic>? server) async {
      final rig = await _member();
      await rig.pump(
        t,
        size: const Size(800, 1600),
        home: ScreenUtilInit(
          designSize: phone,
          builder: (_, _) => const LearnPathPage(
            onRetry: null,
            units: [
              LearnUnit(id: 'a', title: 'Greetings', cefr: 'A1'),
              LearnUnit(id: 'b', title: 'Market', cefr: 'B1'),
            ],
          ),
        ),
      );
      final nav = t.state<NavigatorState>(find.byType(Navigator));
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => ScreenUtilInit(
            designSize: phone,
            builder: (_, _) => PlacementQuizScreen(
              language: 'yo',
              onComplete: nav.maybePop,
              hasInternet: () async => true,
              loadItems: (_) async => [
                for (var i = 0; i < CatEngine.minimumBank; i++)
                  ReviewedPlacementItem(
                    id: 'i$i',
                    skill: 'reading',
                    prompt: 'Prompt $i',
                    options: const ['Yes', 'No'],
                    correctIndex: 0,
                    a: 1.2,
                    b: -1.5 + i * 0.3,
                  ),
              ],
              submitResults: (_) async => server,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      for (var i = 0; i < CatEngine.maximumLength; i++) {
        if (find.text('Yes').evaluate().isEmpty) break;
        await t.tap(find.text('Yes').first);
        await t.pump();
        await t.tap(find.text('Continue'));
        await t.pumpAndSettle();
      }
      await t.tap(find.text('Continue'));
      await t.pumpAndSettle();
    }

    testWidgets('a validated result moves the path', (t) async {
      await retake(t, {'validated': true, 'cefr_level': 'B1'});
      expect(find.textContaining('You are here'), findsOneWidget);
      expect(find.text('Level B1'), findsOneWidget);
      expect(await readPathLevel('swahili'), isNull);
    });

    testWidgets('an unvalidated result leaves the path alone', (t) async {
      await retake(t, {'cefr_level': 'B1'});
      expect(find.textContaining('You are here'), findsNothing);
    });
  });

  screenGoldens('in_app', _member, home: _menu());
}
