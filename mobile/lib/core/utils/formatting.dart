import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Currency and date/time formatting helpers.
///
/// Thin wrappers over `intl` so formatting logic lives in one place and the
/// widgets stay free of ad-hoc `DateFormat`/`NumberFormat` strings.
abstract final class Formatting {
  const Formatting._();

  /// Formats a cost as `"<symbol><amount>"`, e.g. `"₹45"` or `"$4.50"`.
  ///
  /// Whole values render without decimals; fractional values keep up to two
  /// decimal places (trailing zeros trimmed).
  static String cost(double amount, String currencySymbol) {
    final isWhole = amount == amount.roundToDouble();
    final pattern = isWhole ? '#,##0' : '#,##0.##';
    final formatted = NumberFormat(pattern).format(amount);
    return '$currencySymbol$formatted';
  }

  /// Formats a total per currency symbol, e.g. `"₹45"` or `"₹45 + $1.5"`.
  /// Nothing spent is zero in [currencySymbol].
  static String spend(Map<String, double> byCurrency, String currencySymbol) =>
      byCurrency.isEmpty
          ? cost(0, currencySymbol)
          : byCurrency.entries.map((e) => cost(e.value, e.key)).join(' + ');

  /// A number as the user would type it, e.g. `"15"` or `"0.625"`.
  static String editable(double value) => NumberFormat('0.####').format(value);

  /// Time of day only, e.g. `"4:33 PM"`.
  static String time(DateTime dateTime) => DateFormat.jm().format(dateTime);

  /// A short weekday letter, e.g. `"M"`, used for chart axis labels.
  static String weekdayLetter(DateTime date) =>
      DateFormat('EEEEE').format(date);

  /// Timestamp for an entry row, relative to [now] (defaults to `DateTime.now()`):
  /// - today   → `"4:33 PM"`
  /// - yesterday → `"Yesterday, 4:03 PM"` (using the localized [yesterdayLabel])
  /// - earlier → `"Jul 18, 4:03 PM"`
  ///
  /// [yesterdayLabel] is supplied by the caller (from `AppLocalizations`) so the
  /// relative day stays localized without this util depending on `BuildContext`.
  static String entryTimestamp(
    DateTime occurredAt, {
    required String yesterdayLabel,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final timePart = time(occurredAt);

    if (DateUtils.isSameDay(occurredAt, current)) return timePart;
    final yesterday = DateUtils.addDaysToDate(current, -1);
    if (DateUtils.isSameDay(occurredAt, yesterday)) return '$yesterdayLabel, $timePart';
    return '${DateFormat.MMMd().format(occurredAt)}, $timePart';
  }

  /// Heading for a day of entries: "Today", "Yesterday", `"Mon, Jul 18"`, or
  /// `"Jul 18, 2025"` once it's from another year.
  static String day(
    DateTime day, {
    required String todayLabel,
    required String yesterdayLabel,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    if (DateUtils.isSameDay(day, current)) return todayLabel;
    if (DateUtils.isSameDay(day, DateUtils.addDaysToDate(current, -1))) {
      return yesterdayLabel;
    }
    return (day.year == current.year ? DateFormat.MMMEd() : DateFormat.yMMMd())
        .format(day);
  }
}
