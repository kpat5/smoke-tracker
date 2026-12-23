import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../core/constants/personality.dart';
import '../core/constants/roast_intensity.dart';
import '../core/constants/trigger_tag.dart';
import '../models/log_entry.dart';
import '../models/user_profile.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The on-device database, and the app's only way to read or write data.
/// Starts with a default profile and no logs.
@DriftDatabase(tables: [LogEntryRows, ProfileRows])
class AppDatabase extends _$AppDatabase {
  /// Tests pass an in-memory [executor].
  AppDatabase({QueryExecutor? executor})
    : super(executor ?? driftDatabase(name: 'smoke_tracker'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      final profile = UserProfile(
        currencyCode: 'INR',
        currencySymbol: '₹',
        packPrice: 300,
        cigarettesPerPack: 20,
        pricedPerPack: true,
        personality: Personality.excited,
        roastIntensity: RoastIntensity.medium,
        timezone: 'Asia/Kolkata',
        createdAt: DateTime.now(),
        onboarded: false,
      );
      await into(profileRows).insert(
        // SQLite numbers rows from 1, and the table only accepts row 0.
        RawValuesInsertable({
          ...profile.toInsertable().toColumns(false),
          'id': const Constant(0),
        }),
      );
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.addColumn(profileRows, profileRows.onboarded);
      if (from < 3) await m.addColumn(profileRows, profileRows.pricedPerPack);
    },
  );

  /// Every log, newest first. Times are stored to the second, so logs within
  /// the same one go by when they were added.
  Future<List<LogEntry>> allLogs() =>
      (select(logEntryRows)..orderBy([
        (t) => OrderingTerm.desc(t.occurredAt),
        (t) => OrderingTerm.desc(t.rowId),
      ])).get();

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
