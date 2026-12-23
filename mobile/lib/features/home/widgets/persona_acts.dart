import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/personality.dart';
import '../../../core/theme/app_colors.dart';
import 'ink_pen.dart';
import 'stick_figure.dart';

/// Whether the cast may be shown smoking. Off on Apple devices: App Store
/// guideline 1.4.3 bans apps that encourage tobacco use, and a smoking
/// character risks being read that way.
bool get castSmokes =>
    defaultTargetPlatform != TargetPlatform.iOS &&
    defaultTargetPlatform != TargetPlatform.macOS;

/// Eases through `(time, value)` keyframes, holding the ends.
double key(double t, List<(double, double)> frames) {
  if (t <= frames.first.$1) return frames.first.$2;
  for (var i = 1; i < frames.length; i++) {
    final (t1, v1) = frames[i];
    if (t < t1) {
      final (t0, v0) = frames[i - 1];
      final k = (t - t0) / (t1 - t0);
      return v0 + (v1 - v0) * k * k * (3 - 2 * k);
    }
  }
  return frames.last.$2;
}

/// Eases 0 → 1 between [a] and [b], and back to 0 between [c] and [d].
double during(double t, double a, double b, double c, double d) =>
    key(t, [(a, 0), (b, 1), (c, 1), (d, 0)]);

/// Straight-line progress from 0 at [a] to 1 at [b].
double span(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0);

/// Where a foot is relative to the body after walking [distance].
///
/// Driven by distance rather than time, so a planted foot stays put however
/// the walk speeds up or slows down. [cycle] is the ground covered by a left
/// and right step together; [planted] the share of it a foot spends down.
Offset gait(
  double distance, {
  required double cycle,
  required double lift,
  double planted = 0.5,
}) {
  final phase = (distance / cycle) % 1.0;
  final reach = cycle * planted / 2;
  if (phase < planted) return Offset(reach - phase * cycle, 0);
  final k = (phase - planted) / (1 - planted);
  return Offset(
    -reach + 2 * reach * k * k * (3 - 2 * k),
    -lift * math.sin(math.pi * k),
  );
}

/// A hand travelling from [down] to [up] as [k] goes 0 → 1, by way of a fully
/// outstretched arm on [side]. The elbow bends the other way once the arm is
/// overhead, and swapping while it is straight hides the change.
({Offset hand, double elbow}) raiseArm(
  Offset down,
  Offset up,
  double k,
  double side,
) {
  final mid = Offset.lerp(down, up, 0.5)!;
  const length = StickFigure.armBone * 2;
  final out = math.sqrt(length * length - mid.dy * mid.dy) - side * mid.dx;
  return (
    hand: Offset.lerp(down, up, k)! + Offset(side * out * 4 * k * (1 - k), 0),
    elbow: k < 0.5 ? -side : side,
  );
}

/// One persona's looping scene.
abstract class PersonaAct {
  const PersonaAct({
    required this.color,
    required this.seconds,
    required this.stillAt,
    required this.cues,
    this.headroom = 44,
  });

  static PersonaAct of(Personality personality) => switch (personality) {
    Personality.nonchalant => const _AshAct(),
    Personality.caring => const _EmberAct(),
    Personality.excited => const _BlazeAct(),
    Personality.irritable => const _CinderAct(),
    Personality.gentleman => const _WinstonAct(),
  };

  /// Signature colour, used for the backdrop, clothes and props.
  final Color color;

  /// Length of the loop at normal tempo.
  final double seconds;

  /// The moment shown when animations are turned off.
  final double stillAt;

  /// When the persona speaks, as `(start, end)` in scene time. The first cue is
  /// today's line; the rest are the scene's own, in order.
  final List<(double, double)> cues;

  /// Space between the middle of the head and the tail of a speech bubble,
  /// enough to clear the hair or hat.
  final double headroom;

  Color get skyColor => Color.lerp(AppColors.background, color, 0.2)!;
  Color get floorColor => Color.lerp(AppColors.background, color, 0.42)!;

  /// Draws the scene [t] seconds in. The origin is the middle of the floor and
  /// the stage runs from `-halfWidth` to `halfWidth`. [pop] swells 0 → 1 → 0
  /// when a cigarette is logged, and [talk] flaps 0..1 while they speak.
  /// Returns the middle of the head, which is where speech comes from.
  Offset paint(InkPen pen, double t, double halfWidth, double pop, double talk);

  /// Roughly where the lit end of the cigarette is at [t].
  Offset emberAt(double t, double halfWidth);

  /// Smoke curling up from the cigarette and off the top of the page, [rise]
  /// units up. Each point left the ember a moment before the one below it, so
  /// the trail bends behind a persona who is on the move.
  void paintSmoke(
    InkPen pen,
    double t,
    double halfWidth,
    double rise,
    double pop,
  ) {
    if (!castSmokes) return;
    const age = 5.0, points = 34;
    for (final (waves, width) in const [(3, 1.0), (5, 0.6)]) {
      final trail = <Offset>[];
      final halves = <double>[];
      void draw() {
        if (trail.length > 2) _ribbon(pen, trail, halves);
        trail.clear();
        halves.clear();
      }

      for (var i = 0; i < points; i++) {
        final k = i / (points - 1);
        final born = (t - age * k) % seconds;
        final ember = emberAt(born, halfWidth);
        // Whole waves per loop, so the curl joins up at the seam.
        final curl = math.sin(2 * math.pi * waves * born * 2 / seconds + waves);
        final at =
            ember + Offset(26 * curl * math.sqrt(k) * k + 10 * k, -rise * k);
        // Leaving by one side and entering by the other starts a new trail.
        if (trail.isNotEmpty && (at.dx - trail.last.dx).abs() > halfWidth) {
          draw();
        }
        trail.add(at);
        halves.add((1.2 + 11 * k * (1.3 - k)) * width * (1 + pop));
      }
      draw();
    }
  }

  void _ribbon(InkPen pen, List<Offset> trail, List<double> halves) {
    final left = <Offset>[], right = <Offset>[];
    for (var i = 0; i < trail.length; i++) {
      final along =
          trail[math.min(i + 1, trail.length - 1)] - trail[math.max(i - 1, 0)];
      final across = Offset(-along.dy, along.dx) / math.max(along.distance, 1);
      left.add(trail[i] + across * halves[i]);
      right.add(trail[i] - across * halves[i]);
    }
    final outline = Path()..addPolygon([...left, ...right.reversed], true);
    pen.canvas.drawPath(
      outline,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, trail.first.dy),
          Offset(0, trail.last.dy),
          [
            AppColors.card.withValues(alpha: 0.95),
            AppColors.card.withValues(alpha: 0),
          ],
        ),
    );
  }

  void _shadow(InkPen pen, double x, double height) => pen.oval(
    Offset(x, 6),
    (34 - height * 0.2).clamp(10.0, 34.0),
    4,
    color: null,
    fill: InkPen.ink.withValues(alpha: 0.13),
  );

  /// Ink dashes that burst around the head on a new log.
  void _burst(InkPen pen, Offset head, double halfWidth, double pop) {
    if (pop < 0.05) return;
    final center = Offset(
      head.dx.clamp(20 - halfWidth, halfWidth - 20),
      head.dy,
    );
    for (var i = 0; i < 9; i++) {
      final dir = Offset.fromDirection(math.pi * (0.9 + i * 0.15));
      pen.stroke([
        center + dir * (30 + 10 * pop),
        center + dir * (33 + 20 * pop),
      ], color: color);
    }
  }

  /// A quick blink every few seconds, a whole number of times per loop.
  double _blink(double t) {
    final every = seconds / (seconds / 2.7).round();
    return t % every > every - 0.15 ? 0.1 : 1;
  }
}

