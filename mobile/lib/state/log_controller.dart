import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/trigger_tag.dart';
import '../models/log_entry.dart';
import '../models/stats_summary.dart';
import 'providers.dart';
import 'user_controller.dart';

const _uuid = Uuid();

/// Owner of every entry until there are accounts.
const _localUserId = 'mock-user';

/// Every log, newest first. Home and Stats are worked out from this list, so
/// it is the only thing to refresh when a log changes.
final entriesProvider = FutureProvider.autoDispose<List<LogEntry>>(
  (ref) => ref.watch(appDatabaseProvider).allLogs(),
);

/// Stats for one range.
final statsProvider = Provider.autoDispose
    .family<AsyncValue<StatsSummary>, StatsRange>(
      (ref, range) => ref
          .watch(entriesProvider)
          .whenData(
            (logs) => StatsSummary.of(logs, range, now: DateTime.now()),
          ),
    );

/// A one-off price override for the next quick log (e.g. this cigarette was
/// from a different, pricier pack). Null means "use the profile's default
/// per-cigarette price". Reset to null right after each quick log — it never
/// changes the saved settings price, only the entry it was set for.
final quickLogPriceOverrideProvider = StateProvider.autoDispose<double?>(
  (ref) => null,
);

/// One-off trigger for the next quick log — same lifecycle as
/// [quickLogPriceOverrideProvider]: reset to `(none, null)` right after each
/// quick log, never changes what future logs default to.
final quickLogTriggerProvider =
    StateProvider.autoDispose<(TriggerTag, String?)>(
      (ref) => (TriggerTag.none, null),
    );

/// Write actions for log entries. Centralizes cost-snapshotting and refreshes
/// the entries after each change.
class LogActions {
  LogActions(this._ref);

  final Ref _ref;

  /// Creates a new entry using the current profile to snapshot cost/currency.
  /// Pass [costOverride] to price just this one entry differently (e.g. a
  /// different brand/pack that day) without touching the saved settings
  /// price. Returns the created entry (used e.g. for an undo affordance).
  Future<LogEntry> logCigarette({
    required DateTime occurredAt,
    required CreatedVia createdVia,
    TriggerTag trigger = TriggerTag.none,
    String? customTagLabel,
    String? note,
    double? costOverride,
  }) async {
    final profile = await _ref.read(userProfileProvider.future);
    final entry = LogEntry(
      logId: _uuid.v4(),
      userId: _localUserId,
      occurredAt: occurredAt,
      loggedAt: DateTime.now(),
      costSnapshot: costOverride ?? profile.costPerCigarette,
      currencySnapshot: profile.currencySymbol,
      triggerTag: trigger,
      customTagLabel: customTagLabel,
      note: note,
      createdVia: createdVia,
    );
    await _ref.read(appDatabaseProvider).addLog(entry);
    _ref.invalidate(entriesProvider);
    return entry;
  }

  Future<void> updateLog(LogEntry entry) async {
    await _ref.read(appDatabaseProvider).updateLog(entry);
    _ref.invalidate(entriesProvider);
  }

  Future<void> deleteLog(String logId) async {
    await _ref.read(appDatabaseProvider).deleteLog(logId);
    _ref.invalidate(entriesProvider);
  }
}

final logActionsProvider = Provider<LogActions>((ref) => LogActions(ref));
