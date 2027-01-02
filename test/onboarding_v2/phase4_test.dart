import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_step.dart';

import 'harness.dart';

final _full = adult.copyWith(
  minutes: 10,
  daysPerWeek: 5,
  goals: [Goal.family],
  dayPart: DayPart.morning,
);
Future<Rig> _plan() => Rig.create(at: JourneyStep.plan, profile: _full);

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/phase4_test.dart'));

  testWidgets('preparing advances on its own', (t) async {
    final rig = await Rig.create(at: JourneyStep.goal, profile: _full);
    await rig.pump(t);
    rig.controller.advance(JourneyStep.goal);
    rig.controller.advance(JourneyStep.rhythm);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(PreparingStep), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    expect(rig.step, JourneyStep.plan);
  });

  testWidgets('plan reflects answers and starts lesson one', (t) async {
    final rig = await _plan();
    await rig.pump(t);
    expect(find.text('Words for family come first.'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    expect(rig.sent('plan_viewed'), hasLength(1));
    await next(t);
    expect(rig.step, JourneyStep.lesson);
    expect(rig.state.lessonUnit, 'family');
  });

  testWidgets('a suggested pace is labelled', (t) async {
    await (await Rig.create(at: JourneyStep.plan)).pump(t);
    expect(find.textContaining('We picked 10 minutes'), findsOneWidget);
  });

  testWidgets('editing from the plan does not finish onboarding', (t) async {
    final rig = await _plan();
    await rig.pump(t);
    await tapKey(t, 'edit-plan');
    await tapKey(t, 'minutes-20');
    await tapKey(t, 'settings-save');
    expect(find.text('20 min'), findsOneWidget);
    expect(rig.prefs.getString('onboarding_complete'), isNull);
  });

  testWidgets('skip on the plan goes to the lesson', (t) async {
    final rig = await _plan();
    await rig.pump(t);
    await tapKey(t, 'journey-skip');
    expect(rig.step, JourneyStep.lesson);
  });

  screenGoldens('plan', _plan);
  screenGoldens(
    'settings',
    () => Rig.create(
      at: JourneyStep.home,
      profile: _full,
      progress: const JourneyRecord(joined: true, validatedLevel: 'A2'),
    ),
    home: const JourneyFrame(child: PlanSettingsScreen()),
  );
}