/// Ash, nonchalant. A hammock slung from one edge of the screen to the other.
/// A bird lands on Ash's foot, gets a "meh" and leaves. Ash nods off, and the
/// bird comes back to sit on the beanie.
class _AshAct extends PersonaAct {
  const _AshAct()
    : super(
        color: const Color(0xFF7F93A3),
        seconds: 20,
        stillAt: 7.6,
        cues: const [(0.5, 3.8), (7.3, 10.2), (15.8, 18.4)],
        headroom: 58,
      );

  /// The lowest point of the hammock as it sways.
  Offset _sag(double t) {
    final swing = math.sin(2 * math.pi * t / 5);
    return Offset(swing * 9, -58 - swing.abs() * 2);
  }

  @override
  Offset emberAt(double t, double halfWidth) =>
      _sag(t) + const Offset(-33, -36);

  @override
  Offset paint(
    InkPen pen,
    double t,
    double halfWidth,
    double pop,
    double talk,
  ) {
    final post = halfWidth - 24;
    final sag = _sag(t) - Offset(0, pop * 12);

    // Hammock height at x, following the slung curve.
    Offset cloth(double x) {
      final u = (x - sag.dx) / post;
      return Offset(x, sag.dy - 92 * u * u);
    }

    // Clouds, each drifting to where the next one started.
    final gap = halfWidth + 50;
    for (var i = -1; i < 2; i++) {
      _cloud(pen, Offset((i + t / seconds) * gap - 20, -204));
    }

    for (final side in const [-1.0, 1.0]) {
      final x = side * post;
      pen.polygon([
        Offset(x - 6, 0),
        Offset(x - 5, -182),
        Offset(x + 5, -182),
        Offset(x + 6, 0),
      ], fill: color);
      pen.stroke(
        [Offset(x - 7, -148), Offset(x + 7, -152)],
        width: 5,
        color: AppColors.card,
      );
    }
    _shadow(pen, sag.dx, 0);

    final notice = during(t, 6.6, 6.9, 10.2, 10.8);
    final meh = during(t, 7.1, 7.5, 9.0, 9.6);
    final asleep = during(t, 11.6, 12.6, 18.8, 19.5);
    final hip = cloth(sag.dx + 8) - const Offset(0, 7);
    // The toe bobs when the bird touches down and again when it leaves.
    final dip =
        5 * during(t, 6.2, 6.35, 6.4, 6.8) -
        4 * during(t, 10.5, 10.6, 10.65, 11.0);
    final foot = hip + Offset(50, -34 + dip);
    // One arm dangles over the side until it can be bothered.
    final arm = raiseArm(const Offset(6, 50), const Offset(16, -46), meh, 1);
    final figure = StickFigure(
      StickPose(
        hip: hip,
        lean: -1.12,
        headTilt: 0.82,
        footL: cloth(hip.dx + 58) - const Offset(0, 5),
        footR: foot,
        handL: arm.hand,
        handR: const Offset(-18, -26),
        elbows: (arm.elbow, -1),
        knees: (-1, -1),
      ),
    );

    final edge = [
      for (var i = 0; i <= 8; i++) cloth(sag.dx + post * (i / 4 - 1) * 0.72),
    ];
    for (final side in const [-1.0, 1.0]) {
      final tie = Offset(side * post, -150);
      final corner = side < 0 ? edge.first : edge.last;
      for (final spread in const [-7.0, 0.0, 7.0]) {
        pen.stroke([tie, corner + Offset(0, spread)], width: 2);
      }
    }

    figure.drawArmR(pen);
    figure.drawTorso(pen);
    figure.drawLegs(pen, shoe: color);

    // The cloth hangs in front, so Ash sinks into it.
    pen.stroke(
      [
        ...edge,
        for (final p in edge.reversed)
          p + Offset(0, 17 - 0.12 * (sag.dy - p.dy)),
      ],
      closed: true,
      fill: Color.lerp(color, AppColors.card, 0.45),
    );
    for (var i = 1; i < 8; i++) {
      pen.stroke(
        [edge[i] + const Offset(0, 4), edge[i] + const Offset(1, 11)],
        width: 2,
        color: color,
      );
    }

    figure.drawHead(
      pen,
      Face(
        talk: talk,
        eyesOpen: math.max(
          (0.42 * _blink(t) + 0.2 * notice) * (1 - asleep),
          pop,
        ),
        browRaise: -2.5 + 3 * notice + 3 * pop,
        look: Offset(-6 + 8 * notice, 5),
      ),
    );
    figure.onHead(pen, () => _beanie(pen));
    if (castSmokes) {
      figure.drawCigarette(pen, look: const Offset(-5, 5), angle: 0.7);
    }
    if (castSmokes) _smokeRings(pen, t, figure.head);
    figure.drawArmL(pen);
    _snores(pen, t, figure.head);
    _burst(pen, figure.head, halfWidth, pop);
    _bird(
      pen,
      t,
      from: Offset(-halfWidth - 30, -200),
      perch: foot + const Offset(5, -13),
      to: Offset(halfWidth + 30, -230),
      lands: 6.3,
      leaves: 10.5,
    );
    _bird(
      pen,
      t,
      from: Offset(halfWidth + 30, -230),
      perch: figure.head + const Offset(-19, -38),
      to: Offset(-halfWidth - 30, -200),
      lands: 14.8,
      leaves: 18.1,
    );
    return figure.head;
  }

  /// Three Zs that drift up while Ash is out, stopping before Ash talks.
  void _snores(InkPen pen, double t, Offset head) {
    for (var i = 0; i < 3; i++) {
      final k = span(t, 12.4 + i * 0.6, 14.4 + i * 0.6);
      if (k == 0 || k == 1) continue;
      final at = head + Offset(24 + 26 * k, -20 - 58 * k);
      final r = (3 + 4 * k) * math.min(1, 5 * (1 - k));
      pen.polygon(
        [
          at + Offset(-r, -r),
          at + Offset(r, -r),
          at + Offset(-r, r),
          at + Offset(r, r),
        ],
        width: 2.4,
        closed: false,
      );
    }
  }

  /// Lazy rings, widening as they climb.
  void _smokeRings(InkPen pen, double t, Offset head) {
    for (var i = 0; i < 3; i++) {
      final k = ((t % 2.5) + i * 2.5) / 7.5;
      final fade = math.min(k * 8, 1) * (1 - k);
      pen.oval(
        head + Offset(-26 - 26 * k, -34 - 130 * k),
        5 + 15 * k,
        3 + 7 * k,
        angle: -0.25,
        width: 4 - k,
        color: AppColors.card.withValues(alpha: fade),
      );
    }
  }

