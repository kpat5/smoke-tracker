import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/data/app_database.dart';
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

    // Seed data logs 3 entries for today.
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.text('I just smoked'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // One more log ⇒ today's count becomes 4.
    expect(find.text('4'), findsOneWidget);
  });
}
