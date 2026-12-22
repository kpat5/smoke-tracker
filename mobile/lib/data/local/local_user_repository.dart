import 'package:drift/drift.dart';

import '../../core/constants/personality.dart';
import '../../core/constants/roast_intensity.dart';
import '../../models/user_profile.dart';
import '../repositories/user_repository.dart';
import 'app_database.dart';

/// [UserRepository] backed by the single-row `ProfileRows` table.
class LocalUserRepository implements UserRepository {
  LocalUserRepository(this._db);

  final AppDatabase _db;

  @override
  Future<UserProfile> getUser() async {
    final row =
        await (_db.select(
          _db.profileRows,
        )..where((t) => t.id.equals(0))).getSingle();
    return _toModel(row);
  }

  @override
  Future<UserProfile> updateUser(UserProfile profile) async {
    await (_db.update(
      _db.profileRows,
    )..where((t) => t.id.equals(0))).write(
      ProfileRowsCompanion(
        currencyCode: Value(profile.currencyCode),
        currencySymbol: Value(profile.currencySymbol),
        packPrice: Value(profile.packPrice),
        cigarettesPerPack: Value(profile.cigarettesPerPack),
        personality: Value(profile.personality.wireValue),
        roastIntensity: Value(profile.roastIntensity.wireValue),
        timezone: Value(profile.timezone),
        createdAt: Value(profile.createdAt),
      ),
    );
    return profile;
  }

  UserProfile _toModel(ProfileRow row) => UserProfile(
    currencyCode: row.currencyCode,
    currencySymbol: row.currencySymbol,
    packPrice: row.packPrice,
    cigarettesPerPack: row.cigarettesPerPack,
    personality: Personality.fromWire(row.personality),
    roastIntensity: RoastIntensity.fromWire(row.roastIntensity),
    timezone: row.timezone,
    createdAt: row.createdAt,
  );
}
