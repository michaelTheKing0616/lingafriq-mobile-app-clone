
import 'dart:math' as math;
import 'dart:ui';

/// Minimal renderer for the hand-built emblem SVGs embedded in
/// emblem_catalog.g.dart. Supports path, circle, ellipse and grouped
/// translate/scale/rotate transforms, which is all those files use.
class EmblemSvg {
  EmblemSvg._(this._ops);

  final List<_Op> _ops;
  int get shapeCount => _ops.length;
  static final Map<String, EmblemSvg> _cache = <String, EmblemSvg>{};

  factory EmblemSvg.parse(String source) =>
      _cache.putIfAbsent(source, () => EmblemSvg._(_parse(source)));

  void paint(Canvas canvas, Size size) {
    final double s = math.min(size.width, size.height) / 120.0;
    canvas.save();
    canvas.translate((size.width - 120 * s) / 2, (size.height - 120 * s) / 2);
    canvas.scale(s);
    for (final _Op op in _ops) {
      canvas.save();
      for (final _Transform t in op.transforms) {
        t.apply(canvas);
      }
      if (op.fill != null) {
        canvas.drawPath(op.path, Paint()..color = op.fill!..isAntiAlias = true);
      }
      if (op.stroke != null && op.strokeWidth > 0) {
        canvas.drawPath(
          op.path,
          Paint()
            ..color = op.stroke!
            ..style = PaintingStyle.stroke
            ..strokeWidth = op.strokeWidth
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round
            ..isAntiAlias = true,
        );
      }
      canvas.restore();
    }
    canvas.restore();
  }
}

class _Op {
  _Op(this.path, this.fill, this.stroke, this.strokeWidth, this.transforms);
  final Path path;
  final Color? fill;
  final Color? stroke;
  final double strokeWidth;
  final List<_Transform> transforms;
}

class _Transform {
  _Transform(this.kind, this.v);
  final String kind;
  final List<double> v;
  void apply(Canvas c) {
    switch (kind) {
      case 'translate':
        c.translate(v[0], v.length > 1 ? v[1] : 0);
      case 'scale':
        c.scale(v[0], v.length > 1 ? v[1] : v[0]);
      case 'rotate':
        if (v.length >= 3) {
          c.translate(v[1], v[2]);
          c.rotate(v[0] * math.pi / 180);
          c.translate(-v[1], -v[2]);
        } else {
          c.rotate(v[0] * math.pi / 180);
        }
    }
  }
}

final RegExp _tag = RegExp(r'<(/?)(\w+)([^>]*?)(/?)>');
final RegExp _attr = RegExp(r'([\w-]+)="([^"]*)"');

Color? _color(String? v) {
  if (v == null || v == 'none') return null;
  final String h = v.replaceFirst('#', '');
  return Color(int.parse('FF$h', radix: 16));
}

List<_Transform> _transforms(String? v) {
  if (v == null) return const <_Transform>[];
  final List<_Transform> out = <_Transform>[];
  for (final RegExpMatch m in RegExp(r'(\w+)\(([^)]*)\)').allMatches(v)) {
    final List<double> nums = m
        .group(2)!
        .split(RegExp(r'[\s,]+'))
        .where((String s) => s.isNotEmpty)
        .map(double.parse)
        .toList();
    out.add(_Transform(m.group(1)!, nums));
  }
  return out;
}

