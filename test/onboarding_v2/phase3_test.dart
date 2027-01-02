import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/services/age_band_service.dart';

import 'package:lingafriq/services/journey_voice_service.dart';

import 'harness.dart';

final _some = adult.copyWith(experience: Experience.some);
final _timed = adult.copyWith(minutes: 10, goals: [Goal.family]);

Future<Rig> _place() => Rig.create(at: JourneyStep.placement, profile: _some);

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/phase3_test.dart'));

  testWidgets('a beginner skips placement', (t) async {
    final rig = await Rig.create(at: JourneyStep.experience);
    await rig.pump(t);
    await tapKey(t, 'exp-beginner');
    await next(t);
    expect(rig.step, JourneyStep.goal);
  });

  testWidgets('some experience opens placement', (t) async {
    final rig = await Rig.create(at: JourneyStep.experience);
    await rig.pump(t);
    await tapKey(t, 'exp-some');
    await next(t);
    expect(rig.step, JourneyStep.placement);
  });

  group('P3-078 placement', () {
    testWidgets('adaptive run mixes skills and sets a start', (t) async {
      final rig = await _place()
        ..bank = irtBank();
      await rig.pump(t);
      await next(t);
      expect(find.text('What did you hear?'), findsOneWidget);
      while (key('dont-know').evaluate().isNotEmpty) {
        await tapKey(
          t,
          key('irt-0').evaluate().isNotEmpty ? 'irt-0' : 'dont-know',
        );
      }
      final r = rig.profile.placement!;
      expect(r.mode, PlacementMode.adaptive);
      expect(r.itemIds.length, inInclusiveRange(3, 4));
      expect(r.abilities.keys, containsAll(['listening', 'reading']));
      expect(r.startUnit, greaterThan(1));
      expect(r.validated, isFalse);
      await next(t);
      expect(rig.step, JourneyStep.goal);
    });

    testWidgets('a small bank falls back to an unscored ladder', (t) async {
      final rig = await _place();
      rig.mic.now = MicAccess.unavailable;
      await rig.pump(t);
      expect(key('place-warmup'), findsOneWidget);
      expect(rig.sent('placement_fallback'), hasLength(1));
      await next(t);
      final ladder = buildLadder(pack.find('yo')!);
      for (final e in ladder) {
        await tapKey(t, e.isChoice ? 'option-${e.word.id}' : 'said-it');
      }
      await next(t);
      final r = rig.profile.placement!;
      expect(r.mode, PlacementMode.ladder);
      expect(r.abilities, isEmpty);
      expect(r.level, 'A1');
      expect(r.knownThemes, hasLength(3));
    });

    testWidgets('skip starts at A1 and is saved', (t) async {
      final rig = await _place();
      await rig.pump(t);
      await tapKey(t, 'place-skip');
      await rig.controller.settled;
      expect(rig.step, JourneyStep.goal);
      expect(rig.profile.placement!.mode, PlacementMode.skipped);
      expect(rig.prefs.getBool('placement_beginner_skip'), isTrue);
      expect(rig.prefs.getString('placement_start_level'), 'A1');
    });

    testWidgets('the starting unit is editable later', (t) async {
      final rig = await Rig.create(
        at: JourneyStep.home,
        profile: _timed,
        progress: const JourneyRecord(joined: true, guest: true),
      );
      await rig.pump(t, home: const JourneyFrame(child: PlanSettingsScreen()));
      await tapKey(t, 'start-3');
      expect(rig.container.read(learningPlanProvider)!.startUnit, 3);
      await tapKey(t, 'minutes-20');
      expect(rig.profile.minutes, 20);
    });
  });

  group('P3-079 goal', () {
    testWidgets('goal and time share one screen', (t) async {
      final rig = await Rig.create(at: JourneyStep.goal);
      await rig.pump(t);
      for (final m in [5, 10, 15, 20]) {
        expect(key('minutes-$m'), findsOneWidget);
      }
      await tapKey(t, 'goal-heritage');
      await tapKey(t, 'minutes-15');
      await next(t);
      expect(rig.profile.goals, [Goal.heritage]);
      expect(rig.profile.minutes, 15);
      expect(
        rig.container.read(learningPlanProvider)!.units.first.theme,
        StarterTheme.family,
      );
      expect(rig.step, JourneyStep.rhythm);
    });

    testWidgets('teens are not offered the partner goal', (t) async {
      final rig = await Rig.create(
        at: JourneyStep.goal,
        profile: adult.copyWith(ageBand: AgeBand.teen),
      );
      await rig.pump(t);
      expect(key('goal-partner'), findsNothing);
    });

    testWidgets('skipping goals also skips rhythm', (t) async {
      final rig = await Rig.create(at: JourneyStep.goal);
      await rig.pump(t);
      await tapKey(t, 'journey-skip');
      expect(rig.step, JourneyStep.plan);
    });
  });

  testWidgets('rhythm saves days and time of day', (t) async {
    final rig = await Rig.create(at: JourneyStep.rhythm, profile: _timed);
    await rig.pump(t);
    await tapKey(t, 'days-3');
    expect(find.text('30 minutes a week'), findsOneWidget);
    await tapKey(t, 'part-evening');
    await next(t);
    expect(rig.profile.daysPerWeek, 3);
    expect(rig.profile.dayPart, DayPart.evening);
    expect(rig.step, JourneyStep.plan);
  });

  screenGoldens('experience', () => Rig.create(at: JourneyStep.experience));
  screenGoldens('placement', _place);
  screenGoldens('placement_item', _place, act: next);
  screenGoldens(
    'goal',
    () => Rig.create(at: JourneyStep.goal, profile: _timed),
  );
  screenGoldens(
    'rhythm',
    () => Rig.create(
      at: JourneyStep.rhythm,
      profile: _timed.copyWith(daysPerWeek: 5, dayPart: DayPart.evening),
    ),
  );
}
