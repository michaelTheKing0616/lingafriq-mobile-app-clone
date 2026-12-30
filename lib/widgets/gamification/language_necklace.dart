import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/scheduler.dart';

import '../../providers/curriculum_provider.dart';

/// One curriculum unit on a language necklace.
class NecklaceUnit {
  const NecklaceUnit({required this.mastered, required this.milestone, required this.level});
  final bool mastered;

  /// True for the last unit of a CEFR level.
  final bool milestone;
  final String level;
}

bool _bundleRequested = false;

const _cefrOrder = ['A1', 'A2', 'B1', 'B2', 'C1', 'C2'];

/// Units for [language] in curriculum order, from the existing completion data.
final languageNecklaceProvider = Provider.autoDispose.family<List<NecklaceUnit>, String>((ref, language) {
  ref.watch(curriculumProvider);
  final loader = ref.watch(curriculumProvider.notifier);
  if (loader.curriculum == null && !_bundleRequested) {
    _bundleRequested = true;
    SchedulerBinding.instance.addPostFrameCallback((_) => loader.loadCurriculumFromBundle());
  }
  final notifier = ref.watch(curriculumProvider.notifier);
  final levels = notifier.getLevelsForLanguage(language);
  final ordered = [...levels]..sort((a, b) {
      final ia = _cefrOrder.indexOf(a.level);
      final ib = _cefrOrder.indexOf(b.level);
      return (ia < 0 ? 99 : ia).compareTo(ib < 0 ? 99 : ib);
    });
  final out = <NecklaceUnit>[];
  for (final level in ordered) {
    for (var i = 0; i < level.units.length; i++) {
      out.add(NecklaceUnit(
        mastered: level.units[i].isCompleted,
        milestone: i == level.units.length - 1,
        level: level.level,
      ));
    }
  }
  return out;
});

/// Per-language progress necklace: one bead per mastered unit, coral at level ends.
class LanguageNecklace extends StatelessWidget {
  const LanguageNecklace({
    super.key,
    required this.languageName,
    required this.units,
  });

