import 'package:flutter/material.dart';
import 'package:lingafriq/design/journey/journey_controls.dart';
import 'package:lingafriq/design/journey/journey_glyphs.g.dart';
import 'package:lingafriq/design/journey/journey_surfaces.dart';
import 'package:lingafriq/design/journey/journey_theme.dart';

/// Fades and rises into place once. [order] staggers siblings.
class JourneyReveal extends StatefulWidget {
  const JourneyReveal({
    super.key,
    required this.child,
    this.order = 0,
    this.celebrate = false,
  });

  final Widget child;
  final int order;
  final bool celebrate;

  @override
  State<JourneyReveal> createState() => _JourneyRevealState();
}

class _JourneyRevealState extends State<JourneyReveal>
    with SingleTickerProviderStateMixin {
  static const _maxStagger = 3;
  late final AnimationController _c;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    final run = widget.celebrate ? JMotion.celebrate : JMotion.slow;
    final delay = JMotion.instant * widget.order.clamp(0, _maxStagger);
    final total = run + delay;
    _c = AnimationController(vsync: this, duration: total)..forward();
    _t = CurvedAnimation(
      parent: _c,
      curve: Interval(
        delay.inMilliseconds / total.inMilliseconds,
        1,
        curve: JMotion.curve,
      ),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) {
        final v = _t.value;
        if (reduced) return Opacity(opacity: 0.4 + 0.6 * v, child: child);
        return Opacity(
          opacity: v,
          child: Transform.translate(
            offset: Offset(0, (1 - v) * JMotion.rise),
            child: widget.celebrate
                ? Transform.scale(scale: 0.9 + 0.1 * v, child: child)
                : child,
          ),
        );
      },
    );
  }
}

/// Fade-through with a directional slide between steps.
class JourneySwitcher extends StatelessWidget {
  const JourneySwitcher({super.key, required this.child, this.forward = true});

  /// Must carry a key that changes with the step.
  final Widget child;
  final bool forward;

  @override
  Widget build(BuildContext context) {
    final reduced = JMotion.reduced(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dir = (forward ? 1.0 : -1.0) * (rtl ? -1 : 1);
    return AnimatedSwitcher(
      duration: reduced ? JMotion.fast : JMotion.slow,
      switchInCurve: const Interval(0.3, 1, curve: JMotion.curve),
      switchOutCurve: const Interval(0.6, 1, curve: Curves.easeIn),
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [
          // Same wrapper for both, so a leaving step keeps its state.
          for (final p in previous)
            IgnorePointer(
              key: p.key,
              child: ExcludeSemantics(child: p),
            ),
          if (current != null)
            IgnorePointer(
              key: current.key,
              ignoring: false,
              child: ExcludeSemantics(excluding: false, child: current),
            ),
        ],
      ),
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey<Key?>(this.child.key);
        final fade = FadeTransition(opacity: animation, child: child);
        if (reduced) return fade;
        return AnimatedBuilder(
          animation: animation,
          child: fade,
          builder: (context, child) => Transform.translate(
            offset: Offset(
              (1 - animation.value) *
                  JMotion.travel *
                  dir *
                  (incoming ? 1 : -1),
              0,
            ),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

/// Cross-fades inline content and eases its height.
class JourneySwap extends StatelessWidget {
  const JourneySwap({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final d = JMotion.of(context, JMotion.fast);
    final fade = AnimatedSwitcher(
      duration: d,
      switchInCurve: JMotion.curve,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, if (current != null) current],
      ),
      child: child,
    );
    if (JMotion.reduced(context)) return fade;
    return AnimatedSize(
      duration: JMotion.base,
      curve: JMotion.curve,
      alignment: Alignment.topCenter,
      child: fade,
    );
  }
}

/// Overline, headline and supporting line.
class JourneyHeader extends StatelessWidget {
  const JourneyHeader({
    super.key,
    required this.title,
    this.overline,
    this.body,
    this.center = false,
  });

  final String title;
  final String? overline;
  final String? body;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final t = context.jt;
    final align = center ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (overline != null) ...[
          Text(overline!.toUpperCase(), textAlign: align, style: t.overline),
          const SizedBox(height: JSpace.md),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: align,
            textScaler: MediaQuery.textScalerOf(
              context,
            ).clamp(maxScaleFactor: 1.6),
            style: t.h1,
          ),
        ),
        if (body != null) ...[
          const SizedBox(height: JSpace.md),
          Text(body!, textAlign: align, style: t.bodyMuted),
        ],
      ],
    );
  }
}

