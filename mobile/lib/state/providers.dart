import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/app_database.dart';
import '../data/local/local_log_repository.dart';
import '../data/local/local_stats_repository.dart';
import '../data/local/local_user_repository.dart';
import '../data/repositories/log_repository.dart';
import '../data/repositories/stats_repository.dart';
import '../data/repositories/user_repository.dart';

/// Single on-device database shared across the app's repositories.
///
/// Construction is synchronous — drift lazily awaits opening the underlying
/// file (and running first-launch migrations/seeding) on the first query, so
/// no consumer needs to change to accommodate that latency; it's absorbed by
/// the async providers (`userProfileProvider` etc.) that already await their
/// repository calls.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => LocalUserRepository(ref.watch(appDatabaseProvider)),
);

final logRepositoryProvider = Provider<LogRepository>(
  (ref) => LocalLogRepository(ref.watch(appDatabaseProvider)),
);

final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => LocalStatsRepository(ref.watch(appDatabaseProvider)),
);
