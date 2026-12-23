import 'package:flutter/material.dart';

import '../../../core/constants/trigger_tag.dart';
import '../../../core/localization_labels.dart';
import '../../../core/utils/formatting.dart';
import '../../../l10n/app_localizations.dart';
import '../../../models/log_entry.dart';

/// A single entry on its day's sheet: trigger, time, note and cost. Tapping
/// opens the editor.
class LogRow extends StatelessWidget {
  const LogRow({super.key, required this.entry, this.onTap});

  final LogEntry entry;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final details = [
      if (entry.triggerTag != TriggerTag.none)
        entry.triggerTag.label(l10n, entry.customTagLabel),
      if (entry.note case final note?) note,
    ].join(' · ');

    return ListTile(
      onTap: onTap,
      leading: Icon(entry.triggerTag.icon),
      title: Text(Formatting.time(entry.occurredAt), style: text.titleMedium),
      subtitle:
          details.isEmpty
              ? null
              : Text(details, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Text(
        Formatting.cost(entry.costSnapshot, entry.currencySnapshot),
        style: text.titleMedium,
      ),
    );
  }
}
