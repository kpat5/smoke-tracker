import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/core/constants/personality.dart';
import 'package:mobile/core/constants/roast_intensity.dart';
import 'package:mobile/core/constants/trigger_tag.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/data/app_database.dart';
import 'package:mobile/features/entries/entries_screen.dart';
import 'package:mobile/features/home/widgets/animated_mascot.dart';
import 'package:mobile/features/home/widgets/tally_marks.dart';
import 'package:mobile/features/settings/settings_screen.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/models/log_entry.dart';
import 'package:mobile/state/providers.dart';

void main() {
  late AppDatabase db;

  Future<void> settle(WidgetTester tester) async {
    // The personas never stop moving, so pumpAndSettle would hang.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  Future<void> open(WidgetTester tester, String tab) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const SmokeTrackerApp(),
      ),
    );
    await settle(tester);
    await tester.tap(find.text(tab));
    await settle(tester);
  }

  Future<void> log(int daysAgo, String symbol, {String? note}) {
    final now = DateTime.now();
    return db.addLog(
      LogEntry(
        logId: '$daysAgo$symbol',
        userId: 'mock-user',
        occurredAt: DateTime(now.year, now.month, now.day - daysAgo),
        loggedAt: now,
        costSnapshot: 15,
        currencySnapshot: symbol,
        triggerTag: TriggerTag.coffee,
        note: note,
      ),
    );
  }

  setUp(() async {
    db = AppDatabase(executor: NativeDatabase.memory());
    await db.saveProfile((await db.getProfile()).copyWith(onboarded: true));
  });
  tearDown(() => db.close());

  testWidgets('Entries groups by day, with a tally and spend for each', (
    tester,
  ) async {
    await log(0, '₹', note: 'Long call');
    await log(0, r'$');
    await log(1, '₹');
    await open(tester, 'Entries');

    expect(find.text('Coffee · Long call'), findsOneWidget);
    // Entries logged at the same moment can come back in either order.
    expect(find.textContaining(' + '), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(
      tester.widgetList<TallyMarks>(find.byType(TallyMarks)).map((t) => t.count),
      [2, 1],
    );

    await tester.tap(find.text('Coffee · Long call'));
    await settle(tester);
    expect(find.text('Edit entry'), findsOneWidget);
  });

  testWidgets('Settings picks change the persona on the spot', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, 'Settings');
    final before = tester.widget<AnimatedMascot>(find.byType(AnimatedMascot));

    await tester.tap(find.text('Mild'));
    await settle(tester);
    await tester.tap(find.text('Winston'));
    await settle(tester);

    final profile = await db.getProfile();
    expect(profile.roastIntensity, RoastIntensity.mild);
    expect(profile.personality, Personality.gentleman);
    final after = tester.widget<AnimatedMascot>(find.byType(AnimatedMascot));
    expect(after.personality, Personality.gentleman);
    expect(after.line, isNot(before.line));
  });

  testWidgets('both fit a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (var day = 0; day < 4; day++) {
      await log(day, '₹');
      await log(day, r'$');
    }
    for (final screen in const [EntriesScreen(), SettingsScreen()]) {
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: screen,
          ),
        ),
      );
      await settle(tester);
      for (var i = 0; i < 4; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -400));
        await settle(tester);
      }
      expect(tester.takeException(), isNull);
    }
  });
}
