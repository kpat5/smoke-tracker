import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Draws hand-inked shapes: round-capped strokes whose points are nudged a
/// little so nothing looks ruler-straight. The nudge changes with [boil], which
/// gives the lines the gentle shimmer of drawn animation.
class InkPen {
  InkPen(this.canvas, this.boil);

  final Canvas canvas;

  /// Which redraw of the picture this is; the same value gives the same lines.
  final int boil;

  static const Color ink = AppColors.textPrimary;
  static const double lineWidth = 3.4;
  static const double _wobble = 0.45;

  int _strokes = 0;

  Offset _nudge(Offset p, [double wobble = _wobble]) {
    final seed = (++_strokes) * 12.9898 + boil * 78.233;
    return p + Offset(math.sin(seed), math.cos(seed * 1.7)) * wobble;
  }

  /// A smooth line through [points], optionally closed and filled.
  void stroke(
    List<Offset> points, {
    double width = lineWidth,
    Color? color = ink,
    Color? fill,
    bool closed = false,
    double wobble = _wobble,
  }) {
    final p = [for (final point in points) _nudge(point, wobble)];
    final n = p.length;
    Offset at(int i) => closed ? p[i % n] : p[i.clamp(0, n - 1)];
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < (closed ? n : n - 1); i++) {
      final a = at(i), b = at(i + 1);
      final before = closed ? at(i + n - 1) : at(i - 1);
      final c1 = a + (b - before) / 6;
      final c2 = b - (at(i + 2) - a) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, b.dx, b.dy);
    }
    _paint(path, width, color, fill);
  }

  /// Straight-sided shape or line, for props with corners.
  void polygon(
    List<Offset> points, {
    double width = lineWidth,
    Color? color = ink,
    Color? fill,
    bool closed = true,
  }) => _paint(
    Path()..addPolygon([for (final p in points) _nudge(p)], closed),
    width,
    color,
    fill,
  );

  /// A box [halfWidth] and [halfHeight] either side of [center].
  void box(
    Offset center,
    double halfWidth,
    double halfHeight, {
    double width = lineWidth,
    Color? color = ink,
    Color? fill,
  }) => polygon(
    [
      center + Offset(-halfWidth, -halfHeight),
      center + Offset(halfWidth, -halfHeight),
      center + Offset(halfWidth, halfHeight),
      center + Offset(-halfWidth, halfHeight),
    ],
    width: width,
    color: color,
    fill: fill,
  );

  /// An arm or leg: two bones with a softly rounded joint.
  void limb(Offset root, Offset joint, Offset end) {
    final a = _nudge(root), b = _nudge(joint), c = _nudge(end);
    final into = Offset.lerp(b, a, 0.3)!, out = Offset.lerp(b, c, 0.3)!;
    _paint(
      Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(into.dx, into.dy)
        ..quadraticBezierTo(b.dx, b.dy, out.dx, out.dy)
        ..lineTo(c.dx, c.dy),
      lineWidth,
      ink,
      null,
    );
  }

  void oval(
    Offset center,
    double rx,
    double ry, {
    double angle = 0,
    double width = lineWidth,
    Color? color = ink,
    Color? fill,
  }) {
    final cosA = math.cos(angle), sinA = math.sin(angle);
    stroke(
      [
        for (var i = 0; i < 10; i++)
          () {
            final x = math.cos(i * math.pi / 5) * rx;
            final y = math.sin(i * math.pi / 5) * ry;
            return center + Offset(x * cosA - y * sinA, x * sinA + y * cosA);
          }(),
      ],
      width: width,
      color: color,
      fill: fill,
      closed: true,
      // Small dots need a steadier hand or they turn into pebbles.
      wobble: math.min(_wobble, rx * 0.03),
    );
  }

  /// A ready-made outline, for shapes that have to stay steady under text.
  void shape(Path path, {double width = lineWidth, Color? fill}) =>
      _paint(path, width, ink, fill);

  /// A wisp of smoke along [trail], reaching [halves] either side of each point
  /// and fading out towards the end, after staying [solid] for that share of it.
  void ribbon(
    List<Offset> trail,
    List<double> halves, {
    double solid = 0,
    double opacity = 1,
  }) {
    final left = <Offset>[], right = <Offset>[];
    for (var i = 0; i < trail.length; i++) {
      final along =
          trail[math.min(i + 1, trail.length - 1)] - trail[math.max(i - 1, 0)];
      final across = Offset(-along.dy, along.dx) / math.max(along.distance, 1);
      left.add(trail[i] + across * halves[i]);
      right.add(trail[i] - across * halves[i]);
    }
    canvas.drawPath(
      Path()..addPolygon([...left, ...right.reversed], true),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, trail.first.dy),
          Offset(0, trail.last.dy),
          [
            AppColors.card.withValues(alpha: 0.95 * opacity),
            AppColors.card.withValues(alpha: 0),
          ],
          [solid, 1],
        ),
    );
  }

  void _paint(Path path, double width, Color? color, Color? fill) {
    if (fill != null) canvas.drawPath(path, Paint()..color = fill);
    if (color == null) return;
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// Runs [draw] in a coordinate space moved to [origin] and turned by [angle],
  /// mirrored when [flip] is -1.
  void within(
    Offset origin,
    double angle,
    VoidCallback draw, {
    double flip = 1,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(flip, 1);
    canvas.rotate(angle);
    draw();
    canvas.restore();
  }
}
