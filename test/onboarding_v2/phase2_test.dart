import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/services/age_band_service.dart';
import 'package:lingafriq/services/guardian_flow_service.dart';
import 'package:lingafriq/services/journey_voice_service.dart';

import 'harness.dart';

Future<Rig> _lang() =>
    Rig.create(at: JourneyStep.language, profile: const LearnerProfile());
Future<Rig> _age() => Rig.create(
  at: JourneyStep.age,
  profile: const LearnerProfile(language: 'yo'),
);
Future<Rig> _word([String code = 'yo']) => Rig.create(
  at: JourneyStep.firstWord,
  profile: LearnerProfile(language: code, ageBand: AgeBand.adult),
);
Future<Rig> _child() => Rig.create(
  at: JourneyStep.guardian,
  profile: const LearnerProfile(language: 'yo', ageBand: AgeBand.child),
);

Future<void> _speak(WidgetTester t) async {
  final mic = find.byType(JourneyMicButton);
  await t.ensureVisible(mic);
  await t.pumpAndSettle();
  await t.tap(mic);
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
  await t.tap(mic);
  await t.pumpAndSettle();
}

Future<void> _year(WidgetTester t, String y) async {
  await t.enterText(find.byType(EditableText), y);
  await next(t);
}

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/phase2_test.dart'));

  group('P3-075 language', () {
    testWidgets('tapping a tile plays its native greeting', (t) async {
      final rig = await _lang()
        ..content = voicedPack('yo');
      await rig.pump(t);
      await tapKey(t, 'lang-yo');
      expect(rig.audio.played, ['clips/yo-good-morning.mp3']);
      expect(key('audio-yo'), findsOneWidget);
    });

    testWidgets('no recording means no play button and an honest label', (
      t,
    ) async {
      final rig = await _lang();
      await rig.pump(t);
      await tapKey(t, 'lang-yo');
      expect(find.byType(JourneyAudioButton), findsNothing);
      expect(key('no-audio-yo'), findsOneWidget);
      expect(rig.audio.played, isEmpty);
    });

    testWidgets('family flag saves and no account is asked for', (t) async {
      final rig = await _lang();
      await rig.pump(t);
      await tapKey(t, 'lang-yo');
      await tapKey(t, 'family-speaks');
      await next(t);
      expect(rig.profile.familySpeaks, isTrue);
      expect(rig.step, JourneyStep.age);
      expect(rig.signIns, 0);
    });

    testWidgets('search ignores diacritics and recovers from no match', (
      t,
    ) async {
      final rig = await _lang();
      await rig.pump(t);
      await t.enterText(find.byType(EditableText), 'zzz');
      await t.pumpAndSettle();
      await tapOn(t, find.text('See all'));
      await t.enterText(find.byType(EditableText), 'yoruba');
      await t.pumpAndSettle();
      expect(key('lang-yo'), findsOneWidget);
      expect(key('lang-sw'), findsNothing);
    });
  });

  group('P3-081 age', () {
    testWidgets('gives no hint of a cut-off', (t) async {
      await (await _age()).pump(t);
      expect(find.textContaining('13'), findsNothing);
      expect(find.textContaining('18'), findsNothing);
      expect(key('journey-skip'), findsNothing);
    });

    testWidgets('rejects empty, future and early years', (t) async {
      final rig = await _age();
      await rig.pump(t);
      await next(t);
      expect(find.text('Type the year you were born.'), findsOneWidget);
      await _year(t, '2090');
      expect(find.textContaining('has not come yet'), findsOneWidget);
      await _year(t, '1850');
      expect(find.textContaining('too far back'), findsOneWidget);
      expect(rig.step, JourneyStep.age);
    });

    testWidgets('stores the band and moves on', (t) async {
      final rig = await _age();
      await rig.pump(t);
      await _year(t, '1995');
      expect(rig.prefs.getString('registration_age_band'), 'adult');
      expect(rig.step, JourneyStep.firstWord);
    });
  });

  group('P3-082 guardian', () {
    testWidgets('a child stops at the unavailable state', (t) async {
      final rig = await _age();
      await rig.pump(t);
      await _year(t, '2019');
      expect(rig.step, JourneyStep.guardian);
      expect(key('guardian-unavailable'), findsOneWidget);
      expect(key('journey-next'), findsNothing);
      expect(rig.events, isEmpty);
    });

    testWidgets('waits for consent before going on', (t) async {
      final g = FakeGuardian();
      final rig = await _child()
        ..guardian = g;
      await rig.pump(t);
      await t.enterText(find.byType(EditableText), 'parent@mail.test');
      await next(t);
      await next(t);
      expect(rig.step, JourneyStep.guardian);
      g.now = GuardianStatus.consented;
      await next(t);
      expect(rig.step, JourneyStep.firstWord);
      expect(find.byType(JourneyMicButton), findsNothing);
    });
  });

  group('P3-076 first word', () {
    testWidgets('greets in the language with the Tone Lens', (t) async {
      await (await _word()).pump(t);
      expect(find.text(pack.find('yo')!.greeting.text), findsOneWidget);
      expect(find.byType(JourneyToneLens), findsOneWidget);
      expect(find.byType(Guide), findsOneWidget);
    });

    testWidgets('a tonal language without data says so', (t) async {
      await (await _word('ig')).pump(t);
      expect(key('tone-unmapped'), findsOneWidget);
    });

    testWidgets('denied mic explains and offers saying it aloud', (t) async {
      final rig = await _word();
      rig.mic
        ..now = MicAccess.denied
        ..onAsk = MicAccess.denied;
      await rig.pump(t);
      await tapOn(t, find.byType(JourneyMicButton));
      expect(key('mic-denied'), findsOneWidget);
      expect(rig.sent('mic_denied'), hasLength(1));
      await tapKey(t, 'said-it');
      await next(t);
      expect(rig.profile.firstWord, FirstWordOutcome.saidAloud);
      expect(rig.scorer.calls, 0);
    });

    testWidgets('skip continues and is logged', (t) async {
      final rig = await _word();
      await rig.pump(t);
      await tapKey(t, 'journey-skip');
      expect(rig.step, JourneyStep.experience);
      expect(
        rig.sent('onboarding_step_left').single,
        containsPair('outcome', 'skipped'),
      );
    });
  });

  group('P3-077 feedback', () {
    testWidgets('names one syllable and deletes the take', (t) async {
      final rig = await _word();
      await rig.pump(t);
      rig.now = rig.now.add(const Duration(seconds: 40));
      await _speak(t);
      expect(key('feedback-clear'), findsOneWidget);
      expect(find.text('kú'), findsOneWidget);
      expect(rig.mic.discarded, ['take.wav']);
      expect(rig.sent('first_word_spoken').single['seconds'], 40);
      await next(t);
      expect(rig.profile.firstWord, FirstWordOutcome.spoken);
    });

    testWidgets('unsure shows no number and allows a retry', (t) async {
      final rig = await _word();
      rig.scorer.outcome = const LensScoreOutcome(
        phase: ToneOverlayStatus.unsure,
      );
      await rig.pump(t);
      await _speak(t);
      expect(key('feedback-unsure'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      await tapOn(t, find.text('Try again'));
      expect(find.byType(JourneyMicButton), findsOneWidget);
    });

    testWidgets('unavailable still lets the learner continue', (t) async {
      final rig = await _word();
      rig.scorer.outcome = const LensScoreOutcome(
        phase: ToneOverlayStatus.error,
      );
      await rig.pump(t);
      await _speak(t);
      expect(key('feedback-unavailable'), findsOneWidget);
      await next(t);
      expect(rig.step, JourneyStep.experience);
    });
  });

  screenGoldens('language', _lang);
  screenGoldens('age', _age);
  screenGoldens('guardian', _child);
  screenGoldens('first_word', _word);
  screenGoldens('feedback', _word, act: _speak);
}
