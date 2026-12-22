import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/constants/personality.dart';
import 'package:mobile/features/home/widgets/animated_mascot.dart';
import 'package:mobile/features/home/widgets/persona_acts.dart';
import 'package:mobile/features/home/widgets/speech_bubble.dart';
import 'package:mobile/features/home/widgets/stick_figure.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/state/mascot_copy.dart';

void main() {
  Widget wrap(Widget child, {bool disableAnimations = false}) {
    return MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Localizations(
        locale: const Locale('en'),
        delegates: AppLocalizations.localizationsDelegates,
        child: Center(child: child),
      ),
    );
  }

  Future<Uint8List> render(Personality personality, double progress) async {
    final recorder = ui.PictureRecorder();
    PersonaPainter(
      personality: personality,
      scene: AlwaysStoppedAnimation(progress),
      reaction: const AlwaysStoppedAnimation(0),
      reply: const AlwaysStoppedAnimation(1),
      bubbles: [
        for (final _ in PersonaAct.of(personality).cues)
          SpeechBubble(
            'Hello.',
            style: const TextStyle(fontSize: 16),
            textScaler: TextScaler.noScaling,
            maxWidth: 240,
          ),
      ],
      stageHeight: 290,
    ).paint(Canvas(recorder), const Size(400, 400));
    final image = await recorder.endRecording().toImage(400, 400);
    return (await image.toByteData())!.buffer.asUint8List();
  }

  int changedPixels(Uint8List a, Uint8List b) {
    var changed = 0;
    for (var i = 0; i < a.length; i += 4) {
      if ((a[i] - b[i]).abs() > 60) changed++;
    }
    return changed;
  }

  testWidgets('plays a full loop for every personality without throwing', (
    tester,
  ) async {
    for (final personality in Personality.values) {
      await tester.pumpWidget(
        wrap(AnimatedMascot(
            personality: personality,
            count: 3,
            line: 'Hello.',
            stageHeight: 290,
          )),
      );
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('every loop ends where it began', (tester) async {
    await tester.runAsync(() async {
      for (final personality in Personality.values) {
        final first = await render(personality, 0);
        final last = await render(personality, 0.9999);
        final middle = await render(personality, 0.45);
        // The ink wobble moves edge pixels on every redraw, so compare with how
        // different a mid-scene frame is instead of expecting equality.
        expect(
          changedPixels(first, last) * 3,
          lessThan(changedPixels(first, middle)),
          reason: '$personality jumps at the seam',
        );
      }
    });
  });

  test('every cue has a line and fits inside the loop', () {
    for (final personality in Personality.values) {
      final act = PersonaAct.of(personality);
      expect(act.cues.length, 1 + MascotCopy.sceneLines(personality).length);
      var last = 0.0;
      for (final (from, to) in act.cues) {
        expect(from, greaterThanOrEqualTo(last));
        expect(to - from, greaterThan(1.5));
        last = to;
      }
      expect(last, lessThan(act.seconds));
    }
  });

  testWidgets('nobody smokes on Apple devices', (tester) async {
    await tester.runAsync(() async {
      for (final personality in Personality.values) {
        final android = await render(personality, 0.75);
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        expect(castSmokes, isFalse);
        final ios = await render(personality, 0.75);
        debugDefaultTargetPlatformOverride = null;
        expect(castSmokes, isTrue);
        expect(listEquals(android, ios), isFalse, reason: '$personality');
      }
    });
  });

  test('Blaze never smokes while running or jumping', () {
    final act = PersonaAct.of(Personality.excited);
    for (var t = 3.5; t < 10.3; t += 0.05) {
      expect(act.smoking(t), 0, reason: 'at $t');
    }
  });

  testWidgets('the health warning goes wherever a persona does', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const AnimatedMascot(
          personality: Personality.excited,
          count: 0,
          line: 'Hello.',
          stageHeight: 290,
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Smoking is injurious to health.'), findsOneWidget);
  });

  test('a planted foot does not slide', () {
    // Body moves forward by d, so the foot must move back by d relative to it.
    for (var d = 0.0; d < 29; d += 1) {
      final foot = gait(d, cycle: 60, lift: 10);
      expect(foot.dy, 0);
      expect(foot.dx + d, closeTo(15, 1e-9));
    }
  });

  testWidgets('holds static (settles) under reduce-motion', (tester) async {
    await tester.pumpWidget(
      wrap(
        const AnimatedMascot(
          personality: Personality.irritable,
          count: 0,
          line: 'Hello.',
          stageHeight: 290,
        ),
        disableAnimations: true,
      ),
    );
    // With no repeating controller there are no pending timers, so this
    // completes instead of timing out.
    await tester.pumpAndSettle();
    expect(find.byType(AnimatedMascot), findsOneWidget);
  });

  testWidgets('reacts to a count increase without throwing', (tester) async {
    for (final personality in Personality.values) {
      // 9 → 10 also crosses into the busy-day tempo.
      for (final count in const [9, 10]) {
        await tester.pumpWidget(
          wrap(AnimatedMascot(
              personality: personality,
              count: count,
              line: 'Hello.',
              stageHeight: 290,
            )),
        );
      }
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 260));
      expect(tester.takeException(), isNull);
    }
  });
}
