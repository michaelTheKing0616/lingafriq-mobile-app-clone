import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/shared_preferences_provider.dart';
import 'package:lingafriq/screens/onboarding/steps/age_step.dart';
import 'package:lingafriq/screens/onboarding/steps/avatar_step.dart';
import 'package:lingafriq/screens/onboarding/steps/home_step.dart';
import 'package:lingafriq/screens/onboarding/steps/notification_step.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_app_exits.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/journey_account_scope.dart';
import 'package:lingafriq/services/notification_permission_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

/// The progress store, or null where the app root did not provide storage.
final _storeProvider = Provider<JourneyProgressStore?>((ref) {
  try {
    return JourneyProgressStore(ref.watch(sharedPreferencesProvider).prefs);
  } catch (e) {
    logger.debug('journey storage absent: $e', tag: 'onboarding_v2');
    return null;
  }
});

/// Progress of a learner who came through v2, kept fresh while mounted.
final joinedJourneyProvider = Provider.autoDispose<JourneyRecord?>((ref) {
  final store = ref.watch(_storeProvider);
  if (store == null) return null;
  JourneyProgressStore.changes.addListener(ref.invalidateSelf);
  ref.onDispose(
    () => JourneyProgressStore.changes.removeListener(ref.invalidateSelf),
  );
  final record = store.read();
  return record.joined ? record : null;
});

/// Shows one v2 prompt over the main app.
Future<void> openJourneyPrompt(
  BuildContext context,
  WidgetRef ref,
  JourneyStep step,
) async {
  final c = ref.journey;
  c.openInApp(step);
  await Navigator.of(context).push(journeyRoute(_PromptHost(step)));
  c.leaveInApp();
  await c.settled;
}

class _PromptHost extends ConsumerStatefulWidget {
  const _PromptHost(this.step);
  final JourneyStep step;
  @override
  ConsumerState<_PromptHost> createState() => _PromptHostState();
}

class _PromptHostState extends ConsumerState<_PromptHost> {
  @override
  Widget build(BuildContext context) {
    ref.listen(journeyControllerProvider.select((s) => s.step), (_, s) {
      if (s != widget.step && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    });
    return widget.step == JourneyStep.avatar
        ? const AvatarStep()
        : const NotificationStep();
  }
}

/// Wraps the main shell. Reports returns and offers the reminder and avatar
/// prompts that came due inside the app.
class JourneyAppHost extends ConsumerStatefulWidget {
  const JourneyAppHost({super.key, required this.child});
  final Widget child;

  static const settle = Duration(milliseconds: 900);

  @override
  ConsumerState<JourneyAppHost> createState() => _JourneyAppHostState();
}

class _JourneyAppHostState extends ConsumerState<JourneyAppHost> {
  Timer? _timer;
  bool _open = false;
  bool _askAge = false;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onResume: _catchUp);
    JourneyProgressStore.changes.addListener(_schedule);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _catchUp();
      _schedule();
    });
  }

  void _catchUp() {
    if (!mounted) return;
    final store = ref.read(_storeProvider);
    if (store == null) return;
    if (store.read().joined) {
      unawaited(ref.journey.checkReturn());
    } else if (!JourneyAccountScope(
      ref.read(sharedPreferencesProvider).prefs,
    ).hasPendingSync) {
      return;
    }
    unawaited(_sync());
  }

  Future<void> _sync() async {
    await ref.journey.catchUp();
    if (!mounted) return;
    final ask = ref.journey.mustAskAge;
    if (ask != _askAge) setState(() => _askAge = ask);
  }

  @override
  void dispose() {
    _life.dispose();
    JourneyProgressStore.changes.removeListener(_schedule);
    _timer?.cancel();
    super.dispose();
  }

  JourneyStep? _due() {
    final g = ref.read(_storeProvider)?.read();
    if (g == null || !g.joined || g.guest || g.lessonsDone == 0) return null;
    if (ref.read(notificationPermissionServiceProvider).decision ==
        ReminderDecision.unasked) {
      return JourneyStep.reminder;
    }
    return g.avatarDue ? JourneyStep.avatar : null;
  }

  void _schedule() {
    if (!mounted || _open || _due() == null) return;
    _timer?.cancel();
    _timer = Timer(JourneyAppHost.settle, _offer);
  }

  Future<void> _offer() async {
    if (!mounted || _open) return;
    final step = _due();
    if (step == null) return;
    // Never interrupt a lesson or its recap.
    if (ModalRoute.of(context)?.isCurrent == false) return _schedule();
    _open = true;
    try {
      await openJourneyPrompt(context, ref, step);
    } catch (e) {
      logger.warn('prompt not shown', tag: 'onboarding_v2', error: e);
      _open = false;
      return;
    }
    _open = false;
    _schedule();
  }

  @override
  Widget build(BuildContext context) {
    if (!_askAge) return widget.child;
    return JourneyFrame(
      child: AgeStep(onAnswered: () => setState(() => _askAge = false)),
    );
  }
}

