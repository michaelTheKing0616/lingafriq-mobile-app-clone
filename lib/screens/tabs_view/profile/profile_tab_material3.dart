import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/screens/passport/passport_gate.dart' show PassportEntry;
import 'package:lingafriq/screens/profile/handle_setup_offer.dart';
import 'package:lingafriq/screens/progress/progress_coach_section.dart'
    show ProgressEntry;
import 'package:lingafriq/services/env_config.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/navigation_provider.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/tabs_view/profile/change_password_screen.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_edit_screen.dart';
import 'package:lingafriq/screens/tabs_view/profile/suggest_language_screen.dart';
import 'package:lingafriq/screens/tabs_view/standings/standings_tab_material3.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/gamification/currency_display_widget.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/widgets/pan_african_app_bar.dart';
import 'package:lingafriq/providers/tab_scaffold_provider.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:lingafriq/utils/constants.dart';
import 'package:loading_overlay_pro/loading_overlay_pro.dart';
import 'package:lingafriq/providers/auth_provider.dart';
import 'package:lingafriq/providers/dialog_provider.dart';
import 'package:lingafriq/avatars/avatars.dart';
import 'delete_account_dialogue.dart';
import 'package:lingafriq/screens/onboarding/v2/journey_in_app.dart';
import 'package:lingafriq/screens/tabs_view/all_features_screen.dart';
import 'package:lingafriq/features/global_chat/global_chat_policy.dart';
import 'package:lingafriq/navigation/feature_directory.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_tab.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Beautiful Material 3 Profile Tab with Pan-African Design
class ProfileTabMaterial3 extends HookConsumerWidget {
  const ProfileTabMaterial3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final isLoading = ref.watch(apiProvider.select((value) => value.isLoading));
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gamificationState = ref.watch(gamificationProvider);
    final gamificationNotifier = ref.read(gamificationProvider.notifier);
    final gamification = gamificationNotifier.gamification;
    final fetching = useState<bool?>(null);
    final profilePayload = useState<Map<String, dynamic>?>(null);
    final gamificationPayload = useState<Map<String, dynamic>?>(null);
    final statsFailed = useState(false);

    Future<void> load() async {
      fetching.value = true;
      statsFailed.value = false;
      try {
        if (ref.read(userProvider) == null) {
          await ref.read(userProvider.notifier).refreshUser();
        }
        final loadedUser = ref.read(userProvider);
        if (loadedUser != null) {
          profilePayload.value = await loadStoredProfilePayload(ref, loadedUser.id);
        } else {
          profilePayload.value = null;
        }
        gamificationPayload.value = await loadStoredGamificationPayload(ref);
        try {
          await gamificationNotifier.refreshGamification();
        } catch (_) {
          statsFailed.value = true;
        }
        if (gamificationLoadFailed(ref.read(gamificationProvider)) &&
            gamificationPayload.value == null) {
          statsFailed.value = true;
        }
      } catch (_) {
        statsFailed.value = true;
      }
      if (context.mounted) fetching.value = false;
    }

    useEffect(() {
      Future.microtask(load);
      return null;
    }, const []);

