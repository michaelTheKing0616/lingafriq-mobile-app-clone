import 'package:flutter/material.dart';
import 'package:lingafriq/design/journey/journey_controls.dart';
import 'package:lingafriq/design/journey/journey_glyphs.g.dart';
import 'package:lingafriq/design/journey/journey_theme.dart';
import 'package:lingafriq/design/tone_lens/tone_contour.dart';

/// Flat panel inside the page.
class JourneyPanel extends StatelessWidget {
  const JourneyPanel({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(JSpace.lgx),
    this.radius = JSpace.rCard,
    this.outlined = false,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final BorderRadius radius;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? (outlined ? c.raised : c.surface),
        borderRadius: radius,
        border: outlined ? Border.all(color: c.line) : null,
      ),
      child: child,
    );
  }
}

/// Icon on a tinted disc.
class JourneyBadge extends StatelessWidget {
  const JourneyBadge(
    this.glyph, {
    super.key,
    this.size = JSpace.x4,
    this.background,
    this.color,
    this.filled = false,
  });

  final JourneyGlyph glyph;
  final double size;
  final Color? background;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return AnimatedContainer(
      duration: JMotion.of(context, JMotion.fast),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? c.warmSoft,
        shape: BoxShape.circle,
      ),
      child: JourneyIcon(
        glyph,
        size: size / 2,
        color: color ?? c.ink,
        filled: filled,
      ),
    );
  }
}

enum JChoiceState { idle, selected, correct, wrong }

/// A choice row for questions and answers.
class JourneyChoice extends StatelessWidget {
  const JourneyChoice({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.glyph,
    this.leading,
    this.state = JChoiceState.idle,
    this.multi = false,
    this.target = false,
    this.stateLabel,
    this.forced,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final JourneyGlyph? glyph;
  final Widget? leading;
  final JChoiceState state;
  final bool multi;

  /// Renders [title] as target-language text.
  final bool target;

  /// Spoken result, such as "Correct".
  final String? stateLabel;
  final JPress? forced;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final t = context.jt;
    final on = state == JChoiceState.selected;
    final (Color bg, Color edge, Color mark) = switch (state) {
      JChoiceState.idle => (c.raised, c.line, c.lineStrong),
      JChoiceState.selected => (c.brandSoft, c.brandMark, c.fill),
      JChoiceState.correct => (c.successSoft, c.success, c.success),
      JChoiceState.wrong => (c.dangerSoft, c.danger, c.danger),
    };
    final graded = state == JChoiceState.correct || state == JChoiceState.wrong;
    final large = JourneyTheme.isLarge(context);
    final lead =
        leading ??
        (glyph == null
            ? null
            : JourneyBadge(
                glyph!,
                size: JSpace.x3 + JSpace.xs,
                background: on ? c.fill : c.surface,
                color: on ? c.onFill : c.ink,
                filled: on,
              ));
    final indicator = AnimatedContainer(
      duration: JMotion.of(context, JMotion.fast),
      curve: JMotion.curve,
      width: JSpace.xl,
      height: JSpace.xl,
      decoration: BoxDecoration(
        color: state == JChoiceState.idle ? Colors.transparent : mark,
        borderRadius: multi ? JSpace.rSm : JSpace.rPill,
        border: Border.all(
          color: mark,
          width: state == JChoiceState.idle
              ? JSpace.hairline * 1.5
              : JSpace.stroke,
        ),
      ),
      child: state == JChoiceState.idle
          ? null
          : JourneyIcon(
              state == JChoiceState.wrong
                  ? JourneyGlyph.close
                  : JourneyGlyph.check,
              size: JSpace.iconSm,
              color: graded && c.isDark ? c.canvas : c.onFill,
            ),
    );
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: target ? t.target : t.title),
        if (subtitle != null) ...[
          const SizedBox(height: JSpace.xs / 2),
          Text(subtitle!, style: t.small),
        ],
        if (graded && stateLabel != null) ...[
          const SizedBox(height: JSpace.xs),
          Text(stateLabel!, style: t.label.copyWith(color: mark)),
        ],
      ],
    );
    return JourneyPressable(
      onTap: onTap,
      checked: graded ? null : on,
      inGroup: !multi && !graded,
      radius: JSpace.rCard,
      forced: forced,
      builder: (context, s) {
        final idle = state == JChoiceState.idle;
        return AnimatedContainer(
          duration: JMotion.of(context, JMotion.fast),
          curve: JMotion.curve,
          constraints: const BoxConstraints(minHeight: JSpace.x6),
          padding: EdgeInsets.all(
            idle ? JSpace.lg : JSpace.lg - JSpace.hairline,
          ),
          decoration: BoxDecoration(
            color: idle && (s.pressed || s.hovered) ? c.surface : bg,
            borderRadius: JSpace.rCard,
            border: Border.all(
              color: edge,
              width: idle ? JSpace.hairline : JSpace.stroke,
            ),
          ),
          child: Row(
            children: [
              if (lead != null && !large) ...[
                lead,
                const SizedBox(width: JSpace.lg),
              ],
              Expanded(child: text),
              const SizedBox(width: JSpace.md),
              indicator,
            ],
          ),
        );
      },
    );
  }
}

