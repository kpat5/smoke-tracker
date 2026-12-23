import '../core/constants/trigger_tag.dart';

/// How an entry was created — internal analytics only.
enum CreatedVia { quick, backdated }

/// A single logged cigarette.
class LogEntry {
  const LogEntry({
    required this.logId,
    required this.userId,
    required this.occurredAt,
    required this.loggedAt,
    required this.costSnapshot,
    required this.currencySnapshot,
    this.triggerTag = TriggerTag.none,
    String? customTagLabel,
    this.note,
    this.createdVia = CreatedVia.quick,
  }) : customTagLabel = triggerTag == TriggerTag.custom ? customTagLabel : null;

  final String logId;
  final String userId;

  /// When the user actually smoked — editable, can be backdated.
  final DateTime occurredAt;

  /// When the entry was actually recorded in the app.
  final DateTime loggedAt;

  /// Price-per-cigarette at the moment of logging (never recomputed later).
  final double costSnapshot;

  /// Currency symbol captured alongside [costSnapshot]; see `Currency`.
  final String currencySnapshot;

  final TriggerTag triggerTag;

  /// Only kept when [triggerTag] is [TriggerTag.custom].
  final String? customTagLabel;

  final String? note;
  final CreatedVia createdVia;

  /// This entry with everything the editor can change replaced.
  LogEntry edited({
    required DateTime occurredAt,
    required TriggerTag triggerTag,
    required String? customTagLabel,
    required String? note,
  }) => LogEntry(
    logId: logId,
    userId: userId,
    occurredAt: occurredAt,
    loggedAt: loggedAt,
    costSnapshot: costSnapshot,
    currencySnapshot: currencySnapshot,
    triggerTag: triggerTag,
    customTagLabel: customTagLabel,
    note: note,
    createdVia: createdVia,
  );
}

/// What [logs] cost, by currency symbol. Amounts in different currencies are
/// never added together.
Map<String, double> spendByCurrency(Iterable<LogEntry> logs) {
  final spend = <String, double>{};
  for (final log in logs) {
    spend.update(
      log.currencySnapshot,
      (sum) => sum + log.costSnapshot,
      ifAbsent: () => log.costSnapshot,
    );
  }
  return spend;
}
