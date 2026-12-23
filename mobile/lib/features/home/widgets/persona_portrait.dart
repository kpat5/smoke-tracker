import 'package:flutter/material.dart';

import '../../../core/constants/personality.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import 'ink_pen.dart';
import 'persona_acts.dart';
import 'speech_bubble.dart';

/// Draws [act]'s head at [scale], with its middle at [head].
void _drawHead(Canvas canvas, PersonaAct act, Offset head, double scale) {
  canvas.save();
  canvas.translate(head.dx, head.dy);
  canvas.scale(scale);
  act.paintHead(InkPen(canvas, 0));
  canvas.restore();
}

/// A persona's face in an inked circle.
class PersonaPortrait extends StatelessWidget {
  const PersonaPortrait({
    super.key,
    required this.personality,
    this.selected = false,
  });

  final Personality personality;
  final bool selected;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(painter: _PortraitPainter(personality, selected)),
  );
}

class _PortraitPainter extends CustomPainter {
  const _PortraitPainter(this.personality, this.selected);

  final Personality personality;
  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final act = PersonaAct.of(personality);
    final center = size.center(Offset.zero);
    final radius = size.width / 2 - 3;
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    );
    canvas.drawColor(act.skyColor, BlendMode.src);
    _drawHead(canvas, act, center + Offset(0, radius * 0.35), radius / 38);
    canvas.restore();
    InkPen(canvas, 0).oval(center, radius, radius, width: selected ? 4.5 : 2);
  }

  @override
  bool shouldRepaint(_PortraitPainter old) =>
      old.personality != personality || old.selected != selected;
}

/// A persona popping up from behind the ground to say [line], once, when first
/// shown. The health warning is on the ground, as in their full scene.
class PeekingPersona extends StatelessWidget {
  const PeekingPersona({
    super.key,
    required this.personality,
    required this.line,
  });

  final Personality personality;
  final String line;

  static const double _skyHeight = 184;

  @override
  Widget build(BuildContext context) {
    final act = PersonaAct.of(personality);
    final text = Theme.of(context).textTheme;
    final textScaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: 1.3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: line,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(personality),
            tween: Tween(begin: 0, end: 1),
            duration:
                MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 900),
            builder:
                (context, shown, _) => CustomPaint(
                  size: const Size.fromHeight(_skyHeight),
                  painter: _PeekPainter(
                    act,
                    line,
                    text.titleMedium!.copyWith(height: 1.2),
                    textScaler,
                    shown,
                  ),
                ),
          ),
        ),
        ColoredBox(
          color: act.floorColor,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                AppLocalizations.of(context).healthWarning,
                style: text.bodyMedium,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PeekPainter extends CustomPainter {
  const _PeekPainter(
    this.act,
    this.line,
    this.style,
    this.textScaler,
    this.shown,
  );

  final PersonaAct act;
  final String line;
  final TextStyle style;
  final TextScaler textScaler;

  /// Up from the ground in the first part of 0..1, talking by the end of it.
  final double shown;

  static const double _scale = 1.5;

  @override
  void paint(Canvas canvas, Size size) {
    final rise = Curves.easeOutBack.transform(span(shown, 0, 0.6));
    final head = Offset(size.width / 2, size.height - 31 + (1 - rise) * 110);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawColor(act.skyColor, BlendMode.src);
    _drawHead(canvas, act, head, _scale);
    canvas.restore();

    final pen = InkPen(canvas, 0);
    pen.stroke([
      for (var i = 0; i <= 6; i++) Offset(size.width * i / 6, size.height),
    ]);
    // Holding on to the edge.
    for (final side in const [-1.0, 1.0]) {
      pen.oval(
        Offset(head.dx + side * 56, size.height),
        9 * span(shown, 0, 0.3),
        8 * span(shown, 0, 0.3),
        fill: AppColors.card,
      );
    }
    final bubble = SpeechBubble(
      line,
      style: style,
      textScaler: textScaler,
      maxWidth: size.width * 0.8,
    );
    bubble.paint(
      canvas,
      0,
      head - Offset(0, act.headroom * _scale),
      Offset.zero & size,
      Curves.easeOutCubic.transform(span(shown, 0.6, 1)),
    );
    bubble.dispose();
  }

  @override
  bool shouldRepaint(_PeekPainter old) =>
      old.shown != shown ||
      old.act != act ||
      old.line != line ||
      old.style != style ||
      old.textScaler != textScaler;
}
