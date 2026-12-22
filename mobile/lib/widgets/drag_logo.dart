import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../features/home/widgets/ink_pen.dart';
import '../l10n/app_localizations.dart';

/// Off on Apple devices: App Store guideline 1.4.3 bans apps that encourage
/// tobacco use.
bool get _smokes =>
    defaultTargetPlatform != TargetPlatform.iOS &&
    defaultTargetPlatform != TargetPlatform.macOS;

/// The app's name, inked in the same line as the personas, with smoke
/// curling off the tail of the "g". The smoke drifts, or holds still under
/// reduce-motion. Smoke only: nothing here may look like a cigarette, because
/// Google Play bans featuring tobacco products.
///
/// The app icons use the same letters: `tool/render_icons.dart` makes them.
class DragLogo extends StatefulWidget {
  const DragLogo({super.key, required this.height});

  /// Height of the whole logo, including the air the smoke rises through.
  final double height;

  @override
  State<DragLogo> createState() => _DragLogoState();
}

class _DragLogoState extends State<DragLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_smokes && !MediaQuery.disableAnimationsOf(context)) {
      _drift.repeat();
    } else {
      _drift.reset();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).appTitle,
      header: true,
      child: RepaintBoundary(
        child: CustomPaint(
          size: DragLogoPainter.bounds.size *
              (widget.height / DragLogoPainter.bounds.height),
          painter: DragLogoPainter(drift: _drift, smokes: _smokes),
        ),
      ),
    );
  }
}

/// Paints the logo to fill its canvas, which should have the shape of [bounds].
class DragLogoPainter extends CustomPainter {
  DragLogoPainter({required this.drift, required this.smokes})
    : super(repaint: drift);

  /// Progress through one loop of the smoke, 0..1.
  final Animation<double> drift;

  final bool smokes;

  /// The space the logo is drawn in. The letters stand on y = 0.
  static const Rect bounds = Rect.fromLTRB(0, -146, 254, 42);

  /// The part of [bounds] the letters fill.
  static const Rect letterBounds = Rect.fromLTRB(3.5, -72.5, 246.5, 38);

  static const double _weight = 13;

  /// Where the tail of the "g" ends.
  static const Offset _tip = Offset(240, -10);

  static final Path _letters =
      Path()
        // D
        ..moveTo(10, -66)
        ..lineTo(10, 0)
        ..lineTo(24, 0)
        ..cubicTo(48, 0, 62, -13, 62, -33)
        ..cubicTo(62, -53, 48, -66, 24, -66)
        ..close()
        // r
        ..moveTo(84, -42)
        ..lineTo(84, 0)
        ..moveTo(84, -20)
        ..cubicTo(84, -34, 92, -42, 104, -41)
        // a
        ..addOval(const Rect.fromLTRB(116, -42, 153, 0))
        ..moveTo(153, -41)
        ..lineTo(153, 0)
        // g, whose tail loops back under itself and out to the right
        ..addOval(const Rect.fromLTRB(173, -42, 210, 0))
        ..moveTo(210, -41)
        ..lineTo(210, 12)
        ..cubicTo(210, 40, 170, 40, 170, 25)
        ..cubicTo(170, 10, 216, 18, _tip.dx, _tip.dy);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / bounds.width, size.height / bounds.height);
    canvas.translate(-bounds.left, -bounds.top);
    final pen = InkPen(canvas, 0);
    if (smokes) _smoke(pen);
    pen.shape(_letters, width: _weight);
    canvas.restore();
  }

  void _smoke(InkPen pen) {
    const points = 30, rise = 134.0;
    for (final (phase, width) in const [(0.0, 1.0), (0.35, 0.6)]) {
      final trail = <Offset>[];
      final halves = <double>[];
      for (var i = 0; i < points; i++) {
        final k = i / (points - 1);
        final curl = math.sin(2 * math.pi * (1.2 * k - drift.value + phase));
        trail.add(_tip + Offset(17 * curl * math.sqrt(k) - 58 * k * k, -rise * k));
        halves.add((3 + 15 * k * (1.5 - k)) * width);
      }
      pen.ribbon(trail, halves, solid: 0.45);
    }
  }

  @override
  bool shouldRepaint(DragLogoPainter old) => old.smokes != smokes;
}
