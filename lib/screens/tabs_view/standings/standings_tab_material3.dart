import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/tabs_view/standings/leader_board_provider.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/adaptive_progress_indicator.dart';
import 'package:lingafriq/widgets/error_widet.dart';
import 'package:lingafriq/widgets/pan_african_app_bar.dart';
import 'package:lingafriq/providers/tab_scaffold_provider.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/utils/utils.dart';
import 'country_tab.dart';
import 'global_tab.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class StandingsTabIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;
}

final _tabIndexProvider = NotifierProvider<StandingsTabIndexNotifier, int>(
  StandingsTabIndexNotifier.new,
);

/// Beautiful Material 3 Standings Tab with Pan-African Design
class StandingsTabMaterial3 extends HookConsumerWidget {
  const StandingsTabMaterial3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final index = ref.watch(_tabIndexProvider);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? PanAfricanGradients.darkSurface
              : PanAfricanGradients.forest,
        ),
        child: ResponsiveSafeArea(
          child: Column(
            children: [
              // Header with Pan-African App Bar
              PanAfricanAppBar(
                title: l10nOf(context).shellLeaderboard,
                showBackButton: false,
                actions: [
                  Semantics(
                    label: l10nOf(context).shellOpenMenu,
                    button: true,
                    child: IconButton(
                      icon: const Icon(Icons.menu_rounded),
                      onPressed: () {
                        ref.read(scaffoldKeyProvider).currentState?.openDrawer();
                      },
                      tooltip: l10nOf(context).shellMenu,
                    ),
                  ),
                  Semantics(
                    excludeSemantics: true,
                    child: Image.asset(
                      Images.goldBar,
                      height: 0.1.sh,
                    ),
                  ),
                ],
              ),

              // Content
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? PanAfricanColors.surfaceDark
                        : PanAfricanColors.surfaceLight,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(PanAfricanRadius.xl),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Material 3 Segmented Button
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AdaptiveLayout.sideMargin(context),
                          vertical: PanAfricanSpacing.md,
                        ),
                        child: Semantics(
                          label: l10nOf(context).shellLeaderboardViewValueSwitchBetweenGlobal(index == 0 ? 'Global' : 'Country'),
                          child: SegmentedButton<int>(
                          segments: [
                            ButtonSegment<int>(
                              value: 0,
                              label: Text(l10nOf(context).shellGlobal),
                            ),
                            ButtonSegment<int>(
                              value: 1,
                              label: Text(l10nOf(context).shellCountry),
                            ),
                          ],
                          selected: {index},
                          onSelectionChanged: (Set<int> newSelection) {
                            // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
                            ref.read(_tabIndexProvider.notifier).state =
                                newSelection.first;
                          },
                          style: SegmentedButton.styleFrom(
                            selectedBackgroundColor: ModernGriotColors.primary,
                            selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
                            backgroundColor: isDark
                                ? PanAfricanColors.surfaceContainerDark
                                : PanAfricanColors.surfaceContainerLight,
                            foregroundColor: isDark
                                ? PanAfricanColors.textPrimaryDark
                                : PanAfricanColors.textPrimaryLight,
                          ),
                        ),
                        ),
                      ),
                      const Expanded(
                        child: _StandingsBuilder(),
                      ),
                    ],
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

class _StandingsBuilder extends HookConsumerWidget {
  const _StandingsBuilder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(_tabIndexProvider);
    final profilesAsync = ref.watch(leaderboardProvider).profiles;
    final userCountry =
        ref.watch(userProvider.select((value) => value?.nationality)) ?? "";

    return profilesAsync.when(
      data: (profiles) {
        return IndexedStack(
          index: index,
          children: [
            GlobalTab(profiles: profiles),
            CountryTab(
              profiles: profiles
                  .where((e) =>
                      e.nationality.toLowerCase() == userCountry.toLowerCase())
                  .toList(),
            ),
          ],
        );
      },
      error: (e, s) {
        return Center(
          child: StreamErrorWidget(
            error: e,
            onTryAgain: () {
              ref.invalidate(leaderboardProvider);
            },
          ),
        );
      },
      loading: () => AdaptiveProgressIndicator(
        message: l10nOf(context).shellLoadingLeaderboard,
      ),
    );
  }
}

