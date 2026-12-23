import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatting.dart';
import '../../l10n/app_localizations.dart';
import '../../models/stats_summary.dart';
import '../../state/log_controller.dart';
import '../../state/user_controller.dart';
import '../../widgets/app_card.dart';

/// Stats tab: range switch, per-day chart, totals, trigger breakdown, recap.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  StatsRange _range = StatsRange.week;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statsAsync = ref.watch(statsProvider(_range));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabStats)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            SegmentedButton<StatsRange>(
              segments: [
                for (final r in StatsRange.values)
                  ButtonSegment(value: r, label: Text(r.label(l10n))),
              ],
              selected: {_range},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _range = s.first),
            ),
            const SizedBox(height: AppSpacing.md),
            statsAsync.when(
              loading:
                  () => const Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              error: (e, _) => Text('$e'),
              data:
                  (stats) =>
                      stats.totalCount == 0
                          ? Padding(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Center(child: Text(l10n.statsEmpty)),
                          )
                          : _StatsBody(stats: stats),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsBody extends ConsumerWidget {
  const _StatsBody({required this.stats});

  final StatsSummary stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currency =
        ref.watch(userProfileProvider).valueOrNull?.currencySymbol ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PerDayChartCard(stats: stats),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: l10n.statsRangeTotal,
                value: '${stats.totalCount}',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _StatTile(
                label: l10n.statsRangeSpend,
                value: Formatting.spend(stats.totalSpend, currency),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _ByTriggerCard(stats: stats),
        if (stats.range == StatsRange.week) ...[
          const SizedBox(height: AppSpacing.md),
          _RecapCard(count: stats.totalCount),
        ],
      ],
    );
  }
}

class _PerDayChartCard extends StatelessWidget {
  const _PerDayChartCard({required this.stats});

  final StatsSummary stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final showDayLabels = stats.perDay.length <= 10;
    final maxCount = stats.perDay.map((d) => d.$2).reduce(math.max);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.statsCigarettesPerDay, style: theme.textTheme.labelSmall),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 160,
            child: Row(
              children: [
                for (final (day, count) in stats.perDay)
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: FractionallySizedBox(
                            alignment: Alignment.bottomCenter,
                            // Room for one more above the tallest bar.
                            heightFactor: count / (maxCount + 1),
                            child: Container(
                              width: showDayLabels ? 16 : 6,
                              decoration: BoxDecoration(
                                color: AppColors.accent,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.xs,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (showDayLabels)
                          Container(
                            height: 22,
                            padding: const EdgeInsets.only(top: AppSpacing.xs),
                            child: Text(
                              Formatting.weekdayLetter(day),
                              style: theme.textTheme.labelSmall,
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A labelled number on a card.
class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: text.labelSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: text.headlineMedium),
        ],
      ),
    );
  }
}

class _ByTriggerCard extends StatelessWidget {
  const _ByTriggerCard({required this.stats});

  final StatsSummary stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.statsByTrigger, style: theme.textTheme.labelSmall),
          const SizedBox(height: AppSpacing.sm),
          for (final (tag, count) in stats.byTrigger)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tag.label(l10n), style: theme.textTheme.bodyMedium),
                      Text('$count', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.xs),
                    child: LinearProgressIndicator(
                      // Sorted, so the first is the biggest.
                      value: count / stats.byTrigger.first.$2,
                      minHeight: 6,
                      backgroundColor: AppColors.accentSoft,
                      valueColor: const AlwaysStoppedAnimation(
                        AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RecapCard extends StatelessWidget {
  const _RecapCard({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.accentDeep,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.statsWeeklyRecap,
            style: const TextStyle(
              color: AppColors.onAccent,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.statsRecapLogged(count),
            style: const TextStyle(
              color: AppColors.onAccent,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
