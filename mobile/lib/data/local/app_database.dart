import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../mock/mock_seed_data.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// The on-device database: two tables (see `tables.dart`), seeded once on
/// first launch with the same demo data the mock repositories used to hold
/// in memory.
@DriftDatabase(tables: [LogEntryRows, ProfileRows])
class AppDatabase extends _$AppDatabase {
  AppDatabase()
    : _clock = DateTime.now,
      super(driftDatabase(name: 'smoke_tracker'));

  /// Used by tests to open an in-memory database instead of a real file.
  /// [clock] lets tests control what the first-launch seed data (fired by
  /// `onCreate` the moment any query runs against a fresh database) is
  /// timestamped with, instead of the real wall clock.
  AppDatabase.forTesting(super.executor, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _seed();
    },
    // No onUpgrade yet — pre-release app, no installed base to migrate.
  );

  Future<void> _seed() async {
    final now = _clock();
    final profile = buildSeedProfile(now: now);
    final logs = buildSeedLogs(profile, now: now);

    await into(profileRows).insert(
      ProfileRowsCompanion.insert(
        // Must be explicit: SQLite auto-assigns the next rowid (ignoring
        // the column's DEFAULT 0) for an INTEGER PRIMARY KEY column left
        // out of an INSERT, which would fail the `id = 0` check below.
        id: const Value(0),
        currencyCode: profile.currencyCode,
        currencySymbol: profile.currencySymbol,
        packPrice: profile.packPrice,
        cigarettesPerPack: profile.cigarettesPerPack,
        personality: profile.personality.wireValue,
        roastIntensity: profile.roastIntensity.wireValue,
        timezone: profile.timezone,
        createdAt: profile.createdAt,
      ),
    );

    await batch((b) {
      b.insertAll(
        logEntryRows,
        logs
            .map(
              (e) => LogEntryRowsCompanion.insert(
                logId: e.logId,
                userId: e.userId,
                occurredAt: e.occurredAt,
                loggedAt: e.loggedAt,
                costSnapshot: e.costSnapshot,
                currencySnapshot: e.currencySnapshot,
                triggerTag: Value(e.triggerTag.wireValue),
                customTagLabel: Value(e.customTagLabel),
                note: Value(e.note),
                createdVia: Value(e.createdVia.wireValue),
              ),
            )
            .toList(),
      );
    });
  }
}
