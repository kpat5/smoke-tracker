import 'package:drift/drift.dart';

import '../../core/constants/trigger_tag.dart';
import '../../models/stats_summary.dart';
import '../repositories/stats_repository.dart';
import 'app_database.dart';

/// [StatsRepository] backed by SQL aggregation over `LogEntryRows`. Mirrors
/// `MockStatsRepository`'s exact behaviour, just backed by real queries
/// instead of Dart iteration.
class LocalStatsRepository implements StatsRepository {
  LocalStatsRepository(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<StatsSummary> getStats(StatsRange range) async {
    final now = _clock();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final fromDay = switch (range) {
      StatsRange.week => startOfToday.subtract(const Duration(days: 6)),
      StatsRange.month => startOfToday.subtract(const Duration(days: 29)),
      StatsRange.all => await _earliestDay(startOfToday),
    };

    final table = _db.logEntryRows;
    final countExp = table.logId.count();
    final spendExp = table.costSnapshot.sum();

    final totalsQuery = _db.selectOnly(table)
      ..addColumns([countExp, spendExp])
      ..where(table.occurredAt.isBiggerOrEqualValue(fromDay));
    final totalsRow = await totalsQuery.getSingle();

    return StatsSummary(
      range: range,
      totalCount: totalsRow.read(countExp) ?? 0,
      totalSpend: totalsRow.read(spendExp) ?? 0.0,
      currencySymbol: await _currentCurrencySymbol(),
      perDay: await _perDay(fromDay, startOfToday),
      byTrigger: await _byTrigger(fromDay),
    );
  }

  Future<String> _currentCurrencySymbol() async {
    final row =
        await (_db.select(
          _db.profileRows,
        )..where((t) => t.id.equals(0))).getSingle();
    return row.currencySymbol;
  }

  Future<DateTime> _earliestDay(DateTime fallback) async {
    final earliest = _db.logEntryRows.occurredAt.min();
    final query = _db.selectOnly(_db.logEntryRows)..addColumns([earliest]);
    final result = await query.getSingleOrNull();
    final value = result?.read(earliest);
    if (value == null) return fallback;
    return DateTime(value.year, value.month, value.day);
  }

  /// Zero-filled per-day buckets — same logic as (and copied from)
  /// `MockStatsRepository._perDay`, just reading from SQL rows instead of an
  /// in-memory list. Row counts here are tiny (weeks of log entries), so
  /// there's no benefit to pushing this into a SQL `GROUP BY date(...)`.
  Future<List<DailyCount>> _perDay(DateTime fromDay, DateTime lastDay) async {
    final rows =
        await (_db.select(_db.logEntryRows)
              ..where((t) => t.occurredAt.isBiggerOrEqualValue(fromDay)))
            .get();

    final counts = <DateTime, int>{};
    for (final e in rows) {
      final day = DateTime(
        e.occurredAt.year,
        e.occurredAt.month,
        e.occurredAt.day,
      );
      counts[day] = (counts[day] ?? 0) + 1;
    }

    final buckets = <DailyCount>[];
    for (
      var day = fromDay;
      !day.isAfter(lastDay);
      day = day.add(const Duration(days: 1))
    ) {
      buckets.add(DailyCount(date: day, count: counts[day] ?? 0));
    }
    return buckets;
  }

  Future<List<TriggerCount>> _byTrigger(DateTime fromDay) async {
    final table = _db.logEntryRows;
    final countExp = table.logId.count();
    final query = _db.selectOnly(table)
      ..addColumns([table.triggerTag, countExp])
      ..where(table.occurredAt.isBiggerOrEqualValue(fromDay))
      ..groupBy([table.triggerTag])
      ..orderBy([OrderingTerm.desc(countExp)]);

    final rows = await query.get();
    return rows
        .map(
          (r) => TriggerCount(
            tag: TriggerTag.fromWire(r.read(table.triggerTag)),
            count: r.read(countExp) ?? 0,
          ),
        )
        .toList();
  }
}
