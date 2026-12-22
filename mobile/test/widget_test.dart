import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/data/app_database.dart';
import 'package:mobile/features/home/widgets/persona_acts.dart';
import 'package:mobile/state/providers.dart';

void main() {
  testWidgets('tapping "I just smoked" increments today\'s count', (
    tester,
  ) async {
    final db = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const SmokeTrackerApp(),
      ),
    );
    // The mascot idles forever, so pumpAndSettle would hang — advance with
    // fixed pumps instead to let the database resolve.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // A new install starts at zero.
    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.text('I just smoked'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // One more log ⇒ today's count becomes 1.
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('the bottom bar carries on the ground colour on Home only', (
    tester,
  ) async {
    final db = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const SmokeTrackerApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    Color? barColor() =>
        tester
            .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
            .backgroundColor;
    final profile = await db.getProfile();
    expect(barColor(), PersonaAct.of(profile.personality).floorColor);

    await tester.tap(find.text('Stats'));
    await tester.pump();
    expect(barColor(), isNull);
  });
}