/// Top bar: back, progress and an optional skip.
class JourneyTopBar extends StatelessWidget {
  const JourneyTopBar({
    super.key,
    this.onBack,
    this.backLabel,
    this.backGlyph = JourneyGlyph.back,
    this.segments,
    this.progressLabel,
    this.skipLabel,
    this.onSkip,
  });

  final VoidCallback? onBack;
  final String? backLabel;
  final JourneyGlyph backGlyph;
  final List<double>? segments;
  final String? progressLabel;
  final String? skipLabel;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: JSpace.md,
          vertical: JSpace.sm,
        ),
        child: Row(
          children: [
            if (onBack != null)
              JourneyIconButton(
                key: const Key('journey-back'),
                glyph: backGlyph,
                semanticLabel: backLabel ?? '',
                onPressed: onBack,
              )
            else
              const SizedBox(width: JSpace.md, height: JSpace.touch),
            const SizedBox(width: JSpace.md),
            Expanded(
              child: segments == null
                  ? const SizedBox.shrink()
                  : JourneyProgress(
                      segments: segments!,
                      semanticLabel: progressLabel ?? '',
                    ),
            ),
            const SizedBox(width: JSpace.sm),
            if (onSkip != null && skipLabel != null)
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: JSpace.x9 * 1.3),
                child: JourneyButton(
                  key: const Key('journey-skip'),
                  label: skipLabel!,
                  onPressed: onSkip,
                  kind: JButtonKind.quiet,
                  expand: false,
                ),
              )
            else
              const SizedBox(width: JSpace.xs),
          ],
        ),
      ),
    );
  }
}

/// Page frame. Actions stay pinned until large text needs the room.
class JourneyPage extends StatelessWidget {
  const JourneyPage({
    super.key,
    required this.children,
    this.actions = const [],
    this.topBar,
    this.centered = false,
    this.padding = const EdgeInsets.fromLTRB(
      JSpace.gutter,
      JSpace.lg,
      JSpace.gutter,
      JSpace.xl,
    ),
  });

  final List<Widget> children;
  final List<Widget> actions;
  final Widget? topBar;
  final bool centered;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return LayoutBuilder(
      builder: (context, box) {
        final inline = JourneyTheme.isLarge(context) || box.maxHeight < 480;
        final bar = actions.isEmpty
            ? null
            : Padding(
                key: const Key('journey-actions'),
                padding: inline
                    ? const EdgeInsets.only(top: JSpace.xl)
                    : const EdgeInsets.fromLTRB(
                        JSpace.gutter,
                        JSpace.md,
                        JSpace.gutter,
                        JSpace.lg,
                      ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(height: JSpace.sm),
                      actions[i],
                    ],
                  ],
                ),
              );
        final body = LayoutBuilder(
          builder: (context, inner) => SingleChildScrollView(
            key: const Key('journey-body'),
            padding: padding,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (inner.maxHeight - padding.vertical).clamp(
                  0,
                  double.infinity,
                ),
              ),
              child: Column(
                mainAxisAlignment: centered && !inline
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [...children, if (inline && bar != null) bar],
              ),
            ),
          ),
        );
        return ColoredBox(
          color: c.canvas,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: JSpace.maxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (topBar != null) topBar!,
                  Expanded(child: body),
                  if (!inline && bar != null) bar,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Vertical gap.
class JGap extends StatelessWidget {
  const JGap(this.size, {super.key});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}

/// Lays children out in equal columns, collapsing to one at large text.
class JourneyGrid extends StatelessWidget {
  const JourneyGrid({
    super.key,
    required this.children,
    this.columns = 2,
    this.gap = JSpace.md,
    this.collapse = true,
  });

  final List<Widget> children;
  final int columns;
  final double gap;
  final bool collapse;

  @override
  Widget build(BuildContext context) {
    final n = collapse && JourneyTheme.isLarge(context) ? 1 : columns;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i += n) ...[
          if (i > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < n; j++) ...[
                  if (j > 0) SizedBox(width: gap),
                  Expanded(
                    child: i + j < children.length
                        ? children[i + j]
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
