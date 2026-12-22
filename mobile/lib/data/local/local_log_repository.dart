import 'package:drift/drift.dart';

import '../../core/constants/trigger_tag.dart';
import '../../models/log_entry.dart';
import '../repositories/log_repository.dart';
import 'app_database.dart';

/// [LogRepository] backed by the `LogEntryRows` table.
class LocalLogRepository implements LogRepository {
  LocalLogRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<LogEntry>> getLogs({
    required DateTime from,
    required DateTime to,
  }) async {
    final query = _db.select(_db.logEntryRows)
      ..where((t) => t.occurredAt.isBetweenValues(from, to))
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]);
    final rows = await query.get();
    return rows.map(_toModel).toList();
  }

  @override
  Future<LogEntry> createLog(LogEntry entry) async {
    await _db.into(_db.logEntryRows).insert(_toCompanion(entry));
    return entry;
  }

  @override
  Future<LogEntry> updateLog(LogEntry entry) async {
    await (_db.update(
      _db.logEntryRows,
    )..where((t) => t.logId.equals(entry.logId))).write(_toCompanion(entry));
    return entry;
  }

  @override
  Future<void> deleteLog(String logId) async {
    await (_db.delete(
      _db.logEntryRows,
    )..where((t) => t.logId.equals(logId))).go();
  }

  LogEntry _toModel(LogEntryRow row) => LogEntry(
    logId: row.logId,
    userId: row.userId,
    occurredAt: row.occurredAt,
    loggedAt: row.loggedAt,
    costSnapshot: row.costSnapshot,
    currencySnapshot: row.currencySnapshot,
    triggerTag: TriggerTag.fromWire(row.triggerTag),
    customTagLabel: row.customTagLabel,
    note: row.note,
    createdVia: CreatedVia.fromWire(row.createdVia),
  );

  LogEntryRowsCompanion _toCompanion(LogEntry entry) => LogEntryRowsCompanion(
    logId: Value(entry.logId),
    userId: Value(entry.userId),
    occurredAt: Value(entry.occurredAt),
    loggedAt: Value(entry.loggedAt),
    costSnapshot: Value(entry.costSnapshot),
    currencySnapshot: Value(entry.currencySnapshot),
    triggerTag: Value(entry.triggerTag.wireValue),
    customTagLabel: Value(entry.customTagLabel),
    note: Value(entry.note),
    createdVia: Value(entry.createdVia.wireValue),
  );
}
