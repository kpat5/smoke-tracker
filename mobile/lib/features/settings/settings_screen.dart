import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/personality.dart';
import '../../core/constants/roast_intensity.dart';
import '../../core/localization_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatting.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';
import '../../state/log_controller.dart';
import '../../state/mascot_copy.dart';
import '../../state/user_controller.dart';
import '../../widgets/currency_picker.dart';
import '../../widgets/edit_number_dialog.dart';
import '../../widgets/ink_sheet.dart';
import '../home/widgets/animated_mascot.dart';
import '../home/widgets/persona_acts.dart';
import '../home/widgets/persona_portrait.dart';

/// Settings tab, laid out like Home: the persona acts out whatever is picked
/// below them, and the settings sit on their ground.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  /// Clear sky kept above the stage for speech bubbles.
  static const double _speechRoom = 40;

  Future<void> _editNumber(
    BuildContext context, {
    required String title,
    required String initial,
    required ValueChanged<double> onSubmit,
  }) async {
    final parsed = await showEditNumberDialog(
      context,
      title: title,
      initial: initial,
    );
    if (parsed != null) onSubmit(parsed);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profileAsync = ref.watch(userProfileProvider);
    final personality = profileAsync.valueOrNull?.personality;
    final act = personality == null ? null : PersonaAct.of(personality);

    return Scaffold(
      backgroundColor: act?.floorColor,
      appBar: AppBar(
        title: Text(l10n.tabSettings),
        backgroundColor: act?.skyColor,
        scrolledUnderElevation: 0,
      ),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (profile) => _body(context, ref, l10n, profile),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    UserProfile profile,
  ) {
    final text = Theme.of(context).textTheme;
    void save(UserProfile changed) =>
        ref.read(userProfileProvider.notifier).save(changed);
    final now = DateTime.now();
    final count =
        (ref.watch(entriesProvider).valueOrNull ?? const [])
            .where((e) => DateUtils.isSameDay(e.occurredAt, now))
            .length;
    // Whole pixels, so no hairline shows where the stage meets the ground.
    final stageHeight =
        (AnimatedMascot.heightFor(MediaQuery.sizeOf(context)) * 0.8)
            .roundToDouble();

    return ListView(
      children: [
        SizedBox(
          height: stageHeight + _speechRoom,
          child: AnimatedMascot(
            personality: profile.personality,
            count: count,
            line: MascotCopy.homeLine(
              personality: profile.personality,
              intensity: profile.roastIntensity,
              count: count,
            ),
            stageHeight: stageHeight,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Heading(l10n.settingsSectionMascot),
              Row(
                children: [
                  for (final p in Personality.values)
                    Expanded(
                      child: _PersonaOption(
                        personality: p,
                        selected: p == profile.personality,
                        onTap: () => save(profile.copyWith(personality: p)),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.sm,
                  AppSpacing.md,
                ),
                child: Text(
                  profile.personality.bio(l10n),
                  style: text.bodyLarge,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(
                  l10n.settingsRoastIntensity,
                  style: text.titleMedium,
                ),
              ),
              _InkChoice(
                options: {
                  for (final r in RoastIntensity.values) r: r.label(l10n),
                },
                selected: profile.roastIntensity,
                onSelected: (r) => save(profile.copyWith(roastIntensity: r)),
              ),

              _Heading(l10n.settingsSectionTracking),
              _InkChoice(
                options: {
                  false: l10n.settingsPricePerCigarette,
                  true: l10n.settingsPricePerPack,
                },
                selected: profile.pricedPerPack,
                onSelected: (v) => save(profile.copyWith(pricedPerPack: v)),
              ),
              const SizedBox(height: AppSpacing.md),
              InkSheet(
                children: [
                  if (profile.pricedPerPack) ...[
                    _ValueTile(
                      title: l10n.settingsPackPrice,
                      value: Formatting.cost(
                        profile.packPrice,
                        profile.currencySymbol,
                      ),
                      onTap:
                          () => _editNumber(
                            context,
                            title: l10n.settingsPackPrice,
                            initial: Formatting.editable(profile.packPrice),
                            onSubmit:
                                (v) => save(profile.copyWith(packPrice: v)),
                          ),
                    ),
                    _ValueTile(
                      title: l10n.settingsCigarettesPerPack,
                      value: '${profile.cigarettesPerPack}',
                      onTap:
                          () => _editNumber(
                            context,
                            title: l10n.settingsCigarettesPerPack,
                            initial: profile.cigarettesPerPack.toString(),
                            onSubmit:
                                (v) => save(
                                  profile.copyWith(
                                    cigarettesPerPack: v.round(),
                                  ),
                                ),
                          ),
                    ),
                  ] else
                    _ValueTile(
                      title: l10n.quickLogPriceDialogTitle,
                      value: Formatting.cost(
                        profile.costPerCigarette,
                        profile.currencySymbol,
                      ),
                      onTap:
                          () => _editNumber(
                            context,
                            title: l10n.quickLogPriceDialogTitle,
                            initial: Formatting.editable(
                              profile.costPerCigarette,
                            ),
                            onSubmit:
                                (v) => save(profile.withCostPerCigarette(v)),
                          ),
                    ),
                  _ValueTile(
                    title: l10n.settingsCurrency,
                    value: profile.currency.label,
                    onTap: () async {
                      final picked = await showCurrencyPicker(
                        context,
                        selected: profile.currency,
                      );
                      if (picked != null) {
                        save(profile.copyWith(currency: picked));
                      }
                    },
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(
                  l10n.settingsCostSnapshotNote,
                  style: text.bodyMedium,
                ),
              ),

              _Heading(l10n.settingsSectionData),
              InkSheet(
                children: [
                  ListTile(
                    leading: const Icon(Icons.ios_share),
                    title: Text(l10n.settingsExportCsv),
                    onTap: () => _comingSoon(context, l10n),
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_outline),
                    iconColor: AppColors.danger,
                    textColor: AppColors.danger,
                    title: Text(l10n.settingsDeleteData),
                    onTap: () => _comingSoon(context, l10n),
                  ),
                ],
              ),

              _Heading(l10n.settingsNeutralTitle),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.sm,
                  0,
                  AppSpacing.sm,
                  AppSpacing.xl,
                ),
                child: Text(l10n.settingsNeutralBody, style: text.bodyLarge),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _comingSoon(BuildContext context, AppLocalizations l10n) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.comingSoon)));
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontSize: 24),
      ),
    );
  }
}

/// A persona's portrait and name, to pick them by.
class _PersonaOption extends StatelessWidget {
  const _PersonaOption({
    required this.personality,
    required this.selected,
    required this.onTap,
  });

  final Personality personality;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Column(
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 88),
                child: PersonaPortrait(
                  personality: personality,
                  selected: selected,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  personality.label(AppLocalizations.of(context)),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A row of options to pick one from, in Home's ink.
class _InkChoice<T> extends StatelessWidget {
  const _InkChoice({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  /// Every option with its label.
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      style: SegmentedButton.styleFrom(
        backgroundColor: AppColors.card,
        selectedBackgroundColor: AppColors.textPrimary,
        selectedForegroundColor: AppColors.card,
        side: const BorderSide(color: AppColors.textPrimary, width: 2.6),
        minimumSize: const Size.fromHeight(52),
      ),
      segments: [
        for (final MapEntry(:key, :value) in options.entries)
          ButtonSegment(value: key, label: Text(value)),
      ],
      selected: {selected},
      showSelectedIcon: false,
      onSelectionChanged: (s) => onSelected(s.first),
    );
  }
}

/// A setting with its current value, tapped to change it.
class _ValueTile extends StatelessWidget {
  const _ValueTile({
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Shrinks long currency names, which would crowd out the title.
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.4,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const Icon(Icons.edit_outlined, size: 18),
        ],
      ),
      onTap: onTap,
    );
  }
}