  void _cloud(InkPen pen, Offset at) => pen.stroke(
    [
      at + const Offset(-34, 8),
      at + const Offset(-28, -5),
      at + const Offset(-12, -8),
      at + const Offset(2, -17),
      at + const Offset(17, -7),
      at + const Offset(32, -4),
      at + const Offset(36, 8),
    ],
    closed: true,
    color: null,
    fill: AppColors.card.withValues(alpha: 0.75),
  );

  void _beanie(InkPen pen) {
    pen.stroke(
      const [
        Offset(-21, -8),
        Offset(-20, -22),
        Offset(-8, -32),
        Offset(12, -29),
        Offset(21, -8),
      ],
      closed: true,
      fill: color,
    );
    pen.stroke(const [
      Offset(-22, -8),
      Offset(0, -12),
      Offset(22, -8),
    ], width: 7);
    pen.stroke(
      const [Offset(-22, -8), Offset(0, -12), Offset(22, -8)],
      width: 2.5,
      color: AppColors.card,
    );
    pen.oval(const Offset(-8, -34), 5, 5, fill: AppColors.card);
  }

  /// One visit: in from [from], a rest on [perch], away to [to].
  void _bird(
    InkPen pen,
    double t, {
    required Offset from,
    required Offset perch,
    required Offset to,
    required double lands,
    required double leaves,
  }) {
    final arrive = key(t, [(lands - 2.1, 0), (lands, 1)]);
    final leave = key(t, [(leaves, 0), (leaves + 1.8, 1)]);
    if (arrive == 0 || leave == 1) return;
    final flying = arrive < 1 || leave > 0;
    final at =
        leave > 0
            ? Offset.lerp(perch, to, leave)!
            : Offset.lerp(from, perch, arrive)! -
                Offset(0, 34 * math.sin(math.pi * arrive));
    final heading = leave > 0 ? to - perch : perch - from;
    pen.canvas.save();
    pen.canvas.translate(at.dx, at.dy);
    pen.canvas.scale(heading.dx.sign, 1);
    pen.canvas.translate(-at.dx, -at.dy);
    pen.oval(at, 9, 7, fill: AppColors.accent);
    pen.polygon(
      [
        at + const Offset(8, -4),
        at + const Offset(15, -1),
        at + const Offset(8, 1),
      ],
      width: 2,
      fill: AppColors.card,
    );
    pen.oval(at + const Offset(4, -2), 1.3, 1.3, color: null, fill: InkPen.ink);
    pen.stroke([at + const Offset(-8, 0), at + const Offset(-15, -3)]);
    final flap = flying ? 11 * math.sin(t * 26) : -3.0;
    pen.stroke([
      at + const Offset(2, 0),
      at + Offset(-3, -flap),
      at + const Offset(-6, 1),
    ], width: 2.6);
    pen.canvas.restore();
  }
}

/// Ember, caring and shy. Carries water across the stage to a wilting flower,
/// waits for it to lift its head, and goes pink about it. It wilts again once
/// Ember is back at the start, which is why the loop never ends.
class _EmberAct extends PersonaAct {
  const _EmberAct()
    : super(
        color: const Color(0xFFE68A6B),
        seconds: 18,
        stillAt: 10,
        cues: const [(0.4, 3.4), (3.7, 5.9), (9.4, 12.3)],
      );

  static const Color _leaf = Color(0xFF7FA06A);
  static const Color _water = Color(0xFF7FB2CC);

  (double, double) _path(double halfWidth) => (
    -halfWidth + 58,
    halfWidth - 146,
  );
  double _way(double t) => key(t, [(4.2, 0), (6.8, 1), (13.0, 1), (15.6, 0)]);
  double _facing(double t) =>
      key(t, [(12.5, 1), (12.9, -1), (15.8, -1), (16.2, 1)]);

  @override
  Offset emberAt(double t, double halfWidth) {
    final (from, to) = _path(halfWidth);
    final pour = during(t, 6.9, 7.4, 8.6, 9.1);
    return Offset(
      from + (to - from) * _way(t) + (33 + 12 * pour) * _facing(t),
      -121 + 12 * pour,
    );
  }

  @override
  Offset paint(
    InkPen pen,
    double t,
    double halfWidth,
    double pop,
    double talk,
  ) {
    final flower = halfWidth - 62;
    final (from, to) = _path(halfWidth);
    final steps = ((to - from) / 30).round();
    final stride = (to - from) / steps;
    final walked = (to - from) * _way(t);
    final x = from + walked;
    final facing = _facing(t);
    final pour = during(t, 6.9, 7.4, 8.6, 9.1);
    final alive = key(t, [(7.6, 0), (9.0, 1), (16.0, 1), (17.7, 0)]);
    final glad = during(t, 9.0, 9.4, 12.2, 12.5);

    _garden(pen, halfWidth);
    _flower(pen, Offset(flower, 0), alive, t);

    final cycle = stride * 2;
    Offset foot(double offset) {
      final step = facing >= 0 ? walked : (to - from) - walked;
      final g = gait(step + offset, cycle: cycle, lift: 9);
      return Offset(x + (facing >= 0 ? 1 : -1) * g.dx, g.dy - pop * 16);
    }

    final sway = 0.09 * glad * math.sin(t * 5);
    final bob = 1.5 * math.cos(2 * math.pi * walked / stride);
    final side = facing >= 0 ? 1.0 : -1.0;
    // The free hand comes up to the cheek when Ember goes shy.
    final cheek = raiseArm(
      Offset(-facing * (9 + 7 * math.sin(math.pi * walked / stride)), 46),
      const Offset(-19, -17),
      glad,
      -side,
    );
    final figure = StickFigure(
      StickPose(
        hip: Offset(x, -StickFigure.standing + 2 + bob - pop * 16),
        lean: side * 0.05 + 0.12 * pour + sway,
        headTilt: 0.1 * pour + sway * 1.6 + 0.12 * glad,
        facing: facing,
        footL: foot(0),
        footR: foot(cycle / 2),
        handL: cheek.hand,
        handR: Offset.lerp(Offset(facing * 17, 42), const Offset(39, 5), pour)!,
        elbows: (cheek.elbow, side),
      ),
    );

    _shadow(pen, x, pop * 16);
    figure.drawLegs(pen, shoe: color);
    figure.drawTorso(pen);
    _hairBun(pen, figure);
    figure.drawHead(
      pen,
      Face(
        talk: talk,
        mouth: pop > 0.3 ? Mouth.oh : Mouth.smile,
        eyesOpen: _blink(t),
        happyEyes: glad > 0.5,
        browTilt: -0.8,
        browRaise: 2 + 3 * pop,
        look: Offset(side * 2 * pour, 3 * pour + 1),
        blush: 0.45 + 0.55 * glad,
      ),
    );
    _fringe(pen, figure);
    if (castSmokes) {
      figure.drawCigarette(pen, look: Offset(side * 2 * pour, 3 * pour + 1));
    }
    _scarf(pen, figure, facing, t);
    _can(pen, figure.handR, facing, pour);
    figure.drawArmR(pen);
    figure.drawArmL(pen);

    if (pour > 0.9) _drops(pen, figure.handR + const Offset(37, 12), t);
    for (var i = 0; i < 3; i++) {
      final k = span(t, 9.2 + i * 0.6, 11.4 + i * 0.6);
      if (k > 0 && k < 1) {
        _heart(
          pen,
          Offset(flower - 24 + i * 20 + 5 * math.sin(k * 6 + i), -112 - 80 * k),
          (5 + i % 2 * 2) * math.sin(math.pi * k),
        );
      }
    }
    _burst(pen, figure.head, halfWidth, pop);
    return figure.head;
  }

