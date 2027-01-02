import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/design/journey/journey_glyphs.g.dart';
import 'package:lingafriq/design/journey/journey_theme.dart';

/// The only way onboarding v2 draws an icon.
class JourneyIcon extends StatelessWidget {
  const JourneyIcon(
    this.glyph, {
    super.key,
    this.size = JSpace.icon,
    this.color,
    this.filled = false,
    this.semanticLabel,
  });

  final JourneyGlyph glyph;
  final double size;
  final Color? color;
  final bool filled;

  /// Leave null for decorative icons.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(
      filled ? glyph.filled : glyph.outline,
      size: size,
      color: color ?? context.jc.ink,
      semanticLabel: semanticLabel,
    );
    return semanticLabel == null ? ExcludeSemantics(child: icon) : icon;
  }
}

/// Interaction state handed to a [JourneyPressable] builder.
@immutable
class JPress {
  const JPress({
    this.pressed = false,
    this.focused = false,
    this.hovered = false,
    this.enabled = true,
  });
  final bool pressed;
  final bool focused;
  final bool hovered;
  final bool enabled;
}

/// Shared press, focus and keyboard behaviour for every control.
class JourneyPressable extends StatefulWidget {
  const JourneyPressable({
    super.key,
    required this.builder,
    required this.onTap,
    this.semanticLabel,
    this.selected,
    this.checked,
    this.inGroup = false,
    this.radius = JSpace.rLg,
    this.scale = true,
    this.forced,
    this.excludeChildSemantics = false,
  });

  final Widget Function(BuildContext, JPress) builder;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool? selected;
  final bool? checked;
  final bool inGroup;
  final BorderRadius radius;
  final bool scale;

  /// Pins a state for the catalogue and goldens.
  final JPress? forced;
  final bool excludeChildSemantics;

  @override
  State<JourneyPressable> createState() => _JourneyPressableState();
}

class _JourneyPressableState extends State<JourneyPressable> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  void _set(bool v) {
    if (_pressed != v && mounted) setState(() => _pressed = v);
  }

  void _activate() {
    final tap = widget.onTap;
    if (tap == null) return;
    HapticFeedback.selectionClick();
    tap();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final state =
        widget.forced ??
        JPress(
          pressed: _pressed && enabled,
          focused: _focused,
          hovered: _hovered && enabled,
          enabled: enabled,
        );
    final reduced = JMotion.reduced(context);
    Widget body = widget.builder(context, state);
    if (state.focused) {
      body = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: widget.radius,
          border: Border.all(
            color: context.jc.ink,
            width: JSpace.stroke,
            strokeAlign: JSpace.strokeBold,
          ),
        ),
        child: body,
      );
    }
    if (widget.scale && !reduced) {
      body = AnimatedScale(
        scale: state.pressed ? JMotion.pressScale : 1,
        duration: JMotion.instant,
        curve: JMotion.curve,
        child: body,
      );
    }
    return Semantics(
      container: true,
      button: widget.checked == null,
      enabled: enabled,
      selected: widget.selected,
      checked: widget.checked,
      inMutuallyExclusiveGroup: widget.inGroup,
      label: widget.semanticLabel,
      excludeSemantics: widget.excludeChildSemantics,
      onTap: enabled ? _activate : null,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _activate();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: enabled ? (_) => _set(true) : null,
          onTapUp: enabled ? (_) => _set(false) : null,
          onTapCancel: enabled ? () => _set(false) : null,
          onTap: enabled ? _activate : null,
          child: body,
        ),
      ),
    );
  }
}

/// Three dots that pulse once per cycle while work is running.
class JourneyBusy extends StatefulWidget {
  const JourneyBusy({super.key, required this.color});
  final Color color;

  @override
  State<JourneyBusy> createState() => _JourneyBusyState();
}

