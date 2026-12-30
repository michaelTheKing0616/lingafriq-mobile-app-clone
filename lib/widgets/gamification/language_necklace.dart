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
              SizedBox(
                height: units.length > 24 ? 76 : 44,
                width: double.infinity,
                child: CustomPaint(painter: _NecklacePainter(units: units, dark: dark)),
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

  @override
  void paint(Canvas canvas, Size size) {
    final ink = dark ? const Color(0xFFF4EBDD) : const Color(0xFF1A1C24);
    final cord = Paint()
      ..color = const Color(0xFFB96F36)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final n = units.length;
    final rows = n > 24 ? 2 : 1;
    final perRow = (n / rows).ceil();
    final rowH = size.height / rows;
    final slot = (size.width - 24) / perRow;
    final base = (slot * 0.40).clamp(3.0, 6.5).toDouble();
    for (var i = 0; i < n; i++) {
      final row = i ~/ perRow;
      final col = i % perRow;
      final count = row == rows - 1 ? n - perRow * (rows - 1) : perRow;
      final t = count == 1 ? 0.5 : col / (count - 1);
      final sag = rows == 1 ? 14.0 : 6.0;
      double yAt(double tt) => row * rowH + rowH * 0.36 + sag * (1 - (2 * tt - 1) * (2 * tt - 1));
      final x = 12 + (size.width - 24) * t;
      final y = yAt(t);
      if (col < count - 1) {
        final t2 = (col + 1) / (count - 1);
        canvas.drawLine(Offset(x, y), Offset(12 + (size.width - 24) * t2, yAt(t2)), cord);
      }
      final c = Offset(x, y);
      final u = i < units.length ? units[i] : null;
      final milestone = u?.milestone ?? false;
      final mastered = u?.mastered ?? false;
      final r = milestone ? base * 1.35 : base;
      final Color fill = mastered
          ? (milestone ? const Color(0xFFC7463A) : const Color(0xFFFFF4DC))
          : (dark ? const Color(0xFF2E2A26) : Colors.white);
      canvas.drawCircle(c, r, Paint()..color = fill);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..color = mastered ? ink : (milestone ? const Color(0xFFC7463A) : ink.withValues(alpha: 0.40))
          ..style = PaintingStyle.stroke
          ..strokeWidth = milestone ? 1.8 : 1.3,
      );
      if (mastered && milestone) {
        canvas.drawCircle(c, r * 0.38, Paint()..color = const Color(0xFFF7CB46));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _NecklacePainter old) => old.units != units || old.dark != dark;
}
