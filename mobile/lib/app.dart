import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell/home_shell.dart';
import 'l10n/app_localizations.dart';
import 'state/user_controller.dart';

/// Root widget: wires up the theme, localization and the tabbed shell,
/// with the intro in front of it on the first launch.
class SmokeTrackerApp extends ConsumerWidget {
  const SmokeTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ref
          .watch(userProfileProvider)
          .when(
            loading: () => const Scaffold(),
            // Home shows the error.
            error: (_, _) => const HomeShell(),
            data:
                (profile) =>
                    profile.onboarded
                        ? const HomeShell()
                        : OnboardingScreen(profile: profile),
          ),
    );
  }
}