  void _garden(InkPen pen, double halfWidth) {
    // A low picket fence the whole way across.
    for (final y in const [-34.0, -16.0]) {
      pen.stroke(
        [Offset(-halfWidth - 5, y), Offset(0, y - 1), Offset(halfWidth + 5, y)],
        width: 5,
        color: AppColors.card,
      );
    }
    for (var x = -halfWidth + 12; x < halfWidth; x += 32) {
      pen.polygon(
        [
          Offset(x - 6, -3),
          Offset(x - 6, -42),
          Offset(x, -50),
          Offset(x + 6, -42),
          Offset(x + 6, -3),
        ],
        color: floorColor,
        width: 2,
        fill: AppColors.card,
      );
    }
  }

  void _flower(InkPen pen, Offset base, double alive, double t) {
    final droop = 1 - alive;
    final bloom =
        base +
        Offset(34 * droop + 2 * math.sin(t * 2) * alive, -96 + 48 * droop);
    pen.stroke(
      [
        base + const Offset(0, -26),
        base + Offset(3 * droop, -60),
        base + Offset(14 * droop, -84 + 14 * droop),
        bloom,
      ],
      color: _leaf,
      width: 4,
    );
    for (final side in const [-1.0, 1.0]) {
      pen.oval(
        base + Offset(side * 10, -50 + 7 * droop),
        10,
        4,
        angle: side * (-0.5 + 1.2 * droop),
        width: 2.4,
        fill: _leaf,
      );
    }
    final petal = 6 + 5 * alive;
    for (var i = 0; i < 6; i++) {
      final dir = Offset.fromDirection(i * math.pi / 3 + 0.3 * alive);
      pen.oval(
        bloom + dir * (5 + 7 * alive),
        petal,
        petal * 0.72,
        angle: dir.direction,
        width: 2.4,
        fill: Color.lerp(const Color(0xFFC9A79A), color, alive),
      );
    }
    pen.oval(bloom, 6, 6, width: 2.4, fill: AppColors.accentSoft);
    pen.polygon([
      base + const Offset(-19, -28),
      base + const Offset(19, -28),
      base + const Offset(14, 0),
      base + const Offset(-14, 0),
    ], fill: AppColors.accentDeep);
  }

  void _hairBun(InkPen pen, StickFigure figure) => figure.onHead(
    pen,
    () => pen.oval(
      Offset(-figure.pose.facing * 9, -25),
      9,
      8.5,
      fill: InkPen.ink,
    ),
  );

  void _fringe(InkPen pen, StickFigure figure) => figure.onHead(pen, () {
    final f = figure.pose.facing;
    pen.stroke(
      [
        const Offset(-21, -3),
        const Offset(-15, -16),
        const Offset(0, -21.5),
        const Offset(15, -16),
        const Offset(21, -3),
        Offset(12 + 3 * f, -14),
        Offset(5 * f, -16),
        Offset(-12 + 3 * f, -14),
      ],
      closed: true,
      width: 2,
      fill: InkPen.ink,
    );
  });

  void _scarf(InkPen pen, StickFigure figure, double facing, double t) {
    final n = figure.neck + const Offset(0, 2);
    final flutter = 3 * math.sin(2 * math.pi * 11 * t / seconds);
    pen.stroke([
      n,
      n + Offset(-facing * 13, 8 + flutter * 0.4),
      n + Offset(-facing * 20, 24 + flutter),
    ], width: 11);
    pen.stroke(
      [
        n,
        n + Offset(-facing * 13, 8 + flutter * 0.4),
        n + Offset(-facing * 20, 24 + flutter),
      ],
      width: 6,
      color: color,
    );
    pen.oval(n, 13, 5.5, fill: color);
  }

  void _can(InkPen pen, Offset hand, double facing, double pour) {
    pen.canvas.save();
    pen.canvas.translate(hand.dx, hand.dy);
    pen.canvas.scale(facing, 1);
    pen.canvas.rotate(0.55 * pour);
    pen.stroke(const [
      Offset(-10, 9),
      Offset(-5, -1),
      Offset(5, -1),
      Offset(10, 9),
    ], width: 2.8);
    pen.polygon(
      const [Offset(11, 20), Offset(30, 4), Offset(33, 8), Offset(11, 26)],
      width: 2.6,
      fill: AppColors.accentSoft,
    );
    pen.polygon(const [
      Offset(-12, 8),
      Offset(12, 8),
      Offset(13, 28),
      Offset(-13, 28),
    ], fill: AppColors.accentSoft);
    pen.canvas.restore();
  }

  void _drops(InkPen pen, Offset spout, double t) {
    for (var i = 0; i < 6; i++) {
      final k = (t * 2.2 + i / 6) % 1.0;
      final at = spout + Offset(2 + 14 * k + (i % 3 - 1) * 3, 4 + 46 * k * k);
      pen.oval(at, 2, 3.4, color: null, fill: _water);
    }
  }

  void _heart(InkPen pen, Offset at, double r) {
    if (r < 1) return;
    pen.stroke(
      [
        at + Offset(0, r * 1.1),
        at + Offset(-r * 1.1, -r * 0.1),
        at + Offset(-r * 0.6, -r),
        at + Offset(0, -r * 0.35),
        at + Offset(r * 0.6, -r),
        at + Offset(r * 1.1, -r * 0.1),
      ],
      closed: true,
      width: 2.2,
      fill: color,
    );
  }
}

/// Blaze, excited. Has an idea, sprints off one edge and straight back in from
/// the other, star-jumps in a storm of confetti, forgets why, and settles down
/// just in time for the next idea.
class _BlazeAct extends PersonaAct {
  const _BlazeAct()
    : super(
        color: AppColors.accent,
        seconds: 16,
        stillAt: 8.6,
        cues: const [(0.4, 3.4), (10.5, 13.4), (14.0, 15.8)],
        headroom: 58,
      );

  /// When the sprint starts, and when it comes back on from the other side.
  static const double _dash = 4.2, _return = 5.6;

  static const List<Color> _party = [
    AppColors.accentDeep,
    AppColors.card,
    Color(0xFF5E9C9A),
    Color(0xFFF2C14E),
  ];

  static const double _jumpHeight = 46;

  double _offstage(double halfWidth) => halfWidth + 45;

  /// Height of the two star jumps, 0..1.
  double _air(double t) => math.max(
    math.sin(math.pi * span(t, 8.05, 8.85)),
    math.sin(math.pi * span(t, 9.1, 9.9)),
  );

