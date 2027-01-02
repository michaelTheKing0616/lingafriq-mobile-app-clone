import 'package:flutter/material.dart';
import 'package:lingafriq/screens/onboarding/steps/first_word_feedback.dart';
import 'package:lingafriq/screens/onboarding/steps/first_word_step.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/first_word_feedback_service.dart';

/// The question line and prompt for one exercise.
class ExercisePrompt extends StatelessWidget {
  const ExercisePrompt({
    super.key,
    required this.exercise,
    required this.player,
  });
  final Exercise exercise;
  final ClipPlayer player;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = context.jt;
    final w = exercise.word;
    final ask = switch (exercise.kind) {
      ExerciseKind.learn => l.journeyNewWord,
      ExerciseKind.meaning => l.journeyWhatMeans,
      ExerciseKind.recall => l.journeyWhichMeans,
      ExerciseKind.listen => l.journeyWhatHeard,
      ExerciseKind.speak => l.journeySayThis,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(ask, style: t.h2)),
        const JGap(JSpace.lgx),
        JourneyPanel(
          radius: JSpace.rXl,
          padding: const EdgeInsets.symmetric(
            horizontal: JSpace.lgx,
            vertical: JSpace.xxl,
          ),
          child: switch (exercise.kind) {
            ExerciseKind.listen => WordAudio(word: w, player: player),
            ExerciseKind.recall => Text(
              context.tr(w.gloss),
              textAlign: TextAlign.center,
              style: t.h1,
            ),
            ExerciseKind.speak => Column(
              children: [
                TargetLine(w.text, align: TextAlign.center, style: t.targetLg),
                Text(
                  context.tr(w.gloss),
                  textAlign: TextAlign.center,
                  style: t.bodyMuted,
                ),
                if (w.hasAudio) ...[
                  const JGap(JSpace.md),
                  WordAudio(word: w, player: player),
                ],
              ],
            ),
            _ => Column(
              children: [
                TargetLine(w.text, align: TextAlign.center, style: t.targetLg),
                if (w.hasAudio) ...[
                  const JGap(JSpace.md),
                  WordAudio(word: w, player: player),
                ],
              ],
            ),
          },
        ),
        const JGap(JSpace.lgx),
      ],
    );
  }
}

String optionText(BuildContext context, Exercise e, StarterWord o) =>
    e.kind == ExerciseKind.recall ? o.text : context.tr(o.gloss);

/// Answer options. [graded] reveals which one was right.
class ExerciseOptions extends StatelessWidget {
  const ExerciseOptions({
    super.key,
    required this.exercise,
    required this.picked,
    required this.onPick,
    this.graded = false,
  });
  final Exercise exercise;
  final StarterWord? picked;
  final ValueChanged<StarterWord> onPick;
  final bool graded;

  @override
  Widget build(BuildContext context) {
    JChoiceState stateOf(StarterWord o) {
      final mine = picked?.id == o.id;
      if (!graded) return mine ? JChoiceState.selected : JChoiceState.idle;
      if (o.id == exercise.word.id) return JChoiceState.correct;
      return mine ? JChoiceState.wrong : JChoiceState.idle;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final o in exercise.options)
          Padding(
            padding: const EdgeInsets.only(bottom: JSpace.sm),
            child: JourneyChoice(
              key: Key('option-${o.id}'),
              title: optionText(context, exercise, o),
              target: exercise.kind == ExerciseKind.recall,
              state: stateOf(o),
              onTap: () {
                if (!graded) onPick(o);
              },
            ),
          ),
      ],
    );
  }
}

/// Speaking inside a lesson or warm-up.
class SpeakExercise extends StatelessWidget {
  const SpeakExercise({
    super.key,
    required this.text,
    required this.language,
    required this.feedback,
    required this.onResult,
  });
  final String text;
  final StarterLanguage language;
  final FirstWordFeedback? feedback;
  final ValueChanged<FirstWordFeedback> onResult;

  @override
  Widget build(BuildContext context) => JourneySwap(
    child: feedback == null
        ? SpeakPanel(
            key: const ValueKey('speak'),
            text: text,
            languageKey: language.key,
            onResult: onResult,
          )
        : FirstWordFeedbackView(
            key: ValueKey(feedback),
            feedback: feedback!,
            language: context.tr(language.name),
          ),
  );
}

/// Body of one lesson exercise.
class ExerciseBody extends StatelessWidget {
  const ExerciseBody({
    super.key,
    required this.exercise,
    required this.language,
    required this.player,
    required this.picked,
    required this.graded,
    required this.onPick,
    required this.feedback,
    required this.onSpoken,
  });
  final Exercise exercise;
  final StarterLanguage language;
  final ClipPlayer player;
  final StarterWord? picked;
  final bool graded;
  final ValueChanged<StarterWord> onPick;
  final FirstWordFeedback? feedback;
  final ValueChanged<FirstWordFeedback> onSpoken;

  @override
  Widget build(BuildContext context) {
    final e = exercise;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (e.kind == ExerciseKind.learn) ...[
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      themeName(context.l, e.word.theme).toUpperCase(),
                      style: context.jt.overline,
                    ),
                    const JGap(JSpace.xs),
                    Semantics(
                      header: true,
                      child: Text(
                        context.l.journeyNewWord,
                        style: context.jt.h1,
                      ),
                    ),
                  ],
                ),
              ),
              const Guide(LingAiMascotPose.pointLeft, size: JSpace.x7),
            ],
          ),
          const JGap(JSpace.lgx),
          WordStage(
            word: e.word,
            language: language,
            player: player,
            hero: true,
          ),
        ] else
          ExercisePrompt(exercise: e, player: player),
        if (e.isChoice)
          ExerciseOptions(
            exercise: e,
            picked: picked,
            graded: graded,
            onPick: onPick,
          ),
        if (e.kind == ExerciseKind.speak)
          SpeakExercise(
            text: e.word.text,
            language: language,
            feedback: feedback,
            onResult: onSpoken,
          ),
      ],
    );
  }
}