/// Inline notice. Icon and text always travel together.
class JourneyNotice extends StatelessWidget {
  const JourneyNotice({
    super.key,
    required this.body,
    this.title,
    this.tone = JTone.neutral,
    this.glyph,
    this.action,
    this.live = true,
  });

  final String? title;
  final String body;
  final JTone tone;
  final JourneyGlyph? glyph;
  final Widget? action;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final t = context.jt;
    final (bg, fg) = tone.resolve(c);
    final strong = tone == JTone.neutral || tone == JTone.warm ? c.ink : fg;
    return Semantics(
      container: true,
      liveRegion: live,
      child: Container(
        padding: const EdgeInsets.all(JSpace.lg),
        decoration: BoxDecoration(color: bg, borderRadius: JSpace.rLg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            JourneyIcon(
              glyph ?? tone.glyph,
              color: strong,
              size: JSpace.iconLg,
              filled: true,
            ),
            const SizedBox(width: JSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null) ...[
                    Text(title!, style: t.title.copyWith(color: strong)),
                    const SizedBox(height: JSpace.xs),
                  ],
                  Text(body, style: t.small.copyWith(color: c.ink)),
                  if (action != null) ...[
                    const SizedBox(height: JSpace.sm),
                    action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Underlined inline action.
class JourneyLink extends StatelessWidget {
  const JourneyLink({
    super.key,
    required this.label,
    required this.onTap,
    this.glyph,
  });

  final String label;
  final VoidCallback? onTap;
  final JourneyGlyph? glyph;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return JourneyPressable(
      onTap: onTap,
      radius: JSpace.rSm,
      scale: false,
      builder: (context, s) {
        final fg = s.enabled ? c.ink : c.onDisabled;
        return ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: JSpace.touch,
            minWidth: JSpace.touch,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[
                JourneyIcon(glyph!, color: fg),
                const SizedBox(width: JSpace.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  style: context.jt.label.copyWith(
                    color: fg,
                    decoration: TextDecoration.underline,
                    decorationColor: fg,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Segmented progress, one segment per phase.
class JourneyProgress extends StatelessWidget {
  const JourneyProgress({
    super.key,
    required this.segments,
    required this.semanticLabel,
  });

  /// Fill of each segment from 0 to 1.
  final List<double> segments;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < segments.length; i++) ...[
              if (i > 0) const SizedBox(width: JSpace.xs),
              Expanded(
                child: ClipRRect(
                  borderRadius: JSpace.rPill,
                  child: Container(
                    height: JSpace.xs + JSpace.stroke,
                    color: c.line,
                    alignment: AlignmentDirectional.centerStart,
                    child: AnimatedFractionallySizedBox(
                      duration: JMotion.reduced(context)
                          ? Duration.zero
                          : JMotion.slow,
                      curve: JMotion.curve,
                      widthFactor: segments[i].clamp(0, 1),
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: c.brandMark,
                          borderRadius: JSpace.rPill,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Scenic art decoded at display size. Falls back to a typographic tile.
class JourneyArt extends StatelessWidget {
  const JourneyArt({
    super.key,
    required this.asset,
    this.radius = JSpace.rCard,
    this.monogram,
    this.alignment = Alignment.center,
    this.decodeWidth,
  });

  static const _minDecode = 96;
  static const _sourceWidth = 708;

  /// Logical width to decode at. Set it for thumbnails.
  final double? decodeWidth;

  final String? asset;
  final BorderRadius radius;
  final String? monogram;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final fallback = ColoredBox(
      color: c.goldSoft,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(JSpace.md),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              monogram ?? '',
              textScaler: TextScaler.noScaling,
              style: context.jt.greeting.copyWith(color: c.ink),
            ),
          ),
        ),
      ),
    );
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final px = ((decodeWidth ?? JSpace.maxWidth) * dpr).ceil();
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: ClipRRect(
          borderRadius: radius,
          child: asset == null
              ? fallback
              : Image.asset(
                  asset!,
                  fit: BoxFit.cover,
                  alignment: alignment,
                  width: double.infinity,
                  height: double.infinity,
                  cacheWidth: px.clamp(_minDecode, _sourceWidth),
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

/// Tone contour with its spoken sequence written out.
class JourneyToneLens extends StatelessWidget {
  const JourneyToneLens({
    super.key,
    required this.tones,
    required this.title,
    required this.sequence,
    this.background,
  });

  final List<ToneContourKind> tones;
  final String title;
  final String sequence;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final t = context.jt;
    return Semantics(
      container: true,
      label: joinPhrases([title, sequence]),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: JSpace.x6 * tones.length),
                child: ToneContour(
                  color: c.brandMark,
                  background: background ?? c.canvas,
                  kinds: tones,
                ),
              ),
            ),
            const SizedBox(height: JSpace.xs),
            Text(
              sequence,
              textAlign: TextAlign.center,
              style: t.caption.copyWith(color: c.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// Static loading blocks.
class JourneySkeleton extends StatelessWidget {
  const JourneySkeleton({
    super.key,
    required this.semanticLabel,
    this.rows = 4,
  });
  final String semanticLabel;
  final int rows;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    Widget block(double h, [double? w]) => Container(
      height: h,
      width: w,
      decoration: BoxDecoration(color: c.disabled, borderRadius: JSpace.rLg),
    );
    return Semantics(
      label: semanticLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          block(JSpace.xxl, JSpace.x9 * 2),
          const SizedBox(height: JSpace.md),
          block(JSpace.lg, JSpace.x9 * 1.5),
          const SizedBox(height: JSpace.xxl),
          for (var i = 0; i < rows; i++) ...[
            block(JSpace.x7),
            const SizedBox(height: JSpace.md),
          ],
        ],
      ),
    );
  }
}

/// Centred empty or error state.
class JourneyEmpty extends StatelessWidget {
  const JourneyEmpty({
    super.key,
    required this.glyph,
    required this.title,
    required this.body,
    this.action,
  });

  final JourneyGlyph glyph;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = context.jt;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: JSpace.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JourneyBadge(glyph, size: JSpace.x7),
            const SizedBox(height: JSpace.xl),
            Text(title, textAlign: TextAlign.center, style: t.h2),
            const SizedBox(height: JSpace.sm),
            Text(body, textAlign: TextAlign.center, style: t.bodyMuted),
            if (action != null) ...[const SizedBox(height: JSpace.xl), action!],
          ],
        ),
      ),
    );
  }
}

/// Joins already translated phrases for display or for a screen reader.
String joinPhrases(List<String> parts, [String separator = '. ']) =>
    parts.join(separator);

/// Joins short facts on one line.
String joinFacts(List<String> parts) => parts.join(' · ');
