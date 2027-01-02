import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lingafriq/design/journey/journey.dart';
import 'package:lingafriq/design/tone_lens/tone_contour.dart';

import 'kit.dart';

void _noop() {}

Widget _frame(Widget child) => JourneyTheme(
  child: Scaffold(body: SafeArea(child: child)),
);

Widget _catalogue() => _frame(
  JourneyPage(
    topBar: const JourneyTopBar(
      onBack: _noop,
      backLabel: 'Back',
      segments: [1, 0.5, 0, 0],
      progressLabel: 'Step 2',
      skipLabel: 'Skip',
      onSkip: _noop,
    ),
    actions: const [
      JourneyButton(
        label: 'Continue',
        onPressed: _noop,
        trailing: JourneyGlyph.forward,
      ),
      JourneyButton(
        label: 'Skip for now',
        onPressed: _noop,
        kind: JButtonKind.quiet,
      ),
    ],
    children: [
      const JourneyHeader(
        overline: 'Your language',
        title: 'What do you want to learn?',
        body: 'You can change this later.',
      ),
      const JGap(JSpace.xl),
      const JourneyChoice(
        title: 'For my family',
        subtitle: 'Greet elders and keep up at gatherings',
        glyph: JourneyGlyph.family,
        state: JChoiceState.selected,
        onTap: _noop,
      ),
      const JGap(JSpace.md),
      const JourneyChoice(
        title: 'For travel',
        subtitle: 'Markets, directions and small talk',
        glyph: JourneyGlyph.travel,
        onTap: _noop,
      ),
      const JGap(JSpace.md),
      const JourneyChoice(
        title: 'Ẹ kú àárọ̀',
        target: true,
        state: JChoiceState.correct,
        stateLabel: 'Correct',
        onTap: null,
      ),
      const JGap(JSpace.md),
      const JourneyChoice(
        title: 'Ọ̀rẹ́ mi, ɓarawo ƙofa',
        target: true,
        state: JChoiceState.wrong,
        stateLabel: 'Not this one',
        onTap: null,
      ),
      const JGap(JSpace.xl),
      const Wrap(
        spacing: JSpace.sm,
        runSpacing: JSpace.sm,
        children: [
          JourneyChip(label: 'All', selected: true, onTap: _noop),
          JourneyChip(
            label: 'West',
            selected: false,
            onTap: _noop,
            glyph: JourneyGlyph.globe,
          ),
          JourneyTag(label: 'Beta', tone: JTone.warm),
          JourneyTag(label: 'Audio coming', glyph: JourneyGlyph.speakerOff),
        ],
      ),
      const JGap(JSpace.xl),
      Builder(
        builder: (context) => Text(
          'Ẹ káàbọ̀ ሰላም',
          textAlign: TextAlign.center,
          style: context.jt.greeting,
        ),
      ),
      const JourneyToneLens(
        tones: [
          ToneContourKind.mid,
          ToneContourKind.falling,
          ToneContourKind.low,
        ],
        title: 'Tone',
        sequence: 'Mid, falling, low',
      ),
    ],
  ),
);

Widget _catalogue2() => _frame(
  JourneyPage(
    children: [
      const JourneyButton(label: 'Continue', onPressed: null),
      const JGap(JSpace.sm),
      const JourneyButton(
        label: 'Pressed',
        onPressed: _noop,
        forced: JPress(pressed: true),
      ),
      const JGap(JSpace.sm),
      const JourneyButton(
        label: 'Continue with Google',
        leading: JourneyGlyph.google,
        kind: JButtonKind.secondary,
        onPressed: _noop,
        forced: JPress(focused: true),
      ),
      const JGap(JSpace.sm),
      const JourneyButton(label: 'Saving', onPressed: _noop, busy: true),
      const JGap(JSpace.lg),
      JourneyField(
        label: 'Birth year',
        controller: TextEditingController(text: '1800'),
        error: 'Enter a year after 1900.',
      ),
      const JGap(JSpace.lg),
      const JourneyNotice(
        title: 'The check is unsure.',
        body: 'Say the word again in a quiet place.',
        tone: JTone.warning,
      ),
      const JGap(JSpace.sm),
      const JourneyNotice(body: 'The audio did not play.', tone: JTone.danger),
      const JGap(JSpace.lg),
      const Wrap(
        spacing: JSpace.sm,
        runSpacing: JSpace.sm,
        children: [
          JourneyAudioButton(
            semanticLabel: 'Hear it',
            label: 'Hear it',
            prominent: true,
            onPressed: _noop,
          ),
          JourneyAudioButton(
            semanticLabel: 'Slow',
            label: 'Slow',
            glyph: JourneyGlyph.slow,
            onPressed: _noop,
          ),
          JourneyAudioButton(
            semanticLabel: 'Retry',
            state: JAudioState.failed,
            onPressed: _noop,
          ),
        ],
      ),
      const JGap(JSpace.lg),
      const Wrap(
        children: [
          JourneyMicButton(
            state: JMicState.idle,
            semanticLabel: 'Talk',
            onStart: _noop,
            onStop: _noop,
          ),
          JourneyMicButton(
            state: JMicState.recording,
            semanticLabel: 'Stop',
            onStart: _noop,
            onStop: _noop,
          ),
          JourneyMicButton(
            state: JMicState.disabled,
            semanticLabel: 'Off',
            onStart: _noop,
            onStop: _noop,
          ),
        ],
      ),
      const JGap(JSpace.lg),
      const SizedBox(
        height: 200,
        child: Row(
          children: [
            Expanded(
              child: JourneyArt(
                asset: 'assets/images/lang_yoruba.png',
                radius: JSpace.arch,
              ),
            ),
            JGap(JSpace.md),
            Expanded(child: JourneyArt(asset: null, monogram: 'How far?')),
          ],
        ),
      ),
    ],
  ),
);

