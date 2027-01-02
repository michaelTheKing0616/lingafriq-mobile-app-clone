import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/journey_platform.dart';
import 'package:lingafriq/utils/structured_logger.dart';
import 'package:lingafriq/widgets/griot/quiet_glass.dart';

/// App languages with full onboarding copy, named in their own script.
const _appLanguages = {'en': 'English', 'fr': 'Français', 'ar': 'العربية'};
const _brand = 'LingAfriq';
const _featured = ['yo', 'am', 'sw'];

class WelcomeStep extends ConsumerWidget {
  const WelcomeStep({super.key});

  Future<void> _pickLanguage(BuildContext context, WidgetRef ref) async {
    final current = context.lang;
    final code = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheet) => JourneyTheme(
        child: Builder(
          builder: (context) {
            return QuietGlass(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(JSpace.xxl),
              ),
              shadowUp: true,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(JSpace.gutter),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SectionTitle(context.l.journeyAppLanguage),
                      for (final e in _appLanguages.entries) ...[
                        JourneyChoice(
                          title: e.value,
                          state: e.key == current
                              ? JChoiceState.selected
                              : JChoiceState.idle,
                          onTap: () => Navigator.pop(sheet, e.key),
                        ),
                        const JGap(JSpace.sm),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    if (code == null) return;
    ref.journey.update((p) => p.copyWith(appLanguage: code));
    try {
      await ref.read(journeyLocaleProvider)(code);
    } catch (e) {
      logger.warn('locale not applied', tag: 'onboarding_v2', error: e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = context.jt;
    final c = context.jc;
    final pack = ref.watch(starterPackProvider).value;
    final recovered = ref.watch(
      journeyControllerProvider.select((s) => s.recovered),
    );
    final art = [
      for (final code in _featured)
        if (pack?.find(code) case final lang?) lang,
    ];
    final height = MediaQuery.sizeOf(context).height;
    final artHeight = (height * 0.4).clamp(180.0, 360.0);
    final signedIn = ref.journey.isSignedIn || !ref.journey.maySignIn;
    return JourneyPage(
      padding: const EdgeInsets.fromLTRB(
        JSpace.gutter,
        JSpace.md,
        JSpace.gutter,
        JSpace.lg,
      ),
      actions: [
        ContinueButton(
          label: l.journeyStartJourney,
          onPressed: () => ref.journey.advance(JourneyStep.welcome),
        ),
        if (!signedIn)
          JourneyButton(
            label: l.journeyHaveAccount,
            kind: JButtonKind.quiet,
            onPressed: () => ref.read(journeyExitsProvider).signIn(context),
          ),
      ],
      children: [
        Row(
          children: [
            ExcludeSemantics(
              child: Image.asset(
                'assets/images/logo.png',
                width: JSpace.xxl,
                height: JSpace.xxl,
                cacheWidth: 96,
              ),
            ),
            const JGap(JSpace.sm),
            Expanded(
              child: Text(
                _brand,
                textScaler: TextScaler.noScaling,
                style: t.h3,
              ),
            ),
            JourneyChip(
              key: const Key('app-language'),
              label: _appLanguages[context.lang] ?? l.journeyAppLanguage,
              glyph: JourneyGlyph.globe,
              selected: false,
              onTap: () => _pickLanguage(context, ref),
            ),
          ],
        ),
        const JGap(JSpace.lg),
        if (recovered) ...[
          JourneyNotice(body: l.journeyRecovered, tone: JTone.warning),
          const JGap(JSpace.lg),
        ],
        if (art.length == 3) ...[
          ExcludeSemantics(
            child: SizedBox(height: artHeight, child: _Triptych(art)),
          ),
          const JGap(JSpace.xl),
        ],
        JourneyReveal(
          order: 1,
          child: Semantics(
            header: true,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l.journeyWelcomeTop),
                  const TextSpan(text: '\n'),
                  TextSpan(text: l.journeyWelcomeAccent, style: t.italic),
                ],
              ),
              style: t.hero,
              textScaler: MediaQuery.textScalerOf(
                context,
              ).clamp(maxScaleFactor: 1.3),
            ),
          ),
        ),
        const JGap(JSpace.lg),
        JourneyReveal(
          order: 2,
          child: Text(
            l.journeyWelcomeBody,
            style: t.bodyLg.copyWith(color: c.muted),
          ),
        ),
      ],
    );
  }
}

/// Three arched windows, each with a greeting in its own script.
class _Triptych extends StatelessWidget {
  const _Triptych(this.languages);
  final List<StarterLanguage> languages;

  @override
  Widget build(BuildContext context) {
    const drops = [JSpace.x3, JSpace.xs, JSpace.x6];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < languages.length; i++) ...[
          if (i > 0) const JGap(JSpace.sm),
          Expanded(
            flex: i == 1 ? 6 : 5,
            child: JourneyReveal(
              order: i,
              child: Padding(
                padding: EdgeInsets.only(
                  top: drops[i],
                  bottom: JSpace.x6 - drops[i] + JSpace.xs,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: JourneyArt(
                        asset: languages[i].art,
                        radius: JSpace.arch,
                        decodeWidth: 320,
                      ),
                    ),
                    const JGap(JSpace.sm),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        languages[i].greeting.text,
                        textScaler: TextScaler.noScaling,
                        style: context.jt.greetingSm.copyWith(
                          fontSize: context.jt.h3.fontSize,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class PromiseStep extends ConsumerWidget {
  const PromiseStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final c = context.jc;
    final t = context.jt;
    final rows = [
      (
        JourneyGlyph.waveform,
        l.journeyPromise1,
        l.journeyPromise1Body,
        c.brandSoft,
        c.brand,
      ),
      (
        JourneyGlyph.book,
        l.journeyPromise2,
        l.journeyPromise2Body,
        c.goldSoft,
        c.ink,
      ),
      (
        JourneyGlyph.sunrise,
        l.journeyPromise3,
        l.journeyPromise3Body,
        c.warmSoft,
        c.ink,
      ),
    ];
    return StepPage(
      step: JourneyStep.promise,
      actions: [
        ContinueButton(
          label: l.journeyPromiseGo,
          onPressed: () => ref.journey.advance(JourneyStep.promise),
        ),
      ],
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: JSpace.x8,
            child: Guide(LingAiMascotPose.wave, size: JSpace.x8),
          ),
        ),
        const JGap(JSpace.lg),
        JourneyHeader(
          overline: l.journeyPromiseKicker,
          title: l.journeyPromiseTitle,
          body:
              (ref.watch(starterPackProvider).value?.languages ?? const []).any(
                (x) => x.available && x.greeting.hasAudio,
              )
              ? l.onboardingWelcome
              : l.journeyWelcomeQuiet,
        ),
        const JGap(JSpace.xl),
        for (var i = 0; i < rows.length; i++)
          JourneyReveal(
            order: i + 1,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: JSpace.lg),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: c.line)),
              ),
              child: MergeSemantics(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JourneyBadge(
                      rows[i].$1,
                      background: rows[i].$4,
                      color: rows[i].$5,
                    ),
                    const JGap(JSpace.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(rows[i].$2, style: t.h3),
                          const JGap(JSpace.xs),
                          Text(rows[i].$3, style: t.bodyMuted),
                        ],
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
