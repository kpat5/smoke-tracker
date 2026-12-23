import 'package:flutter/material.dart';

import '../core/constants/currency.dart';
import '../core/theme/app_colors.dart';
import '../l10n/app_localizations.dart';

/// Lets the user pick a currency. Returns null if they cancelled.
Future<Currency?> showCurrencyPicker(
  BuildContext context, {
  required Currency selected,
}) => showDialog<Currency>(
  context: context,
  builder:
      (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).settingsCurrency),
        contentPadding: const EdgeInsets.only(top: 16),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final c in Currency.values)
                ListTile(
                  selected: c == selected,
                  selectedColor: AppColors.textPrimary,
                  title: Text(c.label),
                  subtitle: Text(c.code),
                  leading: SizedBox(
                    width: 44,
                    child: Text(
                      c.symbol.trim(),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  trailing: c == selected ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, c),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).actionCancel),
          ),
        ],
      ),
);

/// Shows a currency's symbol, and opens the picker when tapped.
class CurrencyButton extends StatefulWidget {
  const CurrencyButton({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final Currency initial;
  final ValueChanged<Currency> onChanged;

  @override
  State<CurrencyButton> createState() => _CurrencyButtonState();
}

class _CurrencyButtonState extends State<CurrencyButton> {
  late Currency _currency = widget.initial;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(foregroundColor: AppColors.textPrimary),
    iconAlignment: IconAlignment.end,
    icon: Icon(
      Icons.arrow_drop_down,
      semanticLabel: AppLocalizations.of(context).settingsCurrency,
    ),
    label: Text(_currency.symbol.trim()),
    onPressed: () async {
      final picked = await showCurrencyPicker(context, selected: _currency);
      if (picked == null || !mounted) return;
      setState(() => _currency = picked);
      widget.onChanged(picked);
    },
  );
}
