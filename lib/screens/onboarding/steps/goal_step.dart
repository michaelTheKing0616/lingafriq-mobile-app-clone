import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';

/// P3-079: goals and daily time on one screen.
class GoalStep extends ConsumerWidget {
  const GoalStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final p = ref.profile;
    final answered = p.goals.isNotEmpty || p.minutes != null;
    return StepPage(
      step: JourneyStep.goal,
      actions: [
        ContinueButton(
          onPressed: !answered
              ? null
              : () {
                  ref.journey.metrics.track(OnboardingEvent.goalSelected, {
                    'goals': p.goals.map((g) => g.name).join(','),
                    'minutes': p.minutes ?? 0,
                  });
                  ref.journey.advance(JourneyStep.goal);
                },
        ),
      ],
      children: [
        JourneyHeader(title: l.onboardingAskWhy, body: l.journeyGoalBody),
        const JGap(JSpace.lgx),
        GoalPicker(
          profile: p,
          onChanged: (goals) =>
              ref.journey.update((p) => p.copyWith(goals: goals)),
        ),
        const JGap(JSpace.xxl),
        SectionTitle(l.onboardingAskTime),
        MinutesPicker(
          value: p.minutes,
          onChanged: (m) => ref.journey.update((p) => p.copyWith(minutes: m)),
        ),
      ],
    );
  }
}

