import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/steps/exercise_view.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/first_word_feedback_service.dart';
import 'package:lingafriq/services/journey_voice_service.dart';

PlanUnit _unitOf(LearningPlan plan, String? id) =>
    plan.units.where((u) => u.id == id).firstOrNull ?? plan.path.first;

/// A short lesson that runs fully on device.
class LessonStep extends ConsumerStatefulWidget {
  const LessonStep({super.key});
  @override
  ConsumerState<LessonStep> createState() => _LessonStepState();
}

class _LessonStepState extends ConsumerState<LessonStep> {
  late final ClipPlayer _player;
  late final LearningPlan _plan = ref.read(learningPlanProvider)!;
  late final List<Exercise> _items = buildLesson(
    _unitOf(_plan, ref.read(journeyControllerProvider).lessonUnit),
    _plan.language,
    minutes: _plan.minutes,
  );
  StarterWord? _picked;
  bool _graded = false;
  FirstWordFeedback? _spoken;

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

  void _next(int at) {
    if (at + 1 >= _items.length) return ref.journey.finishLesson();
    setState(() {
      _picked = null;
      _graded = false;
      _spoken = null;
    });
    ref.journey.moveLesson(at + 1);
  }

  void _check(Exercise e) {
    if (_picked?.id == e.word.id) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
    setState(() => _graded = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final at = ref
        .watch(journeyControllerProvider.select((s) => s.lessonIndex))
        .clamp(0, _items.length - 1);
    final e = _items[at];
    final right = _picked?.id == e.word.id;
    return JourneyPage(
      key: ValueKey('exercise-$at'),
      topBar: JourneyTopBar(
        backGlyph: JourneyGlyph.close,
        backLabel: l.journeyLeave,
        onBack: () => ref.journey.skip(JourneyStep.lesson),
        segments: [(at + (_graded ? 1 : 0.4)) / _items.length],
        progressLabel: l.journeyProgress(at + 1, _items.length),
        skipLabel: l.journeySkip,
        onSkip: e.kind == ExerciseKind.speak && _spoken == null
            ? () => _next(at)
            : null,
      ),
      actions: [
        if (_graded)
          JourneyNotice(
            key: const Key('lesson-verdict'),
            title: right ? l.journeyRight : l.journeyWrong,
            body: right
                ? joinFacts([e.word.text, context.tr(e.word.gloss)])
                : l.journeyAnswerIs(optionText(context, e, e.word)),
            tone: right ? JTone.success : JTone.danger,
          ),
        if (e.isChoice && !_graded)
          JourneyButton(
            key: const Key('lesson-check'),
            label: l.buttonCheck,
            onPressed: _picked == null ? null : () => _check(e),
          )
        else if (e.kind != ExerciseKind.speak || _spoken != null)
          ContinueButton(onPressed: () => _next(at)),
      ],
      children: [
        JourneyReveal(
          child: ExerciseBody(
            exercise: e,
            language: _plan.language,
            player: _player,
            picked: _picked,
            graded: _graded,
            onPick: (o) => setState(() => _picked = o),
            feedback: _spoken,
            onSpoken: (f) => setState(() => _spoken = f),
          ),
        ),
        if (e.kind == ExerciseKind.learn) ...[
          const JGap(JSpace.md),
          ContentLabel(wordId: e.word.id),
        ],
      ],
    );
  }
}

class CompleteStep extends ConsumerWidget {
  const CompleteStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = context.jt;
    final c = context.jc;
    final plan = ref.watch(learningPlanProvider)!;
    final unit = _unitOf(
      plan,
      ref.watch(journeyControllerProvider.select((s) => s.lessonUnit)),
    );
    return JourneyPage(
      centered: true,
      actions: [
        ContinueButton(
          onPressed: () => ref.journey.advance(JourneyStep.complete),
        ),
      ],
      children: [
        JourneyReveal(
          celebrate: true,
          child: Center(
            child: Container(
              width: JSpace.x9 + JSpace.x4,
              height: JSpace.x9 + JSpace.x4,
              decoration: BoxDecoration(
                color: c.goldSoft,
                shape: BoxShape.circle,
              ),
              child: const Guide(LingAiMascotPose.celebrate),
            ),
          ),
        ),
        const JGap(JSpace.xl),
        JourneyReveal(
          order: 1,
          child: JourneyHeader(
            center: true,
            overline: themeName(l, unit.theme),
            title: l.lineLessonComplete,
            body: l.journeyDoneBody(
              unit.words.length,
              context.tr(plan.language.name),
            ),
          ),
        ),
        const JGap(JSpace.xl),
        JourneyReveal(
          order: 2,
          child: JourneyPanel(
            outlined: true,
            padding: const EdgeInsets.symmetric(
              horizontal: JSpace.lgx,
              vertical: JSpace.sm,
            ),
            child: Semantics(
              label: l.journeyDoneWords,
              child: Column(
                children: [
                  for (var i = 0; i < unit.words.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: JSpace.md),
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : Border(top: BorderSide(color: c.line)),
                      ),
                      child: MergeSemantics(
                        child: Row(
                          children: [
                            Expanded(
                              child: TargetLine(
                                unit.words[i].text,
                                style: t.target,
                              ),
                            ),
                            const JGap(JSpace.md),
                            Expanded(
                              child: Text(
                                context.tr(unit.words[i].gloss),
                                textAlign: TextAlign.end,
                                style: t.small,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
