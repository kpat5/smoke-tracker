import 'package:flutter/material.dart';

import 'ink_pen.dart';

/// Today's count as hand-inked tally marks, in bundles of five. A new mark
/// draws itself in; an undone one is taken back.
class TallyMarks extends StatelessWidget {
  const TallyMarks({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: count.toDouble()),
      duration:
          MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder:
          (context, drawn, _) => CustomPaint(
            size: const Size(double.infinity, 40),
            painter: _TallyPainter(drawn),
          ),
    );
  }
}

class _TallyPainter extends CustomPainter {
  const _TallyPainter(this.drawn);

  /// Marks on the page; the fraction is how much of the newest one is drawn.
  final double drawn;

  static const double _gap = 9;
  static const double _bundle = _gap * 4 + 12;

  @override
  void paint(Canvas canvas, Size size) {
    // Shrink rather than wrap once a busy day outgrows the row.
    final needed = (drawn / 5).ceil() * _bundle;
    if (needed > size.width) {
      canvas.translate(0, size.height * (1 - size.width / needed));
      canvas.scale(size.width / needed);
    }
    final pen = InkPen(canvas, 0);
    for (var i = 0; i < drawn; i++) {
      final left = (i ~/ 5) * _bundle + 3;
      final x = left + (i % 5) * _gap;
      final (from, to) =
          i % 5 == 4
              ? (
                Offset(left - 4, size.height - 11),
                Offset(left + _gap * 3 + 5, 10),
              )
              : (Offset(x + 1.5, 4), Offset(x, size.height - 4));
      final end = Offset.lerp(from, to, (drawn - i).clamp(0.0, 1.0))!;
      pen.stroke([from, Offset.lerp(from, end, 0.5)!, end]);
    }
  }

  @override
  bool shouldRepaint(_TallyPainter old) => old.drawn != drawn;
}