  /// Off one side, in from the other at full speed, then a skid to a stop.
  double _x(double t, double off) {
    if (t < _return) {
      return off * math.pow(span(t, _dash, _return - 0.1), 1.6).toDouble();
    }
    if (t < 7.1) return -off + (off - 34) * (t - _return) / 1.5;
    return -34 * math.pow(1 - span(t, 7.1, 7.6), 2).toDouble();
  }

  @override
  Offset emberAt(double t, double halfWidth) => Offset(
    _x(t, _offstage(halfWidth)) + 27 + 26 * during(t, 3.9, _dash, 6.9, 7.2),
    -122 - _jumpHeight * _air(t),
  );

  @override
  Offset paint(
    InkPen pen,
    double t,
    double halfWidth,
    double pop,
    double talk,
  ) {
    final off = _offstage(halfWidth);
    final x = _x(t, off);
    final running = t > _dash && t < 7.1;
    final skid = during(t, 6.95, 7.15, 7.4, 7.7);
    final air = _air(t);
    final crouch =
        during(t, 7.7, 7.95, 8.0, 8.1) +
        during(t, 8.8, 8.9, 9.02, 9.15) +
        during(t, 9.85, 9.95, 10.05, 10.3) +
        0.8 * during(t, 3.8, 4.05, 4.1, 4.25);
    final puzzled = during(t, 10.3, 10.6, 13.6, 13.8);
    final idea =
        during(t, 3.5, 3.6, 3.95, 4.1) + during(t, 13.7, 13.8, 14.3, 14.6);
    // Too keen to stand still: bounces on the toes between adventures.
    final bounce = during(t, -2, -1, 3.2, 3.5) + during(t, 14.6, 15, 20, 21);
    final bob = 4 * bounce * math.sin(2 * math.pi * t).abs();

    _bunting(pen, t, halfWidth);
    _confetti(pen, t, halfWidth);

    final jump = _jumpHeight * air + 16 * pop;
    final Offset footL, footR;
    if (running) {
      const cycle = 118.0;
      Offset foot(double offset) =>
          Offset(x, 0) +
          gait(x + off + offset, cycle: cycle, lift: 30, planted: 0.36);
      footL = foot(0);
      footR = foot(cycle / 2);
    } else {
      final spread = 12 + 6 * crouch + 26 * air + 10 * skid;
      footL = Offset(x - spread, -jump);
      footR = Offset(x + spread + 12 * skid, -jump);
    }
    final pump = math.sin(2 * math.pi * (x + off) / 118);
    final armsUp = math.max(air, during(t, 8.45, 8.5, 9.45, 9.5));
    ({Offset hand, double elbow}) arm(double side) {
      if (running) {
        return (hand: Offset(22 * pump * side, 26 - 10 * pump.abs()), elbow: 1);
      }
      // One hand scratches the head over a lost thought.
      final scratching = side > 0 ? puzzled : 0.0;
      return raiseArm(
        Offset(side * 16, 44 - 14 * crouch),
        Offset.lerp(
          Offset(side * 34, -38),
          Offset(23 + 2.5 * math.sin(t * 22), -30),
          scratching,
        )!,
        math.max(math.max(armsUp, idea), scratching),
        side,
      );
    }

    final armL = arm(-1), armR = arm(1);

    final figure = StickFigure(
      StickPose(
        hip: Offset(
          x,
          -StickFigure.standing +
              2 +
              (running
                  ? 4 * math.cos(2 * math.pi * (x + off) / 59)
                  : -3 - bob) +
              15 * crouch +
              6 * skid -
              jump,
        ),
        lean:
            running ? 0.3 : -0.28 * skid + (0.3 * during(t, 3.9, 4.05, 5, 5.1)),
        headTilt: 0.24 * puzzled,
        footL: footL,
        footR: footR,
        handL: armL.hand,
        handR: armR.hand,
        elbows: (armL.elbow, armR.elbow),
        // Star jumps open the knees outward; running keeps both forward.
        knees: running ? null : (1, -1),
      ),
    );

    _shadow(pen, x, jump);
    figure.drawArmL(pen);
    figure.drawLegs(pen, shoe: AppColors.accentDeep);
    figure.drawTorso(pen);
    _hair(pen, figure, t);
    figure.drawHead(
      pen,
      Face(
        talk: talk,
        mouth: puzzled > 0.5 ? Mouth.oh : Mouth.grin,
        eyesOpen:
            (air > 0 ? 1 : _blink(t)) *
            (1.1 + 0.25 * math.max(air, idea) + 0.2 * pop),
        browTilt: -0.5,
        browRaise: 2 + 3 * math.max(air, idea),
        look: Offset(
          -6 + 6 * (running ? 1 : 0) + 7 * puzzled * math.sin(t * 5),
          -3 * puzzled,
        ),
      ),
    );
    figure.onHead(
      pen,
      () => pen.stroke(
        const [Offset(-20, -9), Offset(0, -13), Offset(20, -9)],
        width: 5,
        color: AppColors.accentDeep,
      ),
    );
    if (castSmokes) {
      figure.drawCigarette(
        pen,
        look: Offset(running ? 0 : -6, -3 * puzzled),
        // Droops while the thought is missing.
        angle: 0.2 - 0.6 * puzzled,
      );
    }
    figure.drawArmR(pen);

    if (running && x.abs() < off) {
      for (final (dy, len) in const [
        (-96.0, 34.0),
        (-66.0, 48.0),
        (-34.0, 30.0),
      ]) {
        pen.stroke([
          Offset(x - 34, dy),
          Offset(x - 34 - len, dy),
        ], color: AppColors.accentDeep);
      }
    }
    if (skid > 0.1) {
      for (var i = 0; i < 3; i++) {
        final k = span(t, 7.1 + i * 0.08, 7.7 + i * 0.08);
        pen.oval(
          Offset(x + 34 + i * 13 + 12 * k, -5 - 12 * k),
          4 + 5 * k,
          3 + 4 * k,
          width: 2,
          color: InkPen.ink.withValues(alpha: 1 - k),
        );
      }
    }
    if (puzzled > 0.3) _question(pen, figure.head + const Offset(-34, -30));
    if (idea > 0.3 && t < _dash) {
      final at = figure.head + const Offset(-36, -42);
      pen.stroke([at, at + const Offset(0, 13)], width: 5);
      pen.oval(at + const Offset(0, 21), 1.4, 1.4, fill: InkPen.ink);
    }
    _burst(pen, figure.head, halfWidth, pop);
    return figure.head;
  }

  void _hair(InkPen pen, StickFigure figure, double t) =>
      figure.onHead(pen, () {
        double lick(int i) =>
            3 * math.sin(2 * math.pi * 23 * t / seconds + i * 1.8);
        pen.polygon([
          const Offset(-20, -5),
          Offset(-29 + lick(0), -22),
          const Offset(-14, -20),
          Offset(-13 + lick(1), -39),
          const Offset(-3, -25),
          Offset(5 + lick(2), -46),
          const Offset(9, -24),
          Offset(22 + lick(3), -35),
          const Offset(20, -5),
        ], fill: color);
      });

