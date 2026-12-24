import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lingafriq/screens/lesson/widgets/lq_kit.dart';

/// Original line-art drawings of everyday objects for picture quizzes.
/// All drawings share one stroke style: 3px rounded ink strokes on a 100x100
/// grid, with at most one warm accent fill. Drawn in code (no image assets).
/// When a licence-free photo exists for the concept (see [kPictureQuizPhotos]),
/// the photo is shown instead, cropped to a square with rounded corners.
class LineArt extends StatelessWidget {
  const LineArt({
    super.key,
    required this.concept,
    this.size = 120,
    this.color = LqColors.ink,
    this.framed = true,
    this.semanticLabel,
  });

  final String concept;
  final double size;
  final Color color;
  final bool framed;
  final String? semanticLabel;

  static bool supports(String concept) =>
      LineArtPainter.concepts.contains(concept);

  @override
  Widget build(BuildContext context) {
    final photo = kPictureQuizPhotos[concept];
    if (photo != null) return _buildPhoto(photo);
    final art = CustomPaint(
      size: Size.square(size),
      painter: LineArtPainter(concept: concept, color: color),
    );
    final child = framed
        ? Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(size * 0.08),
            decoration: BoxDecoration(
              color: LqColors.surface,
              borderRadius: BorderRadius.circular(size * 0.14),
              border: Border.all(color: LqColors.border, width: 1.5),
            ),
            child: art,
          )
        : SizedBox.square(dimension: size, child: art);

    return Semantics(
      image: true,
      label: semanticLabel ?? 'Line drawing of a $concept',
      child: ExcludeSemantics(child: child),
    );
  }

  Widget _buildPhoto(String asset) {
    final radius = BorderRadius.circular(size * (framed ? 0.14 : 0.10));
    final image = ClipRRect(
      borderRadius: framed
          ? BorderRadius.circular(math.max(0, size * 0.14 - 1.5))
          : radius,
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
        errorBuilder: (_, __, ___) => CustomPaint(
          size: Size.square(size),
          painter: LineArtPainter(concept: concept, color: color),
        ),
      ),
    );
    final child = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        border: framed
            ? Border.all(color: LqColors.border, width: 1.5)
            : null,
      ),
      child: image,
    );
    return Semantics(
      image: true,
      label: semanticLabel ?? 'Photo of a $concept',
      child: ExcludeSemantics(child: child),
    );
  }
}

/// Licence-free photos for picture-quiz concepts: one image per vocab key in
/// [kPictureVocab]. Credits for CC BY photos: picture_quiz_credits.dart.
const Map<String, String> kPictureQuizPhotos = {
  'water': 'assets/images/picture_quiz/water.jpg',
  'food': 'assets/images/picture_quiz/food.jpg',
  'house': 'assets/images/picture_quiz/house.jpg',
  'car': 'assets/images/picture_quiz/car.jpg',
  'market': 'assets/images/picture_quiz/market.jpg',
  'money': 'assets/images/picture_quiz/money.jpg',
  'mother': 'assets/images/picture_quiz/mother.jpg',
  'father': 'assets/images/picture_quiz/father.jpg',
  'family': 'assets/images/picture_quiz/family.jpg',
  'book': 'assets/images/picture_quiz/book.jpg',
  'child': 'assets/images/picture_quiz/child.jpg',
  'road': 'assets/images/picture_quiz/road.jpg',
  'rain': 'assets/images/picture_quiz/rain.jpg',
  'shop': 'assets/images/picture_quiz/shop.jpg',
  'school': 'assets/images/picture_quiz/school.jpg',
  'pepper': 'assets/images/picture_quiz/pepper.jpg',
  'clothing': 'assets/images/picture_quiz/clothing.jpg',
  'meat': 'assets/images/picture_quiz/meat.jpg',
  'tea': 'assets/images/picture_quiz/tea.jpg',
  'banana': 'assets/images/picture_quiz/banana.jpg',
  'corn': 'assets/images/picture_quiz/corn.jpg',
  'coffee': 'assets/images/picture_quiz/coffee.jpg',
  'chicken': 'assets/images/picture_quiz/chicken.jpg',
};

class LineArtPainter extends CustomPainter {
  LineArtPainter({required this.concept, this.color = LqColors.ink});

  final String concept;
  final Color color;

