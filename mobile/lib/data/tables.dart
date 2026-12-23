import 'package:drift/drift.dart';

import '../core/constants/personality.dart';
import '../core/constants/roast_intensity.dart';
import '../core/constants/trigger_tag.dart';
import '../models/log_entry.dart';
import '../models/user_profile.dart';

/// Rows are read and written as [LogEntry] directly. Enum columns hold the
/// enum's name, so renaming a value needs a migration.
@UseRowClass(LogEntry, generateInsertable: true)
class LogEntryRows extends Table {
  TextColumn get logId => text()();
  TextColumn get userId => text()();
  DateTimeColumn get occurredAt => dateTime()();
  DateTimeColumn get loggedAt => dateTime()();
  RealColumn get costSnapshot => real()();
  TextColumn get currencySnapshot => text()();
  TextColumn get triggerTag =>
      text()
          .map(const TriggerTagConverter())
          .withDefault(const Constant('none'))();
  TextColumn get customTagLabel => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get createdVia =>
      textEnum<CreatedVia>().withDefault(const Constant('quick'))();

  @override
  Set<Column> get primaryKey => {logId};
}

class TriggerTagConverter extends TypeConverter<TriggerTag, String> {
  const TriggerTagConverter();

  @override
  TriggerTag fromSql(String fromDb) =>
      TriggerTag.values.firstWhere(
    (t) => t.wireValue == fromDb,
    orElse: () => TriggerTag.none,
  );

  @override
  String toSql(TriggerTag value) => value.wireValue;
}

/// The one on-device user, read and written as [UserProfile]. Pinned to a
/// single row by `id`, which the model doesn't carry.
@UseRowClass(UserProfile, generateInsertable: true)
class ProfileRows extends Table {
  // The self-reference is drift's documented single-row-table idiom.
  IntColumn get id =>
      // ignore: recursive_getters
      integer().withDefault(const Constant(0)).check(id.equals(0))();
  TextColumn get currencyCode => text()();
  TextColumn get currencySymbol => text()();
  RealColumn get packPrice => real()();
  IntColumn get cigarettesPerPack => integer()();
  TextColumn get personality => textEnum<Personality>()();
  TextColumn get roastIntensity => textEnum<RoastIntensity>()();
  TextColumn get timezone => text()();
  DateTimeColumn get createdAt => dateTime()();
  BoolColumn get onboarded => boolean().withDefault(const Constant(false))();
  BoolColumn get pricedPerPack => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}
