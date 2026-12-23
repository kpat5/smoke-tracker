import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'ink_pen.dart';

/// Whether the cast may be shown smoking. Off on Apple devices: App Store
/// guideline 1.4.3 bans apps that encourage tobacco use, and a smoking
/// character risks being read that way.
bool get castSmokes =>
    defaultTargetPlatform != TargetPlatform.iOS &&
    defaultTargetPlatform != TargetPlatform.macOS;

enum Mouth { flat, smile, grin, frown, gritted, oh }

/// What the face is doing. Angles are radians; the rest are 0..1 unless noted.
class Face {
  const Face({
    this.mouth = Mouth.flat,
    this.eyesOpen = 1,
    this.happyEyes = false,
    this.browTilt = 0,
    this.browRaise = 0,
    this.look = Offset.zero,
    this.blush = 0,
    this.flush = 0,
    this.talk = 0,
  });

  final Mouth mouth;
  final double eyesOpen;

  /// Eyes squeezed into upward arcs.
  final bool happyEyes;

  /// Positive pinches the brows down (cross); negative lifts them (tender).
  final double browTilt;

  /// How far the brows sit above their resting height, in stage units.
  final double browRaise;

  /// Shift of the whole face toward whatever is being looked at, in units.
  final Offset look;

  /// Rosy cheeks.
  final double blush;

  /// How red the whole head has gone.
  final double flush;

  /// How far open the mouth is while speaking.
  final double talk;
}

/// A whole-body pose, in stage units with y pointing down and the floor at 0.
///
/// Feet are placed on the stage, hands relative to the shoulder. Knees bend
/// toward [facing] and elbows away from it, unless [elbows] says otherwise.
class StickPose {
  const StickPose({
    required this.hip,
    required this.footL,
    required this.footR,
    required this.handL,
    required this.handR,
    this.lean = 0,
    this.facing = 1,
    this.headTilt = 0,
    this.elbows,
    this.knees,
  });

  final Offset hip;

  /// Tilt of the torso from upright, positive to the viewer's right.
  final double lean;

  final Offset footL, footR;
  final Offset handL, handR;

  /// 1 faces right, -1 left; values between are mid-turn.
  final double facing;

  final double headTilt;

  /// Bend directions (left, right), each 1 or -1.
  final (double, double)? elbows, knees;
}

typedef _Bend = ({Offset joint, Offset end});

/// A posed stick figure: joints solved from a [StickPose], and its drawing.
class StickFigure {
  StickFigure(this.pose) {
    final up = Offset(math.sin(pose.lean), -math.cos(pose.lean));
    neck = pose.hip + up * torso;
    shoulder = pose.hip + up * (torso - 6);
    head = neck + up * (headRadius + 1);
    final side = pose.facing >= 0 ? 1.0 : -1.0;
    final (elbowL, elbowR) = pose.elbows ?? (side, side);
    final (kneeL, kneeR) = pose.knees ?? (-side, -side);
    _armL = _solve(shoulder, shoulder + pose.handL, armBone, elbowL);
    _armR = _solve(shoulder, shoulder + pose.handR, armBone, elbowR);
    _legL = _solve(pose.hip, pose.footL, legBone, kneeL);
    _legR = _solve(pose.hip, pose.footR, legBone, kneeR);
  }

  static const double torso = 48;
  static const double headRadius = 21;
  static const double armBone = 27;
  static const double legBone = 32;

  /// Hip height of a relaxed stance: legs nearly straight.
  static const double standing = 60;

  final StickPose pose;
  late final Offset neck, shoulder, head;
  late final _Bend _armL, _armR, _legL, _legR;

  /// Where the hands really are, so props can sit in them.
  Offset get handL => _armL.end;
  Offset get handR => _armR.end;

  /// Two equal bones reaching from [root] toward [target].
  static _Bend _solve(Offset root, Offset target, double bone, double bend) {
    final delta = target - root;
    final reach = delta.distance.clamp(1.0, bone * 2 - 0.1);
    final angle = delta.direction + bend * math.acos(reach / (2 * bone));
    return (
      joint: root + Offset.fromDirection(angle, bone),
      end: root + Offset.fromDirection(delta.direction, reach),
    );
  }

  void drawLegs(InkPen pen, {Color shoe = AppColors.card}) {
    for (final (leg, target) in [(_legL, pose.footL), (_legR, pose.footR)]) {
      pen.limb(pose.hip, leg.joint, leg.end);
      // Toes drop as the foot leaves the floor.
      final lift = (-target.dy / 40).clamp(0.0, 1.0);
      final angle = pose.facing.sign * lift * 0.7;
      pen.oval(
        leg.end + Offset(pose.facing * 4, -2),
        8,
        3.8,
        angle: angle,
        fill: shoe,
      );
    }
  }

  void drawTorso(InkPen pen) => pen.stroke([
    pose.hip,
    Offset.lerp(pose.hip, neck, 0.5)! - Offset(pose.facing * 1.5, 0),
    neck,
  ]);

  void drawArmL(InkPen pen, {Color hand = AppColors.card}) =>
      _drawArm(pen, _armL, hand);
  void drawArmR(InkPen pen, {Color hand = AppColors.card}) =>
      _drawArm(pen, _armR, hand);

