import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/constants/personality.dart';
import 'package:mobile/core/constants/trigger_tag.dart';
import 'package:mobile/data/app_database.dart';
import 'package:mobile/models/log_entry.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(executor: NativeDatabase.memory()));
  tearDown(() => db.close());

  LogEntry log(String id, DateTime at) => LogEntry(
    logId: id,
    userId: 'me',
    occurredAt: at,
    loggedAt: at,
    costSnapshot: 15,
    currencySnapshot: '₹',
  );

  test('starts empty', () async {
    expect(await db.allLogs(), isEmpty);
  });

  test('lists logs newest first', () async {
    await db.addLog(log('older', DateTime(2026, 7, 19)));
    await db.addLog(log('newest', DateTime(2026, 7, 20)));
    await db.addLog(log('oldest', DateTime(2026, 7, 18)));
    final ids = (await db.allLogs()).map((e) => e.logId);
    expect(ids, ['newest', 'older', 'oldest']);
  });

  test('a log survives create, edit and delete', () async {
    await db.addLog(log('other', DateTime(2026, 7, 19)));
    Future<LogEntry?> stored() async =>
        (await db.allLogs()).where((e) => e.logId == 'test-1').firstOrNull;
    final noon = DateTime(2026, 7, 20, 12);
    final entry = LogEntry(
      logId: 'test-1',
      userId: 'me',
      occurredAt: noon,
      loggedAt: noon,
      costSnapshot: 15,
      currencySnapshot: '₹',
      triggerTag: TriggerTag.custom,
      customTagLabel: 'Deadline',
      note: 'Outside',
      createdVia: CreatedVia.backdated,
    );

    await db.addLog(entry);
    var found = (await stored())!;
    expect(found.occurredAt, noon);
    expect(found.customTagLabel, 'Deadline');
    expect(found.note, 'Outside');
    expect(found.createdVia, CreatedVia.backdated);

    // Clearing the note and moving off a custom tag must reach the disk.
    await db.updateLog(
      entry.edited(
        occurredAt: noon,
        triggerTag: TriggerTag.afterMeal,
        customTagLabel: 'Deadline',
        note: null,
      ),
    );
    found = (await stored())!;
    expect(found.triggerTag, TriggerTag.afterMeal);
    expect(found.customTagLabel, isNull);
    expect(found.note, isNull);

    await db.deleteLog('test-1');
    expect(await stored(), isNull);
    expect(await db.allLogs(), hasLength(1));
  });

  test('saves the profile', () async {
    final profile = await db.getProfile();
    expect(profile.costPerCigarette, 15);

    await db.saveProfile(
      profile.copyWith(packPrice: 340, personality: Personality.gentleman),
    );
    final saved = await db.getProfile();
    expect(saved.packPrice, 340);
    expect(saved.personality, Personality.gentleman);
    expect(saved.createdAt, profile.createdAt);
  });
}
