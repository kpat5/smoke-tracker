import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/widgets/drag_logo.dart';

void main() {
  Widget app({bool disableAnimations = false}) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: const Center(child: DragLogo(height: 76)),
    ),
  );

  bool smokes(WidgetTester tester) =>
      tester
          .widgetList<CustomPaint>(find.byType(CustomPaint))
          .map((paint) => paint.painter)
          .whereType<DragLogoPainter>()
          .single
          .smokes;

  testWidgets('reads as the app name and holds still under reduce-motion', (
    tester,
  ) async {
    await tester.pumpWidget(app(disableAnimations: true));
    // Would time out if the smoke were still drifting.
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Drag'), findsOneWidget);
    expect(smokes(tester), isTrue);
  });

  testWidgets('does not smoke on Apple devices', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(smokes(tester), isFalse);
    debugDefaultTargetPlatformOverride = null;
  });
}
