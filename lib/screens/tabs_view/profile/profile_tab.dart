import 'dart:convert';

import 'package:intl/intl.dart' show DateFormat;
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/models/achievement_model.dart';
import 'package:lingafriq/models/language_response.dart';
import 'package:lingafriq/providers/achievements_provider.dart';
import 'package:lingafriq/screens/achievements/achievements_screen.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_data.dart';
import 'package:lingafriq/screens/progress/progress_dashboard_screen.dart';
import 'package:lingafriq/design/components/ling_button.dart';
import 'package:lingafriq/design/components/ling_state.dart';
import 'package:lingafriq/design/states/empty_state.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:lingafriq/services/connectivity_service.dart';
import 'package:lingafriq/screens/tabs_view/home/home_parts.dart';
import 'package:lingafriq/screens/tabs_view/home/home_tab_material3.dart';
import 'package:lingafriq/utils/games_prefetch_language.dart';
import 'package:lingafriq/widgets/points_and_profile_image_builder.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/providers/api_provider.dart';
import 'package:lingafriq/providers/dio_provider.dart';
import 'package:lingafriq/services/env_config.dart';
import 'package:lingafriq/utils/api.dart';
import 'package:lingafriq/providers/navigation_provider.dart';
import 'package:lingafriq/screens/profile/global_handle_edit_screen.dart';
import 'package:lingafriq/models/profile_model.dart';
import 'package:lingafriq/providers/user_provider.dart';
import 'package:lingafriq/screens/tabs_view/profile/change_password_screen.dart';
import 'package:lingafriq/screens/tabs_view/profile/profile_edit_screen.dart';
import 'package:lingafriq/screens/tabs_view/profile/suggest_language_screen.dart';
import 'package:lingafriq/screens/tabs_view/tabs_view.dart';
import 'package:lingafriq/utils/utils.dart';
import 'package:loading_overlay_pro/loading_overlay_pro.dart';

import '../../../providers/auth_provider.dart';
import '../../../providers/dialog_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/pan_african_design_system.dart';
import 'delete_account_dialogue.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Wallet balances shown on the profile (overridable in tests).
final profileWalletProvider = Provider.autoDispose<(int, int, int)>((ref) {
  final g = ref.watch(gamificationProvider.notifier).gamification;
  return (g.ngwenya, g.cowries, g.ancestralBeads);
});

/// Achievements for the badge row (overridable in tests).
final profileBadgesProvider = Provider.autoDispose<List<Achievement>>((ref) {
  ref.watch(achievementsProvider);
  return ref.read(achievementsProvider.notifier).achievements;
});

/// Languages with their score, for the per-language level rows.
final profileLanguagesProvider = FutureProvider.autoDispose<List<Language>>(
  (ref) async => (await ref.watch(languagesProvider.future)).results,
);

/// Minutes per day for the last 7 days (oldest first), from local progress.
final profileWeekProvider = Provider.autoDispose<List<int>?>(
  (ref) => ref.watch(progressSnapshotProvider).value?.thisWeek,
);

/// OS share sheet (overridable in tests).
final profileShareProvider = Provider<void Function(String text)>(
  (ref) =>
      (text) => Share.share(text),
);

/// Connectivity for the profile's offline note (overridable in tests).
final profileOnlineProvider = FutureProvider.autoDispose<bool>(
  (ref) => ConnectivityService.hasInternet(),
);

