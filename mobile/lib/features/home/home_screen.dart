import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/trigger_tag.dart';
import '../../core/localization_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatting.dart';
import '../../l10n/app_localizations.dart';
import '../../models/log_entry.dart';
import '../../models/user_profile.dart';
import '../../state/log_controller.dart';
import '../../state/mascot_copy.dart';
import '../../state/user_controller.dart';
import '../../widgets/currency_picker.dart';
import '../../widgets/drag_logo.dart';
import '../../widgets/edit_number_dialog.dart';
import '../../widgets/trigger_picker.dart';
import '../quick_log/log_editor_sheet.dart';
import 'widgets/animated_mascot.dart';
import 'widgets/persona_acts.dart';
import 'widgets/tally_marks.dart';

/// Home tab as one picture: the persona acts out their scene and talks in
/// speech bubbles against the sky, and today's numbers and the one-tap log button
/// sit on the ground below. It scrolls on short screens. Per the design doc
/// there is no recent-entries list here.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final entries = ref.watch(entriesProvider).valueOrNull ?? const [];

    return Scaffold(
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => SafeArea(child: Center(child: Text('$e'))),
        data: (profile) {
          final now = DateTime.now();
          final today = entries.where(
            (e) => DateUtils.isSameDay(e.occurredAt, now),
          );
          return _HomeBody(
            profile: profile,
            count: today.length,
            spend: spendByCurrency(today),
          );
        },
      ),
    );
  }
}

class _HomeBody extends ConsumerWidget {
  const _HomeBody({
    required this.profile,
    required this.count,
    required this.spend,
  });

  final UserProfile profile;
  final int count;

  /// Today's spend by currency symbol.
  final Map<String, double> spend;

  /// Screen height that Home fills with no room to spare.
  static const double _compactHeight = 600;

  /// Sky kept above the stage for the logo and speech bubbles.
  static const double _skyRoom = 92;

  static const double _logoHeight = 76;

  /// Where there's no extra sky, so speech bubbles stay clear of it.
  static const double _compactLogoHeight = 56;

