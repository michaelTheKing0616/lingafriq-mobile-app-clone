import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/auth_provider.dart';
import 'package:intl/intl.dart';
import 'package:lingafriq/providers/dialog_provider.dart';
import 'package:lingafriq/screens/settings/settings_screen.dart';
import 'package:lingafriq/widgets/error_boundary.dart';
import 'package:lingafriq/widgets/animations/smooth_transitions.dart';
import 'package:lingafriq/widgets/gamification/level_display_widget.dart';
import 'package:lingafriq/widgets/gamification/currency_display_widget.dart';
import 'package:lingafriq/widgets/gamification/streak_display_widget.dart';
import 'package:lingafriq/utils/performance_utils.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_tab.dart';
import 'package:lingafriq/widgets/error_state_widget.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// User Profile Screen - Pan-African Design System
class UserProfileScreen extends HookConsumerWidget {
  final VoidCallback? onBack;
  final VoidCallback? onLogout;

  const UserProfileScreen({super.key, this.onBack, this.onLogout});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ErrorBoundary(
      errorMessage:
          'Unable to load profile. Please check your connection and try again.',
      child: _buildProfile(context, ref),
    );
  }

  Widget _buildProfile(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final gamificationState = ref.watch(gamificationProvider);
    final gamificationNotifier = ref.read(gamificationProvider.notifier);
    final gamification = gamificationNotifier.gamification;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorScheme = Theme.of(context).colorScheme;
    final fetching = useState<bool?>(null);
    final gamificationPayload = useState<Map<String, dynamic>?>(null);

    Future<void> load() async {
      fetching.value = true;
      try {
        if (ref.read(userProvider) == null) {
          await ref.read(userProvider.notifier).refreshUser();
        }
        gamificationPayload.value = await loadStoredGamificationPayload(ref);
        await gamificationNotifier.refreshGamification();
      } catch (_) {
        // Retry is shown below when the profile or stats never arrived.
      }
      if (context.mounted) fetching.value = false;
    }

    useEffect(() {
      Future.microtask(load);
      return null;
    }, const []);

    // Stored learning language only. Never invent Yoruba.
    final preferredLanguage = storedProfileText(user?.learningLanguage);

    // Member since only when a stored last-login exists.
    final DateTime? memberSinceDate = payloadContainsAnyKey(
          gamificationPayload.value,
          const <String>['lastLogin', 'last_login'],
        )
        ? DateTime.tryParse(
            (gamificationPayload.value!['lastLogin'] ??
                    gamificationPayload.value!['last_login'])
                .toString(),
          )
        : gamification.lastLogin;
    final memberSinceFormatted = memberSinceDate == null
        ? null
        : DateFormat('MMMM yyyy').format(memberSinceDate);

    final storedName = storedProfileText(user?.username) ?? storedProfileName(user);
    final storedEmail = storedProfileText(user?.email);
    final storedInitial = storedName == null || storedName.isEmpty
        ? null
        : storedName[0].toUpperCase();
    final storedLevel = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['level'],
      modelValue: gamification.level,
      missingDefault: 1,
    );
    final storedXp = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['xp', 'totalXP', 'total_xp'],
      modelValue: gamification.xp,
      missingDefault: 0,
    );
    final storedStreak = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['dailyStreak', 'daily_streak', 'streak'],
      modelValue: gamification.dailyStreak,
      missingDefault: 0,
    );
    final storedLevelTitle = storedProfileText(
      gamificationPayload.value?['levelTitle']?.toString(),
    );
    final storedCowries = honestGamificationStat(
      payload: gamificationPayload.value,
      keys: const <String>['cowries', 'ngwenya'],
      modelValue: gamification.cowries,
      missingDefault: 0,
    );

    if (user == null && fetching.value == false) {
      return Scaffold(
        backgroundColor:
            isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
        body: AppErrorState(
          message: 'Unable to load profile. Please check your connection and try again.',
          onRetry: load,
        ),
      );
    }

    if ((gamificationLoadFailed(gamificationState) || fetching.value == false) &&
        user == null &&
        storedLevel == null &&
        storedXp == null &&
        storedStreak == null) {
      return Scaffold(
        backgroundColor:
            isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
        body: AppErrorState(
          message: 'Failed to load profile stats.',
          onRetry: load,
        ),
      );
    }

    return Scaffold(
      backgroundColor:
          isDark ? PanAfricanColors.surfaceDark : PanAfricanColors.surfaceLight,
      body: Column(
        children: [
          // Flat header
          Container(
            decoration: BoxDecoration(
              color: PanAfricanGradients.sunset.colors.first,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(PanAfricanRadius.xl),
                bottomRight: Radius.circular(PanAfricanRadius.xl),
              ),
              boxShadow: PanAfricanShadows.lg,
            ),
            child: Stack(
              children: [
                // Pattern overlay
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(PanAfricanRadius.xl),
                      bottomRight: Radius.circular(PanAfricanRadius.xl),
                    ),
                    child: CustomPaint(
                      painter: _PatternPainter(
                        color: colorScheme.onPrimary.withValues(alpha: 0.1),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    child: Column(
                      children: [
                        // Back button
                        Align(
                          alignment: Alignment.topLeft,
                          child: _HeaderIconButton(
                            icon: Icons.arrow_back_rounded,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              (onBack ?? () => Navigator.pop(context))();
                            },
                          ),
                        ),
                        SizedBox(height: PanAfricanSpacing.md),

                        // Avatar
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.onPrimary,
                              width: 4,
                            ),
                            boxShadow: PanAfricanShadows.lg,
                          ),
                          child: user?.avatar != null
                              ? ClipOval(
                                  child: LazyImage(
                                    imageUrl: user!.avatarUrl,
                                    width: 100.w,
                                    height: 100.w,
                                    placeholder: _AvatarPlaceholder(
                                      initial: storedInitial,
                                    ),
                                  ),
                                )
                              : _AvatarPlaceholder(
                                  initial: storedInitial,
                                ),
                        ),
                        SizedBox(height: PanAfricanSpacing.md),

                        // Username
                        if (storedName != null)
                          Text(
                            storedName,
                            style: PanAfricanTypography.headlineSmall(context)
                                .copyWith(color: colorScheme.onPrimary),
                          ),
                        SizedBox(height: PanAfricanSpacing.xxs),

                        // Email
                        if (storedEmail != null)
                          Text(
                            storedEmail,
                            style: PanAfricanTypography.bodyMedium(context)
                                .copyWith(
                                    color: colorScheme.onPrimary.withValues(alpha: 0.9)),
                          ),
                        SizedBox(height: PanAfricanSpacing.lg),

                        // Stats Row
                        if (gamificationLoadFailed(gamificationState) &&
                            storedLevel == null &&
                            storedXp == null &&
                            storedStreak == null)
                          AppErrorState(
                            message: 'Failed to load profile stats.',
                            onRetry: load,
                          )
                        else
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (storedLevel != null) ...[
                                _HeaderStatItem(
                                  value: 'Lv. $storedLevel',
                                  label: storedLevelTitle ?? '',
                                ),
                                SizedBox(width: PanAfricanSpacing.lg),
                              ],
                              if (storedXp != null) ...[
                                _HeaderStatItem(
                                  value: '$storedXp',
                                  label: 'XP',
                                ),
                                SizedBox(width: PanAfricanSpacing.lg),
                              ],
                              if (storedStreak != null)
                                _HeaderStatItem(
                                  value: '$storedStreak',
                                  label: 'Day Streak',
                                ),
                            ],
                          ),
                        SizedBox(height: PanAfricanSpacing.md),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              child: Column(
                children: [
                  SizedBox(height: PanAfricanSpacing.sm),

                  // Info Card
                  Container(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    decoration: BoxDecoration(
                      color: isDark
                          ? PanAfricanColors.cardDark
                          : PanAfricanColors.cardLight,
                      borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
                      boxShadow: PanAfricanShadows.sm,
                    ),
                    child: Column(
                      children: [
                        if (preferredLanguage != null)
                          _InfoRow(
                            icon: Icons.language_rounded,
                            iconColor: ModernGriotColors.primary,
                            label: 'Learning',
                            value: preferredLanguage.toUpperCase(),
                            isDark: isDark,
                          ),
                        if (preferredLanguage != null &&
                            memberSinceFormatted != null)
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: PanAfricanSpacing.md,
                            ),
                            child: Divider(
                              height: 1,
                              color: isDark
                                  ? PanAfricanColors.borderDark
                                  : PanAfricanColors.borderLight,
                            ),
                          ),
                        if (memberSinceFormatted != null)
                          _InfoRow(
                            icon: Icons.calendar_today_rounded,
                            iconColor: context.panSecondary,
                            label: 'Member since',
                            value: memberSinceFormatted,
                            isDark: isDark,
                          ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 100.ms)
                      .slideY(begin: 0.1, end: 0),
                  SizedBox(height: PanAfricanSpacing.lg),

                  // Gamification Widgets — only when those values were stored.
                  Column(
                    children: [
                      if (storedLevel != null) ...[
                        const LevelDisplayWidget(showXP: true),
                        SizedBox(height: PanAfricanSpacing.md),
                      ],
                      if (storedCowries != null) ...[
                        const CurrencyDisplayWidget(compact: false, showLabels: true),
                        SizedBox(height: PanAfricanSpacing.md),
                      ],
                      if (storedStreak != null)
                        const StreakDisplayWidget(showFreeze: true),
                    ],
                  )
                      .animate()
                      .fadeIn(delay: 200.ms)
                      .slideY(begin: 0.1, end: 0),
                  SizedBox(height: PanAfricanSpacing.lg),

                  // Action Buttons
                  _ActionButton(
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.push(
                        context,
                        SmoothPageRoute(child: const SettingsScreen()),
                      );
                    },
                    isDark: isDark,
                  ),
                  SizedBox(height: PanAfricanSpacing.md),
                  _ActionButton(
                    icon: Icons.logout_rounded,
                    label: 'Logout',
                    onTap: onLogout ??
                        () async {
                          HapticFeedback.mediumImpact();
                          final result = await ref
                              .read(dialogProvider(''))
                              .showPlatformDialogue(
                                title: "Logout",
                                content: const Text(
                                    "Are you sure you want to logout?"),
                                action1OnTap: true,
                                action2OnTap: false,
                                action1Text: "Logout",
                                action2Text: "Cancel",
                              );
                          if (result == true) {
                            await ref.read(authProvider.notifier).signOut();
                          }
                        },
                    isDark: isDark,
                    isDestructive: true,
                  ),
                  SizedBox(height: PanAfricanSpacing.xl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.onPrimary.withValues(alpha: 0.2),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.sm),
          child: Icon(icon, color: colorScheme.onPrimary, size: 24.sp),
        ),
      ),
    );
  }
}