List<_Op> _parse(String src) {
  final List<_Op> ops = <_Op>[];
  final List<List<_Transform>> stack = <List<_Transform>>[<_Transform>[]];
  for (final RegExpMatch m in _tag.allMatches(src)) {
    final bool closing = m.group(1) == '/';
    final String name = m.group(2)!;
    final Map<String, String> a = <String, String>{
      for (final RegExpMatch x in _attr.allMatches(m.group(3)!)) x.group(1)!: x.group(2)!,
    };
    if (name == 'g') {
      if (closing) {
        if (stack.length > 1) stack.removeLast();
      } else {
        stack.add(<_Transform>[...stack.last, ..._transforms(a['transform'])]);
        if (m.group(4) == '/') stack.removeLast();
      }
      continue;
    }
    if (closing) continue;
    Path? path;
    if (name == 'path' && a['d'] != null) {
      path = parseSvgPath(a['d']!);
    } else if (name == 'circle') {
      final double r = double.parse(a['r'] ?? '0');
      path = Path()
        ..addOval(Rect.fromCircle(
          center: Offset(double.parse(a['cx'] ?? '0'), double.parse(a['cy'] ?? '0')),
          radius: r,
        ));
    } else if (name == 'ellipse') {
      final double cx = double.parse(a['cx'] ?? '0');
      final double cy = double.parse(a['cy'] ?? '0');
      path = Path()
        ..addOval(Rect.fromCenter(
          center: Offset(cx, cy),
          width: 2 * double.parse(a['rx'] ?? '0'),
          height: 2 * double.parse(a['ry'] ?? '0'),
        ));
    }
    if (path == null) continue;
    final List<_Transform> own = _transforms(a['transform']);
    ops.add(_Op(
      path,
      _color(a['fill'] ?? '#000000'),
      _color(a['stroke']),
      double.parse(a['stroke-width'] ?? '1'),
      <_Transform>[...stack.last, ...own],
    ));
  }
  return ops;
}



Path parseSvgPath(String d) {
  final Path path = Path();
  final List<String> tokens = RegExp(r'[MmLlHhVvCcQqTtAaZz]|-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?')
      .allMatches(d)
      .map((RegExpMatch m) => m.group(0)!)
      .toList();
  int i = 0;
  double cx = 0, cy = 0, sx = 0, sy = 0;
  double? qx, qy;
  String cmd = '';
  double n() => double.parse(tokens[i++]);
  bool isCmd(String s) => s.length == 1 && RegExp(r'[A-Za-z]').hasMatch(s);
  while (i < tokens.length) {
    if (isCmd(tokens[i])) {
      cmd = tokens[i++];
    } else if (cmd == 'M') {
      cmd = 'L';
    } else if (cmd == 'm') {
      cmd = 'l';
    }
    final bool rel = cmd == cmd.toLowerCase();
    final double ox = rel ? cx : 0, oy = rel ? cy : 0;
    switch (cmd.toUpperCase()) {
      case 'M':
        cx = n() + ox;
        cy = n() + oy;
        path.moveTo(cx, cy);
        sx = cx;
        sy = cy;
        qx = null;
      case 'L':
        cx = n() + ox;
        cy = n() + oy;
        path.lineTo(cx, cy);
        qx = null;
      case 'H':
        cx = n() + ox;
        path.lineTo(cx, cy);
        qx = null;
      case 'V':
        cy = n() + oy;
        path.lineTo(cx, cy);
        qx = null;
      case 'C':
        final double x1 = n() + ox, y1 = n() + oy;
        final double x2 = n() + ox, y2 = n() + oy;
        cx = n() + ox;
        cy = n() + oy;
        path.cubicTo(x1, y1, x2, y2, cx, cy);
        qx = null;
      case 'Q':
        final double x1 = n() + ox, y1 = n() + oy;
        cx = n() + ox;
        cy = n() + oy;
        path.quadraticBezierTo(x1, y1, cx, cy);
        qx = x1;
        qy = y1;
      case 'T':
        final double x1 = qx == null ? cx : 2 * cx - qx;
        final double y1 = qy == null ? cy : 2 * cy - qy;
        cx = n() + ox;
        cy = n() + oy;
        path.quadraticBezierTo(x1, y1, cx, cy);
        qx = x1;
        qy = y1;
      case 'A':
        final double rx = n(), ry = n(), rot = n();
        final bool large = n() != 0, sweep = n() != 0;
        final double ex = n() + ox, ey = n() + oy;
        path.arcToPoint(
          Offset(ex, ey),
          radius: Radius.elliptical(rx, ry),
          rotation: rot,
          largeArc: large,
          clockwise: sweep,
        );
        cx = ex;
        cy = ey;
        qx = null;
      case 'Z':
        path.close();
        cx = sx;
        cy = sy;
        qx = null;
      default:
        i++;
    }
  }
  return path;
}
