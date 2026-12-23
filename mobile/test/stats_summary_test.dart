import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/constants/trigger_tag.dart';
import 'package:mobile/models/log_entry.dart';
import 'package:mobile/models/stats_summary.dart';

void main() {
  final now = DateTime(2026, 7, 20, 18);
  // Three logs a day from the 14th to the 20th, newest first.
  const tags = [
    [TriggerTag.coffee, TriggerTag.stress, TriggerTag.social],
    [TriggerTag.alcohol, TriggerTag.boredom, TriggerTag.afterMeal],
  ];
  final logs = [
    for (var day = 20; day >= 14; day--)
      for (final (i, tag) in tags[day % 2].indexed)
        LogEntry(
          logId: '$day-$i',
          userId: 'me',
          occurredAt: DateTime(2026, 7, day, 20 - i * 4),
          loggedAt: DateTime(2026, 7, day, 20 - i * 4),
          costSnapshot: 15,
          currencySnapshot: '₹',
          triggerTag: tag,
        ),
  ];

  test('a week adds up its logs', () {
    final stats = StatsSummary.of(logs, StatsRange.week, now: now);
    expect(stats.totalCount, 21);
    expect(stats.totalSpend, {'₹': 21 * 15});
    expect(stats.perDay, [
      for (var day = 14; day <= 20; day++) (DateTime(2026, 7, day), 3),
    ]);
    expect(stats.byTrigger, hasLength(6));
    expect(stats.byTrigger.first.$2, 4);
    expect(stats.byTrigger.last.$2, 3);
  });

  test('older logs drop out of the week but stay in the month', () {
    final later = DateTime(2026, 7, 22, 9);
    final week = StatsSummary.of(logs, StatsRange.week, now: later);
    expect(week.totalCount, 15);
    expect(week.perDay.first, (DateTime(2026, 7, 16), 3));
    expect(week.perDay.last, (DateTime(2026, 7, 22), 0));

    final month = StatsSummary.of(logs, StatsRange.month, now: later);
    expect(month.totalCount, 21);
    expect(month.perDay, hasLength(30));
  });

  test('all-time starts at the first log', () {
    final stats = StatsSummary.of(logs, StatsRange.all, now: now);
    expect(stats.perDay.first.$1, DateTime(2026, 7, 14));
    expect(stats.byTrigger.map((t) => t.$1), contains(TriggerTag.alcohol));
  });

  test('no logs is an empty summary', () {
    final stats = StatsSummary.of(const [], StatsRange.all, now: now);
    expect(stats.totalCount, 0);
    expect(stats.perDay, [(DateTime(2026, 7, 20), 0)]);
    expect(stats.byTrigger, isEmpty);
  });
}
