import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/phase1_test.dart'));

  testWidgets('welcome starts the journey', (t) async {
    final rig = await Rig.create();
    await rig.pump(t);
    await next(t);
    expect(rig.step, JourneyStep.promise);
    await tapKey(t, 'journey-back');
    expect(rig.step, JourneyStep.welcome);
  });

  testWidgets('returning learners can reach sign in', (t) async {
    final rig = await Rig.create();
    await rig.pump(t);
    await tapOn(t, find.text('Sign in to my account'));
    expect(rig.signIns, 1);
  });

  testWidgets('app language can be changed on welcome', (t) async {
    final rig = await Rig.create();
    await rig.pump(t);
    await tapKey(t, 'app-language');
    await tapOn(t, find.text('Français'));
    expect(rig.locales, ['fr']);
    expect(rig.profile.appLanguage, 'fr');
  });

  testWidgets('promise can be skipped', (t) async {
    final rig = await Rig.create(
      at: JourneyStep.promise,
      profile: const LearnerProfile(),
    );
    await rig.pump(t);
    await tapKey(t, 'journey-skip');
    expect(rig.step, JourneyStep.language);
  });

  testWidgets('unreadable save restarts and says so', (t) async {
    final rig = await Rig.create(prefs: {'onboarding_step_state': '{oops'});
    await rig.pump(t);
    expect(find.textContaining('start fresh'), findsOneWidget);
  });

  testWidgets('content failure offers retry', (t) async {
    final rig = await Rig.create()
      ..content = null;
    await rig.pump(t);
    expect(key('journey-error'), findsOneWidget);
    rig.content = pack;
    await tapOn(t, find.text('Try again'));
    expect(key('journey-next'), findsOneWidget);
  });

  testWidgets('offline shows a quiet notice and keeps going', (t) async {
    final rig = await Rig.create()
      ..online = false;
    await rig.pump(t);
    expect(key('journey-offline'), findsOneWidget);
    await next(t);
    expect(rig.step, JourneyStep.promise);
  });

  screenGoldens('welcome', Rig.create);
  screenGoldens(
    'promise',
    () => Rig.create(at: JourneyStep.promise, profile: const LearnerProfile()),
  );
}