  void _bunting(InkPen pen, double t, double halfWidth) {
    final flags = (halfWidth / 20).round();
    // Two swags, pinned at the edges and the middle.
    Offset rope(double u) =>
        Offset(u * (halfWidth + 6), -240 + 18 * math.sin(math.pi * u.abs()));
    pen.stroke([for (var i = -8; i <= 8; i++) rope(i / 8)], width: 2.4);
    for (var i = 0; i < flags; i++) {
      final at = rope((i + 0.5) / flags * 2 - 1);
      // Whole sways per loop, so the seam doesn't show.
      final flap = 3 * math.sin(2 * math.pi * t / 4 + i);
      pen.polygon(
        [
          at + const Offset(-9, 0),
          at + const Offset(9, 0),
          at + Offset(flap, 19),
        ],
        width: 2.4,
        fill: _party[i % _party.length],
      );
    }
  }

  void _confetti(InkPen pen, double t, double halfWidth) {
    for (var i = 0; i < 44; i++) {
      final launch = i.isEven ? 8.35 : 9.4;
      final k = span(t, launch, launch + 2.4 + (i % 5) * 0.2);
      if (k == 0 || k == 1) continue;
      final spread = math.sin(i * 12.9898);
      final rise = 40 + 45 * (math.sin(i * 4.1) + 1);
      final out = 1 - math.pow(1 - k, 3);
      final at = Offset(
        spread * halfWidth * 0.98 * out + 5 * math.sin(k * 14 + i),
        -150 - rise * math.sin(math.pi * math.min(k * 1.6, 1)) + 150 * k * k,
      );
      pen.within(at, i + k * 9, () {
        pen.polygon(
          const [
            Offset(-3.4, -2),
            Offset(3.4, -2),
            Offset(3.4, 2),
            Offset(-3.4, 2),
          ],
          width: 1.2,
          fill: _party[i % _party.length],
        );
      });
    }
  }

  void _question(InkPen pen, Offset at) {
    pen.stroke([
      at + const Offset(-6, -7),
      at + const Offset(0, -13),
      at + const Offset(6, -7),
      at + const Offset(0, 0),
      at + const Offset(0, 5),
    ], width: 4);
    pen.oval(at + const Offset(0, 12), 1.4, 1.4, fill: InkPen.ink);
  }
}

/// Cinder, irritable. Boots a tin can at the edge of the screen; it comes
/// straight back. The second half of the loop is the same grudge, mirrored.
class _CinderAct extends PersonaAct {
  const _CinderAct()
    : super(
        color: const Color(0xFFC0492F),
        seconds: 20,
        stillAt: 8.0,
        cues: const [(0.3, 3.4), (7.4, 9.4), (10.4, 13.3), (17.4, 19.4)],
        headroom: 48,
      );

  /// Each half opens with a stand-off this long, spent glaring at the can.
  static const double _standoff = 3;
  double get _half => seconds / 2;

  /// How far from the middle Cinder paces, as a share of half the stage.
  static const double _reach = 0.38;

  double _way(double t) => key(t, [(0.9, 0), (2.4, 1)]);
  double _facing(double t) => key(t, [(6.45, 1), (6.85, -1)]);

  @override
  Offset emberAt(double t, double halfWidth) {
    final half = t % _half - _standoff;
    final x = halfWidth * _reach * (2 * _way(half) - 1) + 33 * _facing(half);
    return Offset(t >= _half ? -x : x, -120);
  }

  @override
  Offset paint(
    InkPen pen,
    double t,
    double halfWidth,
    double pop,
    double talk,
  ) {
    _wall(pen, halfWidth);
    final mirrored = t >= _half;
    pen.canvas.save();
    if (mirrored) pen.canvas.scale(-1, 1);
    final head = _grudge(pen, t % _half - _standoff, halfWidth, pop, talk);
    pen.canvas.restore();
    return mirrored ? Offset(-head.dx, head.dy) : head;
  }

  /// One round against the can. [t] is counted from the end of the stand-off.
  Offset _grudge(
    InkPen pen,
    double t,
    double halfWidth,
    double pop,
    double talk,
  ) {
    final home = halfWidth * _reach;
    final stride = home * 2 / (home / 17).round();
    final walked = home * 2 * _way(t);
    final x = -home + walked;
    final wind = during(t, 2.4, 2.75, 2.78, 2.86);
    final kick = during(t, 2.8, 2.9, 3.05, 3.45);
    final bonk = during(t, 4.0, 4.05, 4.15, 4.5);
    final rage = during(t, 4.4, 4.7, 5.9, 6.4);
    final facing = _facing(t);
    final waiting = 1 - key(t, [(0.7, 0), (0.95, 1), (6.4, 1), (6.9, 0)]);

    final can = _canPosition(t, halfWidth, home);

    // Stamping both feet in turn while furious; one toe tapping while waiting.
    final stamp = math.sin(t * 17) * rage;
    final tap = 7 * waiting * math.max(0, math.sin(t * 6 * math.pi));
    Offset foot(double offset) =>
        Offset(x, -pop * 14) +
        gait(walked + offset, cycle: stride * 2, lift: 17);
    var front = foot(0) + Offset(0, -14 * math.max(0, stamp));
    var back = foot(stride) + Offset(0, -14 * math.max(0, -stamp));
    back = Offset.lerp(back, Offset(x - 40, -24), wind)!;
    back = Offset.lerp(back, Offset(x + 44, -26), kick)!;
    if (facing >= 0) {
      front -= Offset(0, tap);
    } else {
      back -= Offset(0, tap);
    }

    final shake = rage * math.sin(t * 46);
    ({Offset hand, double elbow}) arm(double side) {
      final crossed = Offset(-side * 15, side > 0 ? 18 : 24);
      final swing = Offset(side * 20 + 14 * wind - 20 * kick, 32);
      final fists = Offset(side * 27, -20 + 5 * shake * side);
      final down = Offset.lerp(swing, crossed, waiting)!;
      return raiseArm(down, fists, rage, side);
    }

    final armL = arm(-1), armR = arm(1);

    final figure = StickFigure(
      StickPose(
        hip: Offset(
          x + shake,
          -StickFigure.standing +
              3 +
              2.5 * math.cos(2 * math.pi * walked / stride) +
              9 * bonk -
              pop * 14,
        ),
        lean:
            0.16 * key(t, [(0.8, 0), (1.1, 1), (2.3, 1), (2.6, 0)]) -
            0.22 * kick +
            0.12 * wind,
        headTilt: -0.35 * bonk + 0.05 * shake,
        facing: facing,
        footL: back,
        footR: front,
        handL: armL.hand,
        handR: armR.hand,
        elbows: (armL.elbow, armR.elbow),
      ),
    );

    _shadow(pen, x, pop * 14);
    figure.drawLegs(pen, shoe: InkPen.ink);
    figure.drawTorso(pen);
    figure.drawHead(
      pen,
      Face(
        talk: talk,
        mouth:
            bonk > 0.3
                ? Mouth.oh
                : rage > 0.3 || wind > 0.3
                ? Mouth.gritted
                : Mouth.frown,
        eyesOpen: bonk > 0.3 ? 0.1 : 0.8 * _blink(t) + 0.4 * pop,
        browTilt: 1.0 + 0.35 * rage,
        browRaise: -2.5,
        look: Offset(0, 1 - 2 * rage),
        flush: 0.22 + 0.6 * rage,
      ),
      flushColor: color,
    );
    figure.onHead(
      pen,
      () => pen.polygon(const [
        Offset(-20, -8),
        Offset(-24, -19),
        Offset(-14, -18),
        Offset(-13, -29),
        Offset(-4, -21),
        Offset(1, -32),
        Offset(6, -21),
        Offset(16, -28),
        Offset(15, -17),
        Offset(24, -17),
        Offset(20, -8),
        Offset(0, -15),
      ], fill: InkPen.ink),
    );
    if (castSmokes) {
      figure.drawCigarette(
        pen,
        look: Offset(0, 1 - 2 * rage),
        angle: 0.05 + 0.25 * shake,
      );
    }
    figure.drawArmL(pen);
    figure.drawArmR(pen);

    if (rage > 0.3) {
      // A scribbled storm cloud of temper, behind the head to leave room to
      // speak.
      final at = figure.head + Offset(-46 * facing + shake * 2, -30);
      pen.stroke(
        [
          for (var i = 0; i < 22; i++)
            at +
                Offset(
                  math.sin(i * 2.3) * (22 - i * 0.3),
                  math.cos(i * 1.9) * 9,
                ),
        ],
        width: 2.8,
        color: color,
      );
    }
    if (bonk > 0.1) {
      for (var i = 0; i < 5; i++) {
        final dir = Offset.fromDirection(-math.pi * (0.1 + i * 0.2));
        pen.stroke([
          figure.head + dir * 32,
          figure.head + dir * (36 + 10 * bonk),
        ]);
      }
    }
    // Knock against the edge of the screen.
    final hit = during(t, 3.2, 3.24, 3.3, 3.5);
    if (hit > 0.1) {
      for (final a in const [2.4, 2.8, 3.3, 3.7]) {
        final edge = Offset(halfWidth - 4, -96);
        final dir = Offset.fromDirection(a);
        pen.stroke([edge + dir * 18, edge + dir * (24 + 14 * hit)]);
      }
    }
    _can(pen, can, t);
    _burst(pen, figure.head, halfWidth, pop);
    return figure.head;
  }

