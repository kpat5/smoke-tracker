import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/app_database.dart';

/// The one database. It opens its file on the first query.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