void main() {
  setUpAll(() => loadJourneyFonts('test/onboarding_v2/design_test.dart'));

  for (final (name, c) in [
    ('light', JourneyColors.light),
    ('dark', JourneyColors.dark),
  ]) {
    test('$name text pairs meet WCAG AA', () {
      final grounds = [c.canvas, c.surface, c.raised, c.brandSoft];
      for (final g in grounds) {
        for (final f in [c.ink, c.muted, c.brand]) {
          expect(contrast(f, g), greaterThanOrEqualTo(4.5));
        }
      }
      for (final g in [
        c.warmSoft,
        c.goldSoft,
        c.successSoft,
        c.dangerSoft,
        c.warningSoft,
      ]) {
        expect(contrast(c.ink, g), greaterThanOrEqualTo(4.5));
      }
      for (final tone in JTone.values) {
        final (bg, fg) = tone.resolve(c);
        expect(contrast(fg, bg), greaterThanOrEqualTo(4.5), reason: '$tone');
      }
      expect(contrast(c.onFill, c.fill), greaterThanOrEqualTo(4.5));
      expect(contrast(c.onInverse, c.inverse), greaterThanOrEqualTo(4.5));
      expect(contrast(c.onWarm, c.gold), greaterThanOrEqualTo(4.5));
      expect(contrast(c.onWarm, c.warm), greaterThanOrEqualTo(4.5));
      expect(contrast(c.lineStrong, c.canvas), greaterThanOrEqualTo(3));
      expect(contrast(c.brandMark, c.canvas), greaterThanOrEqualTo(3));
    });
  }

  test('product motion stays within 300 ms', () {
    for (final d in [
      JMotion.instant,
      JMotion.fast,
      JMotion.base,
      JMotion.slow,
    ]) {
      expect(d.inMilliseconds, lessThanOrEqualTo(300));
    }
  });

  test('target text is at least 18 sp with 1.5 leading', () {
    final t = JourneyThemeData.light.type.target;
    expect(t.fontSize, greaterThanOrEqualTo(18));
    expect(t.height, greaterThanOrEqualTo(1.5));
  });

  testWidgets('button fires once and ignores taps when busy or off', (
    tester,
  ) async {
    var n = 0;
    await pumpJourney(
      tester,
      _frame(
        Column(
          children: [
            JourneyButton(label: 'Go', onPressed: () => n++),
            JourneyButton(label: 'Wait', busy: true, onPressed: () => n++),
            const JourneyButton(label: 'Off', onPressed: null),
          ],
        ),
      ),
      reduced: true,
    );
    await tester.tap(find.text('Go'));
    await tester.tap(find.byType(JourneyButton).at(1));
    await tester.tap(find.text('Off'));
    expect(n, 1);
  });

  testWidgets('choice exposes its checked state', (tester) async {
    final h = tester.ensureSemantics();
    await pumpJourney(
      tester,
      _frame(
        const JourneyChoice(
          title: 'For work',
          state: JChoiceState.selected,
          onTap: _noop,
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(JourneyPressable)),
      isSemantics(
        label: 'For work',
        isChecked: true,
        hasCheckedState: true,
        isInMutuallyExclusiveGroup: true,
        hasTapAction: true,
      ),
    );
    h.dispose();
  });

  testWidgets('mic toggles on tap and holds on long press', (tester) async {
    final log = <String>[];
    await pumpJourney(
      tester,
      _frame(
        Center(
          child: JourneyMicButton(
            state: JMicState.idle,
            semanticLabel: 'Talk',
            onStart: () => log.add('start'),
            onStop: () => log.add('stop'),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(JourneyMicButton));
    expect(log, ['start']);
    await tester.longPress(find.byType(JourneyMicButton));
    expect(log, ['start', 'start', 'stop']);
  });

  testWidgets('device text scale is restored and capped at 2', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    late double seen;
    await pumpJourney(
      tester,
      _frame(
        Builder(
          builder: (c) {
            seen = MediaQuery.textScalerOf(c).scale(10) / 10;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(seen, 2);
  });

  testWidgets('catalogue meets tap target and label guidelines', (
    tester,
  ) async {
    final h = tester.ensureSemantics();
    await pumpJourney(tester, _catalogue());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    h.dispose();
  });

  for (final s in [1.0, 1.5, 2.0]) {
    testWidgets('catalogue golden at $s', (tester) async {
      await pumpJourney(tester, _catalogue(), scale: s);
      await golden(tester, 'design/catalogue_$s');
    });
  }
  testWidgets('catalogue golden dark', (tester) async {
    await pumpJourney(tester, _catalogue(), dark: true);
    await golden(tester, 'design/catalogue_dark');
  });
  for (final dark in [false, true]) {
    testWidgets('states golden dark=$dark', (tester) async {
      await pumpJourney(
        tester,
        _catalogue2(),
        dark: dark,
        reduced: true,
        size: const Size(390, 1100),
      );
      await golden(tester, 'design/states_${dark ? 'dark' : 'light'}');
    });
  }
}