class _AvatarPlaceholder extends StatelessWidget {
  final String? initial;

  const _AvatarPlaceholder({required this.initial});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 50.w,
      backgroundColor: colorScheme.surface,
      child: initial == null
          ? Icon(
              Icons.person_rounded,
              color: context.panTertiary,
            )
          : Text(
              initial!,
              style: PanAfricanTypography.headlineLarge(context).copyWith(
                color: context.panTertiary,
              ),
            ),
    );
  }
}

class _HeaderStatItem extends StatelessWidget {
  final String value;
  final String label;

  const _HeaderStatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          value,
          style: PanAfricanTypography.titleLarge(context)
              .copyWith(color: colorScheme.onPrimary),
        ),
        Text(
          label,
          style: PanAfricanTypography.bodySmall(context)
              .copyWith(color: colorScheme.onPrimary.withValues(alpha: 0.8)),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final bool isDark;

  const _InfoRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(PanAfricanSpacing.sm),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(PanAfricanRadius.md),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 24.sp,
          ),
        ),
        SizedBox(width: PanAfricanSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: PanAfricanTypography.bodySmall(context),
              ),
              Text(
                value,
                style: PanAfricanTypography.bodyLarge(context).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDark;
  final bool isDestructive;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDestructive
          ? context.panError.withValues(alpha: 0.1)
          : (isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight),
      borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: PanAfricanSpacing.md,
            vertical: PanAfricanSpacing.md,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(PanAfricanRadius.lg),
            border: Border.all(
              color: isDestructive
                  ? context.panError.withValues(alpha: 0.3)
                  : (isDark
                      ? PanAfricanColors.borderDark
                      : PanAfricanColors.borderLight),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(PanAfricanSpacing.sm),
                decoration: BoxDecoration(
                  color: isDestructive
                      ? context.panError.withValues(alpha: 0.1)
                      : ModernGriotColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                ),
                child: Icon(
                  icon,
                  color: isDestructive
                      ? context.panError
                      : ModernGriotColors.primary,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: PanAfricanSpacing.md),
              Text(
                label,
                style: PanAfricanTypography.bodyLarge(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDestructive ? context.panError : null,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.chevron_right_rounded,
                color: isDestructive
                    ? context.panError
                    : PanAfricanColors.neutralMedium,
                size: 24.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  final Color color;

  _PatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const spacing = 35.0;
    for (double i = 0; i < size.width + size.height; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i - size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
