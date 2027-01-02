import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/design/journey/journey.dart';
import 'package:lingafriq/design/tone_lens/tone_contour.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_app_exits.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_controller.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_flow.dart';
import 'package:lingafriq/screens/onboarding/v2/learner_profile.dart';
import 'package:lingafriq/screens/onboarding/v2/starter_content.dart';
import 'package:lingafriq/services/journey_voice_service.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

export 'package:lingafriq/design/journey/journey.dart';
export 'package:lingafriq/l10n/generated/app_localizations.dart';
export 'package:lingafriq/l10n/l10n_of.dart';
export 'package:lingafriq/screens/onboarding/v2/journey_controller.dart';
export 'package:lingafriq/screens/onboarding/v2/journey_flow.dart';
export 'package:lingafriq/screens/onboarding/v2/learner_profile.dart';
export 'package:lingafriq/screens/onboarding/v2/learning_plan.dart';
export 'package:lingafriq/screens/onboarding/v2/starter_content.dart';
export 'package:lingafriq/services/journey_progress_store.dart';
export 'package:lingafriq/services/onboarding_metrics.dart'
    show OnboardingEvent;
export 'package:lingafriq/widgets/lingai/lingai_characters.dart'
    show LingAiMascotPose;

extension JourneyCopy on BuildContext {
  AppLocalizations get l => l10nOf(this);
  String get lang => Localizations.maybeLocaleOf(this)?.languageCode ?? 'en';
  String tr(LocalText t) => t.of(lang);
}

extension JourneyRef on WidgetRef {
  JourneyController get journey => read(journeyControllerProvider.notifier);
  LearnerProfile get profile =>
      watch(journeyControllerProvider.select((s) => s.profile));
}

/// Ways out of the flow, supplied by the app.
class JourneyExits {
  const JourneyExits({
    required this.signIn,
    required this.enterApp,
    this.retake,
    this.afterSignUp,
  });
  final void Function(BuildContext) signIn;
  final void Function(BuildContext) enterApp;

  /// Opens the server-validated level check for signed-in learners.
  final Future<void> Function(BuildContext)? retake;

  /// Optional offer shown once a new account holds the learner's progress.
  final Future<void> Function(BuildContext)? afterSignUp;
}

final journeyExitsProvider = Provider<JourneyExits>(appJourneyExits);

String themeName(AppLocalizations l, StarterTheme t) => switch (t) {
  StarterTheme.greeting => l.journeyThemeGreeting,
  StarterTheme.family => l.journeyThemeFamily,
  StarterTheme.market => l.journeyThemeMarket,
  StarterTheme.travel => l.journeyThemeTravel,
};

JourneyGlyph themeGlyph(StarterTheme t) => switch (t) {
  StarterTheme.greeting => JourneyGlyph.hand,
  StarterTheme.family => JourneyGlyph.family,
  StarterTheme.market => JourneyGlyph.store,
  StarterTheme.travel => JourneyGlyph.travel,
};

String goalName(AppLocalizations l, Goal g) => switch (g) {
  Goal.family => l.onboardingGoalFamily,
  Goal.heritage => l.onboardingGoalHeritage,
  Goal.travel => l.onboardingGoalTravel,
  Goal.work => l.onboardingGoalWork,
  Goal.school => l.onboardingGoalSchool,
  Goal.partner => l.onboardingGoalPartner,
  Goal.curious => l.onboardingGoalCurious,
};

String minutesName(AppLocalizations l, int m) => switch (m) {
  5 => l.onboardingTime5,
  10 => l.onboardingTime10,
  15 => l.onboardingTime15,
  _ => l.onboardingTime20,
};

String dayPartName(AppLocalizations l, DayPart d) => switch (d) {
  DayPart.morning => l.journeyMorning,
  DayPart.midday => l.journeyMidday,
  DayPart.evening => l.journeyEvening,
  DayPart.night => l.journeyNight,
};

