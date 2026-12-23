import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/core/constants/currency.dart';
import 'package:mobile/data/app_database.dart';
import 'package:mobile/features/home/home_screen.dart';
import 'package:mobile/l10n/app_localizations.dart';
import 'package:mobile/models/log_entry.dart';
import 'package:mobile/state/providers.dart';

void main() {
  test('symbols and codes tell every currency apart', () {
    final all = Currency.values;
    expect(all.map((c) => c.symbol).toSet(), hasLength(all.length));
    expect(all.map((c) => c.code).toSet(), hasLength(all.length));
    expect(all.map((c) => c.code), everyElement(matches(r'^[A-Z]{3}$')));
    for (final c in all) {
      expect(Currency.fromCode(c.code), c);
    }
  });

  group('price on Home', () {
    late AppDatabase db;

    // The mascot idles forever, so pumpAndSettle would hang.
    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
    }

    Future<void> open(
      WidgetTester tester, {
      Widget app = const SmokeTrackerApp(),
    }) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      db = AppDatabase(executor: NativeDatabase.memory());
      addTearDown(db.close);
      await db.saveProfile((await db.getProfile()).copyWith(onboarded: true));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: app,
        ),
      );
      await settle(tester);
    }

    Future<void> tap(WidgetTester tester, Finder finder) async {
      // Lay out first, in case the screen was just resized.
      await tester.pump();
      await tester.ensureVisible(finder);
      await tester.pump();
      await tester.tap(finder);
      await settle(tester);
    }

    testWidgets('stays as set after logging', (tester) async {
      await open(tester);
      await tap(tester, find.text('₹15 per cigarette'));
      await tester.enterText(find.byType(TextField), '18');
      await tap(tester, find.text('Save'));
      expect(find.text('₹18 per cigarette'), findsOneWidget);

      await tap(tester, find.text('I just smoked'));
      await tap(tester, find.text('I just smoked'));
      expect(find.text('₹18 per cigarette'), findsOneWidget);
      expect((await db.allLogs()).map((e) => e.costSnapshot), [18, 18]);
      expect((await db.getProfile()).packPrice, 360);
    });

    testWidgets('changes currency for new logs only', (tester) async {
      await open(tester);
      await tap(tester, find.text('I just smoked'));

      await tap(tester, find.text('₹15 per cigarette'));
      await tap(tester, find.text('₹'));
      await tap(tester, find.text('US dollar'));
      await tester.enterText(find.byType(TextField), '0.65');
      await tap(tester, find.text('Save'));
      expect(find.text(r'$0.65 per cigarette'), findsOneWidget);
      expect(find.text('₹15'), findsOneWidget);

      await tap(tester, find.text('I just smoked'));
      expect(find.text(r'$0.65 + ₹15'), findsOneWidget);
      expect(spendByCurrency(await db.allLogs()), {'₹': 15, r'$': 0.65});
      final profile = await db.getProfile();
      expect((profile.currencyCode, profile.currencySymbol), ('USD', r'$'));
    });

    testWidgets('mixed currencies fit a small screen with large text', (
      tester,
    ) async {
      await open(
        tester,
        app: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: HomeScreen(),
        ),
      );
      final now = DateTime.now();
      for (var i = 0; i < 12; i++) {
        await db.addLog(
          LogEntry(
            logId: '$i',
            userId: 'me',
            occurredAt: now,
            loggedAt: now,
            costSnapshot: 15.25,
            currencySnapshot: i.isEven ? '₹' : r'A$',
          ),
        );
      }
      tester.view.physicalSize = const Size(960, 1704);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tap(tester, find.text('I just smoked'));
      expect(find.text('13'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('cancelling changes nothing', (tester) async {
      await open(tester);
      await tap(tester, find.text('₹15 per cigarette'));
      await tap(tester, find.text('₹'));
      await tap(tester, find.text('Euro'));
      await tap(tester, find.text('Cancel'));
      expect(find.text('₹15 per cigarette'), findsOneWidget);
    });

    testWidgets('currency can be changed in Settings', (tester) async {
      await open(tester);
      await tap(tester, find.text('Settings'));
      await tap(tester, find.text('Indian rupee'));
      await tap(tester, find.text('Euro'));
      expect(find.text('€300'), findsOneWidget);
      await tap(tester, find.text('Home'));
      expect(find.text('€15 per cigarette'), findsOneWidget);
    });

    testWidgets('Settings takes a price per cigarette or per pack', (
      tester,
    ) async {
      await open(tester);
      await tap(tester, find.text('Settings'));
      expect(find.text('Cigarettes per pack'), findsOneWidget);
      await tester.ensureVisible(find.text('Per cigarette'));
      await tap(tester, find.text('Per cigarette'));
      expect(find.text('Pack price'), findsNothing);
      expect(find.text('Cigarettes per pack'), findsNothing);

      await tap(tester, find.text('Price per cigarette'));
      await tester.enterText(find.byType(TextField), '18');
      await tap(tester, find.text('Save'));
      expect(find.text('₹18'), findsOneWidget);

      await tap(tester, find.text('Home'));
      await tap(tester, find.text('I just smoked'));
      expect(find.text('₹18 per cigarette'), findsOneWidget);
      expect((await db.allLogs()).single.costSnapshot, 18);
      expect((await db.getProfile()).pricedPerPack, isFalse);

      // Going back shows the pack that price makes.
      await tap(tester, find.text('Settings'));
      await tap(tester, find.text('Per pack'));
      expect(find.text('₹360'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
    });
  });
}
