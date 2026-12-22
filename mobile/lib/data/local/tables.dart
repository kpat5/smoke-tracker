import 'package:drift/drift.dart';

/// Mirrors [LogEntry] field-for-field. Enum columns store each enum's
/// existing `.wireValue` string, decoded back via that enum's existing
/// `fromWire()` — no new enum<->string mapping is introduced here.
///
/// Named `LogEntryRows` (not `LogEntries`) so drift's generated row class
/// (`LogEntryRow`) doesn't collide with the app's own `LogEntry` model.
class LogEntryRows extends Table {
  TextColumn get logId => text()();
  TextColumn get userId => text()();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get loggedAt => dateTime()();
  RealColumn get costSnapshot => real()();
  TextColumn get currencySnapshot => text()();
  TextColumn get triggerTag => text().withDefault(const Constant('none'))();
  TextColumn get customTagLabel => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get createdVia => text().withDefault(const Constant('quick'))();

  @override
  Set<Column> get primaryKey => {logId};
}

/// Mirrors [UserProfile] field-for-field. There is no `Users` table: the
/// model has no id and there's only ever one on-device user, so this table
/// is pinned to always hold exactly one row (`id` fixed to 0).
class ProfileRows extends Table {
  // The self-reference in `check(id.equals(0))` is drift's documented
  // single-row-table idiom — the getter is only introspected once via
  // reflection, not actually called recursively at runtime.
  IntColumn get id =>
      // ignore: recursive_getters
      integer().withDefault(const Constant(0)).check(id.equals(0))();
  TextColumn get currencyCode => text()();
  TextColumn get currencySymbol => text()();
  RealColumn get packPrice => real()();
  IntColumn get cigarettesPerPack => integer()();
  TextColumn get personality => text()();
  TextColumn get roastIntensity => text()();
  TextColumn get timezone => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
