import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/screens/settings/settings_screen_material3.dart';
import 'package:lingafriq/screens/gamification/badge_collection_screen.dart';
import 'package:lingafriq/screens/gamification/leaderboard_screen.dart';
import 'package:lingafriq/screens/gamification/quest_screen.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_screen.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/profile/handle_setup_offer.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_edit_screen.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';
import 'package:lingafriq/widgets/responsive_safe_area.dart';
import 'package:lingafriq/widgets/skeleton_loader.dart';
import 'package:lingafriq/widgets/error_state_widget.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_tab.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Beautiful Material 3 Profile Screen with Pan-African Design
class ProfileScreenMaterial3 extends HookConsumerWidget {
  const ProfileScreenMaterial3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final user = ref.watch(userProvider);
    final gamificationState = ref.watch(gamificationProvider);
    final gamification = ref.read(gamificationProvider.notifier).gamification;
    final fetching = useState<bool?>(null);
    final gamificationPayload = useState<Map<String, dynamic>?>(null);

    Future<void> load() async {
      fetching.value = true;
      try {
        if (ref.read(userProvider) == null) {
          await ref.read(userProvider.notifier).refreshUser();
        }
        gamificationPayload.value = await loadStoredGamificationPayload(ref);
        await ref.read(gamificationProvider.notifier).refreshGamification();
      } catch (_) {
        // Fall through to Retry when nothing stored is available.
      }
      if (context.mounted) fetching.value = false;
    }

    useEffect(() {
      Future.microtask(load);
      return null;
    }, const []);

