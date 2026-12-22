import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/core/constants/personality.dart';
import 'package:mobile/data/app_database.dart';
import 'package:mobile/state/providers.dart';

void main() {
  late AppDatabase db;

  Future<void> settle(WidgetTester tester) async {
    // The personas never stop moving, so pumpAndSettle would hang.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> launch(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const SmokeTrackerApp(),
      ),
    );
    await settle(tester);
  }

  setUp(() => db = AppDatabase(executor: NativeDatabase.memory()));
  tearDown(() => db.close());

  testWidgets('picks a persona, then never shows again', (tester) async {
    await launch(tester);
    for (final title in const [
      'You smoke. Drag counts.',
      "It's mostly one button",
      'No judgement. None.',
    ]) {
      expect(find.text(title), findsOneWidget);
      await tester.tap(find.text('Next'));
      await settle(tester);
    }
    await tester.tap(find.text('Ash'));
    await settle(tester);
    await tester.tap(find.text('Go with Ash'));
    await settle(tester);
    expect(find.text('I just smoked'), findsOneWidget);
    expect((await db.getProfile()).personality, Personality.nonchalant);

    await launch(tester);
    expect(find.text('I just smoked'), findsOneWidget);
  });

  testWidgets('skip keeps the default persona', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(find.text('I just smoked'), findsOneWidget);
    final profile = await db.getProfile();
    expect(profile.onboarded, isTrue);
    expect(profile.personality, Personality.excited);
  });

  testWidgets('system back goes to the previous page', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Next'));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('You smoke. Drag counts.'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await launch(tester);
    for (var page = 0; page < 3; page++) {
      await tester.tap(find.text('Next'));
      await settle(tester);
      expect(tester.takeException(), isNull);
    }
  });
}
