import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/notification_permission_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// P3-084: explains the one daily reminder before the system asks.
class NotificationStep extends ConsumerStatefulWidget {
  const NotificationStep({super.key});
  @override
  ConsumerState<NotificationStep> createState() => _NotificationStepState();
}

class _NotificationStepState extends ConsumerState<NotificationStep> {
  late final _service = ref.read(notificationPermissionServiceProvider);
  late DayPart _part;
  late ReminderDecision _decision = _service.decision;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final s = ref.read(journeyControllerProvider);
    _part =
        s.profile.dayPart ??
        DayPart.nearest((s.progress.lastLessonAt ?? ref.journey.now).hour);
  }

  void _close() => ref.journey.closePrompt(JourneyStep.reminder);

  Future<void> _enable() async {
    setState(() => _busy = true);
    var d = ReminderDecision.denied;
    try {
      ref.journey.update((p) => p.copyWith(dayPart: _part));
      if (kIsWeb) {
        await _service.decline(_part.hour, 0);
        d = ReminderDecision.declined;
      } else {
        d = await _service.enable(_part.hour, 0);
      }
    } catch (e) {
      logger.warn('reminder not set', tag: 'onboarding_v2', error: e);
    }
    if (!mounted) return;
    ref.journey.metrics.track(OnboardingEvent.reminderAnswered, {
      'decision': d.name,
    });
    if (d == ReminderDecision.denied) {
      return setState(() {
        _busy = false;
        _decision = d;
      });
    }
    _close();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = context.jc;
    if (_decision == ReminderDecision.denied) {
      return JourneyPage(
        key: const Key('reminder-denied'),
        centered: true,
        actions: [
          ContinueButton(onPressed: _close),
          JourneyButton(
            label: l.journeyOpenSettings,
            kind: JButtonKind.secondary,
            onPressed: () => openReminderSettings(_service),
          ),
        ],
        children: [
          JourneyEmpty(
            glyph: JourneyGlyph.bellOff,
            title: l.journeyNudgeOff,
            body: l.journeyNudgeOffBody,
          ),
        ],
      );
    }
    return JourneyPage(
      actions: [
        JourneyButton(
          key: const Key('journey-next'),
          label: l.journeyNudgeOn,
          leading: JourneyGlyph.bell,
          busy: _busy,
          onPressed: _enable,
        ),
        JourneyButton(
          key: const Key('journey-skip'),
          label: l.buttonSkipForNow,
          kind: JButtonKind.quiet,
          onPressed: _busy
              ? null
              : () {
                  ref.journey.metrics.track(OnboardingEvent.reminderAnswered, {
                    'decision': ReminderDecision.declined.name,
                  });
                  ref.journey.skip(JourneyStep.reminder);
                },
        ),
      ],
      children: [
        const JGap(JSpace.xl),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: JourneyBadge(
            JourneyGlyph.bell,
            size: JSpace.x7,
            background: c.goldSoft,
            filled: true,
          ),
        ),
        const JGap(JSpace.xl),
        JourneyHeader(
          title: l.onboardingAskNudge,
          body: kIsWeb ? l.journeyNudgeWeb : l.journeyNudgeBody,
        ),
        const JGap(JSpace.xl),
        DayPartPicker(
          value: _part,
          onChanged: (d) => setState(() => _part = d),
        ),
      ],
    );
  }
}

Future<void> openReminderSettings(NotificationPermissionService s) async {
  try {
    await s.openSettings();
  } catch (e) {
    logger.warn('settings not opened', tag: 'onboarding_v2', error: e);
  }
}
