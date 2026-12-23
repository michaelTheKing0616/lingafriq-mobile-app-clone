import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../models/league_model.dart';
import '../../providers/league_provider.dart';
import '../../utils/pan_african_design_system.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// League/Division Widget showing user's tier and leaderboard position
class LeagueWidget extends ConsumerStatefulWidget {
  final bool showLeaderboard;
  final int maxLeaderboardEntries;

  const LeagueWidget({
    super.key,
    this.showLeaderboard = true,
    this.maxLeaderboardEntries = 10,
  });

  @override
  ConsumerState<LeagueWidget> createState() => _LeagueWidgetState();
}

class _LeagueWidgetState extends ConsumerState<LeagueWidget> {
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final leagueState = ref.watch(leagueProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final config = leagueState.tierConfig;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [PanAfricanColors.surfaceDark, PanAfricanColors.cardDark]
              : [Theme.of(context).colorScheme.surface, PanAfricanColors.surface],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: PanAfricanRadius.lgBR,
        border: Border.all(color: config.color.withValues(alpha: 0.3), width: 2),
        boxShadow: PanAfricanShadows.md,
      ),
      child: Column(
        children: [
          _buildHeader(config, leagueState, isDark),
          _buildUserStatus(leagueState, isDark),
          if (widget.showLeaderboard) _buildLeaderboard(leagueState, isDark),
          _buildFooter(leagueState, isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(LeagueTierConfig config, LeagueState state, bool isDark) {
    return Container(
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      decoration: BoxDecoration(
        gradient: config.gradient,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(PanAfricanRadius.lg - 2),
          topRight: Radius.circular(PanAfricanRadius.lg - 2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56.w,
            height: 56.w,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.5), width: 2),
            ),
            child: Center(
              child: Text(config.emoji, style: TextStyle(fontSize: 32.sp)),
            ),
          ),
          SizedBox(width: PanAfricanSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${config.name} League',
                  style: PanAfricanTypography.headlineSmall(context).copyWith(
                    color: Theme.of(context).colorScheme.onPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Week ends in ${_formatDuration(state.timeRemaining)}',
                  style: PanAfricanTypography.bodySmall(context).copyWith(
                    color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.2),
              borderRadius: PanAfricanRadius.roundBR,
            ),
            child: Column(
              children: [
                Text(
                  '${config.xpMultiplier}%',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                Text(
                  'XP Bonus',
                  style: TextStyle(fontSize: 10.sp, color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserStatus(LeagueState state, bool isDark) {
    final statusMessage = ref.read(leagueProvider.notifier).getStatusMessage();
    final config = state.tierConfig;

    return Container(
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Rank', '#${state.userRank}', Icons.leaderboard_rounded, isDark),
              _buildStatItem('Weekly XP', '${state.userWeeklyXP}', Icons.star_rounded, isDark),
              _buildStatItem('Reward', '${config.weeklyReward} 🐚', Icons.card_giftcard_rounded, isDark),
            ],
          ),
          SizedBox(height: PanAfricanSpacing.sm),
          Container(
            padding: EdgeInsets.all(PanAfricanSpacing.sm),
            decoration: BoxDecoration(
              color: state.willPromote
                  ? ModernGriotColors.primary.withValues(alpha: 0.1)
                  : (state.willDemote ? context.panTertiary.withValues(alpha: 0.1) : (isDark ? Theme.of(context).colorScheme.surface.withValues(alpha: 0.05) : PanAfricanColors.surface)),
              borderRadius: PanAfricanRadius.mdBR,
              border: Border.all(
                color: state.willPromote
                    ? ModernGriotColors.primary.withValues(alpha: 0.3)
                    : (state.willDemote ? context.panTertiary.withValues(alpha: 0.3) : Colors.transparent),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  state.willPromote ? Icons.arrow_upward_rounded : (state.willDemote ? Icons.arrow_downward_rounded : Icons.info_outline_rounded),
                  color: state.willPromote ? ModernGriotColors.primary : (state.willDemote ? context.panTertiary : (isDark ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7) : PanAfricanColors.textSecondary)),
                  size: 20.sp,
                ),
                SizedBox(width: PanAfricanSpacing.xs),
                Expanded(
                  child: Text(
                    statusMessage,
                    style: PanAfricanTypography.bodySmall(context).copyWith(
                      color: isDark ? Theme.of(context).colorScheme.onSurface : PanAfricanColors.textPrimary,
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

  Widget _buildStatItem(String label, String value, IconData icon, bool isDark) {
    return Column(
      children: [
        Icon(icon, color: context.panSecondary, size: 24.sp),
        SizedBox(height: 4.h),
        Text(
          value,
          style: PanAfricanTypography.titleMedium(context).copyWith(
            color: isDark ? Theme.of(context).colorScheme.onSurface : PanAfricanColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: PanAfricanTypography.bodySmall(context).copyWith(
            color: isDark ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6) : PanAfricanColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboard(LeagueState state, bool isDark) {
    final entries = state.leaderboard.take(widget.maxLeaderboardEntries).toList();
    final config = state.tierConfig;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: isDark ? Theme.of(context).colorScheme.surface.withValues(alpha: 0.12) : PanAfricanColors.outline.withValues(alpha: 0.2)),
          Padding(
            padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.sm),
            child: Row(
              children: [
                Text('Leaderboard', style: PanAfricanTypography.titleSmall(context).copyWith(
                  color: isDark ? Theme.of(context).colorScheme.onSurface : PanAfricanColors.textPrimary,
                  fontWeight: FontWeight.bold,
                )),
                const Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: ModernGriotColors.primary.withValues(alpha: 0.1),
                    borderRadius: PanAfricanRadius.roundBR,
                  ),
                  child: Text(
                    'Top ${config.promoteCount} promote ↑',
                    style: TextStyle(fontSize: 10.sp, color: ModernGriotColors.primary, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          ...entries.map((pos) => _buildLeaderboardEntry(pos, state, isDark)),
        ],
      ),
    );
  }

  Widget _buildLeaderboardEntry(LeaguePosition pos, LeagueState state, bool isDark) {
    final isCurrentUser = pos.isCurrentUser;

    return Container(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.xs),
      padding: EdgeInsets.all(PanAfricanSpacing.sm),
      decoration: BoxDecoration(
        color: isCurrentUser
            ? ModernGriotColors.primary.withValues(alpha: 0.15)
            : (pos.willPromote ? ModernGriotColors.primary.withValues(alpha: 0.05) : (pos.willDemote ? context.panTertiary.withValues(alpha: 0.05) : Colors.transparent)),
        borderRadius: PanAfricanRadius.smBR,
        border: isCurrentUser ? Border.all(color: ModernGriotColors.primary, width: 2) : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32.w,
            child: Text(
              _getRankDisplay(pos.rank),
              style: TextStyle(
                fontSize: pos.rank <= 3 ? 18.sp : 14.sp,
                fontWeight: FontWeight.bold,
                color: _getRankColor(pos.rank),
              ),
            ),
          ),
          CircleAvatar(
            radius: 16.r,
            backgroundColor: isDark ? Theme.of(context).colorScheme.surface.withValues(alpha: 0.12) : PanAfricanColors.surface,
            backgroundImage: pos.profilePicUrl != null ? NetworkImage(pos.profilePicUrl!) : null,
            child: pos.profilePicUrl == null
                ? Text(pos.username[0].toUpperCase(), style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold))
                : null,
          ),
          SizedBox(width: PanAfricanSpacing.sm),
          Expanded(
            child: Text(
              pos.username,
              style: PanAfricanTypography.bodyMedium(context).copyWith(
                color: isDark ? Theme.of(context).colorScheme.onSurface : PanAfricanColors.textPrimary,
                fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.normal,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (pos.willPromote)
            Icon(Icons.arrow_upward_rounded, color: ModernGriotColors.primary, size: 16.sp),
          if (pos.willDemote)
            Icon(Icons.arrow_downward_rounded, color: context.panTertiary, size: 16.sp),
          SizedBox(width: PanAfricanSpacing.xs),
          Text(
            '${pos.weeklyXP} XP',
            style: PanAfricanTypography.labelMedium(context).copyWith(
              color: context.panSecondary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(LeagueState state, bool isDark) {
    final config = state.tierConfig;

    return Container(
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (config.demoteCount > 0)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: context.panTertiary.withValues(alpha: 0.1),
                borderRadius: PanAfricanRadius.roundBR,
              ),
              child: Text(
                'Bottom ${config.demoteCount} demote ↓',
                style: TextStyle(fontSize: 10.sp, color: context.panTertiary, fontWeight: FontWeight.bold),
              ),
            ),
          TextButton.icon(
            onPressed: () => ref.read(leagueProvider.notifier).refreshLeaderboard(),
            icon: Icon(Icons.refresh_rounded, size: 16.sp),
            label: const Text('Refresh'),
            style: TextButton.styleFrom(foregroundColor: ModernGriotColors.primary),
          ),
        ],
      ),
    );
  }

  String _getRankDisplay(int rank) {
    switch (rank) {
      case 1: return '🥇';
      case 2: return '🥈';
      case 3: return '🥉';
      default: return '#$rank';
    }
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1: return LingAfriqTokens.hexFFFFD700;
      case 2: return LingAfriqTokens.hexFFC0C0C0;
      case 3: return LingAfriqTokens.hexFFCD7F32;
      default: return PanAfricanColors.textSecondary;
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return '0d 0h';
    final days = duration.inDays;
    final hours = duration.inHours % 24;
    final minutes = duration.inMinutes % 60;
    if (days > 0) return '${days}d ${hours}h';
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }
}

