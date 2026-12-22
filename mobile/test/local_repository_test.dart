import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/constants/trigger_tag.dart';
import 'package:mobile/data/local/app_database.dart';
import 'package:mobile/data/local/local_log_repository.dart';
import 'package:mobile/data/local/local_stats_repository.dart';
import 'package:mobile/data/mock/mock_seed_data.dart';
import 'package:mobile/models/log_entry.dart';
import 'package:mobile/models/stats_summary.dart';

// Fixed clock so seed data and range boundaries line up deterministically —
// matches mock_repository_test.dart's clock exactly.
final _now = DateTime(2026, 7, 20, 18, 0);

/// In-memory database, no file I/O. `AppDatabase`'s `onCreate` fires (and
/// seeds via the fixed [_now]) automatically the first time any query runs
/// against it — no separate manual seeding needed here.
AppDatabase _openTestDb() => AppDatabase.forTesting(
  DatabaseConnection(NativeDatabase.memory()),
  clock: () => _now,
);

void main() {
  group('LocalLogRepository', () {
    late AppDatabase db;

    setUp(() => db = _openTestDb());
    tearDown(() => db.close());

    test('seeds three entries for today', () async {
      final repo = LocalLogRepository(db);
      final start = DateTime(2026, 7, 20);
      final end = DateTime(2026, 7, 20, 23, 59, 59);
      final today = await repo.getLogs(from: start, to: end);
      expect(today, hasLength(3));
    });

    test('create, update and delete round-trip', () async {
      final repo = LocalLogRepository(db);
      final entry = LogEntry(
        logId: 'test-1',
        userId: mockUserId,
        occurredAt: DateTime(2026, 7, 20, 12),
        loggedAt: DateTime(2026, 7, 20, 12),
        costSnapshot: 15,
        currencySnapshot: '₹',
        triggerTag: TriggerTag.stress,
      );
      final window = (
        from: DateTime(2026, 7, 20),
        to: DateTime(2026, 7, 20, 23, 59, 59),
      );

      await repo.createLog(entry);
      var found = await repo.getLogs(from: window.from, to: window.to);
      expect(found.where((e) => e.logId == 'test-1'), hasLength(1));

      await repo.updateLog(entry.copyWith(triggerTag: TriggerTag.coffee));
      found = await repo.getLogs(from: window.from, to: window.to);
      expect(
        found.firstWhere((e) => e.logId == 'test-1').triggerTag,
        TriggerTag.coffee,
      );

      await repo.deleteLog('test-1');
      found = await repo.getLogs(from: window.from, to: window.to);
      expect(found.where((e) => e.logId == 'test-1'), isEmpty);
    });
  });

  group('LocalStatsRepository', () {
    test('week range aggregates the seeded 21 entries', () async {
      final db = _openTestDb();
      addTearDown(db.close);

      final repo = LocalStatsRepository(db, clock: () => _now);
      final stats = await repo.getStats(StatsRange.week);

      expect(stats.totalCount, 21);
      expect(stats.totalSpend, 21 * 15);
      expect(stats.perDay, hasLength(7));
      // Trigger breakdown is sorted highest-first.
      expect(
        stats.byTrigger.first.count,
        greaterThanOrEqualTo(stats.byTrigger.last.count),
      );
    });
  });
}