  Future<void> _logNow(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final (trigger, customTagLabel) = ref.read(quickLogTriggerProvider);
    final created = await ref
        .read(logActionsProvider)
        .logCigarette(
          occurredAt: DateTime.now(),
          createdVia: CreatedVia.quick,
          trigger: trigger,
          customTagLabel: customTagLabel,
        );
    // The trigger only ever applies to the log it was set for.
    ref.read(quickLogTriggerProvider.notifier).state = (TriggerTag.none, null);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.snackLogged),
          action: SnackBarAction(
            label: l10n.actionUndo,
            onPressed:
                () => ref.read(logActionsProvider).deleteLog(created.logId),
          ),
        ),
      );
  }

  /// Changes the saved price, so it holds for every log from now on.
  Future<void> _editPrice(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    var currency = profile.currency;
    final parsed = await showEditNumberDialog(
      context,
      title: l10n.quickLogPriceDialogTitle,
      initial: Formatting.editable(profile.costPerCigarette),
      leading: CurrencyButton(
        initial: currency,
        onChanged: (c) => currency = c,
      ),
    );
    if (parsed != null) {
      await ref
          .read(userProfileProvider.notifier)
          .save(
            profile.withCostPerCigarette(parsed).copyWith(currency: currency),
          );
    }
  }

  Future<void> _editTrigger(
    BuildContext context,
    WidgetRef ref,
    TriggerTag current,
    String? currentCustomLabel,
  ) async {
    final result = await showTriggerPickerDialog(
      context,
      initial: current,
      initialCustomLabel: currentCustomLabel,
    );
    if (result != null) {
      ref.read(quickLogTriggerProvider.notifier).state = result;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final act = PersonaAct.of(profile.personality);
    final (triggerTag, triggerCustomLabel) = ref.watch(quickLogTriggerProvider);
    final triggerLabel =
        triggerTag == TriggerTag.none
            ? l10n.quickLogTriggerLabel
            : triggerTag.label(l10n, triggerCustomLabel);

    return ColoredBox(
      color: act.skyColor,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final stageHeight = AnimatedMascot.heightFor(constraints.biggest);
            // Taller phones get more sky.
            final extraSky = math.max(
              0.0,
              (constraints.maxHeight - _compactHeight) / 2,
            );
            final logoHeight =
                extraSky < _skyRoom / 2 ? _compactLogoHeight : _logoHeight;
            // What the two figures share, between the margins and gaps.
            final figuresWidth =
                constraints.maxWidth - 2 * (AppSpacing.lg + AppSpacing.md);
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sky: the persona, and what they say.
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            // Tucked under the ground so no hairline shows.
                            bottom: -1,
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
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                DragLogo(height: logoHeight),
                                SizedBox(
                                  height:
                                      _skyRoom -
                                      logoHeight +
                                      extraSky +
                                      stageHeight,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Ground: the floor of the scene carries on to the bottom.
                      Expanded(
                        child: ColoredBox(
                          color: act.floorColor,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              AppSpacing.sm,
                              AppSpacing.lg,
                              AppSpacing.sm,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _Figure(
                                      value: '$count',
                                      label: l10n.statTodayLabel,
                                      maxWidth: figuresWidth * 0.4,
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(child: TallyMarks(count: count)),
                                    const SizedBox(width: AppSpacing.md),
                                    _Figure(
                                      value: Formatting.spend(
                                        spend,
                                        profile.currencySymbol,
                                      ),
                                      label: l10n.statSpentTodayLabel,
                                      maxWidth: figuresWidth * 0.6,
                                      alignEnd: true,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                const Spacer(),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Flexible(
                                      flex: 3,
                                      child: _InkTextButton(
                                        icon: Icons.edit_outlined,
                                        label: l10n.quickLogPriceLabel(
                                          Formatting.cost(
                                            profile.costPerCigarette,
                                            profile.currencySymbol,
                                          ),
                                        ),
                                        onPressed:
                                            () => _editPrice(context, ref),
                                      ),
                                    ),
                                    Flexible(
                                      flex: 2,
                                      child: _InkTextButton(
                                        icon: Icons.sell_outlined,
                                        label: triggerLabel,
                                        onPressed:
                                            () => _editTrigger(
                                              context,
                                              ref,
                                              triggerTag,
                                              triggerCustomLabel,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.textPrimary,
                                    foregroundColor: AppColors.onAccent,
                                  ),
                                  onPressed: () => _logNow(context, ref),
                                  child: Text(l10n.ctaJustSmoked),
                                ),
                                Center(
                                  child: _InkTextButton(
                                    label: l10n.logEarlier,
                                    onPressed:
                                        () => LogEditorSheet.show(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// How long text on Home takes to change after a log.
Duration _changeDuration(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 280);

/// A big number that rolls over when it changes, with its label underneath.
/// It shrinks to [maxWidth] for long amounts, mixed currencies and large text.
class _Figure extends StatelessWidget {
  const _Figure({
    required this.value,
    required this.label,
    required this.maxWidth,
    this.alignEnd = false,
  });

  final String value;
  final String label;
  final double maxWidth;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: alignEnd ? Alignment.topRight : Alignment.topLeft,
        child: Column(
          crossAxisAlignment:
              alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            ClipRect(
              child: AnimatedSwitcher(
                duration: _changeDuration(context),
                transitionBuilder:
                    (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 0.6),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                child: Text(
                  value,
                  key: ValueKey(value),
                  style: text.headlineLarge?.copyWith(
                    fontSize: 42,
                    height: 1.1,
                  ),
                ),
              ),
            ),
            Text(
              label,
              style: text.labelSmall?.copyWith(
                color: AppColors.textPrimary.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A quiet text button in the same ink as the drawings.
class _InkTextButton extends StatelessWidget {
  const _InkTextButton({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      style: TextButton.styleFrom(foregroundColor: AppColors.textPrimary),
      onPressed: onPressed,
      icon: icon == null ? null : Icon(icon, size: 16),
      label: Text(label, overflow: TextOverflow.ellipsis),
    );
  }
}