  final String languageName;
  final List<NecklaceUnit> units;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final mastered = units.where((u) => u.mastered).length;
    final label = '$languageName necklace: $mastered of ${units.length} units';
    final ink = dark ? const Color(0xFFF4EBDD) : const Color(0xFF1A1C24);
    return Semantics(
      label: label,
      container: true,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF23201C) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: ink.withValues(alpha: 0.14)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$languageName necklace',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ink),
                    ),
                  ),
                  Text(
                    '$mastered of ${units.length} units',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ink.withValues(alpha: 0.75)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, box) => CustomPaint(
                  size: Size(box.maxWidth, _NecklacePainter.heightFor(units, box.maxWidth)),
                  painter: _NecklacePainter(units: units, dark: dark),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                mastered == 0
                    ? 'Master a unit to add your first bead. Coral beads mark the end of each level.'
                    : 'Each bead is a mastered unit. Coral beads mark the end of each level.',
                style: TextStyle(fontSize: 12.5, color: ink.withValues(alpha: 0.72)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NecklacePainter extends CustomPainter {
  _NecklacePainter({required this.units, required this.dark});
  final List<NecklaceUnit> units;
  final bool dark;

  static List<List<int>> _levels(List<NecklaceUnit> units) {
    final out = <List<int>>[];
    String? cur;
    for (var i = 0; i < units.length; i++) {
      if (units[i].level != cur) {
        out.add(<int>[]);
        cur = units[i].level;
      }
      out.last.add(i);
    }
    return out;
  }

  /// Drop of the U. Deep enough that 42 beads can be ~14 px on one strand.
  static double sagFor(List<NecklaceUnit> units, double width) {
    final n = units.length;
    if (n <= 14) return 22;
    return (width * 0.62).clamp(60.0, 230.0).toDouble();
  }

  static double heightFor(List<NecklaceUnit> units, double width) {
    final bead = _beadSize(units, width);
    return sagFor(units, width) + bead * 1.9 + 10;
  }

  /// Bead diameter from the strand length, kept between 9 and 17 px.
  static double _beadSize(List<NecklaceUnit> units, double width) {
    final n = units.isEmpty ? 1 : units.length;
    final levels = _levels(units).length;
    final sag = sagFor(units, width);
    final arcLen = (width - 20) * 0.9 + sag * 1.9;
    final per = arcLen / (n + levels * 0.8);
    return (per / 1.04).clamp(9.0, 18.0).toDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (units.isEmpty) return;
    final d0 = _beadSize(units, size.width) * 0.8;
    final ink = dark ? const Color(0xFFF4EBDD) : const Color(0xFF1A1C24);
    final w = size.width;
    // Gentle U: quadratic curve from left shoulder down to the middle and up.
    final sag = sagFor(units, w);
    Offset at(double t) {
      // Parametrize by angle so beads spread evenly along a hanging U.
      final ang = 3.14159265 * (1 - t); // pi .. 0
      final rx = (w - 20) / 2;
      final x = w / 2 + rx * math.cos(ang) * (sag < 30 ? 1 : 1);
      final y = 8 + d0 + sag * math.sin(ang) * (sag < 30 ? (1) : 1);
      // shallow case: flatten into a gentle curve
      if (sag < 30) {
        final xx = 8 + (w - 16) * t;
        final u = 2 * t - 1;
        return Offset(xx, 8 + sag * (1 - u * u));
      }
      return Offset(x, y);
    }

    Offset tangent(double t) {
      final a = at((t - 0.01).clamp(0.0, 1.0));
      final b = at((t + 0.01).clamp(0.0, 1.0));
      final d = b - a;
      final len = d.distance == 0 ? 1.0 : d.distance;
      return d / len;
    }

    final cord = Paint()
      ..color = const Color(0xFFB96F36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i <= 60; i++) {
      final p = at(i / 60);
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, cord);

    final d = _beadSize(units, w);
    final levels = _levels(units);
    // Weight slots: bead 1.12d, milestone 1.5d, clasp 0.9d.
    final slots = <(int, double)>[]; // (unit index or -1 clasp, weight)
    for (var li = 0; li < levels.length; li++) {
      if (li > 0) slots.add((-1, 0.9));
      for (final i in levels[li]) {
        slots.add((i, units[i].milestone ? 1.5 : 1.12));
      }
    }
    final total = slots.fold<double>(0, (a, s) => a + s.$2);
    var acc = 0.0;
    for (final (idx, wt) in slots) {
      final t = (acc + wt / 2) / total;
      acc += wt;
      final c = at(t);
      if (idx < 0) {
        // Clasp between levels: small gold bead with ink outline.
        canvas.drawCircle(c, d * 0.26, Paint()..color = const Color(0xFFF7CB46));
        canvas.drawCircle(
          c,
          d * 0.26,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
        continue;
      }
      final u = units[idx];
      if (u.milestone) {
        final tan = tangent(t);
        final angle = tan.direction;
        canvas.save();
        canvas.translate(c.dx, c.dy);
        canvas.rotate(angle);
        final rect = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: d * 1.45, height: d * 1.0),
          Radius.circular(d * 0.42),
        );
        if (u.mastered) {
          canvas.drawRRect(rect, Paint()..color = const Color(0xFFC7463A));
          canvas.drawRRect(
            rect,
            Paint()
              ..color = ink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
          );
          canvas.drawCircle(Offset(-d * 0.34, -d * 0.18), d * 0.12, Paint()..color = const Color(0xFFF7CB46));
        } else {
          canvas.drawRRect(rect, Paint()..color = const Color(0xFFE8A39B));
          canvas.drawRRect(
            rect,
            Paint()
              ..color = const Color(0xFFC7463A)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.3,
          );
        }
        canvas.restore();
        continue;
      }
      final r = d / 2;
      if (u.mastered) {
        canvas.drawCircle(c, r, Paint()..color = const Color(0xFFF7CB46));
        canvas.drawCircle(
          c,
          r,
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.3,
        );
        canvas.drawCircle(c.translate(-r * 0.32, -r * 0.34), r * 0.24, Paint()..color = const Color(0xFFFFF4DC));
      } else {
        canvas.drawCircle(c, r * 0.86, Paint()..color = dark ? const Color(0xFF2A2622) : const Color(0xFFFFFBF5));
        canvas.drawCircle(
          c,
          r * 0.86,
          Paint()
            ..color = ink.withValues(alpha: 0.32)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NecklacePainter old) => old.units != units || old.dark != dark;
}