class _JourneyBusyState extends State<JourneyBusy>
    with SingleTickerProviderStateMixin {
  static const _cycle = Duration(milliseconds: 900);
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _cycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: JSpace.xs),
                  child: Opacity(
                    opacity: _c.isAnimating
                        ? 0.35 +
                              0.65 *
                                  (0.5 +
                                      0.5 *
                                          math.sin(
                                            (_c.value - i / 5) * 2 * math.pi,
                                          ))
                        : 0.8,
                    child: Container(
                      width: JSpace.sm,
                      height: JSpace.sm,
                      decoration: BoxDecoration(
                        color: widget.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum JButtonKind { primary, secondary, quiet, inverse }

/// Full-width action. One [JButtonKind.primary] per screen.
class JourneyButton extends StatelessWidget {
  const JourneyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = JButtonKind.primary,
    this.leading,
    this.trailing,
    this.busy = false,
    this.expand = true,
    this.forced,
  });

  final String label;
  final VoidCallback? onPressed;
  final JButtonKind kind;
  final JourneyGlyph? leading;
  final JourneyGlyph? trailing;
  final bool busy;
  final bool expand;
  final JPress? forced;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return JourneyPressable(
      onTap: busy ? null : onPressed,
      radius: JSpace.rPill,
      forced: forced,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, s) {
        final off = !s.enabled && !busy;
        final (Color bg, Color fg, Color? edge) = switch (kind) {
          JButtonKind.primary =>
            off ? (c.disabled, c.onDisabled, null) : (c.fill, c.onFill, null),
          JButtonKind.inverse =>
            off
                ? (c.disabled, c.onDisabled, null)
                : (c.inverse, c.onInverse, null),
          JButtonKind.secondary =>
            off
                ? (c.canvas, c.onDisabled, c.line)
                : (c.raised, c.ink, c.lineStrong),
          JButtonKind.quiet => (
            Colors.transparent,
            off ? c.onDisabled : c.ink,
            null,
          ),
        };
        final tint = s.pressed ? 0.14 : (s.hovered ? 0.06 : 0.0);
        final fill = bg.a == 0
            ? fg.withValues(alpha: tint / 2)
            : Color.alphaBlend(fg.withValues(alpha: tint), bg);
        final content = Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[
              JourneyIcon(leading!, color: fg),
              const SizedBox(width: JSpace.md),
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: context.jt.button.copyWith(color: fg),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: JSpace.sm),
              JourneyIcon(trailing!, color: fg),
            ],
          ],
        );
        return AnimatedContainer(
          duration: JMotion.of(context, JMotion.fast),
          curve: JMotion.curve,
          constraints: BoxConstraints(
            minHeight: kind == JButtonKind.quiet
                ? JSpace.touch
                : JSpace.control,
            minWidth: JSpace.touch,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: kind == JButtonKind.quiet ? JSpace.lg : JSpace.xl,
            vertical: JSpace.md,
          ),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: JSpace.rPill,
            border: edge == null
                ? null
                : Border.all(color: edge, width: JSpace.hairline),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(opacity: busy ? 0 : 1, child: content),
              if (busy) JourneyBusy(color: fg),
            ],
          ),
        );
      },
    );
  }
}

/// Round 48 dp icon control.
class JourneyIconButton extends StatelessWidget {
  const JourneyIconButton({
    super.key,
    required this.glyph,
    required this.semanticLabel,
    required this.onPressed,
    this.outlined = true,
    this.forced,
  });

  final JourneyGlyph glyph;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool outlined;
  final JPress? forced;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return JourneyPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      radius: JSpace.rPill,
      forced: forced,
      builder: (context, s) => SizedBox.square(
        dimension: JSpace.touch,
        child: Center(
          child: Container(
            width: JSpace.x3,
            height: JSpace.x3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: s.pressed || s.hovered
                  ? c.surface
                  : (outlined ? c.raised : Colors.transparent),
              border: outlined ? Border.all(color: c.line) : null,
            ),
            child: JourneyIcon(glyph, color: s.enabled ? c.ink : c.onDisabled),
          ),
        ),
      ),
    );
  }
}

