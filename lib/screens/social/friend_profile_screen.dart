import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:lingafriq/screens/social/challenge_friend_screen.dart';
import 'package:lingafriq/screens/social/social_gifting_screen.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/widgets/error_state_widget.dart';

class FriendProfileScreen extends HookConsumerWidget {
  final String friendId;

  const FriendProfileScreen({
    super.key,
    required this.friendId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = useState(true);
    final loadFailed = useState(false);
    final friendData = useState<Map<String, dynamic>?>(null);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Future<void> loadFriendProfile() async {
      isLoading.value = true;
      loadFailed.value = false;
      try {
        final response = await ApiService.get(
          ApiContract.url('/api/users/$friendId/profile'),
        );

        if (response.statusCode == null ||
            response.statusCode! < 200 ||
            response.statusCode! >= 300 ||
            response.data == null) {
          loadFailed.value = true;
          friendData.value = null;
          return;
        }

        final parsed = _parseFriendProfile(response.data);
        if (parsed == null) {
          loadFailed.value = true;
          friendData.value = null;
          return;
        }
        friendData.value = parsed;
      } catch (e) {
        loadFailed.value = true;
        friendData.value = null;
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(() {
      loadFriendProfile();
      return null;
    }, []);

    return Semantics(
      label: 'Friend profile. Profile info, stats, and action buttons.',
      child: Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              PolieColors.primary,
              PolieColors.primaryDark,
              PolieColors.obsidian,
            ],
          ),
        ),
        child: SafeArea(
          child: isLoading.value
              ? const Center(
                  child: CircularProgressIndicator(color: PolieColors.goldEmber),
                )
              : loadFailed.value
                  ? AppErrorState(onRetry: loadFriendProfile)
              : friendData.value == null
                  ? Center(
                      child: Text(
                        'Friend not found',
                        style: PolieTypography.body(context).copyWith(
                          color: PolieColors.textSecondary,
                        ),
                      ),
                    )
                  : _buildProfileContent(context, friendData.value!, isDark),
        ),
      ),
    ),
    );
  }

  Widget _buildProfileContent(BuildContext context, Map<String, dynamic> data, bool isDark) {
    final username = _storedPersonLabel(data);
    final bio = _storedNonEmpty(data['bio']);
    final streak = _storedNum(data['streak']);
    final xp = _storedNum(data['xp']);
    final level = _storedNum(data['level']);
    final badges = data['badges'] is List ? data['badges'] as List : const [];
    final languages = data['languages'] is List ? data['languages'] as List : const [];

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(context, username),
          SizedBox(height: PolieSpacing.lg),
          _buildAvatarSection(context, username, isDark),
          SizedBox(height: PolieSpacing.lg),
          if (streak != null || xp != null || level != null) ...[
            _buildStatsSection(context, streak, xp, level, isDark),
            SizedBox(height: PolieSpacing.lg),
          ],
          if (bio != null && bio.isNotEmpty) ...[
            _buildBioSection(context, bio, isDark),
            SizedBox(height: PolieSpacing.lg),
          ],
          if (languages.isNotEmpty) ...[
            _buildLanguagesSection(context, languages, isDark),
            SizedBox(height: PolieSpacing.lg),
          ],
          if (badges.isNotEmpty) ...[
            _buildBadgesSection(context, badges, isDark),
            SizedBox(height: PolieSpacing.lg),
          ],
          _buildActionsSection(context, isDark),
          SizedBox(height: PolieSpacing.xl),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String? username) {
    return Padding(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Row(
        children: [
          Semantics(
            label: 'Back',
            button: true,
            child: IconButton(
            icon: const Icon(Icons.arrow_back, color: PolieColors.textPrimary, semanticLabel: 'Back'),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
          ),
          if (username != null)
            Expanded(
              child: Text(
                username,
                style: PolieTypography.h1(context).copyWith(
                  color: PolieColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAvatarSection(BuildContext context, String? username, bool isDark) {
    return Center(
      child: Column(
        children: [
          CircleAvatar(
            radius: 50.r,
            backgroundColor: PolieColors.royalAmethyst.withValues(alpha: 0.2),
            child: username == null
                ? Icon(
                    Icons.person_outline,
                    color: PolieColors.royalAmethyst,
                    size: 48.sp,
                  )
                : Text(
                    username[0].toUpperCase(),
                    style: PolieTypography.h1(context).copyWith(
                      color: PolieColors.royalAmethyst,
                      fontSize: 48.sp,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(
    BuildContext context,
    num? streak,
    num? xp,
    num? level,
    bool isDark,
  ) {
    return PolieGlassCard(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          if (streak != null)
            _buildStatItem(context, 'Streak', streak.toString(), Icons.local_fire_department_rounded, PolieColors.error),
          if (xp != null)
            _buildStatItem(context, 'XP', xp.toString(), Icons.star_rounded, PolieColors.goldEmber),
          if (level != null)
            _buildStatItem(context, 'Level', level.toString(), Icons.trending_up_rounded, PolieColors.electricTeal),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        SizedBox(height: PolieSpacing.xs),
        Text(
          value,
          style: PolieTypography.h2(context).copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        SizedBox(height: PolieSpacing.xs),
        Text(
          label,
          style: PolieTypography.bodySmall(context).copyWith(
            color: PolieColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildBioSection(BuildContext context, String bio, bool isDark) {
    return PolieGlassCard(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bio',
            style: PolieTypography.h3(context).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: PolieSpacing.sm),
          Text(
            bio,
            style: PolieTypography.body(context),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguagesSection(BuildContext context, List languages, bool isDark) {
    return PolieGlassCard(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Learning',
            style: PolieTypography.h3(context).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: PolieSpacing.sm),
          Wrap(
            spacing: PolieSpacing.sm,
            runSpacing: PolieSpacing.sm,
            children: languages.map((lang) {
              final langName = lang is Map
                  ? _storedNonEmpty(lang['name'] ?? lang['language'])
                  : _storedNonEmpty(lang);
              if (langName == null) {
                return const SizedBox.shrink();
              }
              return Container(
                padding: EdgeInsets.symmetric(
                  horizontal: PolieSpacing.md,
                  vertical: PolieSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: PolieColors.electricTeal.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(PolieRadius.pill),
                  border: Border.all(color: PolieColors.electricTeal.withValues(alpha: 0.5)),
                ),
                child: Text(
                  langName,
                  style: PolieTypography.bodySmall(context),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBadgesSection(BuildContext context, List badges, bool isDark) {
    return PolieGlassCard(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Badges',
            style: PolieTypography.h3(context).copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: PolieSpacing.md),
          SizedBox(
            height: 80.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: badges.length,
              itemBuilder: (context, index) {
                final badge = badges[index];
                final badgeName = badge is Map
                    ? _storedNonEmpty(badge['name'])
                    : _storedNonEmpty(badge);
                return Container(
                  margin: EdgeInsets.only(right: PolieSpacing.sm),
                  width: 80.w,
                  child: Column(
                    children: [
                      Container(
                        width: 60.w,
                        height: 60.w,
                        decoration: BoxDecoration(
                          color: PolieColors.goldEmber.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: PolieColors.goldEmber),
                        ),
                        child: const Icon(
                          Icons.workspace_premium_rounded,
                          color: PolieColors.goldEmber,
                          size: 32,
                        ),
                      ),
                      if (badgeName != null) ...[
                        SizedBox(height: PolieSpacing.xs),
                        Text(
                          badgeName,
                          style: PolieTypography.bodySmall(context),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: PolieSpacing.lg),
      child: Column(
        children: [
          Semantics(
            label: 'Challenge this friend',
            button: true,
            child: PoliePrimaryButton(
            label: 'Challenge',
            icon: Icons.emoji_events_rounded,
            onPressed: () {
              HapticFeedback.mediumImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => ChallengeFriendScreen(friendId: friendId),
                ),
              );
            },
          ),
          ),
          SizedBox(height: PolieSpacing.md),
          Semantics(
            label: 'Send a gift to this friend',
            button: true,
            child: PoliePrimaryButton(
            label: 'Send Gift',
            icon: Icons.card_giftcard_rounded,
            onPressed: () {
              HapticFeedback.mediumImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (ctx) => SocialGiftingScreen(
                    initialReceiverId: friendId,
                  ),
                ),
              );
            },
          ),
          ),
          SizedBox(height: PolieSpacing.md),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  label: 'Remove friend',
                  child: OutlinedButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      _removeFriend(context);
                    },
                    style: OutlinedButton.styleFrom(
                    foregroundColor: PolieColors.error,
                    side: const BorderSide(color: PolieColors.error),
                    ),
                    child: const Text('Remove Friend'),
                  ),
                ),
              ),
              SizedBox(width: PolieSpacing.md),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    _blockFriend(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: PolieColors.error,
                    side: const BorderSide(color: PolieColors.error),
                  ),
                  child: const Text('Block'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _removeFriend(BuildContext context) async {
    // Implement remove friend logic
  }

  Future<void> _blockFriend(BuildContext context) async {
    // Implement block friend logic
  }
}

String? _storedNonEmpty(Object? raw) {
  final value = raw?.toString().trim() ?? '';
  if (value.isEmpty || value == 'null') return null;
  return value;
}

String? _storedPersonLabel(Map<String, dynamic> data) {
  for (final key in <String>[
    'username',
    'displayName',
    'display_name',
    'global_id',
    'globalId',
  ]) {
    final value = _storedNonEmpty(data[key]);
    if (value != null) return value;
  }
  return null;
}

num? _storedNum(Object? raw) {
  if (raw is num) return raw;
  if (raw is String) return num.tryParse(raw.trim());
  return null;
}

Map<String, dynamic>? _parseFriendProfile(Object? raw) {
  if (raw is! Map) return null;
  final map = Map<String, dynamic>.from(raw);
  if (map['data'] is Map &&
      _storedPersonLabel(map) == null &&
      map['username'] == null) {
    return Map<String, dynamic>.from(map['data'] as Map);
  }
  return map;
}