  static const concepts = <String>{
    'water',
    'food',
    'house',
    'car',
    'market',
    'money',
    'mother',
    'father',
    'family',
    'book',
    'child',
    'road',
    'rain',
    'shop',
    'school',
    'pepper',
    'clothing',
    'meat',
    'tea',
    'banana',
    'corn',
    'coffee',
    'chicken',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height) / 100;
    canvas.save();
    canvas.translate((size.width - 100 * s) / 2, (size.height - 100 * s) / 2);
    canvas.scale(s);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final warm = Paint()
      ..color = LqColors.warm.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    final gold = Paint()
      ..color = LqColors.gold.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;
    (_draw[concept] ?? _unknown)(canvas, stroke, warm, gold);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LineArtPainter old) =>
      old.concept != concept || old.color != color;
}

typedef _Draw = void Function(Canvas c, Paint s, Paint warm, Paint gold);

void _unknown(Canvas c, Paint s, Paint w, Paint g) {
  c.drawCircle(const Offset(50, 50), 30, s);
  c.drawLine(const Offset(50, 35), const Offset(50, 55), s);
  c.drawCircle(const Offset(50, 66), 1.5, s);
}

Path _p(List<Offset> pts, {bool close = false}) {
  final p = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (final o in pts.skip(1)) {
    p.lineTo(o.dx, o.dy);
  }
  if (close) p.close();
  return p;
}

void _person(Canvas c, Paint s, Offset head, double r, {bool tall = true}) {
  c.drawCircle(head, r, s);
  final top = head.dy + r + 4;
  final bottom = tall ? 88.0 : 84.0;
  c.drawPath(
    _p([
      Offset(head.dx - r * 1.6, bottom),
      Offset(head.dx - r * 1.3, top + 6),
      Offset(head.dx, top),
      Offset(head.dx + r * 1.3, top + 6),
      Offset(head.dx + r * 1.6, bottom),
    ]),
    s,
  );
}