/// Selectable pill.
class JourneyChip extends StatelessWidget {
  const JourneyChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.glyph,
    this.forced,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final JourneyGlyph? glyph;
  final JPress? forced;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    return JourneyPressable(
      onTap: onTap,
      selected: selected,
      radius: JSpace.rPill,
      forced: forced,
      builder: (context, s) {
        final fg = !s.enabled ? c.onDisabled : (selected ? c.onInverse : c.ink);
        return AnimatedContainer(
          duration: JMotion.of(context, JMotion.fast),
          curve: JMotion.curve,
          constraints: const BoxConstraints(
            minHeight: JSpace.touch,
            minWidth: JSpace.touch,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: JSpace.lg,
            vertical: JSpace.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? c.inverse : (s.pressed ? c.surface : c.raised),
            borderRadius: JSpace.rPill,
            border: Border.all(color: selected ? c.inverse : c.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (glyph != null) ...[
                JourneyIcon(glyph!, size: JSpace.icon, color: fg),
                const SizedBox(width: JSpace.sm),
              ],
              Flexible(
                child: Text(label, style: context.jt.label.copyWith(color: fg)),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Small static tag. Always carries text.
class JourneyTag extends StatelessWidget {
  const JourneyTag({
    super.key,
    required this.label,
    this.glyph,
    this.tone = JTone.neutral,
  });

  final String label;
  final JourneyGlyph? glyph;
  final JTone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = tone.resolve(context.jc);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: JSpace.sm + 2,
        vertical: JSpace.xs,
      ),
      decoration: BoxDecoration(color: bg, borderRadius: JSpace.rPill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (glyph != null) ...[
            JourneyIcon(glyph!, size: JSpace.iconSm, color: fg),
            const SizedBox(width: JSpace.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: context.jt.caption.copyWith(
                color: fg,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum JTone {
  neutral,
  brand,
  warm,
  success,
  danger,
  warning;

  (Color, Color) resolve(JourneyColors c) => switch (this) {
    JTone.neutral => (c.surface, c.muted),
    JTone.brand => (c.brandSoft, c.brand),
    JTone.warm => (c.goldSoft, c.ink),
    JTone.success => (c.successSoft, c.success),
    JTone.danger => (c.dangerSoft, c.danger),
    JTone.warning => (c.warningSoft, c.warning),
  };

  JourneyGlyph get glyph => switch (this) {
    JTone.success => JourneyGlyph.checkCircle,
    JTone.danger => JourneyGlyph.error,
    JTone.warning => JourneyGlyph.warning,
    _ => JourneyGlyph.info,
  };
}

/// Labelled text input with an inline error.
class JourneyField extends StatelessWidget {
  const JourneyField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.error,
    this.glyph,
    this.keyboardType,
    this.formatters,
    this.onChanged,
    this.onSubmitted,
    this.autofill,
    this.large = false,
    this.enabled = true,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final JourneyGlyph? glyph;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofill;
  final bool large;
  final bool enabled;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final t = context.jt;
    OutlineInputBorder edge(Color color, double w) => OutlineInputBorder(
      borderRadius: JSpace.rLg,
      borderSide: BorderSide(color: color, width: w),
    );
    final style = large ? t.h1 : t.body;
    final hasError = error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Text(label, style: t.label)),
        const SizedBox(height: JSpace.sm),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            enabled: enabled,
            autofocus: autofocus,
            keyboardType: keyboardType,
            inputFormatters: formatters,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            autofillHints: autofill,
            autocorrect: false,
            enableSuggestions: false,
            textAlign: large ? TextAlign.center : TextAlign.start,
            style: style.copyWith(color: enabled ? c.ink : c.onDisabled),
            cursorColor: c.brand,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: style.copyWith(color: c.muted),
              filled: true,
              fillColor: enabled ? c.raised : c.disabled,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: JSpace.lg,
                vertical: large ? JSpace.lgx : JSpace.lg,
              ),
              prefixIcon: glyph == null
                  ? null
                  : Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: JSpace.lg,
                        end: JSpace.md,
                      ),
                      child: JourneyIcon(glyph!, color: c.muted),
                    ),
              prefixIconConstraints: const BoxConstraints(),
              enabledBorder: hasError
                  ? edge(c.danger, JSpace.stroke)
                  : edge(c.lineStrong, JSpace.hairline),
              focusedBorder: edge(hasError ? c.danger : c.brand, JSpace.stroke),
              disabledBorder: edge(c.line, JSpace.hairline),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: JSpace.sm),
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                JourneyIcon(JourneyGlyph.error, color: c.danger, filled: true),
                const SizedBox(width: JSpace.sm),
                Expanded(
                  child: Text(error!, style: t.small.copyWith(color: c.danger)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
