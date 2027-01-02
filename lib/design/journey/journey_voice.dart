import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/design/journey/journey_controls.dart';
import 'package:lingafriq/design/journey/journey_glyphs.g.dart';
import 'package:lingafriq/design/journey/journey_theme.dart';

enum JAudioState { idle, playing, replay, failed }

/// Plays a recorded native voice.
class JourneyAudioButton extends StatelessWidget {
  const JourneyAudioButton({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
    this.state = JAudioState.idle,
    this.label,
    this.glyph,
    this.prominent = false,
  });

  final String semanticLabel;
  final String? label;
  final VoidCallback? onPressed;
  final JAudioState state;
  final JourneyGlyph? glyph;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final playing = state == JAudioState.playing;
    final failed = state == JAudioState.failed;
    final icon = switch (state) {
      JAudioState.playing => JourneyGlyph.stop,
      JAudioState.replay => glyph ?? JourneyGlyph.replay,
      JAudioState.failed => JourneyGlyph.replay,
      JAudioState.idle => glyph ?? JourneyGlyph.speaker,
    };
    return JourneyPressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      radius: JSpace.rPill,
      builder: (context, s) {
        final solid = prominent || playing;
        final bg = !s.enabled
            ? c.disabled
            : failed
            ? c.dangerSoft
            : solid
            ? c.inverse
            : (s.pressed ? c.line : c.surface);
        final fg = !s.enabled
            ? c.onDisabled
            : failed
            ? c.danger
            : (solid ? c.onInverse : c.ink);
        return AnimatedContainer(
          duration: JMotion.of(context, JMotion.fast),
          constraints: const BoxConstraints(
            minHeight: JSpace.touch,
            minWidth: JSpace.touch,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: label == null ? JSpace.md : JSpace.lgx,
            vertical: JSpace.sm,
          ),
          decoration: BoxDecoration(color: bg, borderRadius: JSpace.rPill),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              JourneyIcon(icon, color: fg, filled: true),
              if (label != null) ...[
                const SizedBox(width: JSpace.sm),
                Flexible(
                  child: Text(
                    label!,
                    style: context.jt.label.copyWith(color: fg),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

enum JMicState { idle, recording, checking, disabled }

/// Hold to talk. A plain tap, or a screen reader action, toggles instead.
class JourneyMicButton extends StatefulWidget {
  const JourneyMicButton({
    super.key,
    required this.state,
    required this.semanticLabel,
    required this.onStart,
    required this.onStop,
  });

  final JMicState state;
  final String semanticLabel;
  final VoidCallback onStart;
  final VoidCallback onStop;

  @override
  State<JourneyMicButton> createState() => _JourneyMicButtonState();
}

class _JourneyMicButtonState extends State<JourneyMicButton>
    with SingleTickerProviderStateMixin {
  static const _cycle = Duration(milliseconds: 1200);
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: _cycle,
  );
  bool _focused = false;

  bool get _active =>
      widget.state == JMicState.idle || widget.state == JMicState.recording;

  void _sync() {
    final run =
        widget.state == JMicState.recording &&
        !MediaQuery.disableAnimationsOf(context);
    if (run && !_pulse.isAnimating) {
      _pulse.repeat();
    } else if (!run && _pulse.isAnimating) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(JourneyMicButton old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _start() {
    HapticFeedback.lightImpact();
    widget.onStart();
  }

  void _stop() {
    HapticFeedback.selectionClick();
    widget.onStop();
  }

  void _toggle() {
    if (!_active) return;
    widget.state == JMicState.recording ? _stop() : _start();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final rec = widget.state == JMicState.recording;
    final off = widget.state == JMicState.disabled;
    final bg = off ? c.disabled : (rec ? c.inverse : c.fill);
    final fg = off ? c.onDisabled : (rec ? c.onInverse : c.onFill);
    return Semantics(
      container: true,
      button: true,
      enabled: _active,
      toggled: rec,
      label: widget.semanticLabel,
      onTap: _active ? _toggle : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _active,
        mouseCursor: _active ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _toggle();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: _active ? _toggle : null,
          onLongPressStart: _active ? (_) => _start() : null,
          onLongPressEnd: (_) {
            if (_active) _stop();
          },
          child: SizedBox.square(
            dimension: JSpace.x9,
            child: CustomPaint(
              painter: _RingPainter(
                _pulse,
                color: rec ? c.brandMark : c.line,
                active: rec,
              ),
              child: Center(
                child: AnimatedContainer(
                  duration: JMotion.of(context, JMotion.fast),
                  curve: JMotion.curve,
                  width: JSpace.x8 - JSpace.sm,
                  height: JSpace.x8 - JSpace.sm,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: _focused
                        ? Border.all(
                            color: c.ink,
                            width: JSpace.stroke,
                            strokeAlign: JSpace.strokeBold,
                          )
                        : null,
                  ),
                  child: Center(
                    child: widget.state == JMicState.checking
                        ? JourneyBusy(color: fg)
                        : JourneyIcon(
                            off
                                ? JourneyGlyph.micOff
                                : (rec ? JourneyGlyph.stop : JourneyGlyph.mic),
                            size: JSpace.iconXl,
                            color: fg,
                            filled: !off,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.t, {required this.color, required this.active})
    : super(repaint: t);
  final Animation<double> t;
  final Color color;
  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outer = size.shortestSide / 2 - JSpace.stroke;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = active ? JSpace.strokeBold : JSpace.hairline
      ..color = color;
    final wave = active ? math.sin(t.value * 2 * math.pi) * JSpace.xs : 0.0;
    canvas.drawCircle(center, outer - (active ? JSpace.xs : 0) + wave, paint);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.color != color || old.active != active;
}
