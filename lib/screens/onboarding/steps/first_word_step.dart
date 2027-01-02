import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/steps/first_word_feedback.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/first_word_feedback_service.dart';
import 'package:lingafriq/services/journey_voice_service.dart';

/// P3-076: the first spoken word.
class FirstWordStep extends ConsumerStatefulWidget {
  const FirstWordStep({super.key});
  @override
  ConsumerState<FirstWordStep> createState() => _FirstWordStepState();
}

class _FirstWordStepState extends ConsumerState<FirstWordStep> {
  late final ClipPlayer _player;
  FirstWordFeedback? _feedback;

  @override
  void initState() {
    super.initState();
    _player = ClipPlayer(ref.read(journeyAudioProvider));
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  bool get _recorded => _feedback?.kind != FeedbackKind.selfReported;

  void _result(FirstWordFeedback f) {
    final m = ref.journey.metrics;
    m.firstWordSpoken(recorded: f.kind != FeedbackKind.selfReported);
    m.track(OnboardingEvent.firstWordFeedback, {'kind': f.kind.name});
    if (f.kind == FeedbackKind.clear) HapticFeedback.mediumImpact();
    setState(() => _feedback = f);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = context.jt;
    final lang = ref.watch(learningPlanProvider)!.language;
    final word = lang.greeting;
    final f = _feedback;
    final happy =
        f != null &&
        (f.kind == FeedbackKind.clear || f.kind == FeedbackKind.selfReported);
    return StepPage(
      step: JourneyStep.firstWord,
      showSkip: f == null,
      actions: [
        if (f != null) ...[
          ContinueButton(
            onPressed: () => ref.journey.advance(
              JourneyStep.firstWord,
              ref
                  .read(journeyControllerProvider)
                  .profile
                  .copyWith(
                    firstWord: _recorded
                        ? FirstWordOutcome.spoken
                        : FirstWordOutcome.saidAloud,
                  ),
            ),
          ),
          if (f.canRetry)
            JourneyButton(
              label: l.buttonTryAgain,
              kind: JButtonKind.quiet,
              onPressed: () => setState(() => _feedback = null),
            ),
        ],
      ],
      children: [
        Row(
          children: [
            Guide(
              happy ? LingAiMascotPose.thumbsUp : LingAiMascotPose.wave,
              size: JSpace.x6,
              label: l.firstWordGreet,
            ),
            const JGap(JSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(l.firstWordTitle, style: t.h2),
                  ),
                  Text(l.onboardingAskSpeak, style: t.small),
                ],
              ),
            ),
          ],
        ),
        const JGap(JSpace.lg),
        WordStage(
          word: word,
          language: lang,
          player: _player,
          hero: true,
          compact: f != null,
        ),
        const JGap(JSpace.lgx),
        JourneySwap(
          child: f == null
              ? SpeakPanel(
                  key: const ValueKey('speak'),
                  text: word.text,
                  languageKey: lang.key,
                  onResult: _result,
                )
              : FirstWordFeedbackView(
                  key: ValueKey(f),
                  feedback: f,
                  language: context.tr(lang.name),
                ),
        ),
        const JGap(JSpace.sm),
        ContentLabel(wordId: word.id),
      ],
    );
  }
}

/// A word presented large with its sound, meaning and tone.
class WordStage extends StatelessWidget {
  const WordStage({
    super.key,
    required this.word,
    required this.language,
    required this.player,
    this.hero = false,
    this.compact = false,
  });

  final StarterWord word;
  final StarterLanguage language;
  final ClipPlayer player;
  final bool hero;

  /// Drops the extras once feedback needs the room.
  final bool compact;

  static const _longWord = 10;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = context.jt;
    final c = context.jc;
    final long = word.text.characters.length > _longWord;
    final style = hero ? (long ? t.hero : t.greeting) : t.targetLg;
    return JourneyPanel(
      radius: JSpace.rXl,
      padding: const EdgeInsets.all(JSpace.lgx),
      child: Column(
        children: [
          Text(
            context.tr(language.name).toUpperCase(),
            textAlign: TextAlign.center,
            style: t.overline,
          ),
          const JGap(JSpace.sm),
          JourneyReveal(
            child: TargetLine(
              word.text,
              align: TextAlign.center,
              style: style,
              maxScale: 1.3,
            ),
          ),
          Text(
            context.tr(word.gloss),
            textAlign: TextAlign.center,
            style: t.title,
          ),
          if (word.say.isNotEmpty && !compact) ...[
            const JGap(JSpace.xs),
            MergeSemantics(
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: JSpace.sm,
                children: [
                  Text(l.journeySayAs, style: t.small),
                  TargetLine(word.say, style: t.small.copyWith(color: c.ink)),
                ],
              ),
            ),
          ],
          if (word.tones.isNotEmpty) ...[
            const JGap(JSpace.md),
            JourneyToneLens(
              tones: word.tones,
              title: l.journeyToneTitle,
              sequence: toneSequence(l, word.tones),
              background: c.surface,
            ),
          ] else if (hero && language.tonal) ...[
            const JGap(JSpace.md),
            Row(
              key: const Key('tone-unmapped'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                JourneyIcon(
                  JourneyGlyph.waveform,
                  size: JSpace.iconSm,
                  color: c.muted,
                ),
                const JGap(JSpace.sm),
                Flexible(child: Text(l.journeyToneNone, style: t.caption)),
              ],
            ),
          ],
          if (word.hasAudio || !compact) const JGap(JSpace.lg),
          if (word.hasAudio)
            WordAudio(word: word, player: player)
          else if (!compact)
            Row(
              key: const Key('audio-coming'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                JourneyIcon(
                  JourneyGlyph.speakerOff,
                  size: JSpace.iconSm,
                  color: c.muted,
                ),
                const JGap(JSpace.sm),
                Flexible(child: Text(l.journeyAudioComing, style: t.caption)),
              ],
            ),
          if (word.note != null && !compact) ...[
            const JGap(JSpace.lg),
            Divider(height: JSpace.hairline, color: c.line),
            const JGap(JSpace.md),
            Text(
              context.tr(word.note!),
              textAlign: TextAlign.center,
              style: t.small,
            ),
          ],
        ],
      ),
    );
  }
}
