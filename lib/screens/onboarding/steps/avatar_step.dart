import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_ui.dart';
import 'package:lingafriq/services/journey_avatar_service.dart';
import 'package:lingafriq/utils/structured_logger.dart';

enum _Part { skin, hair, outfit, extra }

/// P3-085: optional avatar creation after lesson two.
class AvatarStep extends ConsumerStatefulWidget {
  const AvatarStep({super.key});
  @override
  ConsumerState<AvatarStep> createState() => _AvatarStepState();
}

class _AvatarStepState extends ConsumerState<AvatarStep> {
  late final _store = ref.read(journeyAvatarStoreProvider);
  late UserAvatarConfig _look = _store.load();
  var _part = _Part.skin;
  bool _busy = false;
  bool _failed = false;

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    var ok = false;
    try {
      ok = await _store.save(_look);
    } catch (e) {
      logger.warn('avatar not saved', tag: 'onboarding_v2', error: e);
    }
    if (!mounted) return;
    if (ok) return ref.journey.avatarAnswered(created: true);
    setState(() {
      _busy = false;
      _failed = true;
    });
  }

  void _set(UserAvatarConfig c) => setState(() => _look = c);

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final parts = {
      _Part.skin: l.journeyAvatarSkin,
      _Part.hair: l.journeyAvatarHair,
      _Part.outfit: l.journeyAvatarOutfit,
      _Part.extra: l.journeyAvatarExtra,
    };
    final hair = [
      l.journeyHair0,
      l.journeyHair1,
      l.journeyHair2,
      l.journeyHair3,
      l.journeyHair4,
      l.journeyHair5,
      l.journeyHair6,
      l.journeyHair7,
    ];
    final extras = {
      0: l.journeyExtra0,
      1: l.journeyExtra1,
      4: l.journeyExtra4,
      5: l.journeyExtra5,
    };
    Widget chips(Map<int, String> items, int at, ValueChanged<int> pick) =>
        Wrap(
          alignment: WrapAlignment.center,
          spacing: JSpace.sm,
          runSpacing: JSpace.sm,
          children: [
            for (final e in items.entries)
              JourneyChip(
                key: Key('${_part.name}-${e.key}'),
                label: e.value,
                selected: at == e.key,
                onTap: () => pick(e.key),
              ),
          ],
        );
    Widget swatches(List<Color> colors, int at, ValueChanged<int> pick) =>
        Center(
          child: SizedBox(
            width: (colors.length > 6 ? 4 : 3) * (JSpace.touch + JSpace.md),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: JSpace.md,
              runSpacing: JSpace.sm,
              children: [
                for (var i = 0; i < colors.length; i++)
                  _Swatch(
                    key: Key('${_part.name}-$i'),
                    color: colors[i],
                    label: l.journeyAvatarTone(i + 1),
                    selected: at == i,
                    onTap: () => pick(i),
                  ),
              ],
            ),
          ),
        );
    return StepPage(
      step: JourneyStep.avatar,
      actions: [
        if (_failed)
          JourneyNotice(
            key: const Key('avatar-failed'),
            body: l.journeyAvatarFail,
            tone: JTone.danger,
          ),
        JourneyButton(
          key: const Key('journey-next'),
          label: _failed ? l.buttonTryAgain : l.buttonSaveLook,
          busy: _busy,
          onPressed: _save,
        ),
      ],
      children: [
        JourneyHeader(
          center: true,
          title: l.journeyAvatarTitle,
          body: l.journeyAvatarBody,
        ),
        const JGap(JSpace.lgx),
        Center(
          child: Semantics(
            image: true,
            label: l.journeyAvatarPreview,
            child: AvatarPortrait(config: _look, size: JSpace.x9 + JSpace.x6),
          ),
        ),
        const JGap(JSpace.xl),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: JSpace.sm,
          runSpacing: JSpace.sm,
          children: [
            for (final e in parts.entries)
              JourneyChip(
                key: Key('tab-${e.key.name}'),
                label: e.value,
                selected: _part == e.key,
                onTap: () => setState(() => _part = e.key),
              ),
          ],
        ),
        const JGap(JSpace.lg),
        JourneyPanel(
          child: JourneySwap(
            child: SizedBox(
              key: ValueKey(_part),
              width: double.infinity,
              child: switch (_part) {
                _Part.skin => swatches(
                  [
                    for (var i = 0; i < SkinToneOption.options.length; i++)
                      AvatarPortrait.skin(i),
                  ],
                  _look.skinTone,
                  (i) => _set(_look.copyWith(skinTone: i)),
                ),
                _Part.hair => chips(
                  hair.asMap(),
                  _look.hairStyle,
                  (i) => _set(_look.copyWith(hairStyle: i)),
                ),
                _Part.outfit => swatches(
                  [
                    for (var i = 0; i < OutfitOption.options.length; i++)
                      AvatarPortrait.cloth(i),
                  ],
                  _look.outfit,
                  (i) => _set(_look.copyWith(outfit: i)),
                ),
                _Part.extra => chips(
                  extras,
                  _look.accessory,
                  (i) => _set(_look.copyWith(accessory: i)),
                ),
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    super.key,
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.jc;
    final light = color.computeLuminance() > 0.35;
    return JourneyPressable(
      onTap: onTap,
      checked: selected,
      inGroup: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      radius: JSpace.rPill,
      builder: (context, s) => Container(
        width: JSpace.touch,
        height: JSpace.touch,
        padding: const EdgeInsets.all(JSpace.xs - JSpace.hairline),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? c.ink : Colors.transparent,
            width: JSpace.stroke,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: selected
              ? JourneyIcon(
                  JourneyGlyph.check,
                  color: light
                      ? JourneyColors.light.ink
                      : JourneyColors.light.canvas,
                )
              : null,
        ),
      ),
    );
  }
}

/// Flat illustrated portrait drawn from the shared avatar config.
class AvatarPortrait extends StatelessWidget {
  const AvatarPortrait({super.key, required this.config, required this.size});
  final UserAvatarConfig config;
  final double size;

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  /// The shared palette leans yellow in the middle, so blend evenly
  /// between its two ends.
  static Color skin(int i) {
    final all = SkinToneOption.options;
    final at = i.clamp(0, all.length - 1);
    final deep = _mix(all.first.color, JourneyColors.light.warm, 0.12);
    return _mix(deep, all.last.color, at / (all.length - 1));
  }

  static Color cloth(int i) => _mix(
    OutfitOption
        .options[i.clamp(0, OutfitOption.options.length - 1)]
        .primaryColor,
    JourneyColors.light.muted,
    0.4,
  );

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ClipOval(
      child: CustomPaint(
        size: Size.square(size),
        painter: _PortraitPainter(
          skin: skin(config.skinTone),
          cloth: cloth(config.outfit),
          hair: config.hairStyle,
          extra: config.accessory,
          backdrop: context.jc.isDark
              ? JourneyColors.light.lineStrong
              : JourneyColors.light.goldSoft,
        ),
      ),
    ),
  );
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter({
    required this.skin,
    required this.cloth,
    required this.hair,
    required this.extra,
    required this.backdrop,
  });
  final Color skin, cloth, backdrop;
  final int hair, extra;

  static const _box = 100.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / _box);
    final ink = JourneyColors.light.ink;
    final white = JourneyColors.light.canvas;
    final gold = JourneyColors.light.gold;
    final hairC = AvatarPortrait._mix(Colors.black, ink, 0.5);
    final strand = AvatarPortrait._mix(hairC, white, 0.18);
    Paint fill(Color c) => Paint()..color = c;
    Paint line(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    final h = fill(hairC);

    canvas.drawRect(const Rect.fromLTWH(0, 0, _box, _box), fill(backdrop));

    // Hair behind the head.
    switch (hair) {
      case 0:
        canvas.drawCircle(const Offset(50, 38), 27, h);
      case 1:
        for (final x in [31.0, 36.0, 64.0, 69.0]) {
          canvas.drawLine(Offset(x, 40), Offset(x, 84), line(hairC, 5));
        }
      case 2:
        for (final x in [32.0, 38.0, 62.0, 68.0]) {
          canvas.drawLine(
            Offset(x, 40),
            Offset(x + (x < 50 ? -3 : 3), 76),
            line(hairC, 7),
          );
        }
      case 6:
        for (final a in [-2.6, -2.0, -1.57, -1.14, -0.54]) {
          canvas.drawCircle(
            Offset(50 + 21 * math.cos(a), 42 + 21 * math.sin(a)),
            7,
            h,
          );
        }
      case 7:
        canvas.drawOval(const Rect.fromLTWH(27, 18, 46, 44), h);
      default:
        break;
    }

    // Shoulders and neck.
    canvas.drawPath(
      Path()
        ..moveTo(14, 104)
        ..cubicTo(16, 80, 32, 74, 50, 74)
        ..cubicTo(68, 74, 84, 80, 86, 104)
        ..close(),
      fill(cloth),
    );
    final shade = AvatarPortrait._mix(skin, ink, 0.25);
    canvas.drawRRect(
      RRect.fromLTRBR(43, 56, 57, 80, const Radius.circular(7)),
      fill(shade),
    );
    canvas.drawArc(
      const Rect.fromLTWH(41, 66, 18, 17),
      0.2,
      math.pi - 0.4,
      false,
      line(AvatarPortrait._mix(cloth, white, 0.35), 2),
    );
    if (extra == 1) {
      for (var i = 0; i <= 8; i++) {
        final a = 0.25 + i * (math.pi - 0.5) / 8;
        canvas.drawCircle(
          Offset(50 + 10 * math.cos(a), 75 + 9 * math.sin(a)),
          2,
          fill(i.isEven ? gold : JourneyColors.light.brandMark),
        );
      }
    }

    // Ears and face.
    for (final x in [33.0, 67.0]) {
      canvas.drawCircle(Offset(x, 48), 4, fill(shade));
      if (extra == 4) {
        canvas.drawCircle(Offset(x, 56), 3, line(gold, 1.6));
      }
    }
    canvas.drawRRect(
      RRect.fromLTRBR(34, 26, 66, 66, const Radius.circular(16)),
      fill(skin),
    );

    // Hair over the forehead.
    final cap = Path()
      ..moveTo(33, 44)
      ..cubicTo(31, 18, 69, 18, 67, 44)
      ..cubicTo(64, 34, 58, 32, 50, 33)
      ..cubicTo(42, 32, 36, 34, 33, 44)
      ..close();
    canvas.drawPath(
      cap,
      hair == 5 ? fill(AvatarPortrait._mix(hairC, skin, 0.3)) : h,
    );
    switch (hair) {
      case 1 || 3:
        for (var i = -2; i <= 2; i++) {
          canvas.drawPath(
            Path()
              ..moveTo(50 + i * 6.0, 32 + i.abs() * 1.2)
              ..quadraticBezierTo(50 + i * 6.0, 26, 50 + i * 3.0, 24),
            line(strand, 1.2),
          );
        }
      case 4:
        for (var i = -3; i <= 3; i++) {
          final a = -math.pi / 2 + i * 0.36;
          final o = Offset(50 + 15 * math.cos(a), 40 + 14 * math.sin(a));
          canvas.drawLine(
            o,
            o + Offset(8 * math.cos(a), 8 * math.sin(a)),
            line(hairC, 5.5),
          );
        }
      case 7:
        for (var i = -2; i <= 2; i++) {
          canvas.drawCircle(Offset(50 + i * 7.0, 30 + i.abs() * 2.0), 6, h);
        }
      default:
        break;
    }

    // Features.
    final feature = AvatarPortrait._mix(Colors.black, ink, 0.3);
    for (final x in [43.5, 56.5]) {
      canvas.drawCircle(Offset(x, 47), 2.1, fill(feature));
      canvas.drawCircle(Offset(x + 0.7, 46.3), 0.6, fill(white));
      canvas.drawArc(
        Rect.fromCenter(center: Offset(x, 44), width: 7, height: 4),
        math.pi * 1.15,
        math.pi * 0.7,
        false,
        line(feature, 1.2),
      );
      if (extra == 5) {
        canvas.drawCircle(Offset(x, 47), 5, line(ink, 1.5));
      }
    }
    if (extra == 5) {
      canvas.drawLine(
        const Offset(48.5, 47),
        const Offset(51.5, 47),
        line(ink, 1.5),
      );
    }
    canvas.drawArc(
      const Rect.fromLTWH(44, 50, 12, 9),
      0.35,
      math.pi - 0.7,
      false,
      line(feature, 1.8),
    );
  }

  @override
  bool shouldRepaint(_PortraitPainter o) =>
      o.skin != skin ||
      o.cloth != cloth ||
      o.hair != hair ||
      o.extra != extra ||
      o.backdrop != backdrop;
}