final Map<String, _Draw> _draw = {
  'water': (c, s, w, g) {
    final glass = _p(const [
      Offset(30, 18),
      Offset(36, 86),
      Offset(64, 86),
      Offset(70, 18),
    ], close: true);
    c.drawPath(
      _p(const [
        Offset(33, 46),
        Offset(36, 86),
        Offset(64, 86),
        Offset(67, 46),
      ], close: true),
      w,
    );
    c.drawPath(glass, s);
    c.drawLine(const Offset(33.5, 46), const Offset(66.5, 46), s);
    // drop
    final drop = Path()
      ..moveTo(82, 22)
      ..quadraticBezierTo(90, 34, 82, 38)
      ..quadraticBezierTo(74, 34, 82, 22);
    c.drawPath(drop, s);
  },
  'food': (c, s, w, g) {
    final bowl = Path()
      ..moveTo(14, 50)
      ..quadraticBezierTo(18, 86, 50, 86)
      ..quadraticBezierTo(82, 86, 86, 50)
      ..close();
    c.drawPath(bowl, w);
    c.drawPath(bowl, s);
    c.drawLine(const Offset(10, 50), const Offset(90, 50), s);
    c.drawArc(const Rect.fromLTWH(30, 30, 18, 18), math.pi, math.pi, false, s);
    c.drawArc(const Rect.fromLTWH(50, 28, 18, 20), math.pi, math.pi, false, s);
    for (final x in [40.0, 60.0]) {
      final steam = Path()
        ..moveTo(x, 22)
        ..quadraticBezierTo(x - 4, 16, x, 10);
      c.drawPath(steam, s);
    }
  },
  'house': (c, s, w, g) {
    final roof = _p(const [Offset(10, 48), Offset(50, 14), Offset(90, 48)]);
    c.drawPath(
      _p(const [Offset(10, 48), Offset(50, 14), Offset(90, 48)], close: true),
      w,
    );
    c.drawPath(roof, s);
    c.drawRect(const Rect.fromLTRB(20, 48, 80, 88), s);
    c.drawRect(const Rect.fromLTRB(43, 62, 57, 88), s);
    c.drawRect(const Rect.fromLTRB(26, 56, 37, 67), s);
    c.drawRect(const Rect.fromLTRB(63, 56, 74, 67), s);
  },
  'car': (c, s, w, g) {
    final body = Path()
      ..moveTo(10, 66)
      ..lineTo(12, 54)
      ..quadraticBezierTo(14, 48, 22, 47)
      ..lineTo(32, 46)
      ..lineTo(42, 30)
      ..lineTo(66, 30)
      ..lineTo(74, 46)
      ..lineTo(84, 48)
      ..quadraticBezierTo(90, 50, 90, 58)
      ..lineTo(90, 66)
      ..close();
    c.drawPath(body, w);
    c.drawPath(body, s);
    c.drawPath(
      _p(const [Offset(38, 44), Offset(45, 35), Offset(63, 35), Offset(68, 44)],
          close: true),
      s,
    );
    c.drawLine(const Offset(53, 35), const Offset(53, 44), s);
    for (final x in [28.0, 72.0]) {
      c.drawCircle(Offset(x, 68), 9, Paint()..color = LqColors.canvas);
      c.drawCircle(Offset(x, 68), 9, s);
      c.drawCircle(Offset(x, 68), 3, s);
    }
  },
  'market': (c, s, w, g) {
    // stall with striped awning and goods
    final awning = Path()..moveTo(10, 36);
    for (var i = 0; i < 4; i++) {
      final x = 10.0 + i * 20;
      awning.quadraticBezierTo(x + 10, 48, x + 20, 36);
    }
    awning
      ..lineTo(84, 20)
      ..lineTo(16, 20)
      ..close();
    c.drawPath(awning, w);
    c.drawPath(awning, s);
    c.drawLine(const Offset(18, 42), const Offset(18, 86), s);
    c.drawLine(const Offset(82, 42), const Offset(82, 86), s);
    c.drawLine(const Offset(12, 66), const Offset(88, 66), s);
    c.drawCircle(const Offset(34, 60), 5, s);
    c.drawCircle(const Offset(48, 60), 5, s);
    c.drawCircle(const Offset(64, 60), 5, s);
    c.drawRect(const Rect.fromLTRB(24, 70, 76, 86), s);
  },
  'money': (c, s, w, g) {
    final back = RRect.fromRectAndRadius(
      const Rect.fromLTRB(26, 18, 88, 56),
      const Radius.circular(5),
    );
    c.drawRRect(back, s);
    final front = RRect.fromRectAndRadius(
      const Rect.fromLTRB(12, 40, 74, 80),
      const Radius.circular(5),
    );
    c.drawRRect(front, g);
    c.drawRRect(front, s);
    c.drawCircle(const Offset(43, 60), 10, s);
    c.drawCircle(const Offset(24, 86), 8, s);
    c.drawCircle(const Offset(42, 88), 8, s);
  },
  'mother': (c, s, w, g) {
    // headscarf
    final scarf = Path()
      ..moveTo(32, 36)
      ..quadraticBezierTo(34, 10, 50, 10)
      ..quadraticBezierTo(66, 10, 68, 36)
      ..lineTo(72, 52)
      ..lineTo(28, 52)
      ..close();
    c.drawPath(scarf, w);
    c.drawPath(scarf, s);
    _person(c, s, const Offset(50, 34), 13);
  },
  'father': (c, s, w, g) {
    _person(c, s, const Offset(50, 30), 14);
    // cap
    final cap = Path()
      ..moveTo(35, 26)
      ..quadraticBezierTo(50, 8, 65, 26)
      ..close();
    c.drawPath(cap, g);
    c.drawPath(cap, s);
    c.drawLine(const Offset(32, 26), const Offset(68, 26), s);
  },
  'family': (c, s, w, g) {
    _person(c, s, const Offset(28, 34), 11);
    _person(c, s, const Offset(72, 34), 11);
    c.drawCircle(const Offset(50, 52), 8, s);
    c.drawPath(
      _p(const [
        Offset(40, 88),
        Offset(42, 68),
        Offset(50, 63),
        Offset(58, 68),
        Offset(60, 88),
      ]),
      s,
    );
  },
  'book': (c, s, w, g) {
    final left = Path()
      ..moveTo(50, 28)
      ..quadraticBezierTo(34, 20, 12, 24)
      ..lineTo(12, 76)
      ..quadraticBezierTo(34, 72, 50, 82)
      ..close();
    final right = Path()
      ..moveTo(50, 28)
      ..quadraticBezierTo(66, 20, 88, 24)
      ..lineTo(88, 76)
      ..quadraticBezierTo(66, 72, 50, 82)
      ..close();
    c.drawPath(left, g);
    c.drawPath(left, s);
    c.drawPath(right, s);
    for (final y in [38.0, 48.0, 58.0]) {
      c.drawLine(Offset(20, y), Offset(42, y + 2), s);
      c.drawLine(Offset(58, y + 2), Offset(80, y), s);
    }
  },
  'child': (c, s, w, g) {
    _person(c, s, const Offset(50, 34), 15, tall: false);
    // small ball
    c.drawCircle(const Offset(80, 78), 9, w);
    c.drawCircle(const Offset(80, 78), 9, s);
    // hair tuft
    c.drawArc(const Rect.fromLTWH(42, 14, 16, 10), math.pi, math.pi, false, s);
  },
  'road': (c, s, w, g) {
    c.drawPath(
      _p(const [Offset(30, 88), Offset(42, 16), Offset(58, 16), Offset(70, 88)],
          close: true),
      w,
    );
    c.drawLine(const Offset(30, 88), const Offset(42, 16), s);
    c.drawLine(const Offset(70, 88), const Offset(58, 16), s);
    for (final seg in [(24.0, 34.0), (44.0, 56.0), (66.0, 82.0)]) {
      c.drawLine(Offset(50, seg.$1), Offset(50, seg.$2), s);
    }
  },
  'rain': (c, s, w, g) {
    final cloud = Path()
      ..moveTo(24, 50)
      ..arcToPoint(const Offset(36, 30), radius: const Radius.circular(12))
      ..arcToPoint(const Offset(66, 26), radius: const Radius.circular(18))
      ..arcToPoint(const Offset(80, 50), radius: const Radius.circular(13))
      ..close();
    c.drawPath(cloud, w);
    c.drawPath(cloud, s);
    for (final d in [(32.0, 60.0), (50.0, 66.0), (68.0, 60.0), (41.0, 78.0), (59.0, 78.0)]) {
      c.drawLine(Offset(d.$1, d.$2), Offset(d.$1 - 4, d.$2 + 10), s);
    }
  },
  'shop': (c, s, w, g) {
    c.drawRect(const Rect.fromLTRB(18, 40, 82, 88), s);
    c.drawPath(
      _p(const [Offset(12, 40), Offset(20, 20), Offset(80, 20), Offset(88, 40)],
          close: true),
      w,
    );
    c.drawPath(
      _p(const [Offset(12, 40), Offset(20, 20), Offset(80, 20), Offset(88, 40)],
          close: true),
      s,
    );
    c.drawRect(const Rect.fromLTRB(26, 56, 46, 74), s);
    c.drawRect(const Rect.fromLTRB(56, 56, 72, 88), s);
  },
  'school': (c, s, w, g) {
    c.drawRect(const Rect.fromLTRB(16, 44, 84, 88), s);
    c.drawPath(
      _p(const [Offset(12, 44), Offset(50, 22), Offset(88, 44)], close: true),
      w,
    );
    c.drawPath(_p(const [Offset(12, 44), Offset(50, 22), Offset(88, 44)]), s);
    c.drawLine(const Offset(50, 22), const Offset(50, 8), s);
    c.drawPath(
      _p(const [Offset(50, 8), Offset(64, 12), Offset(50, 16)], close: true),
      s,
    );
    c.drawRect(const Rect.fromLTRB(42, 64, 58, 88), s);
    c.drawCircle(const Offset(50, 36), 4, s);
  },
  'pepper': (c, s, w, g) {
    final pod = Path()
      ..moveTo(34, 30)
      ..quadraticBezierTo(20, 60, 44, 84)
      ..quadraticBezierTo(72, 90, 76, 56)
      ..quadraticBezierTo(78, 36, 62, 30)
      ..close();
    c.drawPath(pod, w);
    c.drawPath(pod, s);
    final stem = Path()
      ..moveTo(48, 30)
      ..quadraticBezierTo(50, 18, 60, 12);
    c.drawPath(stem, s);
  },
  'clothing': (c, s, w, g) {
    final shirt = _p(const [
      Offset(36, 16),
      Offset(20, 24),
      Offset(10, 42),
      Offset(24, 50),
      Offset(28, 42),
      Offset(28, 86),
      Offset(72, 86),
      Offset(72, 42),
      Offset(76, 50),
      Offset(90, 42),
      Offset(80, 24),
      Offset(64, 16),
    ], close: true);
    c.drawPath(shirt, w);
    c.drawPath(shirt, s);
    c.drawArc(const Rect.fromLTWH(38, 10, 24, 16), 0, math.pi, false, s);
  },
  'meat': (c, s, w, g) {
    // skewer of grilled pieces
    c.drawLine(const Offset(14, 86), const Offset(86, 14), s);
    for (final o in [const Offset(36, 64), const Offset(52, 48), const Offset(68, 32)]) {
      c.save();
      c.translate(o.dx, o.dy);
      c.rotate(-math.pi / 4);
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 22, height: 16),
        const Radius.circular(5),
      );
      c.drawRRect(r, w);
      c.drawRRect(r, s);
      c.restore();
    }
  },
  'tea': (c, s, w, g) {
    final cup = Path()
      ..moveTo(20, 40)
      ..lineTo(24, 74)
      ..quadraticBezierTo(26, 82, 36, 82)
      ..lineTo(58, 82)
      ..quadraticBezierTo(68, 82, 70, 74)
      ..lineTo(74, 40)
      ..close();
    c.drawPath(cup, w);
    c.drawPath(cup, s);
    c.drawArc(const Rect.fromLTWH(70, 46, 20, 24), -math.pi / 2, math.pi, false, s);
    c.drawLine(const Offset(14, 88), const Offset(82, 88), s);
    for (final x in [38.0, 54.0]) {
      final steam = Path()
        ..moveTo(x, 32)
        ..quadraticBezierTo(x - 4, 24, x, 16);
      c.drawPath(steam, s);
    }
  },
  'banana': (c, s, w, g) {
    final b = Path()
      ..moveTo(18, 30)
      ..quadraticBezierTo(22, 78, 76, 74)
      ..quadraticBezierTo(84, 72, 82, 64)
      ..quadraticBezierTo(40, 66, 30, 28)
      ..close();
    c.drawPath(b, g);
    c.drawPath(b, s);
    c.drawLine(const Offset(18, 30), const Offset(16, 22), s);
  },
  'corn': (c, s, w, g) {
    final cob = Path()
      ..moveTo(50, 12)
      ..quadraticBezierTo(72, 30, 64, 70)
      ..quadraticBezierTo(50, 86, 36, 70)
      ..quadraticBezierTo(28, 30, 50, 12);
    c.drawPath(cob, g);
    c.drawPath(cob, s);
    for (final y in [34.0, 46.0, 58.0]) {
      c.drawLine(Offset(36, y), Offset(64, y), s);
    }
    c.drawLine(const Offset(50, 20), const Offset(50, 76), s);
    final husk = Path()
      ..moveTo(36, 70)
      ..quadraticBezierTo(22, 80, 24, 90);
    c.drawPath(husk, s);
  },
  'coffee': (c, s, w, g) {
    final cup = Path()
      ..moveTo(22, 42)
      ..lineTo(26, 72)
      ..quadraticBezierTo(28, 80, 38, 80)
      ..lineTo(56, 80)
      ..quadraticBezierTo(66, 80, 68, 72)
      ..lineTo(72, 42)
      ..close();
    c.drawPath(cup, w);
    c.drawPath(cup, s);
    c.drawArc(const Rect.fromLTWH(68, 48, 18, 20), -math.pi / 2, math.pi, false, s);
    // beans
    for (final o in [const Offset(26, 88), const Offset(46, 90)]) {
      c.drawOval(Rect.fromCenter(center: o, width: 14, height: 9), s);
    }
    final steam = Path()
      ..moveTo(46, 34)
      ..quadraticBezierTo(42, 26, 46, 16);
    c.drawPath(steam, s);
  },
  'chicken': (c, s, w, g) {
    c.drawOval(const Rect.fromLTRB(18, 40, 70, 78), w);
    c.drawOval(const Rect.fromLTRB(18, 40, 70, 78), s);
    c.drawCircle(const Offset(72, 36), 10, s);
    c.drawPath(_p(const [Offset(81, 34), Offset(90, 38), Offset(81, 41)]), s);
    c.drawPath(
      _p(const [Offset(66, 27), Offset(68, 20), Offset(72, 26), Offset(76, 20), Offset(78, 27)]),
      s,
    );
    c.drawArc(const Rect.fromLTWH(30, 48, 24, 18), 0, math.pi, false, s);
    c.drawLine(const Offset(36, 78), const Offset(34, 90), s);
    c.drawLine(const Offset(52, 78), const Offset(54, 90), s);
    c.drawPath(
      _p(const [Offset(18, 50), Offset(8, 40), Offset(12, 56)]),
      s,
    );
  },
};
