import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/lingafriq_fonts.dart';
import '../../../widgets/griot/quiet_glass.dart';

/// Shared Home v3 look for lesson and quiz surfaces: white canvas, red
/// accent, warm orange and gold with dark ink. No navy, no green, no
/// gradients, glows or sparkles.
class LqColors {
  LqColors._();

  static const Color canvas = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFAFAFA);
  static const Color border = Color(0xFFE5E7EB);
  static const Color ink = Color(0xFF2B2320);
  static const Color muted = Color(0xFF6B5C54);
  static const Color accent = Color(0xFFC7463A);
  static const Color accentLip = Color(0xFF9E3429);
  static const Color accentTint = Color(0xFFFDECEA);
  static const Color warm = Color(0xFFEB8937);
  static const Color warmTint = Color(0xFFFFF3E8);
  static const Color gold = Color(0xFFF7CB46);
  static const Color goldLip = Color(0xFFD9A91F);
  static const Color goldTint = Color(0xFFFEF9E3);
  static const Color slot = Color(0xFFF3F4F6);
  static const Color track = Color(0xFFE5E7EB);
  // Semantic colours (Tope 2026-12-30): green only for correct/success,
  // a deep crimson for wrong/error that is clearly darker than brand red.
  static const Color success = Color(0xFF1E7A3C);
  static const Color successLip = Color(0xFF145A2B);
  static const Color successTint = Color(0xFFE3F3E8);
  static const Color error = Color(0xFF8E1428);
  static const Color errorLip = Color(0xFF6B0E1E);
  static const Color errorTint = Color(0xFFF9E3E7);
}

bool lqReduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

Duration lqMotion(BuildContext context, [int ms = 180]) =>
    lqReduceMotion(context) ? Duration.zero : Duration(milliseconds: ms);

TextStyle lqText(
  double size, {
  FontWeight weight = FontWeight.w500,
  Color color = LqColors.ink,
  double? height,
}) => TextStyle(
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);

/// Chunky tactile card with a 3px bottom lip and a short press scale.
class LqTactile extends StatefulWidget {
  const LqTactile({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.state = LqTileState.idle,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    this.radius = 16,
    this.semanticLabel,
    this.fill,
    this.expand = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final LqTileState state;
  final EdgeInsets padding;
  final double radius;
  final String? semanticLabel;
  final Color? fill;
  final bool expand;

  @override
  State<LqTactile> createState() => _LqTactileState();
}

enum LqTileState { idle, correct, wrong, muted }

class _LqTactileState extends State<LqTactile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    Color border = LqColors.border;
    Color lip = const Color(0xFFD1D5DB);
    Color fill = widget.fill ?? LqColors.canvas;
    switch (widget.state) {
      case LqTileState.correct:
        border = LqColors.success;
        lip = LqColors.successLip;
        fill = LqColors.successTint;
      case LqTileState.wrong:
        border = LqColors.error;
        lip = LqColors.errorLip;
        fill = LqColors.errorTint;
      case LqTileState.muted:
        fill = LqColors.slot;
      case LqTileState.idle:
        if (widget.selected) {
          border = LqColors.accent;
          lip = LqColors.accent;
          fill = LqColors.accentTint;
        }
    }
    final body = AnimatedScale(
      scale: _down && !lqReduceMotion(context) ? 0.97 : 1,
      duration: lqMotion(context, 120),
      child: AnimatedContainer(
        duration: lqMotion(context),
        width: widget.expand ? double.infinity : null,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: border, width: 2),
          boxShadow: [BoxShadow(color: lip, offset: const Offset(0, 3))],
        ),
        child: widget.child,
      ),
    );
    return Semantics(
      button: widget.onTap != null,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null
            ? null
            : (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: Padding(padding: const EdgeInsets.only(bottom: 3), child: body),
      ),
    );
  }
}

