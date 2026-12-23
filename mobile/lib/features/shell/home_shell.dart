import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../state/user_controller.dart';
import '../entries/entries_screen.dart';
import '../home/home_screen.dart';
import '../home/widgets/persona_acts.dart';
import '../settings/settings_screen.dart';
import '../stats/stats_screen.dart';

/// Root scaffold holding the four bottom-nav tabs. An [IndexedStack] keeps each
/// tab's state alive when switching.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  static const _tabs = [
    HomeScreen(),
    EntriesScreen(),
    StatsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final personality = ref.watch(
      userProfileProvider.select((profile) => profile.valueOrNull?.personality),
    );
    // The persona's ground runs on under the bar, down to the edge of the
    // screen. Stats is the one tab without it.
    final ground =
        _tabs[_index] is! StatsScreen && personality != null
            ? PersonaAct.of(personality).floorColor
            : null;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          // IndexedStack keeps hidden tabs ticking; the persona shouldn't.
          for (final (i, tab) in _tabs.indexed)
            TickerMode(enabled: i == _index, child: tab),
        ],
      ),
      bottomNavigationBar: AnnotatedRegion<SystemUiOverlayStyle>(
        // Android's own buttons sit on the same colour, without its white tint.
        value: SystemUiOverlayStyle(
          systemNavigationBarColor: ground ?? AppColors.background,
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarContrastEnforced: false,
        ),
        child: BottomNavigationBar(
          backgroundColor: ground,
          // Orange and grey are too faint on the persona's colour.
          selectedItemColor: ground == null ? null : AppColors.textPrimary,
          unselectedItemColor:
              ground == null
                  ? null
                  : AppColors.textPrimary.withValues(alpha: 0.7),
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              activeIcon: const Icon(Icons.home),
              label: l10n.tabHome,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.list_alt_outlined),
              activeIcon: const Icon(Icons.list_alt),
              label: l10n.tabEntries,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_outlined),
              activeIcon: const Icon(Icons.bar_chart),
              label: l10n.tabStats,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.settings_outlined),
              activeIcon: const Icon(Icons.settings),
              label: l10n.tabSettings,
            ),
          ],
        ),
      ),
    );
  }
}
