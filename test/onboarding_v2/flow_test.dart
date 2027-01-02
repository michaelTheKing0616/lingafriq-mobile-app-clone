import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/journey_voice_service.dart';
import 'package:lingafriq/services/onboarding_state_service.dart';

import 'harness.dart';

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/flow_test.dart'));

  testWidgets('F-148: first word in few taps, then lesson and sync', (
    t,
  ) async {
    final rig = await Rig.create();
    rig.mic.now = MicAccess.unavailable;
    await rig.pump(t);
    var taps = 0;
    Future<void> tap(String k) async {
      taps++;
      await tapKey(t, k);
    }

    await tap('journey-next');
    await tap('journey-next');
    await tap('lang-yo');
    await tap('journey-next');
    await t.enterText(find.byType(EditableText), '1996');
    await tap('journey-next');
    await tap('said-it');
    // Budget: 6 s per tap plus 15 s to type a year stays under 60 s.
    expect(taps * 6 + 15, lessThanOrEqualTo(60));
    expect(rig.sent('first_word_spoken'), hasLength(1));

    await next(t);
    await tapKey(t, 'exp-some');
    await next(t);
    await tapKey(t, 'place-skip');
    await tapKey(t, 'goal-travel');
    await tapKey(t, 'minutes-5');
    await next(t);
    await tapKey(t, 'days-5');
    await next(t);
    expect(rig.step, JourneyStep.plan);
    await next(t);

    final plan = rig.container.read(learningPlanProvider)!;
    for (final e in buildLesson(plan.path.first, plan.language, minutes: 5)) {
      if (e.isChoice) {
        await tapKey(t, 'option-${e.word.id}');
        await tapKey(t, 'lesson-check');
      }
      if (e.kind == ExerciseKind.speak) await tapKey(t, 'said-it');
      await next(t);
    }
    expect(rig.step, JourneyStep.complete);
    await next(t);
    await tapKey(t, 'link-google');
    await tapKey(t, 'journey-skip');
    expect(rig.entered, 1);

    final body = rig.link.merged.single;
    expect(body['learning_language'], 'yo');
    expect(jsonEncode(body), isNot(contains('1996')));
    final stored = jsonDecode(
      rig.prefs.getString(OnboardingStateService.storageKey)!,
    );
    expect(stored['steps']['1']['profile']['placement']['mode'], 'skipped');
    expect(rig.prefs.getString('onboarding_complete'), 'true');
    expect(rig.prefs.getBool('onboarding_seen'), isTrue);
    expect(rig.prefs.getInt('daily_duration'), 5);
    expect(rig.sent('onboarding_step_entered').length, greaterThan(10));
  });

  testWidgets('F-148: skipping every optional step reaches home', (t) async {
    final rig = await Rig.create(at: JourneyStep.firstWord);
    await rig.pump(t);
    while (rig.step != JourneyStep.home) {
      await tapKey(
        t,
        rig.step == JourneyStep.lesson ? 'journey-back' : 'journey-skip',
      );
    }
    expect(rig.sent('save_prompt_shown'), isEmpty);
  });

  group('persistence', () {
    test('resumes on the same step after a kill', () async {
      final rig = await Rig.create(at: JourneyStep.goal);
      final c = await rig.boot();
      c.update((p) => p.copyWith(minutes: 15));
      c.advance(JourneyStep.goal);
      await c.settled;
      await rig.boot();
      expect(rig.step, JourneyStep.rhythm);
      expect(rig.profile.minutes, 15);
      expect(rig.state.stack.last, JourneyStep.goal);
    });

    test('resumes mid-lesson', () async {
      final rig = await Rig.create(at: JourneyStep.plan);
      final c = await rig.boot();
      c.startLesson('market');
      c.moveLesson(3);
      await c.settled;
      await rig.boot();
      expect(rig.state.lessonIndex, 3);
      expect(rig.state.lessonUnit, 'market');
    });

    test('migrates v1 answers', () async {
      final rig = await Rig.create();
      await OnboardingStateService(rig.prefs).saveStep(
        step: 1,
        answer: {
          'learning_language': 'sw',
          'learning_reasons': ['business'],
          'self_reported_level': 'basic',
          'daily_duration_minutes': 20,
        },
      );
      await rig.boot();
      expect(rig.step, JourneyStep.age);
      expect(rig.profile.goals, [Goal.work]);
      expect(rig.profile.experience, Experience.conversational);
      expect(rig.profile.migrated, isTrue);
    });

    test('a forged snapshot cannot skip the guardian', () async {
      final rig = await Rig.create(
        at: JourneyStep.home,
        prefs: {'registration_birth_year': 2019},
      );
      await rig.boot();
      expect(rig.step, JourneyStep.guardian);
    });

    test('double taps advance once', () async {
      final rig = await Rig.create();
      final c = await rig.boot();
      c
        ..advance(JourneyStep.welcome)
        ..advance(JourneyStep.welcome);
      expect(rig.step, JourneyStep.promise);
    });

    test('changing language clears language answers', () async {
      final rig = await Rig.create(
        at: JourneyStep.language,
        profile: adult.copyWith(firstWord: FirstWordOutcome.spoken),
      );
      (await rig.boot()).chooseLanguage('ig');
      expect(rig.profile.firstWord, isNull);
    });

    test('signed-in learners skip save and sync through the outbox', () async {
      final rig = await Rig.create(
        at: JourneyStep.complete,
        progress: const JourneyRecord(lessons: ['yo:family']),
      );
      rig.link.isSignedIn = true;
      final c = await rig.boot();
      c.advance(JourneyStep.complete);
      expect(rig.step, JourneyStep.reminder);
      c.skip(JourneyStep.reminder);
      await c.settled;
      await Future<void>.delayed(Duration.zero);
      await c.settled;
      await Future<void>.delayed(Duration.zero);
      expect(rig.outbox, hasLength(1));
      expect(rig.state.finished, isTrue);
    });
  });
}
