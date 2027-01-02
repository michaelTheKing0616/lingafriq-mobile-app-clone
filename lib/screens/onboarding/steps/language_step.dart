import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/journey_voice_service.dart';

/// P3-075: language tiles with native greeting audio.
class LanguageStep extends ConsumerStatefulWidget {
  const LanguageStep({super.key, this.switching = false});

  /// Opened from home to move to another language.
  final bool switching;
  @override
  ConsumerState<LanguageStep> createState() => _LanguageStepState();
}

class _LanguageStepState extends ConsumerState<LanguageStep> {
  final _search = TextEditingController();
  late final ClipPlayer _player;
  StarterRegion? _region;
  late String? _picked = ref.read(journeyControllerProvider).profile.language;

  @override
  void initState() {
    super.initState();
    _player = ClipPlayer(ref.read(journeyAudioProvider));
  }

  @override
  void dispose() {
    _search.dispose();
    _player.dispose();
    super.dispose();
  }

  void _choose(StarterLanguage lang) {
    if (widget.switching) {
      setState(() => _picked = lang.code);
    } else {
      ref.journey.chooseLanguage(lang.code);
    }
    if (lang.greeting.hasAudio) _player.playWord(lang.greeting);
  }

  String _regionName(AppLocalizations l, StarterRegion r) => switch (r) {
    StarterRegion.west => l.journeyRegionWest,
    StarterRegion.east => l.journeyRegionEast,
    StarterRegion.central => l.journeyRegionCentral,
    StarterRegion.south => l.journeyRegionSouth,
    StarterRegion.north => l.journeyRegionNorth,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final profile = ref.profile;
    final pack = ref.watch(starterPackProvider).value;
    if (pack == null) {
      return JourneyPage(
        children: [JourneySkeleton(semanticLabel: l.journeyLoading)],
      );
    }
    final switching = widget.switching;
    final chosen = pack.find(switching ? _picked : profile.language);
    final regions = [
      for (final r in StarterRegion.values)
        if (pack.languages.any((x) => x.region == r)) r,
    ];
    final shown = [
      for (final x in pack.languages)
        if ((_region == null || x.region == _region) &&
            x.matches(_search.text, context.lang))
          x,
    ];
    final open = shown.where((x) => x.available).toList();
    final soon = shown.where((x) => !x.available).toList();

    final actions = <Widget>[
      if (chosen != null && !switching)
        JourneyChoice(
          key: const Key('family-speaks'),
          title: l.onboardingFamilySpeaks,
          subtitle: l.journeyFamilyHint,
          multi: true,
          state: profile.familySpeaks
              ? JChoiceState.selected
              : JChoiceState.idle,
          onTap: () => ref.journey.update(
            (p) => p.copyWith(familySpeaks: !p.familySpeaks),
          ),
        ),
      ContinueButton(
        label: chosen == null
            ? null
            : l.journeyChooseLanguage(context.tr(chosen.name)),
        onPressed: chosen == null
            ? null
            : () {
                if (switching) {
                  unawaited(ref.journey.switchLanguage(chosen.code));
                  Navigator.of(context).maybePop();
                  return;
                }
                ref.journey.metrics.track(OnboardingEvent.languageSelected, {
                  'language': chosen.code,
                  'family_speaks': profile.familySpeaks,
                });
                ref.journey.advance(JourneyStep.language);
              },
      ),
    ];
    final children = <Widget>[
      JourneyHeader(
        title: l.onboardingAskTarget,
        body: switching ? l.journeySwitchBody : null,
      ),
      const JGap(JSpace.lgx),
      JourneyField(
        label: l.journeySearchLabel,
        hint: l.journeySearchHint,
        glyph: JourneyGlyph.search,
        controller: _search,
        onChanged: (_) => setState(() {}),
      ),
      const JGap(JSpace.md),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: [
            JourneyChip(
              label: l.journeyRegionAll,
              selected: _region == null,
              onTap: () => setState(() => _region = null),
            ),
            for (final r in regions) ...[
              const JGap(JSpace.sm),
              JourneyChip(
                label: _regionName(l, r),
                selected: _region == r,
                onTap: () => setState(() => _region = r),
              ),
            ],
          ],
        ),
      ),
      const JGap(JSpace.lg),
      if (shown.isEmpty)
        JourneyEmpty(
          glyph: JourneyGlyph.search,
          title: l.journeyNoMatch,
          body: l.journeyNoMatchBody,
          action: JourneyButton(
            label: l.journeySeeAll,
            kind: JButtonKind.secondary,
            expand: false,
            onPressed: () => setState(() {
              _search.clear();
              _region = null;
            }),
          ),
        ),
      JourneyGrid(
        children: [
          for (final x in open)
            _LanguageTile(
              key: Key('lang-${x.code}'),
              language: x,
              selected: x.code == chosen?.code,
              player: _player,
              onTap: () => _choose(x),
            ),
        ],
      ),
      if (soon.isNotEmpty) ...[
        const JGap(JSpace.xl),
        SectionTitle(l.journeyComingSoon),
        for (final x in soon) ...[
          JourneyPanel(
            outlined: true,
            padding: const EdgeInsets.all(JSpace.lg),
            child: MergeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TargetLine(x.endonym, style: context.jt.greetingSm),
                        Text(context.tr(x.name), style: context.jt.small),
                      ],
                    ),
                  ),
                  JourneyTag(
                    label: l.journeyComingSoon,
                    glyph: JourneyGlyph.clock,
                  ),
                ],
              ),
            ),
          ),
          const JGap(JSpace.sm),
        ],
      ],
    ];
    if (switching) {
      return JourneyPage(
        topBar: JourneyTopBar(
          backLabel: l.journeyBack,
          onBack: () => Navigator.of(context).maybePop(),
        ),
        actions: actions,
        children: children,
      );
    }
    return StepPage(
      step: JourneyStep.language,
      actions: actions,
      children: children,
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    super.key,
    required this.language,
    required this.selected,
    required this.player,
    required this.onTap,
  });

  final StarterLanguage language;
  final bool selected;
  final ClipPlayer player;
  final VoidCallback onTap;

  static const _artHeight = 92.0;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final t = context.jt;
    final l = context.l;
    final word = language.greeting;
    final name = context.tr(language.name);
    final sameName = foldForSearch(name) == foldForSearch(language.endonym);
    final label = [
      name,
      word.text,
      if (!word.hasAudio) l.journeyAudioComing,
    ].join(', ');
    final art = SizedBox(
      height: _artHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          JourneyArt(
            asset: language.art,
            radius: JSpace.rMd,
            monogram: word.text,
            decodeWidth: 240,
          ),
          if (selected)
            PositionedDirectional(
              top: JSpace.sm,
              end: JSpace.sm,
              child: JourneyBadge(
                JourneyGlyph.check,
                size: JSpace.xl + JSpace.xs,
                background: c.fill,
                color: c.onFill,
              ),
            ),
        ],
      ),
    );
    return Stack(
      children: [
        Positioned.fill(
          child: JourneyPressable(
            onTap: onTap,
            checked: selected,
            inGroup: true,
            semanticLabel: label,
            excludeChildSemantics: true,
            radius: JSpace.rCard,
            scale: false,
            builder: (context, s) => AnimatedContainer(
              duration: JMotion.of(context, JMotion.fast),
              curve: JMotion.curve,
              decoration: BoxDecoration(
                color: selected
                    ? c.brandSoft
                    : (s.pressed ? c.surface : c.raised),
                borderRadius: JSpace.rCard,
                border: Border.all(
                  color: selected ? c.brandMark : c.line,
                  width: JSpace.stroke,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(JSpace.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IgnorePointer(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      art,
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          JSpace.xs,
                          JSpace.md,
                          JSpace.xs,
                          JSpace.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: t.title),
                            if (!sameName)
                              TargetLine(language.endonym, style: t.caption),
                            const JGap(JSpace.xs),
                            TargetLine(
                              word.text,
                              style: t.greetingSm.copyWith(
                                color: c.brand,
                                fontSize: t.h3.fontSize,
                              ),
                            ),
                            if (!word.hasAudio) ...[
                              const JGap(JSpace.xs),
                              Row(
                                children: [
                                  JourneyIcon(
                                    JourneyGlyph.speakerOff,
                                    size: JSpace.iconSm,
                                    color: c.muted,
                                  ),
                                  const JGap(JSpace.xs),
                                  Expanded(
                                    child: Text(
                                      l.journeyAudioComing,
                                      key: Key('no-audio-${language.code}'),
                                      style: t.caption,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (word.hasAudio)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ListenableBuilder(
                    listenable: player,
                    builder: (context, _) => JourneyAudioButton(
                      key: Key('audio-${language.code}'),
                      state: player.stateOf(word.id),
                      semanticLabel: l.journeyHearIn(name),
                      onPressed: () => player.playWord(word),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
