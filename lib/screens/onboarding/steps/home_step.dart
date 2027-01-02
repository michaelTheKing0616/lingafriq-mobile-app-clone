import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/steps/avatar_step.dart';
import 'package:lingafriq/screens/onboarding/steps/language_step.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_settings_screen.dart';
import 'package:lingafriq/screens/onboarding/steps/plan_step.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/journey_avatar_service.dart';
import 'package:lingafriq/services/notification_permission_service.dart';

/// On-device home for learners without an account.
class HomeStep extends ConsumerStatefulWidget {
  const HomeStep({super.key});
  @override
  ConsumerState<HomeStep> createState() => _HomeStepState();
}

class _HomeStepState extends ConsumerState<HomeStep> {
  static const _artHeight = 168.0;

  @override
  void initState() {
    super.initState();
    ref.journey.checkReturn();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = context.jt;
    final c = context.jc;
    final plan = ref.watch(learningPlanProvider)!;
    final g = ref.watch(journeyControllerProvider.select((s) => s.progress));
    final ctl = ref.journey;
    final lang = plan.language;
    final done = g.doneIn(lang.code);
    final next = plan.nextAfter(done);
    final due = ref
        .watch(notificationPermissionServiceProvider)
        .inAppReminderDue(ctl.now, lastLesson: g.lastLessonAt);
    void open(PlanUnit u) => ctl.startLesson(u.id, fromHome: true);

    return JourneyPage(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    joinFacts([
                      l.journeyHomeKicker,
                      context.tr(lang.name),
                    ]).toUpperCase(),
                    style: t.overline,
                  ),
                  Semantics(
                    header: true,
                    child: TargetLine(
                      lang.greeting.text,
                      style: t.h1,
                      maxScale: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const JGap(JSpace.md),
            const Guide(LingAiMascotPose.wave, size: JSpace.x6),
          ],
        ),
        const JGap(JSpace.lgx),
        if (due) ...[
          JourneyNotice(
            key: const Key('in-app-reminder'),
            body: l.journeyHomeDue(context.tr(lang.name)),
            glyph: JourneyGlyph.bell,
            tone: JTone.warm,
          ),
          const JGap(JSpace.lg),
        ],
        JourneyReveal(
          child: JourneyPanel(
            outlined: true,
            radius: JSpace.rXl,
            padding: const EdgeInsets.all(JSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: _artHeight,
                  child: JourneyArt(
                    asset: lang.art,
                    radius: JSpace.rCard,
                    monogram: lang.endonym,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(JSpace.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (next != null) ...[
                        Text(
                          l.journeyHomeNext.toUpperCase(),
                          style: t.overline,
                        ),
                        const JGap(JSpace.xs),
                        Text(themeName(l, next.theme), style: t.h2),
                        const JGap(JSpace.xs),
                        Text(
                          joinFacts([
                            l.journeyWords(next.words.length),
                            l.journeyPlanMinutes(plan.minutes),
                          ]),
                          style: t.small,
                        ),
                      ] else ...[
                        Text(l.journeyHomeDone, style: t.h2),
                        const JGap(JSpace.xs),
                        Text(l.journeyHomeDoneBody, style: t.small),
                      ],
                      const JGap(JSpace.lg),
                      ContinueButton(
                        label: next == null ? l.journeyReview : l.buttonStart,
                        onPressed: () => open(next ?? plan.path.first),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (g.lessonsDone > 0 && !ctl.isSignedIn) ...[
          const JGap(JSpace.lg),
          JourneyPressable(
            key: const Key('home-save'),
            onTap: () => ctl.openFromHome(JourneyStep.save),
            radius: JSpace.rCard,
            builder: (context, s) => JourneyPanel(
              color: c.isDark ? c.goldSoft : c.inverse,
              child: Row(
                children: [
                  JourneyIcon(
                    JourneyGlyph.cloud,
                    color: (c.isDark ? c.ink : c.onInverse),
                    size: JSpace.iconLg,
                    filled: true,
                  ),
                  const JGap(JSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.journeySaveCard,
                          style: t.title.copyWith(
                            color: (c.isDark ? c.ink : c.onInverse),
                          ),
                        ),
                        Text(
                          l.onboardingSaveWhy,
                          style: t.small.copyWith(
                            color: (c.isDark ? c.ink : c.onInverse),
                          ),
                        ),
                      ],
                    ),
                  ),
                  JourneyIcon(
                    JourneyGlyph.chevron,
                    color: (c.isDark ? c.ink : c.onInverse),
                  ),
                ],
              ),
            ),
          ),
        ],
        const JGap(JSpace.xxl),
        SectionTitle(l.journeyPlanPath),
        for (var i = 0; i < plan.path.length; i++)
          PathRow(
            key: Key('unit-${plan.path[i].id}'),
            unit: plan.path[i],
            current: plan.path[i].id == next?.id,
            done: done.contains(plan.path[i].id),
            last: i == plan.path.length - 1,
            onTap: () => open(plan.path[i]),
          ),
        const JGap(JSpace.xxl),
        SectionTitle(l.journeyMe),
        MenuRow(
          key: const Key('home-plan'),
          leading: const JourneyBadge(JourneyGlyph.path, size: JSpace.x3),
          title: l.journeySettingsTitle,
          subtitle: joinFacts([
            minutesName(l, plan.minutes),
            l.journeyDaysWeek(plan.daysPerWeek),
          ]),
          onTap: () => Navigator.of(context).push(planSettingsRoute()),
        ),
        const JGap(JSpace.sm),
        MenuRow(
          key: const Key('home-language'),
          leading: const JourneyBadge(JourneyGlyph.translate, size: JSpace.x3),
          title: l.journeySwitchLanguage,
          subtitle: context.tr(lang.name),
          onTap: () => Navigator.of(
            context,
          ).push(journeyRoute(const LanguageStep(switching: true))),
        ),
        const JGap(JSpace.sm),
        AvatarEntry(onOpen: () => ctl.openFromHome(JourneyStep.avatar)),
        if (!ctl.isSignedIn && ctl.maySignIn) ...[
          const JGap(JSpace.lg),
          JourneyButton(
            key: const Key('home-sign-in'),
            label: l.journeyHaveAccount,
            kind: JButtonKind.quiet,
            onPressed: () => ref.read(journeyExitsProvider).signIn(context),
          ),
        ],
      ],
    );
  }
}

/// Avatar row that states honestly when creation unlocks (P3-085 AC1).
class AvatarEntry extends ConsumerWidget {
  const AvatarEntry({super.key, required this.onOpen});
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final g = ref.watch(journeyControllerProvider.select((s) => s.progress));
    return MenuRow(
      key: const Key('avatar-entry'),
      leading: ExcludeSemantics(
        child: AvatarPortrait(
          config: ref.watch(journeyAvatarStoreProvider).load(),
          size: JSpace.x3,
        ),
      ),
      title: l.journeyAvatarOpen,
      subtitle: g.avatarOpen ? null : l.journeyAvatarLocked,
      hint: g.avatarOpen ? null : l.profileAvatarLater,
      onTap: g.avatarOpen ? onOpen : null,
    );
  }
}

class MenuRow extends StatelessWidget {
  const MenuRow({
    super.key,
    required this.leading,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.hint,
  });
  final Widget leading;
  final String title;
  final String? subtitle;
  final String? hint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final t = context.jt;
    Widget row(bool pressed) => Container(
      constraints: const BoxConstraints(minHeight: JSpace.x6),
      padding: const EdgeInsets.all(JSpace.md),
      decoration: BoxDecoration(
        color: pressed ? c.surface : c.raised,
        borderRadius: JSpace.rLg,
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          leading,
          const JGap(JSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.title),
                if (subtitle != null) Text(subtitle!, style: t.small),
              ],
            ),
          ),
          const JGap(JSpace.sm),
          JourneyIcon(
            onTap == null ? JourneyGlyph.lock : JourneyGlyph.chevron,
            color: c.muted,
          ),
        ],
      ),
    );
    if (onTap == null) {
      return Semantics(
        container: true,
        enabled: false,
        label: [title, subtitle, hint].nonNulls.join('. '),
        child: ExcludeSemantics(child: row(false)),
      );
    }
    return JourneyPressable(
      onTap: onTap,
      builder: (context, s) => row(s.pressed),
    );
  }
}
