import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../core/constants/personality.dart';
import '../core/constants/roast_intensity.dart';
import '../core/constants/trigger_tag.dart';
import '../models/log_entry.dart';
import '../models/user_profile.dart';
import 'seed_data.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The on-device database, and the app's only way to read or write data.
/// Seeded with demo data on first launch.
@DriftDatabase(tables: [LogEntryRows, ProfileRows])
class AppDatabase extends _$AppDatabase {
  /// Tests pass an in-memory [executor] and a fixed [seedDate].
  AppDatabase({QueryExecutor? executor, this.seedDate})
    : super(executor ?? driftDatabase(name: 'smoke_tracker'));

  final DateTime? seedDate;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      final now = seedDate ?? DateTime.now();
      final profile = buildSeedProfile(now);
      await into(profileRows).insert(
        // SQLite numbers rows from 1, and the table only accepts row 0.
        RawValuesInsertable({
          ...profile.toInsertable().toColumns(false),
          'id': const Constant(0),
        }),
      );
      await batch(
        (b) => b.insertAll(logEntryRows, [
          for (final log in buildSeedLogs(profile, now)) log.toInsertable(),
        ]),
      );
    },
  );

  /// Every log, newest first.
  Future<List<LogEntry>> allLogs() =>
      (select(logEntryRows)
        ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])).get();

  Future<void> addLog(LogEntry log) =>
      into(logEntryRows).insert(log.toInsertable());

  Future<void> updateLog(LogEntry log) => (update(logEntryRows)
    ..where((t) => t.logId.equals(log.logId))).write(log.toInsertable());

  Future<void> deleteLog(String logId) =>
      (delete(logEntryRows)..where((t) => t.logId.equals(logId))).go();

  Future<UserProfile> getProfile() => select(profileRows).getSingle();

  Future<void> saveProfile(UserProfile profile) =>
      update(profileRows).write(profile.toInsertable());
}