  void _drawArm(InkPen pen, _Bend arm, Color hand) {
    pen.limb(shoulder, arm.joint, arm.end);
    pen.oval(arm.end, 5, 4.6, fill: hand);
  }

  /// Runs [draw] in head space: origin at the head's centre, turned with it.
  void onHead(InkPen pen, VoidCallback draw) =>
      pen.within(head, pose.lean + pose.headTilt, draw);

  /// The head and face. [flushColor] is what [Face.flush] fades toward.
  void drawHead(InkPen pen, Face face, {Color flushColor = AppColors.danger}) {
    onHead(pen, () {
      pen.oval(
        Offset.zero,
        headRadius,
        headRadius * 0.97,
        fill: Color.lerp(AppColors.card, flushColor, face.flush),
      );
      _drawFace(pen, face);
    });
  }

  /// A lit cigarette in the corner of the mouth, tilted up by [angle].
  /// [length] beyond the usual adds a holder. Draws nothing unless
  /// [castSmokes].
  void drawCigarette(
    InkPen pen, {
    Offset look = Offset.zero,
    double angle = 0.12,
    double length = 20,
  }) {
    if (!castSmokes) return;
    onHead(pen, () {
      pen.canvas.translate(pose.facing * 10 + look.dx, 10 + look.dy);
      pen.canvas.scale(pose.facing, 1);
      pen.canvas.rotate(-angle);
      void segment(double from, double to, double width, Color color) =>
          pen.stroke(
            [Offset(from, 0), Offset(to, 0)],
            width: width,
            color: color,
            wobble: 0.15,
          );
      segment(0, length, 6.6, InkPen.ink);
      if (length > 20) segment(0, length - 14, 2.4, AppColors.card);
      segment(length - 14, length - 1, 3.4, AppColors.card);
      segment(length - 1, length, 3.4, AppColors.accent);
    });
  }

  void _drawFace(InkPen pen, Face face) {
    final center = Offset(pose.facing * 6, 0) + face.look;
    if (face.blush > 0) {
      for (final side in const [-1.0, 1.0]) {
        pen.oval(
          center + Offset(side * 11, 5),
          4,
          2.6,
          color: null,
          fill: AppColors.accentDeep.withValues(alpha: 0.4 * face.blush),
        );
      }
    }
    for (final side in const [-1.0, 1.0]) {
      final eye = center + Offset(side * 5, -3);
      if (face.happyEyes) {
        pen.stroke([
          eye + const Offset(-3.2, 1.5),
          eye + const Offset(0, -2),
          eye + const Offset(3.2, 1.5),
        ], width: 2.4);
      } else if (face.eyesOpen < 0.15) {
        pen.stroke([
          eye + const Offset(-3, 1),
          eye + const Offset(3, 1),
        ], width: 2.4);
      } else {
        pen.oval(eye, 2.5, 4.4 * face.eyesOpen, color: null, fill: InkPen.ink);
        // A lid line makes half-shut eyes read as bored, not small.
        if (face.eyesOpen < 0.7) {
          final lid = eye - Offset(0, 4.4 * face.eyesOpen);
          pen.stroke([
            lid - const Offset(4, 0),
            lid + const Offset(4, 0),
          ], width: 2.2);
        }
      }
      final brow = eye - Offset(0, 9 + face.browRaise);
      final tilt = face.browTilt * 3.2;
      pen.stroke([
        brow + Offset(side * 4.5, -tilt),
        brow + Offset(-side * 3.5, tilt),
      ], width: 2.6);
    }
    _drawMouth(
      pen,
      center + const Offset(0, 8.5),
      face.talk > 0.5 ? Mouth.oh : face.mouth,
    );
  }

  void _drawMouth(InkPen pen, Offset c, Mouth mouth) {
    switch (mouth) {
      case Mouth.flat:
        pen.stroke([
          c - const Offset(5, 0),
          c + const Offset(5, -0.5),
        ], width: 2.6);
      case Mouth.smile:
        pen.stroke([
          c + const Offset(-5.5, -1.5),
          c + const Offset(0, 2),
          c + const Offset(5.5, -1.5),
        ], width: 2.6);
      case Mouth.frown:
        pen.stroke([
          c + const Offset(-5.5, 2.5),
          c + const Offset(0, -1),
          c + const Offset(5.5, 2.5),
        ], width: 2.6);
      case Mouth.grin:
        pen.polygon(
          [
            c + const Offset(-8, -3),
            c + const Offset(8, -3),
            c + const Offset(5, 4),
            c + const Offset(0, 6.5),
            c + const Offset(-5, 4),
          ],
          width: 2.4,
          fill: AppColors.accentDeep,
        );
      case Mouth.gritted:
        pen.polygon(
          [
            c + const Offset(-7, -1.5),
            c + const Offset(7, -1.5),
            c + const Offset(8, 4.5),
            c + const Offset(-8, 4.5),
          ],
          width: 2.4,
          fill: AppColors.card,
        );
        for (final x in const [-3.0, 0.0, 3.0]) {
          pen.stroke([c + Offset(x, -1), c + Offset(x, 4)], width: 1.4);
        }
      case Mouth.oh:
        pen.oval(c + const Offset(0, 1), 3, 4, fill: InkPen.ink, width: 1.5);
    }
  }
}