  /// Boot → screen edge → head → floor on the other side.
  Offset _canPosition(double t, double halfWidth, double home) {
    final start = Offset(home + 32, -9);
    final edge = Offset(halfWidth - 14, -96);
    final head = Offset(home + 4, -166);
    Offset arc(Offset a, Offset b, double k, double rise) =>
        Offset.lerp(a, b, k)! - Offset(0, rise * 4 * k * (1 - k));
    if (t < 2.86) return start;
    if (t < 3.22) return arc(start, edge, span(t, 2.86, 3.22), 8);
    if (t < 4.02) return arc(edge, head, span(t, 3.22, 4.02), 34);
    final landing = Offset(10 - home, -9);
    if (t < 4.75) return arc(head, landing, span(t, 4.02, 4.75), 22);
    final rest = Offset(-home - 32, -9);
    return arc(landing, rest, span(t, 4.75, 5.05), 10);
  }

  void _can(InkPen pen, Offset at, double t) {
    final spin = t < 2.86 ? 0.0 : -5 * math.pi * key(t, [(2.86, 0), (5.05, 1)]);
    // An odd number of half turns still ends upright: the can is symmetrical.
    pen.within(at, spin, () {
      pen.polygon(const [
        Offset(-6.5, -9),
        Offset(6.5, -9),
        Offset(6.5, 9),
        Offset(-6.5, 9),
      ], fill: AppColors.card);
      pen.polygon(
        const [
          Offset(-6.5, -4),
          Offset(6.5, -4),
          Offset(6.5, 4),
          Offset(-6.5, 4),
        ],
        width: 2,
        fill: color,
      );
    });
  }

  void _wall(InkPen pen, double halfWidth) {
    // A few loose bricks suggest the wall without crowding the action.
    final brick = Color.lerp(AppColors.background, color, 0.38)!;
    const spots = [
      Offset(-0.95, -60),
      Offset(-0.78, -78),
      Offset(-0.9, -96),
      Offset(-0.2, -214),
      Offset(-0.36, -196),
      Offset(0.62, -196),
      Offset(0.8, -178),
      Offset(0.94, -196),
      Offset(0.9, -42),
    ];
    for (final s in spots) {
      final at = Offset(s.dx * halfWidth, s.dy);
      pen.polygon(
        [
          at + const Offset(-15, -7),
          at + const Offset(15, -7),
          at + const Offset(15, 7),
          at + const Offset(-15, 7),
        ],
        width: 2.6,
        color: brick,
      );
    }
  }
}

/// Winston, the gentleman. Strolls the boulevard with a cane, tips the top
/// hat, sends it spinning skyward and catches it on the head without a glance.
class _WinstonAct extends PersonaAct {
  const _WinstonAct()
    : super(
        color: const Color(0xFFB8944E),
        seconds: 18,
        stillAt: 8.4,
        cues: const [(0.4, 3.5), (6.9, 8.7), (10.8, 13.2)],
        headroom: 68,
      );

  (double, double) _path(double halfWidth) => (
    -halfWidth + 70,
    halfWidth - 104,
  );
  double _way(double t) => key(t, [(3.8, 0), (7.2, 1), (13.9, 1), (17.2, 0)]);
  double _facing(double t) =>
      key(t, [(13.4, 1), (13.8, -1), (17.3, -1), (17.7, 1)]);

  @override
  Offset emberAt(double t, double halfWidth) {
    final (from, to) = _path(halfWidth);
    final bow = during(t, 7.8, 8.2, 8.5, 8.8);
    return Offset(
      from + (to - from) * _way(t) + (41 + 12 * bow) * _facing(t),
      -122 + 14 * bow,
    );
  }