JourneyGlyph dayPartGlyph(DayPart d) => switch (d) {
  DayPart.morning => JourneyGlyph.sunrise,
  DayPart.midday => JourneyGlyph.sun,
  DayPart.evening => JourneyGlyph.clock,
  DayPart.night => JourneyGlyph.moon,
};

String dayPartTime(BuildContext context, DayPart d) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: d.hour, minute: 0),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

String toneSequence(AppLocalizations l, List<ToneContourKind> tones) {
  final s = tones
      .map(
        (t) => switch (t) {
          ToneContourKind.high => l.journeyToneHigh,
          ToneContourKind.mid || ToneContourKind.downstep => l.journeyToneMid,
          ToneContourKind.low => l.journeyToneLow,
          ToneContourKind.rising => l.journeyToneRising,
          ToneContourKind.falling => l.journeyToneFalling,
        },
      )
      .join(', ');
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// Target-language text keeps its own reading direction inside RTL pages.
class TargetLine extends StatelessWidget {
  const TargetLine(
    this.text, {
    super.key,
    required this.style,
    this.align = TextAlign.start,
    this.maxScale = 1.6,
  });
  final String text;
  final TextStyle style;
  final TextAlign align;
  final double maxScale;

  @override
  Widget build(BuildContext context) {
    final rtl = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final outer = Directionality.of(context);
    final resolved = align == TextAlign.start
        ? (outer == TextDirection.rtl ? TextAlign.right : TextAlign.left)
        : align;
    return Text(
      text,
      style: style,
      textAlign: resolved,
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(
        context,
      ).clamp(maxScaleFactor: maxScale),
    );
  }
}

/// A step page wired to the flow's back, progress and skip.
class StepPage extends ConsumerWidget {
  const StepPage({
    super.key,
    required this.step,
    required this.children,
    this.actions = const [],
    this.centered = false,
    this.showSkip = true,
    this.onSkip,
  });

  final JourneyStep step;
  final List<Widget> children;
  final List<Widget> actions;
  final bool centered;
  final bool showSkip;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final state = ref.watch(journeyControllerProvider);
    final c = ref.journey;
    final steps = stepsFor(state.profile, c.flow);
    final counted = steps.where((s) => s.showsProgress).toList();
    final canSkip = showSkip && step.optional;
    return JourneyPage(
      centered: centered,
      topBar: JourneyTopBar(
        onBack: state.canGoBack ? c.back : null,
        backLabel: l.journeyBack,
        segments: step.showsProgress ? progressFor(step, steps) : null,
        progressLabel: l.journeyProgress(
          counted.indexOf(step) + 1,
          counted.length,
        ),
        skipLabel: l.journeySkip,
        onSkip: canSkip ? (onSkip ?? () => c.skip(step)) : null,
      ),
      actions: actions,
      children: children,
    );
  }
}

class ContinueButton extends StatelessWidget {
  const ContinueButton({
    super.key,
    required this.onPressed,
    this.label,
    this.busy = false,
  });
  final VoidCallback? onPressed;
  final String? label;
  final bool busy;

  @override
  Widget build(BuildContext context) => JourneyButton(
    key: const Key('journey-next'),
    label: label ?? context.l.journeyGoOn,
    trailing: JourneyGlyph.forward,
    onPressed: onPressed,
    busy: busy,
  );
}

class Guide extends StatelessWidget {
  const Guide(this.pose, {super.key, this.size = JSpace.x9, this.label});
  final LingAiMascotPose pose;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) => Center(
    child: RepaintBoundary(
      child: LingAiCharacter(
        pose: pose,
        width: size,
        height: size,
        semanticLabel: label,
        decorative: label == null,
      ),
    ),
  );
}

/// Plays one clip at a time for a screen.
class ClipPlayer extends ChangeNotifier {
  ClipPlayer(this._audio);
  final JourneyAudio _audio;
  String? _id;
  JAudioState _state = JAudioState.idle;
  bool _disposed = false;
  int _run = 0;

  JAudioState stateOf(String id) => _id == id ? _state : JAudioState.idle;