/// Plan, reminder and avatar rows for the profile tab.
class JourneyProfileMenu extends ConsumerWidget {
  const JourneyProfileMenu({super.key, required this.openFeatures});
  final VoidCallback openFeatures;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(joinedJourneyProvider);
    ref.listen(joinedJourneyProvider, (_, next) {
      if (next != null) ref.journey.refreshProgress();
    });
    return JourneyTheme(
      child: Builder(
        builder: (context) {
          final l = context.l;
          return Padding(
            padding: const EdgeInsets.only(bottom: JSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: JSpace.sm,
              children: [
                if (g != null) ..._joined(context, ref, g),
                MenuRow(
                  key: const Key('me-features'),
                  leading: const JourneyBadge(
                    JourneyGlyph.grid,
                    size: JSpace.x3,
                  ),
                  title: l.journeyFeaturesTitle,
                  subtitle: l.journeyFeaturesHint,
                  onTap: openFeatures,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _joined(BuildContext context, WidgetRef ref, JourneyRecord g) {
    final l = context.l;
    final plan = ref.watch(learningPlanProvider);
    final reminders = ref.watch(notificationPermissionServiceProvider);
    final now = ref.journey.now;
    final level = g.levelFor(plan?.language.code);
    return [
      if (plan != null &&
          reminders.inAppReminderDue(now, lastLesson: g.lastLessonAt))
        JourneyNotice(
          key: const Key('in-app-reminder'),
          body: l.journeyHomeDue(context.tr(plan.language.name)),
          glyph: JourneyGlyph.bell,
          tone: JTone.warm,
        ),
      if (plan != null)
        MenuRow(
          key: const Key('me-plan'),
          leading: const JourneyBadge(JourneyGlyph.path, size: JSpace.x3),
          title: l.journeySettingsTitle,
          subtitle: [
            if (level != null) l.journeySettingsLevel(level),
            minutesName(l, plan.minutes),
            l.journeyDaysWeek(plan.daysPerWeek),
          ].join(' · '),
          onTap: () async {
            ref.journey.refreshProgress();
            await Navigator.of(context).push(planSettingsRoute());
          },
        ),
      if (g.lessonsDone > 0 &&
          (reminders.decision == ReminderDecision.unasked ||
              reminders.decision == ReminderDecision.declined))
        MenuRow(
          key: const Key('me-reminder'),
          leading: const JourneyBadge(JourneyGlyph.bell, size: JSpace.x3),
          title: l.journeyNudgeTitle,
          subtitle: l.journeyNudgeOn,
          onTap: () async {
            await openJourneyPrompt(context, ref, JourneyStep.reminder);
            ref.invalidate(joinedJourneyProvider);
          },
        ),
      AvatarEntry(
        onOpen: () => openJourneyPrompt(context, ref, JourneyStep.avatar),
      ),
    ];
  }
}

/// F-012 AC3: retake from a path and show the validated level.
class PathRetakeCard extends StatefulWidget {
  const PathRetakeCard({
    super.key,
    this.language,
    this.onLevel,
    this.open = openPlacementRetake,
  });
  final String? language;
  final ValueChanged<String?>? onLevel;
  final Future<void> Function(BuildContext, {String? language}) open;

  @override
  State<PathRetakeCard> createState() => _PathRetakeCardState();
}

class _PathRetakeCardState extends State<PathRetakeCard> {
  String? _level;

  @override
  void initState() {
    super.initState();
    JourneyProgressStore.changes.addListener(_load);
    unawaited(_load());
  }

  @override
  void dispose() {
    JourneyProgressStore.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final level = await readPathLevel(widget.language);
      if (!mounted || level == _level) return;
      setState(() => _level = level);
      widget.onLevel?.call(level);
    } catch (e) {
      logger.warn('path level unreadable', tag: 'onboarding_v2', error: e);
    }
  }

  Future<void> _retake() async {
    final code = widget.language;
    try {
      await widget.open(
        context,
        language: code == null ? null : journeyLanguageCode(code),
      );
    } catch (e) {
      logger.warn('retake failed', tag: 'onboarding_v2', error: e);
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) => JourneyTheme(
    child: Builder(
      builder: (context) => MenuRow(
        key: const Key('path-retake'),
        leading: const JourneyBadge(JourneyGlyph.target, size: JSpace.x3),
        title: context.l.journeyRetake,
        subtitle: _level == null
            ? context.l.journeyRetakeHint
            : context.l.journeySettingsLevel(_level!),
        onTap: _retake,
      ),
    ),
  );
}
