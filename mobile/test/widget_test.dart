import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/app.dart';
import 'package:mobile/data/mock/mock_database.dart';
import 'package:mobile/data/mock/mock_log_repository.dart';
import 'package:mobile/data/mock/mock_stats_repository.dart';
import 'package:mobile/data/mock/mock_user_repository.dart';
import 'package:mobile/state/providers.dart';

void main() {
  testWidgets('tapping "I just smoked" increments today\'s count', (
    tester,
  ) async {
    // Override the repository providers back to the in-memory mocks — a
    // widget test shouldn't exercise the real on-device database (and its
    // path_provider platform channel).
    final db = MockDatabase();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userRepositoryProvider.overrideWithValue(MockUserRepository(db)),
          logRepositoryProvider.overrideWithValue(MockLogRepository(db)),
          statsRepositoryProvider.overrideWithValue(MockStatsRepository(db)),
        ],
        child: const SmokeTrackerApp(),
      ),
    );
    // The mascot idles forever, so pumpAndSettle would hang — advance with
    // fixed pumps instead to let the async mock providers resolve.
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