  Future<void> toggle(String id, String clip, {bool slow = false}) async {
    final run = ++_run;
    if (_id == id && _state == JAudioState.playing) {
      await _audio.stop();
      _set(id, JAudioState.replay);
      return;
    }
    _set(id, JAudioState.playing);
    final ok = await _audio.play(clip, slow: slow);
    if (run == _run) _set(id, ok ? JAudioState.replay : JAudioState.failed);
  }

  Future<void> playWord(StarterWord w, {bool slow = false}) {
    if (slow && w.audioSlow != null)
      return toggle('${w.id}/slow', w.audioSlow!);
    return toggle(slow ? '${w.id}/slow' : w.id, w.audio!, slow: slow);
  }

  void _set(String id, JAudioState s) {
    if (_disposed) return;
    _id = id;
    _state = s;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    if (_state == JAudioState.playing) unawaited(_audio.stop());
    super.dispose();
  }
}

/// Listen and slow controls, or an honest label when no recording exists.
class WordAudio extends StatelessWidget {
  const WordAudio({super.key, required this.word, required this.player});
  final StarterWord word;
  final ClipPlayer player;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (!word.hasAudio) {
      return Center(
        child: JourneyTag(
          key: const Key('audio-coming'),
          label: l.journeyAudioComing,
          glyph: JourneyGlyph.speakerOff,
        ),
      );
    }
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final main = player.stateOf(word.id);
        final slow = player.stateOf('${word.id}/slow');
        String label(JAudioState s, String idle) => switch (s) {
          JAudioState.playing => l.buttonStop,
          JAudioState.replay => l.journeyAgain,
          JAudioState.failed => l.buttonTryAgain,
          JAudioState.idle => idle,
        };
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: JSpace.sm,
              runSpacing: JSpace.sm,
              children: [
                JourneyAudioButton(
                  key: const Key('audio-play'),
                  state: main,
                  prominent: true,
                  label: label(main, l.buttonHearIt),
                  semanticLabel: label(main, l.buttonHearIt),
                  onPressed: () => player.playWord(word),
                ),
                JourneyAudioButton(
                  state: slow,
                  glyph: JourneyGlyph.slow,
                  label: l.journeySlow,
                  semanticLabel: l.journeySlow,
                  onPressed: () => player.playWord(word, slow: true),
                ),
              ],
            ),
            if (main == JAudioState.failed || slow == JAudioState.failed) ...[
              const JGap(JSpace.md),
              JourneyNotice(body: l.journeyAudioFail, tone: JTone.danger),
            ],
          ],
        );
      },
    );
  }
}

/// Beta label with a way to report a mistake.
class ContentLabel extends ConsumerWidget {
  const ContentLabel({super.key, required this.wordId});
  final String wordId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final beta = ref.watch(starterPackProvider).value?.isBeta ?? true;
    final reported = ref.watch(
      journeyControllerProvider.select(
        (s) => s.progress.reports.contains(wordId),
      ),
    );
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: JSpace.md,
      children: [
        if (beta)
          Tooltip(
            message: l.journeyBetaNote,
            triggerMode: TooltipTriggerMode.tap,
            child: JourneyTag(
              label: l.journeyBeta,
              glyph: JourneyGlyph.info,
              tone: JTone.warm,
            ),
          ),
        if (reported)
          Semantics(
            liveRegion: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: JSpace.touch),
              child: Align(
                widthFactor: 1,
                child: Text(l.journeyReported, style: context.jt.caption),
              ),
            ),
          )
        else
          JourneyLink(
            label: l.journeyReport,
            glyph: JourneyGlyph.flag,
            onTap: () => ref.journey.reportWord(wordId),
          ),
      ],
    );
  }
}