    final storedName = storedProfileText(user?.username) ?? storedProfileName(user);
    final storedEmail = storedProfileText(user?.email);
    final storedLevel = storedProfileText(user?.level);
    final storedStreak = honestProfileStreak(user, profilePayload.value);
    final storedRank = honestProfileRank(user, profilePayload.value);
    final storedXp = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['xp', 'totalXP', 'total_xp'],
      modelValue: gamification.xp,
      missingDefault: 0,
    );
    final storedGamificationLevel = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['level'],
      modelValue: gamification.level,
      missingDefault: 1,
    );
    final storedDailyStreak = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['dailyStreak', 'daily_streak', 'streak'],
      modelValue: gamification.dailyStreak,
      missingDefault: 0,
    );
    final storedCowries = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['cowries', 'ngwenya'],
      modelValue: gamification.cowries,
      missingDefault: 0,
    );
    final badgesStored = payloadContainsAnyKey(
      gamificationPayload.value,
      const <String>['unlockedBadges', 'unlocked_badges'],
    );
    final unlockedBadges = badgesStored
        ? ((gamificationPayload.value!['unlockedBadges'] ??
                    gamificationPayload.value!['unlocked_badges']) as List?)
                ?.length ??
            gamificationNotifier.unlockedBadges.length
        : null;
    final totalBadges = gamificationNotifier.allBadges.length;
    final badgeProgress = unlockedBadges != null && totalBadges > 0
        ? unlockedBadges / totalBadges
        : 0.0;
    final levelTitleStored = storedProfileText(
      gamificationPayload.value?['levelTitle']?.toString(),
    );
    final profileFailed = user == null && fetching.value == false;
    final showStatsRetry = (statsFailed.value ||
            gamificationLoadFailed(gamificationState)) &&
        storedXp == null &&
        storedGamificationLevel == null &&
        storedDailyStreak == null &&
        storedCowries == null;

    return LoadingOverlayPro(
      isLoading: isLoading,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            color: isDark
                ? PanAfricanGradients.darkSurface.colors.first
                : PanAfricanGradients.forest.colors.first,
          ),
          child: ResponsiveSafeArea(
            child: Column(
              children: [
                // Header with Pan-African App Bar
                PanAfricanAppBar(
                  title: l10nOf(context).shellProfile,
                  showBackButton: false,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.menu_rounded),
                      onPressed: () {
                        ref.read(scaffoldKeyProvider).currentState?.openDrawer();
                      },
                      tooltip: l10nOf(context).shellMenu,
                    ),
                  ],
                ),

                if (profileFailed)
                  Expanded(
                    child: PanAfricanErrorState(
                      title: l10nOf(context).profErrorTitle,
                      description: l10nOf(context).profErrorBody,
                      retryLabel: l10nOf(context).shellRetry,
                      onRetry: load,
                    ),
                  )
                else ...[
                // Profile Header
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AdaptiveLayout.sideMargin(context),
                    vertical: PanAfricanSpacing.md,
                  ),
                  child: PanAfricanCard(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    child: Row(
                      children: [
                        // Profile Avatar (from Avatar Intelligence System)
                        Semantics(
                          label: l10nOf(context).shellProfileAvatarTapToEditProfile,
                          button: true,
                          child: LingAfriqAvatar(
                            size: 0.25.sw,
                            showBorder: true,
                            onTap: () {
                              ref.read(navigationProvider).navigateTo(
                                const ProfileEditScreen(),
                              );
                            },
                          ),
                        ),
                        SizedBox(width: PanAfricanSpacing.md),
                        // Profile Details
                        Expanded(
                          child: Semantics(
                            label: [
                              if (storedName != null) storedName,
                              if (storedEmail != null) storedEmail,
                              if (storedLevel != null)
                                l10nOf(context).shellLevelValue(storedLevel),
                              if (storedStreak != null)
                                l10nOf(context).shellStreakValue('$storedStreak'),
                            ].join(', '),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (storedName != null)
                                  Text(
                                    storedName,
                                    style: PanAfricanTypography.headlineSmall(context),
                                  ),
                                SizedBox(height: PanAfricanSpacing.xs),
                                if (storedEmail != null)
                                  Text(
                                    storedEmail,
                                    style: PanAfricanTypography.bodyMedium(context).copyWith(
                                      color: PanAfricanColors.neutralMedium,
                                    ),
                                  ),
                                SizedBox(height: PanAfricanSpacing.sm),
                                Wrap(
                                  spacing: PanAfricanSpacing.xs,
                                  runSpacing: PanAfricanSpacing.xxs,
                                  children: [
                                    if (storedLevel != null)
                                      PanAfricanBadge(
                                        label: l10nOf(context).shellLevelValue(storedLevel),
                                        color: ModernGriotColors.primary,
                                        icon: Icons.trending_up_rounded,
                                      ),
                                    if (storedStreak != null)
                                      PanAfricanBadge(
                                        label: l10nOf(context).shellStreakValue('$storedStreak'),
                                        color: context.panTertiary,
                                        icon: Icons.local_fire_department_rounded,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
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
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: AdaptiveLayout.sideMargin(context),
                        vertical: PanAfricanSpacing.md,
                      ),
                      child: Column(
                        children: [
                          const ProfileHandleSetup(showStored: true),
                          if (showStatsRetry)
                            PanAfricanErrorState(
                              title: l10nOf(context).profErrorTitle,
                              description: l10nOf(context).profErrorBody,
                              retryLabel: l10nOf(context).shellRetry,
                              onRetry: load,
                            )
                          else ...[
                          if (storedCowries != null) ...[
                            const CurrencyDisplayWidget(compact: false),
                            SizedBox(height: PanAfricanSpacing.md),
                          ],

                          // Achievements Summary
                          PanAfricanCard(
                            padding: EdgeInsets.all(PanAfricanSpacing.lg),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.workspace_premium_rounded,
                                        color: context.panSecondary),
                                    SizedBox(width: PanAfricanSpacing.sm),
                                    Text(
                                      l10nOf(context).shellAchievements,
                                      style: PanAfricanTypography.titleLarge(context),
                                    ),
                                    if (unlockedBadges != null) ...[
                                      const Spacer(),
                                      Text(
                                        l10nOf(context).shellUnlockedbadgesTotalbadges(unlockedBadges.toString(), totalBadges.toString()),
                                        style: PanAfricanTypography.labelLarge(context).copyWith(
                                          color: PanAfricanColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                if (unlockedBadges != null) ...[
                                  SizedBox(height: PanAfricanSpacing.sm),
                                  Semantics(
                                    label: l10nOf(context).shellAchievementProgressUnlockedbadgesOutOfTotal(unlockedBadges.toString(), totalBadges.toString()),
                                    value: '${(badgeProgress * 100).toInt()}%',
                                    child: PanAfricanProgressBar(
                                      progress: badgeProgress,
                                      color: context.panSecondary,
                                      height: 8.h,
                                    ),
                                  ),
                                ],
                                SizedBox(height: PanAfricanSpacing.md),
                                Wrap(
                                  spacing: PanAfricanSpacing.sm,
                                  runSpacing: PanAfricanSpacing.xxs,
                                  children: [
                                    if (storedXp != null)
                                      PanAfricanBadge(
                                        label: l10nOf(context).shellValueXp('$storedXp'),
                                        color: ModernGriotColors.primary,
                                        icon: Icons.stars_rounded,
                                      ),
                                    if (levelTitleStored != null)
                                      PanAfricanBadge(
                                        label: levelTitleStored,
                                        color: context.panTertiary,
                                        icon: Icons.emoji_events_rounded,
                                      ),
                                    if (storedDailyStreak != null)
                                      PanAfricanBadge(
                                        label: l10nOf(context).shellStreakValue('$storedDailyStreak'),
                                        color: PanAfricanColors.kenteRed,
                                        icon: Icons.local_fire_department_rounded,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          ],
                          SizedBox(height: PanAfricanSpacing.md),

                          // Global Ranking
                          if (storedRank != null)
                            _ProfileCard(
                              isDark: isDark,
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.emoji_events_rounded,
                                    color: context.panSecondary,
                                  ),
                                  SizedBox(width: PanAfricanSpacing.sm),
                                  Expanded(
                                    child: Text(
                                      l10nOf(context).shellGlobalRanking,
                                      style: PanAfricanTypography.titleMedium(
                                        context,
                                      ),
                                    ),
                                  ),
                                  Semantics(
                                    label: l10nOf(context).shellGlobalRankValue('$storedRank'),
                                    child: PanAfricanBadge(
                                      label: l10nOf(context).shellValue12bd('$storedRank'),
                                      color: ModernGriotColors.primary,
                                      icon: Icons.trending_up_rounded,
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () {
                                ref.read(navigationProvider).navigateTo(
                                      const StandingsTabMaterial3(),
                                    );
                              },
                            ),

                          SizedBox(height: PanAfricanSpacing.md),

                          // Menu Items
                          const ProgressEntry(),
                          const PassportEntry(),
                          JourneyProfileMenu(
                            openFeatures: () => AllFeaturesScreen.open(
                              context,
                              hiddenKeys: ref.read(globalChatEntryVisibleProvider)
                                  ? const <String>{}
                                  : kGlobalChatFeatureKeys,
                            ),
                          ),
                          _ProfileCard(
                            isDark: isDark,
                            child: PanAfricanListTile(
                              title: l10nOf(context).shellChangePassword,
                              subtitle: l10nOf(context).shellUpdateYourCredentialsSecurely,
                              leading: const Icon(
                                Icons.lock_outline,
                                color: ModernGriotColors.primary,
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: PanAfricanColors.neutralMedium,
                              ),
                            ),
                            onTap: () {
                              ref.read(navigationProvider).navigateTo(
                                const ChangePasswordScreen(),
                              );
                            },
                          ),

                          _ProfileCard(
                            isDark: isDark,
                            child: PanAfricanListTile(
                              title: l10nOf(context).shellGiveUsFeedback,
                              subtitle: l10nOf(context).shellHelpUsImproveLingafriq,
                              leading: const Icon(
                                Icons.feedback_outlined,
                                color: ModernGriotColors.primary,
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: PanAfricanColors.neutralMedium,
                              ),
                            ),
                            onTap: () {
                              ref.read(navigationProvider).navigateTo(
                                const SuggestLanguageScreen(),
                              );
                            },
                          ),

                          _ProfileCard(
                            isDark: isDark,
                            child: PanAfricanListTile(
                              title: l10nOf(context).shellWhoAreWe,
                              subtitle: l10nOf(context).shellLearnAboutTheLingafriqMission,
                              leading: const Icon(
                                Icons.info_outline,
                                color: ModernGriotColors.primary,
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: PanAfricanColors.neutralMedium,
                              ),
                            ),
                            onTap: () {
                              kLaunchUrl('${EnvConfig.appWebUrl}/#about-us');
                            },
                          ),

                          _ProfileCard(
                            isDark: isDark,
                            child: PanAfricanListTile(
                              title: l10nOf(context).shellPrivacyUserPolicy,
                              subtitle: l10nOf(context).shellReadHowYourDataIsProtected,
                              leading: const Icon(
                                Icons.privacy_tip_outlined,
                                color: ModernGriotColors.primary,
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: PanAfricanColors.neutralMedium,
                              ),
                            ),
                            onTap: () {
                              kLaunchUrl('${EnvConfig.appWebUrl}/app-policy.html');
                            },
                          ),

                          _ProfileCard(
                            isDark: isDark,
                            child: PanAfricanListTile(
                              title: l10nOf(context).shellDeleteYourAccount,
                              subtitle: l10nOf(context).shellThisActionIsPermanent,
                              leading: Icon(
                                Icons.delete_outline,
                                color: context.panError,
                              ),
                              trailing: const Icon(
                                Icons.chevron_right,
                                color: PanAfricanColors.neutralMedium,
                              ),
                            ),
                            onTap: () async {
                              final result =
                                  await DeleteAccountDialog.showDeleteAccountDialog(
                                context,
                              );
                              if (result != true) return;
                              if (!context.mounted) return;
                              final typedPassword =
                                  await EnterPasswordDialog.show(context);
                              if (typedPassword == null ||
                                  typedPassword.isEmpty) {
                                return;
                              }

                              final data = {
                                "current_password": typedPassword,
                              };
                              final deleteResult =
                                  await ref.read(apiProvider.notifier).deleteUser(
                                        data,
                                      );
                              if (deleteResult != true) return;
                              await ref
                                  .read(dialogProvider(""))
                                  .showPlatformDialogue(
                                    title: l10nOf(context).shellAccountDeleted,
                                  );
                              ref.read(authProvider.notifier).signOut(
                                    deleteAccount: true,
                                  );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool isDark;

  const _ProfileCard({
    required this.child,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return PanAfricanCard(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.md),
      backgroundColor:
          isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
      onTap: onTap,
      child: child,
    );
  }
}

