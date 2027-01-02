import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';

/// Self-reported experience. Decides whether placement is offered.
class ExperienceStep extends ConsumerWidget {
  const ExperienceStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final p = ref.profile;
    final lang = ref.watch(learningPlanProvider)!.language;
    (String, String) copy(Experience e) => switch (e) {
      Experience.beginner => (l.journeyExpNew, l.journeyExpNewBody),
      Experience.some => (l.journeyExpSome, l.journeyExpSomeBody),
      Experience.conversational => (l.journeyExpTalk, l.journeyExpTalkBody),
      Experience.advanced => (l.journeyExpMore, l.journeyExpMoreBody),
    };
    return StepPage(
      step: JourneyStep.experience,
      actions: [
        ContinueButton(
          onPressed: p.experience == null
              ? null
              : () {
                  ref.journey.metrics.track(
                    OnboardingEvent.experienceSelected,
                    {'experience': p.experience!.name},
                  );
                  ref.journey.advance(JourneyStep.experience);
                },
        ),
      ],
      children: [
        const CarriedGreeting(),
        JourneyHeader(title: l.journeyExpTitle(context.tr(lang.name))),
        const JGap(JSpace.xl),
        for (final e in Experience.values) ...[
          JourneyReveal(
            order: e.index,
            child: JourneyChoice(
              key: Key('exp-${e.name}'),
              title: copy(e).$1,
              subtitle: copy(e).$2,
              leading: _LevelBars(
                level: e.index + 1,
                selected: p.experience == e,
              ),
              state: p.experience == e
                  ? JChoiceState.selected
                  : JChoiceState.idle,
              onTap: () => ref.journey.update(
                (p) => p.experience == e
                    ? p
                    : p.copyWith(
                        experience: e,
                        placement: null,
                        startUnit: null,
                      ),
              ),
            ),
          ),
          const JGap(JSpace.md),
        ],
      ],
    );
  }
}

class _LevelBars extends StatelessWidget {
  const _LevelBars({required this.level, required this.selected});
  final int level;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return ExcludeSemantics(
      child: Container(
        width: JSpace.x3 + JSpace.xs,
        height: JSpace.x3 + JSpace.xs,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? c.fill : c.surface,
          shape: BoxShape.circle,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 1; i <= Experience.values.length; i++)
              Container(
                width: JSpace.xs,
                height: JSpace.xs + JSpace.xs * i,
                margin: const EdgeInsets.symmetric(horizontal: JSpace.hairline),
                decoration: BoxDecoration(
                  borderRadius: JSpace.rPill,
                  color: i <= level
                      ? (selected ? c.onFill : c.ink)
                      : (selected ? c.onFill.withValues(alpha: 0.35) : c.line),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