/// Compact selectable tile used for minutes and days.
class PickTile extends StatelessWidget {
  const PickTile({
    super.key,
    required this.value,
    required this.unit,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });
  final String value;
  final String unit;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final t = context.jt;
    return JourneyPressable(
      onTap: onTap,
      checked: selected,
      inGroup: true,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      builder: (context, s) => AnimatedContainer(
        duration: JMotion.of(context, JMotion.fast),
        curve: JMotion.curve,
        padding: const EdgeInsets.symmetric(
          vertical: JSpace.md,
          horizontal: JSpace.xs,
        ),
        decoration: BoxDecoration(
          color: selected ? c.fill : (s.pressed ? c.surface : c.raised),
          borderRadius: JSpace.rLg,
          border: Border.all(
            color: selected ? c.fill : c.line,
            width: JSpace.stroke,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: t.numeral.copyWith(color: selected ? c.onFill : c.ink),
            ),
            Text(
              unit,
              textAlign: TextAlign.center,
              style: t.caption.copyWith(color: selected ? c.onFill : c.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class MinutesPicker extends StatelessWidget {
  const MinutesPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => JourneyGrid(
    columns: JourneyTheme.isLarge(context) ? 2 : 4,
    collapse: false,
    gap: JSpace.sm,
    children: [
      for (final m in dailyMinuteOptions)
        PickTile(
          key: Key('minutes-$m'),
          value: '$m',
          unit: context.l.journeyMinShort,
          semanticLabel: minutesName(context.l, m),
          selected: value == m,
          onTap: () => onChanged(m),
        ),
    ],
  );
}

class DayPartPicker extends StatelessWidget {
  const DayPartPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final DayPart? value;
  final ValueChanged<DayPart> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final t = context.jt;
    return JourneyGrid(
      gap: JSpace.sm,
      children: [
        for (final d in DayPart.values)
          JourneyPressable(
            key: Key('part-${d.name}'),
            checked: value == d,
            inGroup: true,
            onTap: () => onChanged(d),
            builder: (context, s) => AnimatedContainer(
              duration: JMotion.of(context, JMotion.fast),
              padding: const EdgeInsets.all(JSpace.md),
              decoration: BoxDecoration(
                color: value == d ? c.brandSoft : c.raised,
                borderRadius: JSpace.rLg,
                border: Border.all(
                  color: value == d ? c.brandMark : c.line,
                  width: JSpace.stroke,
                ),
              ),
              child: Row(
                children: [
                  JourneyIcon(
                    dayPartGlyph(d),
                    filled: value == d,
                    color: value == d ? c.brand : c.muted,
                  ),
                  const JGap(JSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dayPartName(context.l, d), style: t.label),
                        Text(dayPartTime(context, d), style: t.caption),
                      ],
                    ),
                  ),
                  if (value == d)
                    JourneyIcon(
                      JourneyGlyph.check,
                      size: JSpace.iconSm,
                      color: c.brand,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: JSpace.md),
    child: Semantics(header: true, child: Text(text, style: context.jt.h3)),
  );
}

/// Frame for a v2 screen pushed on its own.
class JourneyFrame extends StatelessWidget {
  const JourneyFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => JourneyTheme(
    child: Builder(
      builder: (context) => Scaffold(
        backgroundColor: context.jc.canvas,
        body: SafeArea(child: child),
      ),
    ),
  );
}

Route<void> journeyRoute(Widget child) =>
    MaterialPageRoute<void>(builder: (_) => JourneyFrame(child: child));

/// The chosen greeting, carried between steps for continuity.
class CarriedGreeting extends ConsumerWidget {
  const CarriedGreeting({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(learningPlanProvider)?.language;
    if (lang == null) return const SizedBox.shrink();
    final c = context.jc;
    return Padding(
      padding: const EdgeInsets.only(bottom: JSpace.lgx),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: ExcludeSemantics(
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(
              JSpace.xs,
              JSpace.xs,
              JSpace.lg,
              JSpace.xs,
            ),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: JSpace.rPill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: JSpace.x3,
                  child: JourneyArt(
                    asset: lang.art,
                    radius: JSpace.rPill,
                    monogram: lang.endonym.characters.first,
                    decodeWidth: 96,
                  ),
                ),
                const JGap(JSpace.md),
                Flexible(
                  child: TargetLine(
                    lang.greeting.text,
                    maxScale: 1.3,
                    style: context.jt.greetingSm.copyWith(
                      color: c.brand,
                      fontSize: context.jt.h3.fontSize,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