/// Multi-select goals, shared by onboarding and settings.
class GoalPicker extends StatelessWidget {
  const GoalPicker({super.key, required this.profile, required this.onChanged});
  final LearnerProfile profile;
  final ValueChanged<List<Goal>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    (JourneyGlyph, String) look(Goal g) => switch (g) {
      Goal.family => (JourneyGlyph.family, l.onboardingHintFamily),
      Goal.heritage => (JourneyGlyph.heritage, l.onboardingHintHeritage),
      Goal.travel => (JourneyGlyph.travel, l.onboardingHintTravel),
      Goal.work => (JourneyGlyph.work, l.onboardingHintWork),
      Goal.school => (JourneyGlyph.school, l.journeyHintSchool),
      Goal.partner => (JourneyGlyph.partner, l.journeyHintPartner),
      Goal.curious => (JourneyGlyph.curious, l.journeyHintCurious),
    };
    final goals = profile.goals;
    final offered = Goal.offeredTo(profile.ageBand);
    final last = goals.lastOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JourneyGrid(
          gap: JSpace.sm,
          children: [
            for (final g in offered)
              _GoalTile(
                key: Key('goal-${g.name}'),
                title: goalName(l, g),
                hint: look(g).$2,
                glyph: look(g).$1,
                selected: goals.contains(g),
                onTap: () => onChanged(
                  goals.contains(g)
                      ? [...goals.where((x) => x != g)]
                      : [...goals, g],
                ),
              ),
          ],
        ),
        JourneySwap(
          child: last == null
              ? const SizedBox(key: ValueKey('none'), width: double.infinity)
              : Padding(
                  key: ValueKey(last),
                  padding: const EdgeInsets.only(top: JSpace.md),
                  child: Row(
                    children: [
                      JourneyIcon(
                        look(last).$1,
                        size: JSpace.iconSm,
                        color: context.jc.brand,
                      ),
                      const JGap(JSpace.sm),
                      Expanded(
                        child: Text(look(last).$2, style: context.jt.small),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    super.key,
    required this.title,
    required this.hint,
    required this.glyph,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String hint;
  final JourneyGlyph glyph;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return JourneyPressable(
      onTap: onTap,
      checked: selected,
      semanticLabel: joinPhrases([title, hint]),
      excludeChildSemantics: true,
      builder: (context, s) => AnimatedContainer(
        duration: JMotion.of(context, JMotion.fast),
        curve: JMotion.curve,
        constraints: const BoxConstraints(minHeight: JSpace.x6),
        padding: const EdgeInsets.symmetric(
          horizontal: JSpace.md,
          vertical: JSpace.md,
        ),
        decoration: BoxDecoration(
          color: selected ? c.brandSoft : (s.pressed ? c.surface : c.raised),
          borderRadius: JSpace.rLg,
          border: Border.all(
            color: selected ? c.brandMark : c.line,
            width: JSpace.stroke,
          ),
        ),
        child: Row(
          children: [
            JourneyIcon(
              selected ? JourneyGlyph.checkCircle : glyph,
              size: JSpace.iconLg,
              filled: selected,
              color: selected ? c.brand : c.ink,
            ),
            const JGap(JSpace.sm + JSpace.xs / 2),
            Expanded(child: Text(title, style: context.jt.label)),
          ],
        ),
      ),
    );
  }
}

/// Days per week and the part of day that suits the learner.
class RhythmStep extends ConsumerWidget {
  const RhythmStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final p = ref.profile;
    final plan = ref.watch(learningPlanProvider)!;
    final answered = p.daysPerWeek != null || p.dayPart != null;
    return StepPage(
      step: JourneyStep.rhythm,
      actions: [
        ContinueButton(
          onPressed: !answered
              ? null
              : () {
                  ref.journey.metrics.track(OnboardingEvent.rhythmSelected, {
                    'days': plan.daysPerWeek,
                    'part': p.dayPart?.name ?? 'none',
                  });
                  ref.journey.advance(JourneyStep.rhythm);
                },
        ),
      ],
      children: [
        JourneyHeader(title: l.journeyRhythmTitle, body: l.journeyRhythmBody),
        const JGap(JSpace.xl),
        DaysPicker(
          value: p.daysPerWeek,
          onChanged: (d) =>
              ref.journey.update((p) => p.copyWith(daysPerWeek: d)),
        ),
        const JGap(JSpace.lg),
        WeekStrip(days: p.daysPerWeek ?? 0, total: plan.weeklyMinutes),
        const JGap(JSpace.xxl),
        SectionTitle(l.journeyWhenTitle),
        DayPartPicker(
          value: p.dayPart,
          onChanged: (d) => ref.journey.update((p) => p.copyWith(dayPart: d)),
        ),
      ],
    );
  }
}

class DaysPicker extends StatelessWidget {
  const DaysPicker({super.key, required this.value, required this.onChanged});
  final int? value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return JourneyGrid(
      columns: weeklyDayOptions.length,
      collapse: false,
      gap: JSpace.sm,
      children: [
        for (final d in weeklyDayOptions)
          PickTile(
            key: Key('days-$d'),
            value: '$d',
            unit: l.journeyDays(d).replaceFirst('$d', '').trim(),
            semanticLabel: l.journeyDaysWeek(d),
            selected: value == d,
            onTap: () => onChanged(d),
          ),
      ],
    );
  }
}

/// Seven marks showing how full the week is.
class WeekStrip extends StatelessWidget {
  const WeekStrip({super.key, required this.days, required this.total});
  final int days;
  final int total;

  static const _spread = {
    3: {0, 2, 4},
    5: {0, 1, 2, 3, 4},
    7: {0, 1, 2, 3, 4, 5, 6},
  };

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final on = _spread[days] ?? const <int>{};
    return JourneyPanel(
      padding: const EdgeInsets.all(JSpace.lg),
      child: Column(
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < DateTime.daysPerWeek; i++) ...[
                  if (i > 0) const JGap(JSpace.sm),
                  Expanded(
                    child: AnimatedContainer(
                      duration: JMotion.of(context, JMotion.base),
                      curve: JMotion.curve,
                      height: JSpace.sm,
                      decoration: BoxDecoration(
                        color: on.contains(i) ? c.brandMark : c.line,
                        borderRadius: JSpace.rPill,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (days > 0) ...[
            const JGap(JSpace.md),
            Semantics(
              liveRegion: true,
              child: Text(
                context.l.journeyWeekTotal(total),
                style: context.jt.label,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