/// Flat red primary action (Check / Continue) with a darker lip.
class LqButton extends StatelessWidget {
  const LqButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = LqColors.accent,
    this.foreground = Colors.white,
    this.icon,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color color;
  final Color foreground;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    final bg = outlined
        ? LqColors.canvas
        : (disabled ? const Color(0xFFE5E7EB) : color);
    final fg = outlined
        ? LqColors.accent
        : (disabled ? LqColors.muted : foreground);
    final lip = outlined
        ? LqColors.border
        : (disabled
              ? const Color(0xFFD1D5DB)
              : Color.lerp(color, Colors.black, 0.22)!);
    return Semantics(
      button: true,
      enabled: !disabled,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: outlined ? Border.all(color: LqColors.border, width: 2) : null,
            boxShadow: [BoxShadow(color: lip, offset: const Offset(0, 3))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, color: fg, size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  textAlign: TextAlign.center,
                  style: lqText(16, weight: FontWeight.w800, color: fg),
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

/// Round audio button: filled red "play" or outlined "slow".
class LqAudioButton extends StatelessWidget {
  const LqAudioButton({
    super.key,
    required this.onTap,
    this.slow = false,
    this.size = 64,
    this.label,
  });

  final VoidCallback? onTap;
  final bool slow;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: slow ? LqColors.canvas : LqColors.accent,
        border: Border.all(
          color: slow ? LqColors.accent : LqColors.accentLip,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: slow ? LqColors.border : LqColors.accentLip,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: slow
          ? Center(
              child: Text(
                '0.75x',
                style: lqText(
                  size * 0.24,
                  weight: FontWeight.w800,
                  color: LqColors.accent,
                ),
              ),
            )
          : Icon(Icons.volume_up_rounded, color: Colors.white, size: size * 0.5),
    );
    return Semantics(
      button: true,
      label: label ?? (slow ? 'Play slowly' : 'Play audio'),
      child: GestureDetector(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.only(bottom: 3), child: circle),
      ),
    );
  }
}

/// Flat rounded progress track (filled part is solid red).
class LqProgress extends StatelessWidget {
  const LqProgress({super.key, required this.value, this.height = 12});
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: LqColors.track,
        alignment: AlignmentDirectional.centerStart,
        child: AnimatedFractionallySizedBox(
          duration: lqMotion(context, 220),
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: LqColors.accent,
              borderRadius: BorderRadius.circular(height),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small pill label.
class LqPill extends StatelessWidget {
  const LqPill({
    super.key,
    required this.text,
    this.color = LqColors.goldTint,
    this.ink = LqColors.ink,
    this.icon,
    this.border,
  });
  final String text;
  final Color color;
  final Color ink;
  final IconData? icon;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
        border: border == null ? null : Border.all(color: border!, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: ink),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              style: lqText(13, weight: FontWeight.w700, color: ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Word chip used by word banks, matching and letter wheels.
class LqChip extends StatelessWidget {
  const LqChip({
    super.key,
    required this.text,
    this.onTap,
    this.used = false,
    this.state = LqTileState.idle,
    this.selected = false,
    this.fontSize = 17,
  });
  final String text;
  final VoidCallback? onTap;
  final bool used;
  final LqTileState state;
  final bool selected;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    if (used) {
      return ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.only(bottom: 3),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: LqColors.slot,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LqColors.slot, width: 2),
          ),
          child: Text(
            text,
            style: lqText(fontSize, weight: FontWeight.w700, color: LqColors.slot),
          ),
        ),
      );
    }
    return LqTactile(
      expand: false,
      onTap: onTap,
      selected: selected,
      state: state,
      radius: 12,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      semanticLabel: text,
      child: Text(
        text,
        style: lqText(fontSize, weight: FontWeight.w700),
      ),
    );
  }
}

/// Feedback verdict shown after an answer is checked.
class LqVerdict {
  const LqVerdict({
    required this.correct,
    this.correctAnswer,
    this.why,
    this.onReplay,
    this.xp = 10,
  });
  final bool correct;
  final String? correctAnswer;
  final String? why;
  final VoidCallback? onReplay;
  final int xp;
}