/// Profile (profile-progress pack 01/10: art header with name and actions,
/// handle line, Overview 2x2 stats, then grouped account rows). The header
/// wears the learner's language identity (palette + motif from Home).
class ProfileTab extends HookConsumerWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = l10nOf(context);
    final user = ref.watch(userProvider);
    final isLoading = ref.watch(apiProvider.select((value) => value.isLoading));
    // null = not tried yet, true = fetching, false = fetch failed.
    final fetching = useState<bool?>(null);
    Future<void> load() async {
      fetching.value = true;
      try {
        await ref.read(userProvider.notifier).refreshUser();
      } catch (_) {
        // Fall through to the error state below.
      }
      if (context.mounted) fetching.value = false;
    }

    useEffect(() {
      if (user == null) Future.microtask(load);
      return null;
    }, const []);

    final Widget body;
    final bar = _StateBar(title: l.profTitle, closeLabel: l.profClose);
    if (user == null && fetching.value == false) {
      body = Column(
        key: const Key('profile-error'),
        children: [
          bar,
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(PanAfricanSpacing.md),
                child: PanAfricanErrorState(
                  title: l.profErrorTitle,
                  description: l.profErrorBody,
                  retryLabel: l.shellRetry,
                  onRetry: load,
                ),
              ),
            ),
          ),
        ],
      );
    } else if (user == null) {
      body = _ProfileSkeleton(label: l.profLoading);
    } else {
      body = _ProfileBody(user: user);
    }
    return LoadingOverlayPro(
      isLoading: isLoading,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: body,
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.user});
  final ProfileModel user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = l10nOf(context);
    final scheme = Theme.of(context).colorScheme;
    final tier = ref.watch(ageTierStatusProvider).value?.tier?.toLowerCase();
    final private = tier == 'child' || tier == 'teen';
    final online = ref.watch(profileOnlineProvider).value ?? true;
    final wallet = ref.watch(profileWalletProvider);
    final slug = learningLanguageSlug(user.learningLanguage);
    final langName = slug == null
        ? null
        : (languageIdentity(slug).native ??
              '${slug[0].toUpperCase()}${slug.substring(1)}');
    final handle = storedProfileHandle(user);
    final m = PanAfricanSpacing.md;
    final bigText = MediaQuery.textScalerOf(context).scale(10) > 13;
    final name = [
      user.first_name,
      user.last_name,
    ].where((s) => s.trim().isNotEmpty).join(' ');

    void open(Widget w) => ref.read(navigationProvider).navigateTo(w);

    final String storedLevel = (user.level ?? '').trim();
    final stats = <_Stat>[
      if (user.streak != null)
        _Stat(
          Icons.local_fire_department_rounded,
          LingAfriqTokens.hexFFB4401A,
          l.profStreakDays(user.streak!),
          l.profStreakLabel,
        ),
      if (user.completed_point != null)
        _Stat(
          Icons.bolt_rounded,
          LingAfriqTokens.hexFF8C5A00,
          l.profXpValue(user.completed_point!),
          l.profXpLabel,
        ),
      if (private)
        _Stat(
          Icons.lock_rounded,
          _profileSecondary(scheme),
          l.profPrivateValue,
          l.profRankLabel,
          key: const Key('profile-private'),
        )
      else if (user.rank != null)
        _Stat(
          Icons.emoji_events_rounded,
          ModernGriotColors.primary,
          l.profRankValue(user.rank!),
          l.profRankLabel,
          onTap: () => ref.read(tabIndexProvider.notifier).setIndex(2),
          a11yHint: l.profOpenLeaderboard,
          key: const Key('profile-rank'),
        ),
      if (storedLevel.isNotEmpty)
        _Stat(
          Icons.school_rounded,
          ModernGriotColors.primary,
          storedLevel,
          l.profLevelLabel,
        ),
    ];

    Widget section(String title) => Padding(
      padding: EdgeInsets.only(
        top: PanAfricanSpacing.lg,
        bottom: PanAfricanSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title.toUpperCase(),
          style: PanAfricanTypography.labelLarge(context).copyWith(
            color: _profileSecondary(scheme),
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _ProfileHeader(
            name: name.isEmpty ? user.username : name,
            slug: slug,
            onEdit: () => open(const ProfileEditScreen()),
            editLabel: l.profEdit,
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(m, m, m, PanAfricanSpacing.xl),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      [
                        if (handle != null) '\u2066@$handle\u2069',
                        if (langName != null)
                          l.profLearning('\u2068$langName\u2069'),
                      ].join(' · ').toUpperCase(),
                      key: const Key('profile-handle'),
                      style: PanAfricanTypography.labelLarge(context).copyWith(
                        color: _profileSecondary(scheme),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    // F-138 AC1: a signed-in learner without a stored handle is offered setup.
                    if (handle == null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton(
                          key: const Key('profile-handle-setup'),
                          onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      const GlobalHandleEditScreen(),
                                ),
                              ),
                          child: Text(l.revRvMeHandleChoose),
                        ),
                      ),
                    if (!online) ...[
                      SizedBox(height: PanAfricanSpacing.sm),
                      _Note(
                        key: const Key('profile-offline'),
                        icon: Icons.cloud_off_rounded,
                        text: l.profOffline,
                      ),
                    ],
                    section(l.profOverview),
                    _StatsGrid(stats: stats, oneColumn: bigText),
                    if (tier == 'teen') ...[
                      SizedBox(height: PanAfricanSpacing.sm),
                      const _TeenPrivacyCard(),
                    ] else if (private) ...[
                      SizedBox(height: PanAfricanSpacing.xs),
                      _Note(
                        icon: Icons.shield_rounded,
                        text: l.profPrivateHint,
                      ),
                    ],
                    section(l.profThisWeek),
                    _WeekStrip(
                      minutes: ref.watch(profileWeekProvider),
                      today: ref.watch(progressClockProvider)(),
                      onSeeAll: () => open(const ProgressDashboardScreen()),
                    ),
                    section(l.profLanguages),
                    _Languages(
                      langs:
                          ref.watch(profileLanguagesProvider).value ?? const [],
                      learningSlug: slug,
                    ),
                    section(l.profBadges),
                    _Badges(
                      badges: ref.watch(profileBadgesProvider),
                      onViewAll: () => open(const AchievementsScreen()),
                    ),
                    section(l.profWallet),
                    _Wallet(
                      items: [
                        (
                          Icons.toll_rounded,
                          LingAfriqTokens.hexFF8C5A00,
                          wallet.$1,
                          l.profNgwenya,
                        ),
                        (
                          Icons.spa_rounded,
                          LingAfriqTokens.hexFFB4401A,
                          wallet.$2,
                          l.profCowries,
                        ),
                        (
                          Icons.diamond_rounded,
                          ModernGriotColors.primary,
                          wallet.$3,
                          l.profBeads,
                        ),
                      ],
                      oneColumn: bigText,
                    ),
                    if (online &&
                        !private &&
                        user.streak != null &&
                        user.completed_point != null) ...[
                      SizedBox(height: PanAfricanSpacing.lg),
                      _ShareCard(
                        slug: slug,
                        streak: user.streak!,
                        xp: user.completed_point!,
                        onShare: () => ref.read(profileShareProvider)(
                          l.profShareText(
                            langName ?? 'LingAfriq',
                            user.streak!,
                            user.completed_point!,
                          ),
                        ),
                      ),
                    ],
                    section(l.profSecurity),
                    _Group(
                      rows: [
                        _Row(
                          Icons.edit_rounded,
                          l.profEdit,
                          () => open(const ProfileEditScreen()),
                        ),
                        _Row(
                          Icons.lock_reset_rounded,
                          l.profChangePassword,
                          () => open(const ChangePasswordScreen()),
                        ),
                      ],
                    ),
                    section(l.profHelpLegal),
                    _Group(
                      rows: [
                        _Row(
                          Icons.forum_rounded,
                          l.profFeedback,
                          () => open(const SuggestLanguageScreen()),
                        ),
                        _Row(
                          Icons.info_rounded,
                          l.profAboutApp,
                          () => kLaunchUrl('${EnvConfig.appWebUrl}/#about-us'),
                        ),
                        _Row(
                          Icons.privacy_tip_rounded,
                          l.profPolicy,
                          () => kLaunchUrl(
                            '${EnvConfig.appWebUrl}/app-policy.html',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: PanAfricanSpacing.md),
                    _Group(
                      rows: [
                        _Row(
                          Icons.delete_forever_rounded,
                          l.profDelete,
                          () => _deleteAccount(context, ref, l.profDeleted),
                          danger: true,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> _deleteAccount(
  BuildContext context,
  WidgetRef ref,
  String doneTitle,
) async {
  final result = await DeleteAccountDialog.showDeleteAccountDialog(context);
  if (result != true || !context.mounted) return;
  final typedPassword = await EnterPasswordDialog.show(context);
  if (typedPassword == null || typedPassword.isEmpty) return;
  final deleteResult = await ref.read(apiProvider.notifier).deleteUser({
    "current_password": typedPassword,
  });
  if (deleteResult != true) return;
  await ref.read(dialogProvider("")).showPlatformDialogue(title: doneTitle);
  ref.read(authProvider.notifier).signOut(deleteAccount: true);
}

/// Language-identity header: base colour gradient with its code-drawn motif,
/// name at the top, edit action, and the avatar on a cream disc.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.slug,
    required this.onEdit,
    required this.editLabel,
  });
  final String name;
  final String? slug;
  final VoidCallback onEdit;
  final String editLabel;

  @override
  Widget build(BuildContext context) {
    final id = languageIdentity(slug ?? 'lingafriq');
    final base = slug == null ? ModernGriotColors.primary : id.base;
    final onBase = slug == null ? Colors.white : languageForeground(base);
    final avatar = (MediaQuery.sizeOf(context).width * 0.30).clamp(96.0, 148.0);
    return DecoratedBox(
      key: const Key('profile-header'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [base, Color.lerp(base, Colors.black, 0.25)!],
        ),
      ),
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.35,
              child: ClipRect(
                child: CustomPaint(painter: MotifPainter(id.motif, id.accent)),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                PanAfricanSpacing.md,
                PanAfricanSpacing.sm,
                PanAfricanSpacing.xs,
                PanAfricanSpacing.lg,
              ),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(top: PanAfricanSpacing.xs),
                          child: Semantics(
                            header: true,
                            child: Text(
                              name,
                              key: const Key('profile-name'),
                              style: PanAfricanTypography.headlineSmall(context)
                                  .copyWith(
                                    color: onBase,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        key: const Key('profile-edit'),
                        tooltip: editLabel,
                        onPressed: onEdit,
                        constraints: const BoxConstraints(
                          minWidth: AdaptiveLayout.minTouchTarget,
                          minHeight: AdaptiveLayout.minTouchTarget,
                        ),
                        icon: Icon(
                          Icons.edit_rounded,
                          color: onBase,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: kHeaderAvatarDisc,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    // Decorative: the name above already labels the header.
                    child: ExcludeSemantics(
                      child: ProfileImageBuilder(
                        size: Size(avatar, avatar),
                        showEditIcon: false,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat {
  const _Stat(
    this.icon,
    this.color,
    this.value,
    this.label, {
    this.onTap,
    this.a11yHint,
    this.key,
  });
  final IconData icon;
  final Color color;
  final String value, label;
  final VoidCallback? onTap;
  final String? a11yHint;
  final Key? key;
}

/// Pack 01/10 "Overview": bordered 2x2 tiles, icon + big value + small label.
class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.stats, required this.oneColumn});
  final List<_Stat> stats;
  final bool oneColumn;

  @override
  Widget build(BuildContext context) {
    final gap = PanAfricanSpacing.xs;
    Widget tile(_Stat s) => _StatTile(stat: s);
    if (oneColumn) {
      return Column(
        children: [
          for (final s in stats) ...[tile(s), SizedBox(height: gap)],
        ],
      );
    }
    return Column(
      children: [
        for (var r = 0; r < stats.length; r += 2) ...[
          if (r > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(stats[r])),
                if (r + 1 < stats.length) ...[
                  SizedBox(width: gap),
                  Expanded(child: tile(stats[r + 1])),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.stat});
  final _Stat stat;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = stat;
    final content = Padding(
      padding: EdgeInsets.all(PanAfricanSpacing.sm),
      child: Row(
        children: [
          Icon(s.icon, color: s.color, size: 28.sp),
          SizedBox(width: PanAfricanSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  s.value,
                  style: PanAfricanTypography.titleMedium(context).copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  s.label,
                  style: PanAfricanTypography.bodySmall(context)
                      .copyWith(color: _profileSecondary(scheme)),
                ),
              ],
            ),
          ),
          if (s.onTap != null)
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? Icons.chevron_left_rounded
                  : Icons.chevron_right_rounded,
              color: _profileSecondary(scheme),
            ),
        ],
      ),
    );
    return Semantics(
      key: s.key,
      button: s.onTap != null,
      hint: s.a11yHint,
      child: Material(
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outlineVariant, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AdaptiveLayout.minTouchTarget + 16,
          ),
          child: s.onTap == null
              ? content
              : InkWell(onTap: s.onTap, child: content),
        ),
      ),
    );
  }
}

class _Wallet extends StatelessWidget {
  const _Wallet({required this.items, required this.oneColumn});
  final List<(IconData, Color, int, String)> items;
  final bool oneColumn;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget cell((IconData, Color, int, String) i) => MergeSemantics(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.sm),
        child: Column(
          children: [
            Icon(i.$1, color: i.$2, size: 24.sp),
            SizedBox(height: PanAfricanSpacing.xxs),
            Text(
              l10nOf(context).shellValue75ce('${i.$3}'),
              style: PanAfricanTypography.titleMedium(
                context,
              ).copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
            ),
            Text(
              i.$4,
              textAlign: TextAlign.center,
              style: PanAfricanTypography.bodySmall(context)
                  .copyWith(color: _profileSecondary(scheme)),
            ),
          ],
        ),
      ),
    );
    return DecoratedBox(
      key: const Key('profile-wallet'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant, width: 2),
      ),
      child: oneColumn
          ? Column(children: [for (final i in items) cell(i)])
          : Row(
              children: [
                for (final (n, i) in items.indexed) ...[
                  if (n > 0)
                    SizedBox(
                      height: 40,
                      child: VerticalDivider(color: scheme.outlineVariant),
                    ),
                  Expanded(child: cell(i)),
                ],
              ],
            ),
    );
  }
}

class _Row {
  const _Row(this.icon, this.title, this.onTap, {this.danger = false});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool danger;
}

class _Group extends StatelessWidget {
  const _Group({required this.rows});
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
            ListTile(
              minTileHeight: 56,
              leading: Icon(
                r.icon,
                color: r.danger ? scheme.error : ModernGriotColors.primary,
              ),
              title: Text(
                r.title,
                style: PanAfricanTypography.bodyLarge(context).copyWith(
                  color: r.danger ? scheme.error : scheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: Icon(
                rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
                color: _profileSecondary(scheme),
              ),
              onTap: r.onTap,
            ),
          ],
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(PanAfricanSpacing.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20.sp, color: _profileSecondary(scheme)),
            SizedBox(width: PanAfricanSpacing.xs),
            Expanded(
              child: Text(
                text,
                style: PanAfricanTypography.bodySmall(context)
                    .copyWith(color: scheme.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Header for the loading/error states: title plus a close that pops when
/// pushed, or returns to Home when shown as a tab.
class _StateBar extends ConsumerWidget {
  const _StateBar({required this.title, required this.closeLabel});
  final String title, closeLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          PanAfricanSpacing.xxs,
          PanAfricanSpacing.xxs,
          PanAfricanSpacing.md,
          0,
        ),
        child: Row(
          children: [
            IconButton(
              key: const Key('profile-close'),
              tooltip: closeLabel,
              icon: Icon(Icons.close_rounded, color: scheme.onSurface),
              onPressed: () {
                final nav = Navigator.of(context);
                if (nav.canPop()) {
                  nav.pop();
                } else {
                  ref.read(tabIndexProvider.notifier).setIndex(0);
                }
              },
            ),
            SizedBox(width: PanAfricanSpacing.xxs),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: PanAfricanTypography.titleLarge(context)
                      .copyWith(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Brand primary (restored LingAfriq red) used behind the profile header in loading/default states.
const kProfileNavy = ModernGriotColors.primary;

Color _profileSecondary(ColorScheme scheme) =>
    scheme.brightness == Brightness.dark
        ? const Color(0xFFE8DED6)
        : const Color(0xFF4F433D);

BoxDecoration _cardDeco(ColorScheme scheme) => BoxDecoration(
  color: scheme.surface,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: scheme.outlineVariant, width: 2),
);

/// Pack 02 streak calendar, compact: the last 7 days, today ringed.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.minutes,
    required this.today,
    required this.onSeeAll,
  });
  final List<int>? minutes;
  final DateTime today;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final week = minutes ?? List.filled(7, 0);
    return Container(
      key: const Key('profile-week'),
      decoration: _cardDeco(scheme),
      padding: EdgeInsets.fromLTRB(
        PanAfricanSpacing.sm,
        PanAfricanSpacing.sm,
        PanAfricanSpacing.sm,
        0,
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final day = today.subtract(Duration(days: 6 - i));
                      final done = week[i] > 0;
                      return Semantics(
                        container: true,
                        label: l.profDayA11y(
                          DateFormat.EEEE(locale).format(day),
                          done ? l.profDayDone : l.profDayMissed,
                        ),
                        excludeSemantics: true,
                        child: Column(
                          children: [
                            FittedBox(
                              child: Text(
                                DateFormat('EEEEE', locale).format(day),
                                style: PanAfricanTypography.labelMedium(context)
                                    .copyWith(
                                      color: _profileSecondary(scheme),
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            SizedBox(height: PanAfricanSpacing.xxs),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: done
                                    ? kProgressGold
                                    : scheme.surfaceContainerHighest,
                                border: i == 6
                                    ? Border.all(
                                        color: ModernGriotColors.primary,
                                        width: 3,
                                      )
                                    : null,
                              ),
                              child: done
                                  ? const Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 18,
                                      color: LingAfriqTokens.hexFF8A2E0C,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const Key('profile-see-progress'),
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  AdaptiveLayout.minTouchTarget,
                  AdaptiveLayout.minTouchTarget,
                ),
                foregroundColor: ModernGriotColors.primary,
              ),
              child: Text(
                l.profSeeProgress,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pack 06: one row per language with its level and a thin progress bar.
class _Languages extends StatelessWidget {
  const _Languages({required this.langs, required this.learningSlug});
  final List<Language> langs;
  final String? learningSlug;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final scheme = Theme.of(context).colorScheme;
    final shown =
        langs
            .where(
              (g) =>
                  g.total_score > 0 ||
                  learningLanguageSlug(g.name) == learningSlug,
            )
            .take(4)
            .toList()
          ..sort((a, b) => b.total_score.compareTo(a.total_score));
    if (shown.isEmpty) {
      return Container(
        key: const Key('profile-langs-empty'),
        decoration: _cardDeco(scheme),
        padding: EdgeInsets.all(PanAfricanSpacing.sm),
        child: Text(
          l.profLangEmpty,
          style: PanAfricanTypography.bodyMedium(context)
              .copyWith(color: _profileSecondary(scheme)),
        ),
      );
    }
    return Container(
      key: const Key('profile-langs'),
      decoration: _cardDeco(scheme),
      padding: EdgeInsets.all(PanAfricanSpacing.sm),
      child: Column(
        children: [
          for (final (i, g) in shown.indexed) ...[
            if (i > 0) SizedBox(height: PanAfricanSpacing.sm),
            _LangRow(lang: g),
          ],
        ],
      ),
    );
  }
}

class _LangRow extends StatelessWidget {
  const _LangRow({required this.lang});
  final Language lang;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final scheme = Theme.of(context).colorScheme;
    final slug = learningLanguageSlug(lang.name) ?? lang.name.toLowerCase();
    final id = languageIdentity(slug);
    final pct = lang.total_score.clamp(0, 100);
    return MergeSemantics(
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: id.base, shape: BoxShape.circle),
            child: ClipOval(
              child: CustomPaint(painter: MotifPainter(id.motif, id.accent)),
            ),
          ),
          SizedBox(width: PanAfricanSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  id.native ?? lang.name,
                  style: PanAfricanTypography.titleSmall(context).copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onSurface,
                  ),
                ),
                Text(
                  l.profLangProgress(lang.level_language, pct),
                  style: PanAfricanTypography.bodySmall(context)
                      .copyWith(color: _profileSecondary(scheme)),
                ),
                SizedBox(height: PanAfricanSpacing.xxs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: pct / 100,
                    minHeight: 6,
                    color: ModernGriotColors.primary,
                    backgroundColor: scheme.surfaceContainerHighest,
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

IconData _badgeIcon(AchievementType t) => switch (t) {
  AchievementType.streak => Icons.local_fire_department_rounded,
  AchievementType.xp => Icons.bolt_rounded,
  AchievementType.trophy => Icons.emoji_events_rounded,
  AchievementType.medal => Icons.military_tech_rounded,
  AchievementType.milestone => Icons.flag_rounded,
  AchievementType.badge => Icons.workspace_premium_rounded,
};

/// Pack 05/10: three badges (unlocked first, locked as outlines) + view all.
class _Badges extends StatelessWidget {
  const _Badges({required this.badges, required this.onViewAll});
  final List<Achievement> badges;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final scheme = Theme.of(context).colorScheme;
    final sorted = [...badges]
      ..sort((a, b) => (b.isUnlocked ? 1 : 0) - (a.isUnlocked ? 1 : 0));
    final done = badges.where((b) => b.isUnlocked).length;
    return Container(
      key: const Key('profile-badges'),
      decoration: _cardDeco(scheme),
      padding: EdgeInsets.fromLTRB(
        PanAfricanSpacing.sm,
        PanAfricanSpacing.sm,
        PanAfricanSpacing.sm,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.profBadgesCount(done, badges.length),
            style: PanAfricanTypography.titleSmall(
              context,
            ).copyWith(fontWeight: FontWeight.w800, color: kProgressGoldText),
          ),
          SizedBox(height: PanAfricanSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: i < sorted.length
                      ? _BadgeView(a: sorted[i])
                      : const SizedBox.shrink(),
                ),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const Key('profile-badges-all'),
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  AdaptiveLayout.minTouchTarget,
                  AdaptiveLayout.minTouchTarget,
                ),
                foregroundColor: ModernGriotColors.primary,
              ),
              child: Text(
                l.profViewAll,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeView extends StatelessWidget {
  const _BadgeView({required this.a});
  final Achievement a;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final scheme = Theme.of(context).colorScheme;
    final on = a.isUnlocked;
    return Semantics(
      label: on ? a.name : l.profBadgeLocked(a.name),
      excludeSemantics: true,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? kProgressGold : scheme.surface,
              border: Border.all(
                color: on ? LingAfriqTokens.hexFF8C5A00 : scheme.outlineVariant,
                width: 3,
              ),
            ),
            child: Icon(
              on ? _badgeIcon(a.type) : Icons.lock_rounded,
              size: 30,
              color: on ? LingAfriqTokens.hexFF5C3B00 : scheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: PanAfricanSpacing.xxs),
          Text(
            a.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: PanAfricanTypography.bodySmall(context)
                .copyWith(color: scheme.onSurface, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Pack 07 share card: a language-coloured preview with streak and XP.
class _ShareCard extends StatelessWidget {
  const _ShareCard({
    required this.slug,
    required this.streak,
    required this.xp,
    required this.onShare,
  });
  final String? slug;
  final int streak, xp;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final id = languageIdentity(slug ?? 'lingafriq');
    final base = slug == null ? ModernGriotColors.primary : id.base;
    final onBase = slug == null ? Colors.white : languageForeground(base);
    return ClipRRect(
      key: const Key('profile-share'),
      borderRadius: BorderRadius.circular(16),
      child: DecoratedBox(
        decoration: BoxDecoration(color: base),
        child: Stack(
          children: [
            Positioned.fill(
              child: Opacity(
                opacity: 0.3,
                child: ClipRect(
                  child: CustomPaint(
                    painter: MotifPainter(id.motif, id.accent),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.profShareTitle,
                    style: PanAfricanTypography.titleMedium(context).copyWith(
                      color: onBase,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.xxs),
                  Text(
                    l.profShareBody,
                    style: PanAfricanTypography.bodyMedium(context)
                        .copyWith(color: onBase),
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  FilledButton.icon(
                    key: const Key('profile-share-button'),
                    onPressed: onShare,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2B2320),
                      minimumSize: const Size(0, AdaptiveLayout.minTouchTarget),
                    ),
                    icon: const Icon(Icons.ios_share_rounded),
                    label: Text(
                      l.profShare,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Loading: header, avatar, name, handle and the 2x2 stats in placeholder
/// shapes, so nothing jumps when the profile arrives.
class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final block = scheme.surfaceContainerHighest;
    final onHeader = Colors.white.withValues(alpha: 0.25);
    Widget bar(double w, double h, Color c) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(h / 2),
      ),
    );
    Widget tile() => Container(
      height: 80,
      decoration: BoxDecoration(
        color: block,
        borderRadius: BorderRadius.circular(16),
      ),
    );
    final avatar = (MediaQuery.sizeOf(context).width * 0.30).clamp(96.0, 148.0);
    return Semantics(
      key: const Key('profile-loading'),
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          children: [
            ColoredBox(
              color: kProfileNavy,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    PanAfricanSpacing.md,
                    PanAfricanSpacing.md,
                    PanAfricanSpacing.md,
                    PanAfricanSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bar(200, 30, onHeader),
                      SizedBox(height: PanAfricanSpacing.md),
                      Center(
                        child: Container(
                          width: avatar,
                          height: avatar,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: onHeader,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(220, 16, block),
                  SizedBox(height: PanAfricanSpacing.lg),
                  bar(96, 16, block),
                  SizedBox(height: PanAfricanSpacing.sm),
                  Row(
                    children: [
                      Expanded(child: tile()),
                      SizedBox(width: PanAfricanSpacing.sm),
                      Expanded(child: tile()),
                    ],
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  Row(
                    children: [
                      Expanded(child: tile()),
                      SizedBox(width: PanAfricanSpacing.sm),
                      Expanded(child: tile()),
                    ],
                  ),
                  SizedBox(height: PanAfricanSpacing.lg),
                  bar(110, 16, block),
                  SizedBox(height: PanAfricanSpacing.sm),
                  Container(
                    height: 104,
                    padding: EdgeInsets.all(PanAfricanSpacing.sm),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: block, width: 2),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < 7; i++)
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: block,
                            ),
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.lg),
                  bar(120, 16, block),
                  SizedBox(height: PanAfricanSpacing.sm),
                  for (var i = 0; i < 2; i++) ...[
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: block,
                          ),
                        ),
                        SizedBox(width: PanAfricanSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              bar(100, 14, block),
                              SizedBox(height: PanAfricanSpacing.xs),
                              bar(double.infinity, 8, block),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: PanAfricanSpacing.sm),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileDetailsBuilder extends ConsumerWidget {
  final CrossAxisAlignment? crossAxisAlignment;
  const ProfileDetailsBuilder({super.key, this.crossAxisAlignment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);

    return Column(
      crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.start,
      children: [
        // if (user?.rank.toString().isNotEmpty ?? false)
        //   Container(
        //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        //     decoration: BoxDecoration(
        //       color: Colors.white.withOpacity(0.20),
        //       borderRadius: BorderRadius.circular(100),
        //     ),
        //     child: (user?.rank.toString().firstLetterUpperCase() ?? "Beginner").text.make(),
        //   ),
        if (user != null)
          user.username.text.color(context.adaptive).xl3.semiBold.make(),
        4.heightBox,
        if (user != null) user.email.text.color(context.adaptive).lg.make(),
        8.heightBox,
      ],
    ).pOnly(right: 12);
  }
}

class ProfileImageBuilder extends ConsumerWidget {
  final VoidCallback? onTap;
  final bool showEditIcon;
  final Size? size;
  const ProfileImageBuilder({
    super.key,
    this.onTap,
    this.showEditIcon = true,
    this.size,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider);
    final current = kAvatarsList.containsKey(user?.avatar)
        ? kAvatarsList[user?.avatar]!
        : kAvatarsList.values.first;

    return Container(
      width: size?.width ?? 0.3.sw,
      height: size?.height ?? 0.3.sw,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: context.adaptive12,
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(1000),
            child: Image.asset(
              current,
              width: 0.3.sw,
              height: 0.3.sw,
              // Until the avatar decodes (or if it fails) show the learner's
              // initial instead of an empty ring.
              frameBuilder: (context, child, frame, sync) =>
                  sync || frame != null ? child : _initial(context, user),
              errorBuilder: (context, _, __) => _initial(context, user),
            ),
          ).p8(),
          if (showEditIcon)
            Align(
              alignment: Alignment.topRight,
              child: InkWell(
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit_outlined,
                    color: context.panTertiary,
                    size: 24.sp,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Widget _initial(BuildContext context, ProfileModel? user) {
  final first = (user?.first_name ?? '').trim();
  final name = first.isNotEmpty ? first : (user?.username ?? '').trim();
  return Container(
    key: const Key('avatar-initial'),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: context.panSecondary,
    ),
    child: FittedBox(
      child: Padding(
        padding: const EdgeInsets.all(6),
        // No name yet (signed out / still loading): a person glyph, never
        // a bare "?".
        child: name.isEmpty
            ? const Icon(
                Icons.person_rounded,
                key: Key('avatar-initial-glyph'),
                size: 28,
                color: PanAfricanColors.neutralDarkest,
              )
            : Text(
                name.characters.first.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 28,
                  color: PanAfricanColors.neutralDarkest,
                ),
              ),
      ),
    ),
  );
}

/// Teen accounts: private-profile badge plus what that protects.
class _TeenPrivacyCard extends StatelessWidget {
  const _TeenPrivacyCard();

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final scheme = Theme.of(context).colorScheme;
    Widget line(IconData i, String t) => Padding(
      padding: EdgeInsets.only(top: PanAfricanSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(i, size: 20, color: kProfileNavy),
          SizedBox(width: PanAfricanSpacing.xs),
          Expanded(
            child: Text(
              t,
              style: PanAfricanTypography.bodySmall(context)
                  .copyWith(color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
    return Container(
      key: const Key('profile-teen-card'),
      padding: EdgeInsets.all(PanAfricanSpacing.sm),
      decoration: BoxDecoration(
        color: const Color(0xFFFDF1E6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: kProfileNavy.withValues(alpha: 0.35),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: l.profTeenBadge,
            excludeSemantics: true,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: PanAfricanSpacing.sm,
                vertical: PanAfricanSpacing.xxs,
              ),
              decoration: BoxDecoration(
                color: kProfileNavy,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lock_rounded, size: 16, color: Colors.white),
                  SizedBox(width: PanAfricanSpacing.xxs),
                  Flexible(
                    child: Text(
                      l.profTeenBadge,
                      style: PanAfricanTypography.labelLarge(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: PanAfricanSpacing.xs),
          Text(
            l.profTeenTitle,
            style: PanAfricanTypography.titleMedium(context)
                .copyWith(fontWeight: FontWeight.w800, color: scheme.onSurface),
          ),
          line(Icons.visibility_off_rounded, l.profTeenHidden),
          line(Icons.speaker_notes_off_rounded, l.profTeenNoDm),
          line(Icons.family_restroom_rounded, l.profTeenParent),
        ],
      ),
    );
  }
}

/// Name to show for [account]. Empty parts are skipped. No stand-in name.
String? meAccountName(ProfileModel? account) {
  if (account == null) return null;
  final String joined = <String>[
    account.first_name.trim(),
    account.last_name.trim(),
  ].where((String part) => part.isNotEmpty).join(' ');
  if (joined.isNotEmpty) return joined;
  final String username = account.username.trim();
  if (username.isEmpty) return null;
  return username;
}

/// Saved avatar asset for [account]. An unknown key is not replaced.
String? meAccountAvatarAsset(ProfileModel? account) {
  final String key = (account?.avatar ?? '').trim();
  if (key.isEmpty) return null;
  final String? asset = kAvatarsList[key];
  if (asset == null || asset.isEmpty) return null;
  return asset;
}

/// Profile and avatar opened from Me.
///
/// A missing name and avatar is an empty screen. Points, rank, and email
/// are not painted here.
class MeProfileScreen extends StatelessWidget {
  const MeProfileScreen({super.key, this.account, this.onBack});

  static const Key emptyKey = ValueKey<String>('me-profile-empty');

  static const Key nameKey = ValueKey<String>('me-profile-name');

  static const Key avatarKey = ValueKey<String>('me-profile-avatar');

  static const Key noAvatarKey = ValueKey<String>('me-profile-no-avatar');

  static const Key noNameKey = ValueKey<String>('me-profile-no-name');

  final ProfileModel? account;

  final VoidCallback? onBack;

  void _back(BuildContext context) {
    final VoidCallback? custom = onBack;
    if (custom != null) {
      custom();
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = l10nOf(context);
    final LingPalette palette = LingPalette.of(Theme.of(context).brightness);
    final String? name = meAccountName(account);
    final String? asset = meAccountAvatarAsset(account);
    final bool ready = name != null || asset != null;
    return Scaffold(
      backgroundColor: palette.surface,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(LingAfriqTokens.spacing16),
          children: <Widget>[
            if (!ready)
              LingEmptyState(
                key: emptyKey,
                title: l10n.hubHMeProfile,
                whatHappened: l10n.hubHMeProfileEmptyWhat,
                why: l10n.hubHMeProfileEmptyWhy,
                whatToDo: l10n.hubHMeProfileEmptyNext,
                actionLabel: l10n.hubHMeBack,
                unavailableLabel: l10n.commonStateUnavailable,
                onAction: () => _back(context),
              )
            else ...<Widget>[
              Text(
                l10n.hubHMeProfile,
                style: lingBody(palette.onSurface),
                softWrap: true,
                overflow: TextOverflow.visible,
              ),
              const SizedBox(height: LingAfriqTokens.spacing16),
              if (name == null)
                Text(
                  l10n.hubHMeNoName,
                  key: noNameKey,
                  style: lingBody(palette.onSurface),
                  softWrap: true,
                  overflow: TextOverflow.visible,
                )
              else
                Semantics(
                  key: nameKey,
                  container: true,
                  label: name,
                  child: ExcludeSemantics(
                    child: Text(
                      name,
                      style: lingBody(palette.onSurface),
                      softWrap: true,
                      overflow: TextOverflow.visible,
                    ),
                  ),
                ),
              const SizedBox(height: LingAfriqTokens.spacing16),
              if (asset == null)
                Text(
                  l10n.hubHMeNoAvatar,
                  key: noAvatarKey,
                  style: lingBody(palette.onSurfaceVariant),
                  softWrap: true,
                  overflow: TextOverflow.visible,
                )
              else
                Semantics(
                  key: avatarKey,
                  container: true,
                  image: true,
                  label: l10n.hubHMeAvatar,
                  child: ExcludeSemantics(
                    child: Image.asset(
                      asset,
                      width: LingAfriqTokens.spacing64,
                      height: LingAfriqTokens.spacing64,
                      fit: BoxFit.contain,
                      errorBuilder:
                          (
                            BuildContext context,
                            Object error,
                            StackTrace? stack,
                          ) {
                            return Text(
                              l10n.hubHMeNoAvatar,
                              key: noAvatarKey,
                              style: lingBody(palette.onSurfaceVariant),
                              softWrap: true,
                              overflow: TextOverflow.visible,
                            );
                          },
                    ),
                  ),
                ),
              const SizedBox(height: LingAfriqTokens.spacing16),
              LingButton(
                label: l10n.hubHMeBack,
                unavailableLabel: l10n.commonStateUnavailable,
                onPressed: () => _back(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Test override for the raw stored profile payload. Null loads live data.
final profileHonestyProfilePayloadProvider =
    Provider<Map<String, dynamic>?>((ref) => null);

/// Test override for the raw stored gamification payload. Null loads live data.
final profileHonestyGamificationPayloadProvider =
    Provider<Map<String, dynamic>?>((ref) => null);

/// Trimmed stored text, or null when the value was never stored.
String? storedProfileText(String? value) {
  final String trimmed = (value ?? '').trim();
  if (trimmed.isEmpty) return null;
  return trimmed;
}

/// Stored display name from first/last, then username. Never a stand-in.
String? storedProfileName(ProfileModel? user) {
  if (user == null) return null;
  final String joined = <String>[
    user.first_name.trim(),
    user.last_name.trim(),
  ].where((String part) => part.isNotEmpty).join(' ');
  if (joined.isNotEmpty) return joined;
  return storedProfileText(user.username);
}

/// Stored handle from global_id only. A missing handle stays unlabeled.
String? storedProfileHandle(ProfileModel? user) {
  if (user == null) return null;
  final String? globalId = storedProfileText(user.global_id)?.replaceFirst('@', '');
  if (globalId != null && globalId.isNotEmpty) return globalId;
  return null;
}

/// Integer stored under one of [keys], including a stored 0.
int? storedIntFromPayload(Map<String, dynamic>? payload, List<String> keys) {
  if (payload == null) return null;
  for (final String key in keys) {
    if (!payload.containsKey(key) || payload[key] == null) continue;
    final dynamic raw = payload[key];
    if (raw is num) return raw.toInt();
    final int? parsed = int.tryParse(raw.toString());
    if (parsed != null) return parsed;
  }
  return null;
}

bool payloadContainsAnyKey(Map<String, dynamic>? payload, List<String> keys) {
  if (payload == null) return false;
  for (final String key in keys) {
    if (payload.containsKey(key) && payload[key] != null) return true;
  }
  return false;
}

/// Profile rank. An omitted payload rank stays unlabeled. A stored 0 still shows.
int? honestProfileRank(
  ProfileModel? user,
  Map<String, dynamic>? payload,
) {
  if (payload != null) {
    if (!payloadContainsAnyKey(payload, const <String>['rank'])) return null;
    return storedIntFromPayload(payload, const <String>['rank']);
  }
  return user?.rank;
}

/// Profile streak. An omitted payload streak stays unlabeled. A stored 0 still
/// shows. A missing model streak stays unlabeled.
int? honestProfileStreak(
  ProfileModel? user,
  Map<String, dynamic>? payload,
) {
  if (payloadContainsAnyKey(payload, const <String>[
    'streak',
    'dailyStreak',
    'daily_streak',
  ])) {
    return storedIntFromPayload(payload, const <String>[
      'streak',
      'dailyStreak',
      'daily_streak',
    ]);
  }
  if (payload != null) return null;
  return user?.streak;
}

/// Gamification stat. Missing payload keys stay unlabeled. Stored zeros show.
/// Without a payload, only values that cannot be the model default may show.
int? honestGamificationStat({
  required Map<String, dynamic>? payload,
  required List<String> keys,
  required int modelValue,
  required int missingDefault,
}) {
  if (payload != null) {
    if (!payloadContainsAnyKey(payload, keys)) return null;
    return storedIntFromPayload(payload, keys);
  }
  if (modelValue != missingDefault) return modelValue;
  return null;
}

Map<String, dynamic>? decodeStoredJsonMap(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  try {
    final dynamic decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
  } catch (_) {
    return null;
  }
  return null;
}

Map<String, dynamic>? mapFromResponseData(dynamic data) {
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  if (data is List && data.isNotEmpty) {
    return mapFromResponseData(data.first);
  }
  return null;
}

/// Loads the raw stored profile payload so omitted fields stay omitted.
Future<Map<String, dynamic>?> loadStoredProfilePayload(
  WidgetRef ref,
  int userId,
) async {
  final Map<String, dynamic>? override = ref.read(
    profileHonestyProfilePayloadProvider,
  );
  if (override != null) return override;
  if (userId <= 0) return null;
  try {
    final response = await ref.read(client).get(Api.userProfile(userId));
    if (response.statusCode != 200) return null;
    return mapFromResponseData(response.data);
  } catch (_) {
    return null;
  }
}

/// Loads gamification JSON already stored on this phone.
Future<Map<String, dynamic>?> loadStoredGamificationPayload(WidgetRef ref) async {
  final Map<String, dynamic>? override = ref.read(
    profileHonestyGamificationPayloadProvider,
  );
  if (override != null) return override;
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return decodeStoredJsonMap(prefs.getString('user_gamification'));
  } catch (_) {
    return null;
  }
}

bool gamificationLoadFailed(GamificationState state) {
  return state.hasError ||
      (state.serverBalanceError != null &&
          state.serverBalanceError!.trim().isNotEmpty);
}
