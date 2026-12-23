import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'ink_pen.dart';

/// One line a persona says, laid out once and drawn as an inked bubble whose
/// tail follows the speaker.
class SpeechBubble {
  SpeechBubble(
    String line, {
    required TextStyle style,
    required TextScaler textScaler,
    required double maxWidth,
  }) : _text = TextPainter(
         text: TextSpan(text: line, style: style),
         textAlign: TextAlign.center,
         textDirection: TextDirection.ltr,
         textScaler: textScaler,
         textWidthBasis: TextWidthBasis.longestLine,
       )..layout(maxWidth: maxWidth - _padX * 2);

  static const double _padX = 14;
  static const double _padY = 9;
  static const double _tail = 13;
  static const double _margin = 8;

  final TextPainter _text;

  /// Draws the bubble in screen pixels with its tail at [tip], inside
  /// [bounds]. [grow] goes 0 → 1 as it pops out of the speaker.
  void paint(Canvas canvas, int boil, Offset tip, Rect bounds, double grow) {
    if (grow <= 0) return;
    final width = _text.width + _padX * 2;
    final height = _text.height + _padY * 2;
    final left = _clamp(
      tip.dx - width / 2,
      bounds.left + _margin,
      bounds.right - _margin - width,
    );
    final top = math.max(bounds.top, tip.dy - _tail - height);
    final box = Rect.fromLTWH(left, top, width, height);
    // The tail leaves the flat part of the bubble's edge, even when the speaker
    // is right at the side of the screen.
    final root = _clamp(tip.dx, box.left + 26, box.right - 26);
    final point = Offset(
      _clamp(tip.dx, bounds.left + _margin, bounds.right - _margin),
      box.bottom + _tail,
    );

    canvas.save();
    canvas.translate(point.dx, point.dy);
    canvas.scale(grow);
    canvas.translate(-point.dx, -point.dy);
    InkPen(canvas, boil).shape(
      Path.combine(
        PathOperation.union,
        Path()
          ..addRRect(RRect.fromRectAndRadius(box, const Radius.circular(18))),
        Path()..addPolygon([
          Offset(root - 8, box.bottom - 2),
          point,
          Offset(root + 8, box.bottom - 2),
        ], true),
      ),
      width: 2.6,
      fill: AppColors.card,
    );
    _text.paint(canvas, box.topLeft + const Offset(_padX, _padY));
    canvas.restore();
  }

  void dispose() => _text.dispose();

  static double _clamp(double v, double low, double high) =>
      math.max(low, math.min(v, high));
}