/// Distinct correct / wrong feedback panel (gold + check vs soft red + X),
/// with the correct answer, a short "Why", audio replay and the action row.
class LqFeedbackSheet extends StatelessWidget {
  const LqFeedbackSheet({
    super.key,
    required this.verdict,
    required this.actions,
    this.correctTitle = 'Nice work!',
    this.wrongTitle = 'Not quite',
  });

  final LqVerdict verdict;
  final Widget actions;
  final String correctTitle;
  final String wrongTitle;

  @override
  Widget build(BuildContext context) {
    final ok = verdict.correct;
    final bg = ok ? LqColors.successTint : LqColors.errorTint;
    final top = ok ? LqColors.success : LqColors.error;
    final panel = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: top, width: 4)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: ok ? LqColors.success : LqColors.error,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      ok ? Icons.check_rounded : Icons.close_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                ok ? correctTitle : wrongTitle,
                                style: lqText(19, weight: FontWeight.w800),
                              ),
                            ),
                            if (ok)
                              LqPill(
                                text: '+${verdict.xp} XP',
                                color: LqColors.gold,
                                icon: Icons.bolt_rounded,
                              ),
                          ],
                        ),
                        if (!ok && verdict.correctAnswer != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Correct answer:',
                            style: lqText(
                              13,
                              weight: FontWeight.w700,
                              color: LqColors.muted,
                            ),
                          ),
                          Text(
                            verdict.correctAnswer!,
                            style: lqText(17, weight: FontWeight.w800),
                          ),
                        ],
                        if (verdict.why != null &&
                            verdict.why!.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: ok ? 'Tip: ' : 'Why: ',
                                  style: lqText(14, weight: FontWeight.w800),
                                ),
                                TextSpan(
                                  text: verdict.why!,
                                  style: lqText(14),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (verdict.onReplay != null) ...[
                          const SizedBox(height: 8),
                          LqTactile(
                            expand: false,
                            onTap: verdict.onReplay,
                            radius: 999,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            semanticLabel: 'Replay audio',
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.volume_up_rounded,
                                  size: 18,
                                  color: LqColors.accent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Replay',
                                  style: lqText(
                                    14,
                                    weight: FontWeight.w700,
                                    color: LqColors.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions,
        ],
      ),
    );
    if (lqReduceMotion(context)) return panel;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (_, t, c) =>
          FractionalTranslation(translation: Offset(0, t * 0.3), child: c),
      child: panel,
    );
  }
}

/// Progressive hint: 1) meaning breakdown, 2) first letters / tone marks,
/// 3) reveal. Used by the lesson hint drawer.
class LqHintButton extends StatefulWidget {
  const LqHintButton({super.key, required this.steps});
  final List<String> steps;

  @override
  State<LqHintButton> createState() => _LqHintButtonState();
}

class _LqHintButtonState extends State<LqHintButton> {
  int _shown = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.steps.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LqTactile(
          expand: false,
          radius: 999,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          onTap: _shown >= widget.steps.length
              ? null
              : () => setState(() => _shown++),
          semanticLabel: 'Hint',
          fill: LqColors.warmTint,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lightbulb_outline_rounded,
                size: 18,
                color: LqColors.ink,
              ),
              const SizedBox(width: 6),
              Text(
                _shown == 0 ? 'Hint' : 'Hint $_shown/${widget.steps.length}',
                style: lqText(14, weight: FontWeight.w700),
              ),
            ],
          ),
        ),
        for (var i = 0; i < _shown; i++)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LqColors.warmTint,
              borderRadius: BorderRadius.circular(12),
              border: const BorderDirectional(
                start: BorderSide(color: LqColors.warm, width: 4),
              ),
            ),
            child: Text(widget.steps[i], style: lqText(14)),
          ),
      ],
    );
  }
}

/// Radio-style choice row (Khan-style spacious choice with a round marker).
class LqRadioChoice extends StatelessWidget {
  const LqRadioChoice({
    super.key,
    required this.text,
    required this.onTap,
    this.selected = false,
    this.state = LqTileState.idle,
    this.leading,
  });
  final String text;
  final VoidCallback? onTap;
  final bool selected;
  final LqTileState state;
  final String? leading;

