import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// Builds the plan, saves it and warms the art before showing it.
class PreparingStep extends ConsumerStatefulWidget {
  const PreparingStep({super.key});
  @override
  ConsumerState<PreparingStep> createState() => _PreparingStepState();
}

class _PreparingStepState extends ConsumerState<PreparingStep> {
  static const _beat = Duration(milliseconds: 450);
  int _done = 0;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _run();
  }

  Future<void> _tick() async {
    await Future<void>.delayed(_beat);
    if (mounted) setState(() => _done++);
  }

  Future<void> _run() async {
    final c = ref.journey;
    final plan = ref.read(learningPlanProvider)!;
    await _tick();
    await c.settled;
    await _tick();
    final art = plan.language.art;
    if (art != null && mounted) {
      unawaited(
        precacheImage(
          AssetImage(art),
          context,
          onError: (e, _) =>
              logger.warn('art not warmed', tag: 'onboarding_v2', error: e),
        ),
      );
    }
    await _tick();
    if (mounted) c.advance(JourneyStep.preparing);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.jc;
    final t = context.jt;
    final plan = ref.watch(learningPlanProvider)!;
    final rows = [l.journeyPrep1, l.journeyPrep2, l.journeyPrep3];
    return JourneyPage(
      centered: true,
      children: [
        const Guide(LingAiMascotPose.pointRight),
        const JGap(JSpace.xl),
        JourneyHeader(
          center: true,
          title: l.journeyPrepTitle(context.tr(plan.language.name)),
        ),
        const JGap(JSpace.xxl),
        JourneyProgress(
          segments: [_done / rows.length],
          semanticLabel: l.journeyProgress(_done, rows.length),
        ),
        const JGap(JSpace.xl),
        for (var i = 0; i < rows.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: JSpace.sm),
            child: Row(
              children: [
                SizedBox(
                  width: JSpace.x4,
                  height: JSpace.xl,
                  child: i < _done
                      ? JourneyIcon(
                          JourneyGlyph.checkCircle,
                          filled: true,
                          size: JSpace.iconLg,
                          color: c.brand,
                        )
                      : (i == _done
                            ? Center(child: JourneyBusy(color: c.muted))
                            : null),
                ),
                const JGap(JSpace.md),
                Expanded(
                  child: Text(
                    rows[i],
                    style: i <= _done ? t.body : t.bodyMuted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class PlanStep extends ConsumerStatefulWidget {
  const PlanStep({super.key});
  @override
  ConsumerState<PlanStep> createState() => _PlanStepState();
}

class _PlanStepState extends ConsumerState<PlanStep> {
  @override
  void initState() {
    super.initState();
    ref.journey.metrics.track(OnboardingEvent.planViewed);
  }

  void _start() =>
      ref.journey.startLesson(ref.read(learningPlanProvider)!.path.first.id);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = context.jt;
    final c = context.jc;
    final plan = ref.watch(learningPlanProvider)!;
    final first = plan.path.first;
    return StepPage(
      step: JourneyStep.plan,
      onSkip: _start,
      actions: [
        ContinueButton(label: l.journeyPlanGo, onPressed: _start),
        JourneyButton(
          key: const Key('edit-plan'),
          label: l.journeyEdit,
          leading: JourneyGlyph.edit,
          kind: JButtonKind.quiet,
          onPressed: () => Navigator.of(context).push(planSettingsRoute()),
        ),
      ],
      children: [
        JourneyHeader(
          overline: l.journeyPlanKicker,
          title: l.journeyPlanTitle(context.tr(plan.language.name)),
        ),
        const JGap(JSpace.lgx),
        JourneyReveal(
          child: JourneyPanel(
            color: c.isDark ? c.surface : c.inverse,
            radius: JSpace.rXl,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: JSpace.x6,
                      height: JSpace.x7 + JSpace.sm,
                      child: JourneyArt(
                        asset: plan.language.art,
                        radius: JSpace.arch,
                        monogram: plan.language.endonym,
                        decodeWidth: 120,
                      ),
                    ),
                    const JGap(JSpace.lg),
                    Expanded(
                      child: MergeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l.journeyPlanStart,
                              style: t.caption.copyWith(color: _onCard(c)),
                            ),
                            const JGap(JSpace.xs),
                            Text(
                              themeName(l, first.theme),
                              style: t.h2.copyWith(color: _onCard(c)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const JGap(JSpace.lgx),
                Container(
                  height: JSpace.hairline,
                  color: _onCard(c).withValues(alpha: 0.2),
                ),
                const JGap(JSpace.lg),
                Wrap(
                  spacing: JSpace.xxl,
                  runSpacing: JSpace.md,
                  children: [
                    _Fact(
                      l.journeyPlanDaily,
                      l.journeyPlanMinutes(plan.minutes),
                    ),
                    _Fact(l.journeyPlanWeekly, l.journeyDays(plan.daysPerWeek)),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (plan.minutesSuggested) ...[
          const JGap(JSpace.md),
          Text(l.journeyPlanSuggested, style: t.small),
        ],
        const JGap(JSpace.xl),
        SectionTitle(l.journeyPlanPath),
        if (plan.familyFirst) ...[
          Row(
            children: [
              JourneyIcon(
                JourneyGlyph.family,
                size: JSpace.iconSm,
                color: c.brand,
              ),
              const JGap(JSpace.sm),
              Expanded(child: Text(l.journeyPlanFamily, style: t.small)),
            ],
          ),
          const JGap(JSpace.md),
        ],
        for (var i = 0; i < plan.path.length; i++)
          JourneyReveal(
            order: i + 1,
            child: PathRow(
              unit: plan.path[i],
              current: i == 0,
              last: i == plan.path.length - 1,
            ),
          ),
        const JGap(JSpace.lg),
        Row(
          children: [
            JourneyIcon(JourneyGlyph.target, color: c.muted),
            const JGap(JSpace.sm),
            Expanded(
              child: Text(l.journeyPlanGoal(plan.wordCount), style: t.label),
            ),
          ],
        ),
      ],
    );
  }
}

Color _onCard(JourneyColors c) => c.isDark ? c.ink : c.onInverse;

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final t = context.jt;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.caption.copyWith(color: _onCard(c))),
          Text(value, style: t.h3.copyWith(color: _onCard(c))),
        ],
      ),
    );
  }
}

/// One stop on the learner's path.
class PathRow extends StatelessWidget {
  const PathRow({
    super.key,
    required this.unit,
    this.current = false,
    this.done = false,
    this.last = false,
    this.onTap,
  });
  final PlanUnit unit;
  final bool current;
  final bool done;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.jc;
    final t = context.jt;
    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              JourneyBadge(
                done ? JourneyGlyph.check : themeGlyph(unit.theme),
                size: JSpace.x3 + JSpace.xs,
                background: current
                    ? c.fill
                    : (done ? c.successSoft : c.surface),
                color: current ? c.onFill : (done ? c.success : c.ink),
                filled: current,
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: JSpace.stroke,
                    constraints: const BoxConstraints(minHeight: JSpace.lg),
                    color: c.line,
                  ),
                ),
            ],
          ),
          const JGap(JSpace.lg),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 0 : JSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(themeName(l, unit.theme), style: t.title),
                  Text(
                    done ? l.journeyDone : l.journeyWords(unit.words.length),
                    style: t.small,
                  ),
                ],
              ),
            ),
          ),
          if (onTap != null)
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(JSpace.md),
                child: JourneyIcon(JourneyGlyph.chevron, color: c.muted),
              ),
            ),
        ],
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return JourneyPressable(
      onTap: onTap,
      scale: false,
      builder: (context, s) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: JSpace.x4),
        child: row,
      ),
    );
  }
}
