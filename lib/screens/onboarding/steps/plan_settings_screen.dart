import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/steps/goal_step.dart';
import 'package:lingafriq/screens/onboarding/steps/notification_step.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/notification_permission_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

Route<void> planSettingsRoute() => journeyRoute(const PlanSettingsScreen());

/// Edits the starting unit, pace and goals after onboarding (P3-078 AC5).
class PlanSettingsScreen extends ConsumerStatefulWidget {
  const PlanSettingsScreen({super.key});
  @override
  ConsumerState<PlanSettingsScreen> createState() => _PlanSettingsState();
}

class _PlanSettingsState extends ConsumerState<PlanSettingsScreen> {
  late final JourneyController _c;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _c = ref.journey;
  }

  @override
  void dispose() {
    if (_dirty) unawaited(_commit());
    super.dispose();
  }

  Future<void> _commit() async {
    try {
      await _c.commitEdits();
    } catch (e) {
      logger.warn('plan edits not saved', tag: 'onboarding_v2', error: e);
    }
  }

  void _edit(LearnerProfile Function(LearnerProfile) change) {
    _dirty = true;
    _c.update(change);
  }

  Future<void> _setPart(DayPart d) async {
    _edit((p) => p.copyWith(dayPart: d));
    final s = ref.read(notificationPermissionServiceProvider);
    try {
      switch (s.decision) {
        case ReminderDecision.unasked:
          break;
        case ReminderDecision.granted:
          await s.enable(d.hour, 0);
        case ReminderDecision.denied || ReminderDecision.declined:
          await s.decline(d.hour, 0);
      }
    } catch (e) {
      logger.warn('reminder not moved', tag: 'onboarding_v2', error: e);
    }
  }

  Future<void> _retake(Future<void> Function(BuildContext) open) async {
    try {
      await open(context);
    } catch (e) {
      logger.warn('retake failed', tag: 'onboarding_v2', error: e);
    }
    _c.refreshProgress();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final pack = ref.watch(starterPackProvider);
    final plan = ref.watch(learningPlanProvider);
    final bar = JourneyTopBar(
      backLabel: l.journeyBack,
      onBack: () => Navigator.of(context).maybePop(),
    );
    if (plan == null) {
      return JourneyPage(
        topBar: bar,
        children: [
          if (pack.isLoading)
            JourneySkeleton(semanticLabel: l.journeyLoading)
          else
            JourneyEmpty(
              glyph: JourneyGlyph.warning,
              title: l.journeyLoadWhat,
              body: l.journeyLoadWhy,
              action: JourneyButton(
                label: l.buttonTryAgain,
                expand: false,
                onPressed: () => ref.invalidate(starterPackProvider),
              ),
            ),
        ],
      );
    }
    final state = ref.watch(journeyControllerProvider);
    final p = state.profile;
    final level = state.progress.levelFor(p.language);
    final reminders = ref.watch(notificationPermissionServiceProvider);
    final retake = ref.watch(journeyExitsProvider).retake;
    return JourneyPage(
      topBar: bar,
      actions: [
        JourneyButton(
          key: const Key('settings-save'),
          label: l.buttonSave,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
      children: [
        JourneyHeader(
          overline: context.tr(plan.language.name),
          title: l.journeySettingsTitle,
        ),
        if (level != null) ...[
          const JGap(JSpace.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: JourneyTag(
              label: l.journeySettingsLevel(level),
              glyph: JourneyGlyph.target,
              tone: JTone.warm,
            ),
          ),
        ],
        const JGap(JSpace.xl),
        SectionTitle(l.journeySettingsStart),
        for (final u in plan.units)
          Padding(
            padding: const EdgeInsets.only(bottom: JSpace.sm),
            child: JourneyChoice(
              key: Key('start-${u.number}'),
              title: themeName(l, u.theme),
              subtitle: l.journeyUnitN(u.number),
              glyph: themeGlyph(u.theme),
              state: plan.startUnit == u.number
                  ? JChoiceState.selected
                  : JChoiceState.idle,
              onTap: () => _edit((p) => p.copyWith(startUnit: u.number)),
            ),
          ),
        if (retake != null && state.progress.joined && _c.isSignedIn)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: JourneyLink(
              key: const Key('retake'),
              label: l.journeyRetake,
              glyph: JourneyGlyph.target,
              onTap: () => _retake(retake),
            ),
          ),
        const JGap(JSpace.xl),
        SectionTitle(l.onboardingAskTime),
        MinutesPicker(
          value: plan.minutes,
          onChanged: (m) => _edit((p) => p.copyWith(minutes: m)),
        ),
        const JGap(JSpace.xl),
        SectionTitle(l.journeyRhythmBody),
        DaysPicker(
          value: plan.daysPerWeek,
          onChanged: (d) => _edit((p) => p.copyWith(daysPerWeek: d)),
        ),
        const JGap(JSpace.xl),
        SectionTitle(l.journeyWhenTitle),
        DayPartPicker(value: p.dayPart, onChanged: _setPart),
        if (reminders.decision == ReminderDecision.denied) ...[
          const JGap(JSpace.md),
          JourneyNotice(
            key: const Key('reminder-settings'),
            title: l.journeyNudgeOff,
            body: l.journeyNudgeOffBody,
            glyph: JourneyGlyph.bellOff,
            live: false,
            action: JourneyLink(
              label: l.journeyOpenSettings,
              onTap: () => openReminderSettings(reminders),
            ),
          ),
        ],
        const JGap(JSpace.xl),
        SectionTitle(l.onboardingAskWhy),
        GoalPicker(
          profile: p,
          onChanged: (g) => _edit((p) {
            final next = p.copyWith(goals: g);
            if (p.startUnit == null) return next;
            // Keep the chosen unit when goals reorder the path.
            final chosen = plan.path.first.id;
            final moved = LearningPlan.build(next, plan.language);
            return next.copyWith(
              startUnit: moved.units.firstWhere((u) => u.id == chosen).number,
            );
          }),
        ),
      ],
    );
  }
}