  @override
  Widget build(BuildContext context) {
    final active = selected || state != LqTileState.idle;
    final mark = state == LqTileState.correct
        ? Icons.check_rounded
        : state == LqTileState.wrong
        ? Icons.close_rounded
        : null;
    return LqTactile(
      onTap: onTap,
      selected: selected,
      state: state,
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: state == LqTileState.correct
                  ? LqColors.gold
                  : state == LqTileState.wrong
                  ? LqColors.accent
                  : selected
                  ? LqColors.accent
                  : LqColors.canvas,
              border: Border.all(
                color: active ? Colors.transparent : const Color(0xFFBFC5CC),
                width: 2,
              ),
            ),
            child: mark != null
                ? Icon(
                    mark,
                    size: 18,
                    color: state == LqTileState.correct
                        ? LqColors.ink
                        : Colors.white,
                  )
                : leading != null
                ? Center(
                    child: Text(
                      leading!,
                      style: lqText(
                        13,
                        weight: FontWeight.w800,
                        color: selected ? Colors.white : LqColors.muted,
                      ),
                    ),
                  )
                : selected
                ? Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: lqText(17, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

/// Draws a dashed underline (answer slots in the word bank).
class LqUnderline extends StatelessWidget {
  const LqUnderline({super.key, required this.child, this.color = LqColors.muted});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashPainter(color),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: child,
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    const dash = 6.0, gap = 4.0;
    var x = 0.0;
    final y = size.height - 1;
    while (x < size.width) {
      canvas.drawLine(Offset(x, y), Offset(math.min(x + dash, size.width), y), p);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashPainter old) => old.color != color;
}

/// Tactile outlined choice button style (white card, 2px border, press tint).
ButtonStyle lqChoiceButtonStyle({bool selected = false}) =>
    OutlinedButton.styleFrom(
      backgroundColor: selected ? LqColors.accentTint : LqColors.canvas,
      foregroundColor: LqColors.ink,
      disabledForegroundColor: LqColors.ink,
      minimumSize: const Size(48, 52),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      textStyle: const TextStyle(fontFamily: LingAfriqFonts.text, fontFamilyFallback: LingAfriqFonts.fallback, fontSize: 17, fontWeight: FontWeight.w600),
      side: BorderSide(
        color: selected ? LqColors.accent : LqColors.border,
        width: 2,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );

/// Tactile chip button style (word bank / diacritic keys).
ButtonStyle lqChipButtonStyle() => OutlinedButton.styleFrom(
  backgroundColor: LqColors.canvas,
  foregroundColor: LqColors.ink,
  disabledForegroundColor: LqColors.slot,
  minimumSize: const Size(48, 46),
  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
  textStyle: const TextStyle(fontFamily: LingAfriqFonts.text, fontFamilyFallback: LingAfriqFonts.fallback, fontSize: 16, fontWeight: FontWeight.w700),
  side: const BorderSide(color: LqColors.border, width: 2),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
);

/// Flat red action text-button style (Check).
ButtonStyle lqActionButtonStyle() => FilledButton.styleFrom(
  backgroundColor: LqColors.accent,
  foregroundColor: Colors.white,
  disabledBackgroundColor: LqColors.track,
  disabledForegroundColor: LqColors.muted,
  minimumSize: const Size(120, 48),
  textStyle: const TextStyle(fontFamily: LingAfriqFonts.text, fontFamilyFallback: LingAfriqFonts.fallback, fontSize: 16, fontWeight: FontWeight.w800),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
);

/// Verdict text colour without green: dark ink for correct, red for wrong.
Color lqVerdictInk(bool correct) =>
    correct ? LqColors.successLip : LqColors.error;

/// Shared floating bottom action bar (Check / Continue) for lesson and quiz
/// screens, drawn with the quiet glass finish.
class LqBottomBar extends StatelessWidget {
  const LqBottomBar({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return QuietGlass(
      hairline: QuietGlassHairline.all,
      padding: padding ?? const EdgeInsets.all(16),
      child: child,
    );
  }
}
