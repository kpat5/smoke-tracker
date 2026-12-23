import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatting.dart';
import '../../l10n/app_localizations.dart';
import '../../models/log_entry.dart';
import '../../state/log_controller.dart';
import '../../state/mascot_copy.dart';
import '../../state/user_controller.dart';
import '../../widgets/ink_sheet.dart';
import '../home/widgets/persona_acts.dart';
import '../home/widgets/persona_portrait.dart';
import '../home/widgets/tally_marks.dart';
import '../quick_log/log_editor_sheet.dart';
import 'widgets/log_row.dart';

/// Entries tab: the full log, a sheet of paper per day, with the persona
/// looking over the top. Tap a row to edit or delete.
class EntriesScreen extends ConsumerWidget {
  const EntriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final personality = ref.watch(
      userProfileProvider.select((profile) => profile.valueOrNull?.personality),
    );
    final act = personality == null ? null : PersonaAct.of(personality);

    return Scaffold(
      backgroundColor: act?.floorColor,
      appBar: AppBar(
        title: Text(l10n.tabEntries),
        backgroundColor: act?.skyColor,
        scrolledUnderElevation: 0,
      ),
      body: ref
          .watch(entriesProvider)
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('$e')),
            data: (entries) {
              final days = _byDay(entries);
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                itemCount: days.length + 1,
                itemBuilder: (context, index) {
                  if (index > 0) return _Day(entries: days[index - 1]);
                  return Column(
                    children: [
                      if (personality != null)
                        PeekingPersona(
                          personality: personality,
                          line: MascotCopy.entriesLine(
                            personality,
                            empty: entries.isEmpty,
                          ),
                        ),
                      if (entries.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Text(
                            l10n.entriesEmpty,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          ),
    );
  }

  /// Splits [entries], newest first, wherever the day changes.
  static List<List<LogEntry>> _byDay(List<LogEntry> entries) {
    final days = <List<LogEntry>>[];
    for (final entry in entries) {
      if (days.isEmpty ||
          !DateUtils.isSameDay(days.last.first.occurredAt, entry.occurredAt)) {
        days.add([]);
      }
      days.last.add(entry);
    }
    return days;
  }
}

/// One day: its name, tally and spend, then its entries on a sheet.
class _Day extends StatelessWidget {
  const _Day({required this.entries});

  final List<LogEntry> entries;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.35;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        0,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: Row(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Text(
                    Formatting.day(
                      entries.first.occurredAt,
                      todayLabel: l10n.relativeToday,
                      yesterdayLabel: l10n.relativeYesterday,
                    ),
                    style: text.headlineMedium?.copyWith(fontSize: 24),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    label: '${entries.length}',
                    child: TallyMarks(count: entries.length),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Shrinks rather than overflow on mixed currencies.
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      Formatting.spend(
                        spendByCurrency(entries),
                        entries.first.currencySnapshot,
                      ),
                      style: text.titleMedium?.copyWith(fontSize: 18),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          InkSheet(
            children: [
              for (final entry in entries)
                LogRow(
                  entry: entry,
                  onTap: () => LogEditorSheet.show(context, existing: entry),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
