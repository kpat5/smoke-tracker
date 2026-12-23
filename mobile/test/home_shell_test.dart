import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/data/app_database.dart';
import 'package:mobile/features/home/widgets/persona_acts.dart';
import 'package:mobile/features/shell/home_shell.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/state/providers.dart';

void main() {
  testWidgets('the bottom bar carries on the ground colour except on Stats', (
    tester,
  ) async {
    final db = AppDatabase(executor: NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: HomeShell(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    Color? barColor() =>
        tester
            .widget<BottomNavigationBar>(find.byType(BottomNavigationBar))
            .backgroundColor;
    final profile = await db.getProfile();
    final ground = PersonaAct.of(profile.personality).floorColor;
    expect(barColor(), ground);

    for (final (tab, color) in [
      ('Entries', ground),
      ('Stats', null),
      ('Settings', ground),
    ]) {
      await tester.tap(find.text(tab));
      await tester.pump();
      expect(barColor(), color, reason: tab);
    }
  });
}
