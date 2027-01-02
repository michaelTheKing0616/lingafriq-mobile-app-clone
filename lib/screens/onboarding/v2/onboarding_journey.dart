import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/steps/age_step.dart';
import 'package:lingafriq/screens/onboarding/steps/avatar_step.dart';
import 'package:lingafriq/screens/onboarding/steps/experience_step.dart';
import 'package:lingafriq/screens/onboarding/steps/first_word_step.dart';
import 'package:lingafriq/screens/onboarding/steps/goal_step.dart';
import 'package:lingafriq/screens/onboarding/steps/guardian_route.dart';
import 'package:lingafriq/screens/onboarding/steps/home_step.dart';
import 'package:lingafriq/screens/onboarding/steps/language_step.dart';
import 'package:lingafriq/screens/onboarding/steps/lesson_step.dart';
import 'package:lingafriq/screens/onboarding/steps/notification_step.dart';
import 'package:lingafriq/screens/onboarding/steps/placement_step.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_step.dart';
import 'package:lingafriq/screens/onboarding/steps/save_progress_step.dart';
import 'package:lingafriq/screens/onboarding/steps/welcome_step.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/journey_platform.dart';

Widget journeyStepView(JourneyStep step) => switch (step) {
  JourneyStep.welcome => const WelcomeStep(),
  JourneyStep.promise => const PromiseStep(),
  JourneyStep.language => const LanguageStep(),
  JourneyStep.age => const AgeStep(),
  JourneyStep.guardian => const GuardianRoute(),
  JourneyStep.firstWord => const FirstWordStep(),
  JourneyStep.experience => const ExperienceStep(),
  JourneyStep.placement => const PlacementStep(),
  JourneyStep.goal => const GoalStep(),
  JourneyStep.rhythm => const RhythmStep(),
  JourneyStep.preparing => const PreparingStep(),
  JourneyStep.plan => const PlanStep(),
  JourneyStep.lesson => const LessonStep(),
  JourneyStep.complete => const CompleteStep(),
  JourneyStep.save => const SaveProgressStep(),
  JourneyStep.reminder => const NotificationStep(),
  JourneyStep.avatar => const AvatarStep(),
  JourneyStep.home => const HomeStep(),
};

/// Onboarding v2. Shows the current step and owns system back.
class OnboardingJourney extends ConsumerStatefulWidget {
  const OnboardingJourney({super.key});
  @override
  ConsumerState<OnboardingJourney> createState() => _OnboardingJourneyState();
}

class _OnboardingJourneyState extends ConsumerState<OnboardingJourney> {
  bool _left = false;
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(
      onResume: () => unawaited(ref.journey.catchUp()),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final s = ref.read(journeyControllerProvider);
      // A guest who signed in elsewhere, or a hand-off cut short.
      if (s.step == JourneyStep.home && ref.journey.isSignedIn) {
        ref.journey.enterApp();
      } else {
        unawaited(ref.journey.catchUp());
      }
    });
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    ref.read(journeyExitsProvider).enterApp(context);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(journeyControllerProvider.select((s) => s.finished), (_, f) {
      if (f) _leave();
    });
    final pack = ref.watch(starterPackProvider);
    final s = ref.watch(journeyControllerProvider);
    final ctl = ref.journey;
    final inLesson = s.step == JourneyStep.lesson;
    return PopScope(
      canPop: !s.canGoBack && !inLesson,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        inLesson ? ctl.skip(JourneyStep.lesson) : ctl.back();
      },
      child: JourneyFrame(
        child: Builder(
          builder: (context) {
            final l = context.l;
            if (pack.hasError && !pack.isLoading) {
              return JourneyPage(
                key: const Key('journey-error'),
                centered: true,
                children: [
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
            final content = pack.value;
            final lost =
                content != null &&
                s.profile.language != null &&
                content.find(s.profile.language) == null;
            if (lost) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) ctl.resetLanguage();
              });
            }
            if (content == null || lost) {
              return JourneyPage(
                children: [JourneySkeleton(semanticLabel: l.journeyLoading)],
              );
            }
            final offline = ref.watch(journeyOnlineProvider).value == false;
            return Column(
              children: [
                if (s.saveFailed)
                  _Banner(l.journeyNotSaved, JTone.danger, JourneyGlyph.error)
                else if (offline)
                  _Banner(
                    joinPhrases([l.stateYouAreOffline, l.journeyOfflineBody]),
                    JTone.neutral,
                    JourneyGlyph.offline,
                    key: const Key('journey-offline'),
                  ),
                Expanded(
                  child: JourneySwitcher(
                    forward: s.forward,
                    child: KeyedSubtree(
                      key: ValueKey(s.step),
                      child: journeyStepView(s.step),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.text, this.tone, this.glyph, {super.key});
  final String text;
  final JTone tone;
  final JourneyGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = tone.resolve(context.jc);
    return Semantics(
      liveRegion: true,
      child: Container(
        color: bg,
        padding: const EdgeInsets.symmetric(
          horizontal: JSpace.gutter,
          vertical: JSpace.sm,
        ),
        child: Row(
          children: [
            JourneyIcon(glyph, size: JSpace.iconSm, color: fg),
            const JGap(JSpace.sm),
            Expanded(
              child: Text(
                text,
                textScaler: MediaQuery.textScalerOf(
                  context,
                ).clamp(maxScaleFactor: 1.3),
                style: context.jt.caption.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
