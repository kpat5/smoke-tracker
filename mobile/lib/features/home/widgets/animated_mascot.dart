import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constants/personality.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/app_localizations.dart';
import '../../../state/mascot_copy.dart';
import 'ink_pen.dart';
import 'persona_acts.dart';
import 'speech_bubble.dart';

/// The Smoke Tracker personas: hand-inked stick figures who each play out a
/// looping scene across the full width they are given. Drawn entirely in
/// Flutter (no art asset). They talk in speech bubbles as they go, and logging a
/// cigarette makes them jump and say [line] on the spot.
///
/// A health warning is written on the floor, so it goes wherever they do.
///
/// Fills its parent. The stage takes the bottom [stageHeight]; anything above it
/// is open sky for speech.
class AnimatedMascot extends StatefulWidget {
  const AnimatedMascot({
    super.key,
    required this.personality,
    required this.count,
    required this.line,
    required this.stageHeight,
  });

  final Personality personality;

  /// What they have to say about today.
  final String line;

  /// From [heightFor].
  final double stageHeight;

  /// Today's log count. Sets the tempo, and an increase triggers the reaction.
  final int count;

  static const double _maxHeight = 380;
  static const double _maxScreenShare = 0.4;

  /// Stage height for a [screen] of this size. Tablets and landscape phones get
  /// more floor rather than a giant who pushes the log button off screen.
  static double heightFor(Size screen) => [
    screen.width * PersonaPainter.height / PersonaPainter.width,
    screen.height * _maxScreenShare,
    _maxHeight,
  ].reduce(math.min);

  @override
  State<AnimatedMascot> createState() => _AnimatedMascotState();
}

