import 'package:flutter/material.dart';

import '../core/constants/trigger_tag.dart';
import 'log_entry.dart';

/// Time range for the Stats tab.
enum StatsRange { week, month, all }

/// Totals and breakdowns of the logs in a range.
class StatsSummary {
  const StatsSummary._({
    required this.range,
    required this.totalCount,
    required this.totalSpend,
    required this.perDay,
    required this.byTrigger,
  });

  /// Summarises the part of [logs] (every log, newest first) in [range].
  factory StatsSummary.of(
    List<LogEntry> logs,
    StatsRange range, {
    required DateTime now,
  }) {
    final today = DateUtils.dateOnly(now);
    final from = switch (range) {
      StatsRange.week => DateUtils.addDaysToDate(today, -6),
      StatsRange.month => DateUtils.addDaysToDate(today, -29),
      StatsRange.all =>
        logs.isEmpty ? today : DateUtils.dateOnly(logs.last.occurredAt),
    };

    final inRange =
        logs.takeWhile((log) => !log.occurredAt.isBefore(from)).toList();
    final days = <DateTime, int>{};
    final triggers = <TriggerTag, int>{};
    for (final log in inRange) {
      days.update(
        DateUtils.dateOnly(log.occurredAt),
        (n) => n + 1,
        ifAbsent: () => 1,
      );
      triggers.update(log.triggerTag, (n) => n + 1, ifAbsent: () => 1);
    }

    return StatsSummary._(
      range: range,
      totalCount: inRange.length,
      totalSpend: spendByCurrency(inRange),
      perDay: [
        for (
          var day = from;
          !day.isAfter(today);
          day = DateUtils.addDaysToDate(day, 1)
        )
          (day, days[day] ?? 0),
      ],
      byTrigger: [for (final e in triggers.entries) (e.key, e.value)]
        ..sort((a, b) => b.$2.compareTo(a.$2)),
    );
  }

  final StatsRange range;
  final int totalCount;

  /// Spend by currency symbol.
  final Map<String, double> totalSpend;

  /// Count for each day in the range, oldest first, quiet days included.
  final List<(DateTime, int)> perDay;

  /// Count for each trigger, highest first.
  final List<(TriggerTag, int)> byTrigger;
}
