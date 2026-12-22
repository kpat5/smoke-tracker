import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/personality.dart';
import '../../core/localization_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../l10n/app_localizations.dart';
import '../../models/user_profile.dart';
import '../../state/mascot_copy.dart';
import '../../state/user_controller.dart';
import '../home/widgets/animated_mascot.dart';
import '../home/widgets/persona_acts.dart';

/// The first-launch intro: what the app is, what it does, that it doesn't
/// judge, and which persona to keep. A different persona hosts each page.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pageCount = 4;

  final _pages = PageController();
  int _page = 0;
  late Personality _pick = widget.profile.personality;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _finish() => ref
      .read(userProfileProvider.notifier)
      .save(widget.profile.copyWith(personality: _pick, onboarded: true));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final last = _page == _pageCount - 1;

    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goTo(_page - 1);
      },
      child: Scaffold(
        body: Stack(
          children: [
            PageView(
              controller: _pages,
              onPageChanged: (page) => setState(() => _page = page),
              children: [
                _Page(
                  host: Personality.gentleman,
                  line: l10n.onboardingWelcomeLine,
                  title: l10n.onboardingWelcomeTitle,
                  children: [
                    Text(l10n.onboardingWelcomeBody, style: text.bodyLarge),
                  ],
                ),
                _Page(
                  host: Personality.excited,
                  line: l10n.onboardingFeaturesLine,
                  title: l10n.onboardingFeaturesTitle,
                  children: [
                    for (final (icon, label) in [
                      (Icons.touch_app_outlined, l10n.onboardingFeatureLog),
                      (Icons.history, l10n.onboardingFeatureLate),
                      (Icons.sell_outlined, l10n.onboardingFeatureTrigger),
                      (Icons.bar_chart, l10n.onboardingFeatureStats),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(icon, size: 22),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(child: Text(label, style: text.bodyLarge)),
                          ],
                        ),
                      ),
                  ],
                ),
                _Page(
                  host: Personality.irritable,
                  line: l10n.onboardingNeutralLine,
                  title: l10n.onboardingNeutralTitle,
                  children: [
                    Text(l10n.onboardingNeutralBody, style: text.bodyLarge),
                  ],
                ),
                _Page(
                  host: _pick,
                  line: MascotCopy.introLine(_pick),
                  title: l10n.onboardingPersonaTitle,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        for (final p in Personality.values)
                          ChoiceChip(
                            label: Text(p.label(l10n)),
                            selected: _pick == p,
                            selectedColor: AppColors.textPrimary,
                            showCheckmark: false,
                            visualDensity: VisualDensity.compact,
                            onSelected: (_) => setState(() => _pick = p),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(_pick.bio(l10n), style: text.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Text(l10n.onboardingPersonaBody, style: text.bodyLarge),
                  ],
                ),
              ],
            ),
            if (!last)
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                    ),
                    onPressed: _finish,
                    child: Text(l10n.onboardingSkip),
                  ),
                ),
              ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SafeArea(
                minimum: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: SizedBox(
                    height: _Page.controlsHeight,
                    child: Column(
                      children: [
                        Semantics(
                          label: l10n.onboardingStep(_page + 1, _pageCount),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var i = 0; i < _pageCount; i++)
                                Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.all(AppSpacing.xs),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.textPrimary.withValues(
                                      alpha: i == _page ? 1 : 0.25,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.textPrimary,
                              foregroundColor: AppColors.onAccent,
                            ),
                            onPressed: last ? _finish : () => _goTo(_page + 1),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                last
                                    ? l10n.onboardingPersonaCta(
                                      _pick.label(l10n),
                                    )
                                    : l10n.onboardingNext,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One page, laid out like Home: [host] acts and talks against the sky, and
/// the words sit on the ground.
class _Page extends StatelessWidget {
  const _Page({
    required this.host,
    required this.line,
    required this.title,
    required this.children,
  });

  final Personality host;
  final String line;
  final String title;
  final List<Widget> children;

  /// Kept clear at the bottom for the dots and button drawn over every page.
  static const double controlsHeight = 80;

  /// Clear sky kept above the stage for speech bubbles.
  static const double _speechRoom = 64;

  @override
  Widget build(BuildContext context) {
    final act = PersonaAct.of(host);
    final screen = MediaQuery.sizeOf(context);
    return ColoredBox(
      color: act.floorColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ColoredBox(
              color: act.skyColor,
              child: SafeArea(
                bottom: false,
                child: LayoutBuilder(
                  builder:
                      (context, sky) => AnimatedMascot(
                        personality: host,
                        count: 0,
                        line: line,
                        stageHeight: math.min(
                          AnimatedMascot.heightFor(screen),
                          math.max(0, sky.maxHeight - _speechRoom),
                        ),
                      ),
                ),
              ),
            ),
          ),
          // Long text scrolls rather than squeezing the persona out.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: screen.height * 0.45),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ...children,
                ],
              ),
            ),
          ),
          const SafeArea(
            top: false,
            minimum: EdgeInsets.only(bottom: AppSpacing.md),
            child: SizedBox(height: controlsHeight),
          ),
        ],
      ),
    );
  }
}