    final storedStreak = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['dailyStreak', 'daily_streak', 'streak'],
      modelValue: gamification.dailyStreak,
      missingDefault: 0,
    );
    final storedXp = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['xp', 'totalXP', 'total_xp'],
      modelValue: gamification.xp,
      missingDefault: 0,
    );
    final storedLevel = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['level'],
      modelValue: gamification.level,
      missingDefault: 1,
    );
    final statsFailed = gamificationLoadFailed(gamificationState) ||
        (fetching.value == false &&
            user == null &&
            storedStreak == null &&
            storedXp == null &&
            storedLevel == null);
    final profileFailed = user == null && fetching.value == false;

    return Scaffold(
      body: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: ResponsiveSafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(context, isDark),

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
                  child: profileFailed
                      ? AppErrorState(
                          message: 'Failed to load profile stats.',
                          onRetry: load,
                        )
                      : SingleChildScrollView(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    child: Column(
                      children: [
                        SizedBox(height: PanAfricanSpacing.sm),

                        // Profile Info Card
                        _buildProfileInfoCard(context, isDark, user, ref),
                        const ProfileHandleSetup(
                          padding: EdgeInsets.only(top: LingAfriqTokens.spacing16),
                        ),
                        SizedBox(height: PanAfricanSpacing.lg),

                        // Stats
                        statsFailed &&
                                storedStreak == null &&
                                storedXp == null &&
                                storedLevel == null
                            ? AppErrorState(
                                message: gamificationState.errorMessage ??
                                    'Failed to load profile stats.',
                                onRetry: load,
                              )
                            : gamificationState.isLoading &&
                                    storedStreak == null &&
                                    storedXp == null &&
                                    storedLevel == null
                            ? Row(
                                children: [
                                  const Expanded(child: SkeletonStatCard()),
                                  SizedBox(width: PanAfricanSpacing.sm),
                                  const Expanded(child: SkeletonStatCard()),
                                  SizedBox(width: PanAfricanSpacing.sm),
                                  const Expanded(child: SkeletonStatCard()),
                                ],
                              )
                            : _buildStats(
                          context,
                          isDark,
                              streak: storedStreak,
                              totalXp: storedXp,
                              level: storedLevel,
                            ),
                        SizedBox(height: PanAfricanSpacing.lg),

                        // Menu Items
                        _buildMenuItems(context, isDark),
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
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      child: Row(
        children: [
          _HeaderIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
          SizedBox(width: PanAfricanSpacing.md),
          Expanded(
            child: Text(
              'Profile',
              style: PanAfricanTypography.headlineMedium(context)
                  .copyWith(color: onSurface),
            ),
          ),
          _HeaderIconButton(
            icon: Icons.settings_rounded,
            onTap: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                SmoothPageRoute(
                  child: const SettingsScreenMaterial3(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileInfoCard(
      BuildContext context, bool isDark, ProfileModel? user, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final displayName = storedProfileName(user);
    final globalId = storedProfileHandle(user);
    final avatar = user?.avatar;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
        boxShadow: PanAfricanShadows.sm,
      ),
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: PanAfricanShadows.sm,
                ),
                child: CircleAvatar(
                  radius: 50.w,
                  backgroundColor: ModernGriotColors.primary,
                  backgroundImage: avatar != null && avatar.isNotEmpty
                      ? NetworkImage(avatar)
                      : null,
                  child: avatar == null || avatar.isEmpty
                      ? Icon(
                          Icons.person_rounded,
                          size: 50.sp,
                          color: colorScheme.onPrimary,
                        )
                      : null,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(PanAfricanSpacing.xxs),
                  decoration: BoxDecoration(
                    color: ModernGriotColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark
                          ? PanAfricanColors.surfaceDark
                          : PanAfricanColors.surfaceLight,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: 16.sp,
                    color: colorScheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: PanAfricanSpacing.md),
          if (displayName != null)
            Text(
              displayName,
              style: PanAfricanTypography.headlineSmall(context),
            ),
          if (globalId != null) ...[
          SizedBox(height: PanAfricanSpacing.xxs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.alternate_email_rounded,
                size: 14.sp,
                color: ModernGriotColors.primary,
              ),
              SizedBox(width: PanAfricanSpacing.xxs),
              Text(
                '@$globalId',
                style: PanAfricanTypography.bodyMedium(context).copyWith(
                  color: ModernGriotColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(width: PanAfricanSpacing.xs),
              Tooltip(
                message: 'Your unique handle (global_id) - shown in chat and search',
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 14.sp,
                  color: PanAfricanColors.neutralMedium,
                ),
              ),
            ],
          ),
          ],
          SizedBox(height: PanAfricanSpacing.md),
          PanAfricanButton(
            label: 'Edit Profile',
            icon: Icons.edit_rounded,
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                SmoothPageRoute(
                  child: const ProfileEditScreen(),
                ),
              );
            },
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1);
  }

  Widget _buildStats(
    BuildContext context,
    bool isDark, {
    required int? streak,
    required int? totalXp,
    required int? level,
  }) {
    final children = <Widget>[
      if (streak != null)
        Expanded(
          child: _StatItem(
            label: 'Streak',
            value: '$streak',
            icon: Icons.local_fire_department_rounded,
            color: context.panTertiary,
            isDark: isDark,
          )
              .animate(delay: 100.ms)
              .fadeIn(duration: 300.ms)
              .slideX(begin: -0.1),
        ),
      if (totalXp != null)
        Expanded(
          child: _StatItem(
            label: 'XP',
            value: _formatCompactNumber(totalXp),
            icon: Icons.star_rounded,
            color: context.panSecondary,
            isDark: isDark,
          ).animate(delay: 200.ms).fadeIn(duration: 300.ms),
        ),
      if (level != null)
        Expanded(
          child: _StatItem(
            label: 'Level',
            value: '$level',
            icon: Icons.trending_up_rounded,
            color: ModernGriotColors.primary,
            isDark: isDark,
          ).animate(delay: 300.ms).fadeIn(duration: 300.ms).slideX(begin: 0.1),
        ),
    ];
    if (children.isEmpty) return const SizedBox.shrink();
    return Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(width: PanAfricanSpacing.sm),
          children[i],
        ],
      ],
    );
  }

  String _formatCompactNumber(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 10000) return '${(value / 1000).toStringAsFixed(1)}K';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(2)}K';
    return value.toString();
  }

  Widget _buildMenuItems(BuildContext context, bool isDark) {
    final iconColor = ModernGriotColors.primary;
    final menuItems = [
      _MenuItem(
        title: 'Badges',
        icon: Icons.workspace_premium_rounded,
        color: iconColor,
        onTap: () {
          Navigator.push(
            context,
            SmoothPageRoute(
              child: const BadgeCollectionScreen(),
            ),
          );
        },
      ),
      _MenuItem(
        title: 'Leaderboard',
        icon: Icons.emoji_events_rounded,
        color: iconColor,
        onTap: () {
          Navigator.push(
            context,
            SmoothPageRoute(
              child: const LeaderboardScreen(),
            ),
          );
        },
      ),
      _MenuItem(
        title: 'Achievements',
        icon: Icons.stars_rounded,
        color: iconColor,
        onTap: () {
          Navigator.push(
            context,
            SmoothPageRoute(child: const QuestScreen()),
          );
        },
      ),
      _MenuItem(
        title: 'Progress',
        icon: Icons.timeline_rounded,
        color: iconColor,
        onTap: () {
          Navigator.push(
            context,
            SmoothPageRoute(child: const ProgressDashboardScreen()),
          );
        },
      ),
      _MenuItem(
        title: 'Settings',
        icon: Icons.settings_rounded,
        color: iconColor,
        onTap: () {
          Navigator.push(
            context,
            SmoothPageRoute(
              child: const SettingsScreenMaterial3(),
            ),
          );
        },
      ),
    ];

    return Column(
      children: menuItems.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        return Container(
          margin: EdgeInsets.only(bottom: PanAfricanSpacing.sm),
          decoration: BoxDecoration(
            color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
            borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
            boxShadow: PanAfricanShadows.sm,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                HapticFeedback.lightImpact();
                item.onTap();
              },
              borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: PanAfricanSpacing.sm,
                  vertical: PanAfricanSpacing.md,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(PanAfricanSpacing.sm),
                      decoration: BoxDecoration(
                        color: item.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                      ),
                      child: Icon(
                        item.icon,
                        color: item.color,
                        size: 24.sp,
                      ),
                    ),
                    SizedBox(width: PanAfricanSpacing.md),
                    Expanded(
                      child: Text(
                        item.title,
                        style: PanAfricanTypography.bodyLarge(context),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: PanAfricanColors.neutralMedium,
                      size: 24.sp,
                    ),
                  ],
                ),
              ),
            ),
          ),
        )
            .animate(delay: (index * 50).ms)
            .fadeIn(duration: 300.ms)
            .slideX(begin: 0.1);
      }).toList(),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Material(
      color: onSurface.withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.sm),
          child: Icon(icon, color: onSurface, size: 24.sp),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
        boxShadow: PanAfricanShadows.sm,
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.sp),
          SizedBox(height: PanAfricanSpacing.xs),
          Text(
            value,
            style: PanAfricanTypography.titleLarge(context),
          ),
          SizedBox(height: PanAfricanSpacing.xxs),
          Text(
            label,
            style: PanAfricanTypography.bodySmall(context),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MenuItem({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}