class _AnimatedMascotState extends State<AnimatedMascot>
    with TickerProviderStateMixin {
  static const Duration _reactionDuration = Duration(milliseconds: 620);
  static const Duration _replyDuration = Duration(milliseconds: 3600);
  static const double _maxTextScale = 1.6;

  late final AnimationController _scene = AnimationController(vsync: this);
  late final AnimationController _reaction = AnimationController(
    vsync: this,
    duration: _reactionDuration,
  );
  /// Saying [AnimatedMascot.line] straight after a log.
  late final AnimationController _reply = AnimationController(
    vsync: this,
    duration: _replyDuration,
    value: 1,
  );
  bool _reduceMotion = false;
  List<SpeechBubble> _bubbles = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    _play();
  }

  @override
  void didUpdateWidget(AnimatedMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.personality != oldWidget.personality) {
      _scene.value = 0;
      _play();
    } else if (MascotCopy.scenarioFor(widget.count) !=
        MascotCopy.scenarioFor(oldWidget.count)) {
      _play();
    }
    if (!_reduceMotion && widget.count > oldWidget.count) {
      _reaction.forward(from: 0);
      _reply.forward(from: 0);
    } else if (!_reduceMotion &&
        widget.count == oldWidget.count &&
        widget.personality == oldWidget.personality &&
        widget.line != oldWidget.line) {
      // Settings changed how they talk, so let's hear it.
      _reply.forward(from: 0);
    }
  }

  /// Loops the scene from wherever it is, quicker the busier today has been.
  /// Reduce-motion holds one telling moment instead.
  void _play() {
    final act = PersonaAct.of(widget.personality);
    if (_reduceMotion) {
      _scene.value = act.stillAt / act.seconds;
      return;
    }
    final tempo = switch (MascotCopy.scenarioFor(widget.count)) {
      MascotScenario.zeroToday => 0.85,
      MascotScenario.someToday => 1.0,
      MascotScenario.manyToday => 1.2,
    };
    _scene.repeat(
      period: Duration(milliseconds: (act.seconds * 1000 / tempo).round()),
    );
  }

  @override
  void dispose() {
    _scene.dispose();
    _reaction.dispose();
    _reply.dispose();
    _clearBubbles();
    super.dispose();
  }

  void _clearBubbles() {
    for (final bubble in _bubbles) {
      bubble.dispose();
    }
  }

  void _layOutBubbles(double width) {
    _clearBubbles();
    final style =
        Theme.of(context).textTheme.titleMedium!.copyWith(height: 1.2);
    final textScaler = MediaQuery.textScalerOf(
      context,
    ).clamp(maxScaleFactor: _maxTextScale);
    _bubbles = [
      for (final line in [
        widget.line,
        ...MascotCopy.sceneLines(widget.personality),
      ])
        SpeechBubble(
          line,
          style: style,
          textScaler: textScaler,
          maxWidth: math.min(width * 0.8, 300),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    // The drawing is silent to screen readers, so hand them today's line.
    return Semantics(
      label: widget.line,
      child: RepaintBoundary(
        child: LayoutBuilder(
          builder: (context, constraints) {
            _layOutBubbles(constraints.maxWidth);
            return CustomPaint(
              size: Size.infinite,
              painter: PersonaPainter(
                personality: widget.personality,
                scene: _scene,
                reaction: _reaction,
                reply: _reply,
                bubbles: _bubbles,
                holdFirstLine: _reduceMotion,
                stageHeight: widget.stageHeight,
              ),
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  // One line at any text size, to stay clear of their feet.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      AppLocalizations.of(context).healthWarning,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Paints one persona's stage: backdrop, floor, and their act at the current
/// moment of [scene].
class PersonaPainter extends CustomPainter {
  PersonaPainter({
    required this.personality,
    required this.scene,
    required this.reaction,
    required this.reply,
    required this.bubbles,
    required this.stageHeight,
    this.holdFirstLine = false,
  }) : super(repaint: Listenable.merge([scene, reaction, reply]));

  final Personality personality;

  /// Progress through the act, 0..1.
  final Animation<double> scene;

  /// Progress through the jump after a new log, 0..1.
  final Animation<double> reaction;

  /// Progress through the spoken reply to a new log, 0..1. Finished at rest.
  final Animation<double> reply;

  /// One for each of the act's cues: today's line, then the scene's own.
  final List<SpeechBubble> bubbles;

  /// Keeps today's line up the whole time, for a scene that isn't moving.
  final bool holdFirstLine;

  /// How much of the canvas, from the bottom, the act plays out on.
  final double stageHeight;

  /// Nominal stage size in stage units. [stageHeight] always maps to [height];
  /// a wider canvas simply gives the act more floor.
  static const double width = 400;
  static const double height = 290;
  static const double _floorY = 246;

  /// How many times a second the ink lines are "redrawn".
  static const double _boilRate = 7;

  @override
  void paint(Canvas canvas, Size size) {
    final act = PersonaAct.of(personality);
    final scale = stageHeight / height;
    final halfWidth = size.width / scale / 2;
    final t = (scene.value % 1.0) * act.seconds;

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.drawColor(act.skyColor, BlendMode.src);
    canvas.translate(0, size.height - stageHeight);
    canvas.scale(scale);
    canvas.translate(halfWidth, _floorY);

    final pen = InkPen(canvas, (t * _boilRate).floor());
    canvas.drawRect(
      Rect.fromLTRB(-halfWidth, 0, halfWidth, height - _floorY),
      Paint()..color = act.floorColor,
    );
    pen.stroke([
      for (var i = 0; i <= 6; i++) Offset(halfWidth * (i / 3 - 1), 0),
    ]);
    final pop = math.sin(reaction.value * math.pi);
    final (line, grow) = _speech(act, t);
    final talk = grow == 1 && !holdFirstLine ? math.sin(t * 19).abs() : 0.0;
    final head = act.paint(pen, t, halfWidth, pop, talk);
    canvas.restore();

    if (grow == 0) return;
    // Text is laid out in screen pixels, so it stays readable on small stages.
    final mouth = Offset(
      (head.dx + halfWidth) * scale,
      size.height - stageHeight + (head.dy - act.headroom + _floorY) * scale,
    );
    bubbles[line].paint(canvas, pen.boil, mouth, Offset.zero & size, grow);
  }

  /// Which bubble is up at [t], and how far it has popped out.
  (int, double) _speech(PersonaAct act, double t) {
    if (holdFirstLine) return (0, 1);
    final r = reply.value;
    if (r < _replyShare) {
      return (0, during(r, 0, 0.05, _replyShare - 0.05, _replyShare));
    }
    for (final (i, (from, to)) in act.cues.indexed) {
      if (t >= from && t < to) {
        // Coming back from a reply mid-line, pop in afresh.
        final fresh = r < 1 ? span(r, _replyShare, 1) : 1.0;
        return (i, during(t, from, from + 0.18, to - 0.14, to) * fresh);
      }
    }
    return (0, 0);
  }

  /// The rest of [reply] brings back whatever the scene was saying.
  static const double _replyShare = 0.95;

  @override
  bool shouldRepaint(PersonaPainter old) =>
      old.personality != personality ||
      old.stageHeight != stageHeight ||
      old.holdFirstLine != holdFirstLine ||
      old.bubbles != bubbles;
}