  @override
  Offset paint(
    InkPen pen,
    double t,
    double halfWidth,
    double pop,
    double talk,
  ) {
    final (from, to) = _path(halfWidth);
    final steps = ((to - from) / 34).round();
    final stride = (to - from) / steps;
    final walked = (to - from) * _way(t);
    final x = from + walked;
    final facing = _facing(t);
    final side = facing >= 0 ? 1.0 : -1.0;
    final ahead = facing >= 0 ? walked : (to - from) - walked;
    final cycle = stride * 2;

    _boulevard(pen, halfWidth);

    Offset foot(double offset) {
      final g = gait(ahead + offset, cycle: cycle, lift: 10);
      return Offset(x + side * g.dx, g.dy - pop * 12);
    }

    // Reach for the brim, lift, hold, then flick.
    final reach = during(t, 7.4, 7.8, 9.15, 9.6);
    final lift = key(t, [
      (7.8, 0),
      (8.2, 1),
      (8.6, 1),
      (8.8, 0.3),
      (8.95, 1.5),
    ]);
    final bow = during(t, 7.8, 8.2, 8.5, 8.8);
    final dip = during(t, 10.35, 10.43, 10.45, 10.8);
    final arm = raiseArm(
      Offset(-facing * (9 + 6 * math.sin(math.pi * walked / stride)), 46),
      Offset(-20, -34 - 12 * lift.clamp(0.0, 1.0)),
      reach,
      -side,
    );

    final figure = StickFigure(
      StickPose(
        hip: Offset(
          x,
          -StickFigure.standing +
              1.5 +
              1.5 * math.cos(2 * math.pi * walked / stride) +
              5 * dip -
              pop * 12,
        ),
        lean: 0.2 * bow,
        headTilt: 0.12 * bow - 0.05 * side,
        facing: facing,
        footL: foot(0),
        footR: foot(cycle / 2),
        handL: arm.hand,
        handR: Offset(facing * 25, 32),
        elbows: (arm.elbow, side),
      ),
    );

    _shadow(pen, x, pop * 12);
    _cane(pen, figure.handR, x, facing, ahead, cycle, pop);
    figure.drawLegs(pen, shoe: InkPen.ink);
    figure.drawTorso(pen);
    _coatTails(pen, figure);
    figure.drawHead(
      pen,
      Face(
        talk: talk,
        mouth: pop > 0.4 ? Mouth.oh : Mouth.smile,
        eyesOpen: bow > 0.4 || dip > 0.3 ? 0.1 : _blink(t),
        browRaise: 1.5 + 4 * pop,
        browTilt: -0.15,
      ),
    );
    _finery(pen, figure, t);
    // A cigarette holder, naturally.
    if (castSmokes) figure.drawCigarette(pen, length: 31, angle: 0.18);
    _hat(pen, figure, t, lift, pop);
    figure.drawArmR(pen);
    figure.drawArmL(pen);
    _burst(pen, figure.head, halfWidth, pop);
    return figure.head;
  }

  void _hat(InkPen pen, StickFigure figure, double t, double lift, double pop) {
    void hat() {
      pen.polygon(const [
        Offset(-14, 0),
        Offset(-16, -30),
        Offset(16, -30),
        Offset(14, 0),
      ], fill: InkPen.ink);
      pen.polygon(
        const [
          Offset(-14, -2),
          Offset(-14.6, -9),
          Offset(14.6, -9),
          Offset(14, -2),
        ],
        width: 1.5,
        fill: color,
      );
      pen.stroke(const [
        Offset(-25, -1),
        Offset(0, 2),
        Offset(25, -1),
      ], width: 6);
    }

    final flight = span(t, 8.95, 10.4);
    final tilt = figure.pose.lean + figure.pose.headTilt;
    final seat =
        figure.head + Offset.fromDirection(tilt - math.pi / 2, 14 + 10 * pop);
    if (flight > 0 && flight < 1) {
      // Leaves from the raised hand, lands on the head after two turns.
      final release = figure.head + const Offset(0, -35);
      final at =
          Offset.lerp(release, seat, flight)! -
          Offset(0, 4 * 46 * flight * (1 - flight));
      pen.within(at, 4 * math.pi * flight, hat);
    } else {
      final raised = flight == 0 ? 14 * lift : 0.0;
      pen.within(seat - Offset(0, raised), tilt - 0.1 * raised / 14, hat);
    }
  }

  void _finery(InkPen pen, StickFigure figure, double t) {
    figure.onHead(pen, () {
      final c = Offset(figure.pose.facing * 6, 0);
      // Handlebar moustache, with a small satisfied twitch after the catch.
      final curl = 2 * during(t, 10.6, 10.7, 10.75, 10.9);
      for (final side in const [-1.0, 1.0]) {
        pen.stroke(
          [
            c + const Offset(0, 5.5),
            c + Offset(side * 6, 5),
            c + Offset(side * 13, 3 - curl),
            c + Offset(side * 7, 8),
          ],
          closed: true,
          width: 1.6,
          fill: InkPen.ink,
        );
      }
      final eye = c + const Offset(5, -3);
      pen.oval(eye, 6.6, 6.8, width: 2.2, color: color);
      pen.stroke(
        [
          eye + const Offset(6, 3),
          eye + const Offset(9, 12),
          eye + const Offset(4, 21),
        ],
        width: 1.4,
        color: color,
      );
    });
    // Bow tie.
    final n = figure.neck + const Offset(0, 4);
    for (final side in const [-1.0, 1.0]) {
      pen.polygon(
        [n, n + Offset(side * 10, -5), n + Offset(side * 10, 5)],
        width: 2.4,
        fill: color,
      );
    }
  }

  void _coatTails(InkPen pen, StickFigure figure) {
    final facing = figure.pose.facing;
    final hip = figure.pose.hip;
    final chest = Offset.lerp(figure.neck, hip, 0.25)!;
    pen.stroke(
      [
        chest,
        Offset.lerp(chest, hip, 0.6)! + Offset(-facing * 7, 0),
        hip + Offset(-facing * 15, 20),
        hip + Offset(-facing * 4, 12),
        hip + Offset(facing * 2, -4),
      ],
      closed: true,
      fill: color,
    );
  }

  /// The tip plants and lifts with the stride, like a third foot.
  void _cane(
    InkPen pen,
    Offset hand,
    double x,
    double facing,
    double ahead,
    double cycle,
    double pop,
  ) {
    final g = gait(ahead + cycle / 2, cycle: cycle, lift: 14);
    final tip = Offset(x + facing * (30 + g.dx * 0.8), g.dy - pop * 12);
    pen.stroke([hand + const Offset(0, -3), tip], width: 4.2);
    pen.oval(hand + const Offset(0, -8), 5.5, 5.5, fill: color);
  }

  void _boulevard(InkPen pen, double halfWidth) {
    // Clipped topiary on the left, a street lamp on the right.
    final left = -halfWidth + 22;
    final hedge = Color.lerp(color, const Color(0xFF6F8F62), 0.6)!;
    pen.stroke([Offset(left, 0), Offset(left, -50)], width: 5);
    for (final (y, r) in const [(-44.0, 22.0), (-82.0, 17.0), (-112.0, 11.0)]) {
      pen.oval(Offset(left, y), r, r * 0.95, fill: hedge);
    }
    final lamp = halfWidth - 30;
    pen.oval(
      Offset(lamp, -188),
      44,
      44,
      color: null,
      fill: AppColors.card.withValues(alpha: 0.45),
    );
    pen.stroke([Offset(lamp, 0), Offset(lamp, -170)], width: 5);
    pen.stroke([Offset(lamp - 11, 0), Offset(lamp + 11, 0)], width: 8);
    pen.polygon([
      Offset(lamp - 9, -170),
      Offset(lamp + 9, -170),
      Offset(lamp + 14, -200),
      Offset(lamp - 14, -200),
    ], fill: AppColors.card);
    pen.polygon([
      Offset(lamp - 18, -200),
      Offset(lamp + 18, -200),
      Offset(lamp, -214),
    ], fill: InkPen.ink);
  }
}
