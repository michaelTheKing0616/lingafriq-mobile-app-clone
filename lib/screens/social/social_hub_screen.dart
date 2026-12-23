import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/providers/social_feed_provider.dart';
import 'package:lingafriq/screens/social/friend_profile_screen.dart';
import 'package:lingafriq/screens/social/challenge_friend_screen.dart';
import 'package:lingafriq/screens/social/community_corrections_screen.dart';
import 'package:lingafriq/screens/gamification/tribe_selection_screen.dart';
import 'package:lingafriq/screens/chat/tribe_chat_screen.dart';
import 'package:lingafriq/config/api_contract.dart';
import 'package:lingafriq/utils/api_service.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/widgets/error_state_widget.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class SocialHubScreen extends HookConsumerWidget {
  const SocialHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tabController = useTabController(initialLength: 4);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final feedState = ref.watch(socialFeedProvider);

    useEffect(() {
      ref.read(socialFeedProvider.notifier).loadFeed();
      return null;
    }, []);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? PanAfricanGradients.darkSurface
              : const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    ModernGriotColors.primary,
                    ModernGriotColorsDark.primaryContainer,
                    PanAfricanColors.surfaceLight,
                  ],
                ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, isDark),
              TabBar(
                controller: tabController,
                tabs: const [
                  Tab(text: 'Feed'),
                  Tab(text: 'Friends'),
                  Tab(text: 'Challenges'),
                  Tab(text: 'Tribes'),
                ],
                labelColor: PanAfricanColors.accent,
                unselectedLabelColor: PanAfricanColors.textSecondary,
                indicatorColor: PanAfricanColors.accent,
              ),
              Expanded(
                child: TabBarView(
                  controller: tabController,
                  children: [
                    _FeedTab(
                      feedItems: feedState.items,
                      loadFailed: feedState.hasLoadFailed,
                    ),
                    _FriendsTab(),
                    _ChallengesTab(),
                    _TribesTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: EdgeInsets.all(PanAfricanSpacing.lg),
      child: Row(
        children: [
          Semantics(
            label: 'Back',
            button: true,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: PanAfricanColors.textPrimary),
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pop();
              },
            ),
          ),
          SizedBox(width: PanAfricanSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Social Hub',
                  style: PanAfricanTypography.headlineLarge(context).copyWith(
                    color: PanAfricanColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.xs),
                Text(
                  'Connect and compete with friends',
                  style: PanAfricanTypography.bodySmall(context).copyWith(
                    color: PanAfricanColors.textSecondary,
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.sm),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CommunityCorrectionsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.rule_folder_outlined),
                    label: const Text('Community Corrections'),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: PanAfricanColors.accent),
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Social features guide',
            icon: const Icon(Icons.help_outline_rounded, color: PanAfricanColors.textPrimary),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pushNamed(
                context,
                '/features_guide',
                arguments: {'tab': 4},
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FeedTab extends HookConsumerWidget {
  final List<SocialFeedItem> feedItems;
  final bool loadFailed;

  const _FeedTab({
    required this.feedItems,
    required this.loadFailed,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = useState(false);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Future<void> refreshFeed() async {
      isLoading.value = true;
      await ref.read(socialFeedProvider.notifier).loadFeed();
      isLoading.value = false;
    }

    if (loadFailed && !isLoading.value) {
      return Center(
        child: TextButton(
          onPressed: refreshFeed,
          child: const Text('Retry'),
        ),
      );
    }

    if (feedItems.isEmpty && !isLoading.value) {
      return RefreshIndicator(
        onRefresh: refreshFeed,
        color: PanAfricanColors.accent,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.rss_feed_outlined,
                    size: 64.sp,
                    color: PanAfricanColors.textSecondary,
                  ),
                  SizedBox(height: PanAfricanSpacing.lg),
                  Text(
                    'No activity yet',
                    style: PanAfricanTypography.titleSmall(context).copyWith(
                      color: PanAfricanColors.textSecondary,
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  Text(
                    'Your feed will show friend activities here',
                    style: PanAfricanTypography.bodyMedium(context).copyWith(
                      color: PanAfricanColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refreshFeed,
      color: PanAfricanColors.accent,
      child: ListView.builder(
        padding: EdgeInsets.all(PanAfricanSpacing.lg),
        itemCount: feedItems.length,
        itemBuilder: (context, index) {
          final item = feedItems[index];
          return _buildFeedCard(context, item, isDark)
              .animate(delay: Duration(milliseconds: index * 50))
              .fadeIn(duration: 300.ms)
              .slideY(begin: 0.1, end: 0);
        },
      ),
    );
  }

  Widget _buildFeedCard(BuildContext context, SocialFeedItem item, bool isDark) {
    IconData icon;
    Color iconColor;
    String title;
    String subtitle = '';

    switch (item.type) {
      case 'lesson_complete':
        icon = Icons.school;
        iconColor = PanAfricanColors.kenteBlue;
        title = _feedActorTitle(item.userName, 'completed a lesson');
        subtitle = item.details ?? '';
        break;
      case 'badge_earned':
        icon = Icons.emoji_events;
        iconColor = PanAfricanColors.accent;
        title = _feedActorTitle(item.userName, 'earned a badge');
        subtitle = item.details ?? '';
        break;
      case 'streak_milestone':
        icon = Icons.local_fire_department;
        iconColor = context.panError;
        title = _feedActorTitle(item.userName, 'reached a streak milestone');
        subtitle = item.details ?? '';
        break;
      case 'quest_progress':
        icon = Icons.flag;
        iconColor = PanAfricanColors.ankaraPurple;
        title = _feedActorTitle(item.userName, 'made quest progress');
        subtitle = item.details ?? '';
        break;
      default:
        icon = Icons.notifications;
        iconColor = PanAfricanColors.textSecondary;
        title = item.type == null
            ? (item.userName ?? '')
            : _feedActorTitle(item.userName, 'has an update');
        subtitle = item.details ?? '';
    }

    final timeAgo =
        item.timestamp == null ? null : _formatTimeAgo(item.timestamp!);

    return Padding(
      padding: EdgeInsets.only(bottom: PanAfricanSpacing.md),
      child: PanAfricanCard(
        padding: EdgeInsets.all(PanAfricanSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24.r,
              backgroundColor: iconColor.withValues(alpha: 0.2),
              child: Icon(icon, color: iconColor, size: 24.sp),
            ),
            SizedBox(width: PanAfricanSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: PanAfricanTypography.bodyMedium(context).copyWith(
                      color: PanAfricanColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    SizedBox(height: PanAfricanSpacing.xs),
                    Text(
                      subtitle,
                      style: PanAfricanTypography.bodySmall(context).copyWith(
                        color: PanAfricanColors.textSecondary,
                      ),
                    ),
                  ],
                  if (timeAgo != null) ...[
                    SizedBox(height: PanAfricanSpacing.xs),
                    Text(
                      timeAgo,
                      style: PanAfricanTypography.bodySmall(context).copyWith(
                        color: PanAfricanColors.textSecondary,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _feedActorTitle(String? userName, String action) {
    if (userName == null) return action;
    return '$userName $action';
  }

  String _formatTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}

bool _isSuccessfulStatus(int? statusCode) {
  return statusCode != null && statusCode >= 200 && statusCode < 300;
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

bool? _storedBool(Object? raw) {
  if (raw is bool) return raw;
  return null;
}

List<Map<String, dynamic>>? _parseStoredMapList(
  Object? raw, {
  List<String> listKeys = const <String>[],
}) {
  Object? list = raw;
  if (raw is Map) {
    list = null;
    for (final key in listKeys) {
      if (raw[key] is List) {
        list = raw[key];
        break;
      }
    }
    if (list == null) return null;
  }
  if (list is! List) return null;
  return list
      .whereType<Map>()
      .map((entry) => Map<String, dynamic>.from(entry))
      .toList();
}

class _FriendsTab extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = useState('');
    final friends = useState<List<Map<String, dynamic>>>([]);
    final isLoading = useState(true);
    final loadFailed = useState(false);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Future<void> loadFriends() async {
      isLoading.value = true;
      loadFailed.value = false;
      try {
        final response = await ApiService.get(
          ApiContract.url('/api/social/friends'),
        );

        if (!_isSuccessfulStatus(response.statusCode) || response.data == null) {
          loadFailed.value = true;
          friends.value = [];
          return;
        }

        final parsed = _parseStoredMapList(
          response.data,
          listKeys: const ['friends', 'data'],
        );
        if (parsed == null) {
          loadFailed.value = true;
          friends.value = [];
          return;
        }
        friends.value = parsed;
      } catch (e) {
        loadFailed.value = true;
        friends.value = [];
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(() {
      loadFriends();
      return null;
    }, []);

    final filteredFriends = friends.value.where((friend) {
      final name = _storedPersonLabel(friend);
      if (name == null) return false;
      return name.toLowerCase().contains(searchQuery.value.toLowerCase());
    }).toList();

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(PanAfricanSpacing.lg),
          child: TextField(
            onChanged: (value) => searchQuery.value = value,
            decoration: InputDecoration(
              hintText: 'Search friends...',
              prefixIcon: const Icon(Icons.search, color: PanAfricanColors.textSecondary),
              filled: true,
              fillColor: PanAfricanColors.surfaceContainerLight.withValues(alpha: 0.5),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                borderSide: BorderSide.none,
              ),
              hintStyle: PanAfricanTypography.bodyMedium(context).copyWith(
                color: PanAfricanColors.textSecondary,
              ),
            ),
            style: PanAfricanTypography.bodyMedium(context).copyWith(
              color: PanAfricanColors.textPrimary,
            ),
          ),
        ),
        Expanded(
          child: isLoading.value
              ? const Center(
                  child: CircularProgressIndicator(color: PanAfricanColors.accent),
                )
              : loadFailed.value
                  ? AppErrorState(onRetry: loadFriends)
              : filteredFriends.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 64.sp,
                            color: PanAfricanColors.textSecondary,
                          ),
                          SizedBox(height: PanAfricanSpacing.lg),
                          Text(
                            searchQuery.value.isEmpty
                                ? 'No friends yet'
                                : 'No friends found',
                            style: PanAfricanTypography.titleSmall(context).copyWith(
                              color: PanAfricanColors.textSecondary,
                            ),
                          ),
                          SizedBox(height: PanAfricanSpacing.sm),
                          Text(
                            searchQuery.value.isEmpty
                                ? 'Add friends to see them here'
                                : 'Try a different search',
                            style: PanAfricanTypography.bodyMedium(context).copyWith(
                              color: PanAfricanColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.lg),
                      itemCount: filteredFriends.length,
                      itemBuilder: (context, index) {
                        final friend = filteredFriends[index];
                        return _buildFriendCard(context, friend, isDark);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildFriendCard(BuildContext context, Map<String, dynamic> friend, bool isDark) {
    final friendId = friend['id']?.toString() ?? friend['_id']?.toString() ?? '';
    final username = _storedPersonLabel(friend);
    if (username == null) {
      return const SizedBox.shrink();
    }
    final streak = _storedNum(friend['streak']);
    final xp = _storedNum(friend['xp']);
    final isOnline = _storedBool(friend['isOnline'] ?? friend['is_online']);
    final learningLanguage = _storedNonEmpty(
      friend['learningLanguage'] ?? friend['learning_language'],
    );
    final avatar = _storedNonEmpty(friend['avatar']);

    return Padding(
      padding: EdgeInsets.only(bottom: PanAfricanSpacing.md),
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => FriendProfileScreen(friendId: friendId),
            ),
          );
        },
        child: PanAfricanCard(
          padding: EdgeInsets.all(PanAfricanSpacing.md),
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28.r,
                    backgroundColor: PanAfricanColors.ankaraPurple.withValues(alpha: 0.2),
                    backgroundImage: avatar != null ? NetworkImage(avatar) : null,
                    child: avatar == null
                        ? Text(
                            username[0].toUpperCase(),
                            style: PanAfricanTypography.titleSmall(context).copyWith(
                              color: PanAfricanColors.ankaraPurple,
                            ),
                          )
                        : null,
                  ),
                  if (isOnline == true)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14.w,
                        height: 14.w,
                        decoration: BoxDecoration(
                          color: context.panSuccess,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: PanAfricanColors.surfaceDark,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(width: PanAfricanSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      username,
                      style: PanAfricanTypography.bodyMedium(context).copyWith(
                        color: PanAfricanColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (streak != null || xp != null) ...[
                      SizedBox(height: PanAfricanSpacing.xs),
                      Row(
                        children: [
                          if (streak != null) ...[
                            Icon(Icons.local_fire_department, size: 14.sp, color: context.panError),
                            SizedBox(width: PanAfricanSpacing.xs),
                            Text(
                              '$streak',
                              style: PanAfricanTypography.bodySmall(context).copyWith(
                                color: PanAfricanColors.textSecondary,
                              ),
                            ),
                          ],
                          if (streak != null && xp != null)
                            SizedBox(width: PanAfricanSpacing.sm),
                          if (xp != null) ...[
                            Icon(Icons.star, size: 14.sp, color: PanAfricanColors.accent),
                            SizedBox(width: PanAfricanSpacing.xs),
                            Text(
                              '$xp XP',
                              style: PanAfricanTypography.bodySmall(context).copyWith(
                                color: PanAfricanColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                    if (learningLanguage != null) ...[
                      SizedBox(height: PanAfricanSpacing.xs),
                      Text(
                        'Learning $learningLanguage',
                        style: PanAfricanTypography.bodySmall(context).copyWith(
                          color: PanAfricanColors.textSecondary,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: PanAfricanColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChallengesTab extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeChallenges = useState<List<Map<String, dynamic>>>([]);
    final challengeResults = useState<List<Map<String, dynamic>>>([]);
    final isLoading = useState(true);
    final loadFailed = useState(false);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Future<void> loadChallenges() async {
      isLoading.value = true;
      loadFailed.value = false;
      try {
        final response = await ApiService.get(
          ApiContract.url('/api/social/challenges'),
        );

        if (!_isSuccessfulStatus(response.statusCode) || response.data == null) {
          loadFailed.value = true;
          activeChallenges.value = [];
          challengeResults.value = [];
          return;
        }

        final data = response.data;
        if (data is! Map) {
          loadFailed.value = true;
          activeChallenges.value = [];
          challengeResults.value = [];
          return;
        }

        final active = data.containsKey('active')
            ? _parseStoredMapList(data['active'])
            : <Map<String, dynamic>>[];
        final results = data.containsKey('results')
            ? _parseStoredMapList(data['results'])
            : <Map<String, dynamic>>[];
        if (active == null || results == null) {
          loadFailed.value = true;
          activeChallenges.value = [];
          challengeResults.value = [];
          return;
        }
        activeChallenges.value = active;
        challengeResults.value = results;
      } catch (e) {
        loadFailed.value = true;
        activeChallenges.value = [];
        challengeResults.value = [];
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(() {
      loadChallenges();
      return null;
    }, []);

    return isLoading.value
        ? const Center(
            child: CircularProgressIndicator(color: PanAfricanColors.accent),
          )
        : loadFailed.value
            ? AppErrorState(onRetry: loadChallenges)
        : SingleChildScrollView(
            padding: EdgeInsets.all(PanAfricanSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (ctx) => const ChallengeFriendScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Challenge a Friend'),
                    style: FilledButton.styleFrom(
                      backgroundColor: PanAfricanColors.accent,
                      padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.md),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(PanAfricanRadius.md),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: PanAfricanSpacing.xl),
                if (activeChallenges.value.isNotEmpty) ...[
                  Text(
                    'Active Challenges',
                    style: PanAfricanTypography.titleSmall(context).copyWith(
                      color: PanAfricanColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.md),
                  ...activeChallenges.value.map((challenge) => _buildChallengeCard(context, challenge, isDark, isActive: true)),
                  SizedBox(height: PanAfricanSpacing.xl),
                ],
                if (challengeResults.value.isNotEmpty) ...[
                  Text(
                    'Recent Results',
                    style: PanAfricanTypography.titleSmall(context).copyWith(
                      color: PanAfricanColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.md),
                  ...challengeResults.value.map((challenge) => _buildChallengeCard(context, challenge, isDark, isActive: false)),
                ],
                if (activeChallenges.value.isEmpty && challengeResults.value.isEmpty)
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.emoji_events_outlined,
                          size: 64.sp,
                          color: PanAfricanColors.textSecondary,
                        ),
                        SizedBox(height: PanAfricanSpacing.lg),
                        Text(
                          'No challenges yet',
                          style: PanAfricanTypography.titleSmall(context).copyWith(
                            color: PanAfricanColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: PanAfricanSpacing.sm),
                        Text(
                          'Challenge a friend to compete!',
                          style: PanAfricanTypography.bodyMedium(context).copyWith(
                            color: PanAfricanColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
  }

  Widget _buildChallengeCard(BuildContext context, Map<String, dynamic> challenge, bool isDark, {required bool isActive}) {
    final friendName = _storedNonEmpty(challenge['friendName']) ??
        _storedPersonLabel(challenge);
    final challengeType = _storedNonEmpty(challenge['type']);
    final progress = _storedNum(challenge['progress']);
    final friendProgress = _storedNum(challenge['friendProgress']);
    final won = _storedBool(challenge['won']);
    final ended = _storedBool(challenge['ended']);

    return Padding(
      padding: EdgeInsets.only(bottom: PanAfricanSpacing.md),
      child: PanAfricanCard(
        padding: EdgeInsets.all(PanAfricanSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (challengeType != null)
                  Text(
                    challengeType,
                    style: PanAfricanTypography.bodyMedium(context).copyWith(
                      color: PanAfricanColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (!isActive && ended == true && won != null)
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.sm, vertical: 4),
                    decoration: BoxDecoration(
                      color: won ? context.panSuccess.withValues(alpha: 0.2) : LingAfriqTokens.hexFFBA1A1A.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(PanAfricanRadius.sm),
                    ),
                    child: Text(
                      won ? 'Won' : 'Lost',
                      style: PanAfricanTypography.labelMedium(context).copyWith(
                        color: won ? context.panSuccess : LingAfriqTokens.hexFFBA1A1A,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            if (friendName != null) ...[
              SizedBox(height: PanAfricanSpacing.sm),
              Text(
                'vs $friendName',
                style: PanAfricanTypography.bodySmall(context).copyWith(
                  color: PanAfricanColors.textSecondary,
                ),
              ),
            ],
            if (isActive && progress != null && friendProgress != null) ...[
              SizedBox(height: PanAfricanSpacing.md),
              Text(
                'You: ${progress.toStringAsFixed(0)}',
                style: PanAfricanTypography.bodySmall(context).copyWith(
                  color: PanAfricanColors.textPrimary,
                ),
              ),
              SizedBox(height: PanAfricanSpacing.xs),
              LinearProgressIndicator(
                value: (progress + friendProgress) == 0
                    ? 0
                    : progress / (progress + friendProgress),
                backgroundColor: PanAfricanColors.textSecondary.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(PanAfricanColors.accent),
                minHeight: 6.h,
              ),
              if (friendName != null) ...[
                SizedBox(height: PanAfricanSpacing.xs),
                Text(
                  '$friendName: ${friendProgress.toStringAsFixed(0)}',
                  style: PanAfricanTypography.bodySmall(context).copyWith(
                    color: PanAfricanColors.textSecondary,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _TribesTab extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tribeData = useState<Map<String, dynamic>?>(null);
    final isLoading = useState(true);
    final loadFailed = useState(false);

    Future<void> loadTribeData() async {
      isLoading.value = true;
      loadFailed.value = false;
      try {
        final response = await ApiService.get(
          ApiContract.url(ApiContract.tribes.me),
        );

        if (!_isSuccessfulStatus(response.statusCode) || response.data == null) {
          loadFailed.value = true;
          tribeData.value = null;
          return;
        }

        final payload = response.data;
        if (payload is! Map) {
          loadFailed.value = true;
          tribeData.value = null;
          return;
        }
        final memberships = payload['data'];
        if (memberships is! List) {
          loadFailed.value = true;
          tribeData.value = null;
          return;
        }
        if (memberships.isEmpty) {
          tribeData.value = null;
          return;
        }

        final firstRaw = memberships.first;
        if (firstRaw is! Map) {
          loadFailed.value = true;
          tribeData.value = null;
          return;
        }
        final first = Map<String, dynamic>.from(firstRaw);
        final tribe = (first['tribe'] is Map)
            ? Map<String, dynamic>.from(first['tribe'] as Map)
            : <String, dynamic>{};
        final tribeId = _storedNonEmpty(tribe['id']) ??
            _storedNonEmpty(first['tribe_id']) ??
            '';
        List<Map<String, dynamic>> leaderboardEntries = <Map<String, dynamic>>[];
        if (tribeId.isNotEmpty) {
          final leaderboardResponse = await ApiService.get(
            ApiContract.url('/api/leaderboards/tribe/$tribeId'),
          );
          if (!_isSuccessfulStatus(leaderboardResponse.statusCode) ||
              leaderboardResponse.data == null) {
            loadFailed.value = true;
            tribeData.value = null;
            return;
          }
          final parsedLeaderboard = _parseStoredMapList(
            leaderboardResponse.data,
            listKeys: const ['entries', 'data'],
          );
          if (parsedLeaderboard == null) {
            loadFailed.value = true;
            tribeData.value = null;
            return;
          }
          leaderboardEntries = parsedLeaderboard;
        }

        tribeData.value = {
          'id': tribeId,
          'name': _storedNonEmpty(tribe['name']),
          'memberCount': _storedNum(tribe['members_count'] ?? tribe['memberCount']),
          'rank': leaderboardEntries.isNotEmpty
              ? _storedNum(leaderboardEntries.first['rank'])
              : null,
          'leaderboardEntries': leaderboardEntries.take(3).toList(),
        };
      } catch (e) {
        loadFailed.value = true;
        tribeData.value = null;
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(() {
      loadTribeData();
      return null;
    }, []);

    return isLoading.value
        ? const Center(
            child: CircularProgressIndicator(color: PanAfricanColors.accent),
          )
        : loadFailed.value
            ? AppErrorState(onRetry: loadTribeData)
        : tribeData.value == null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.group_outlined,
                      size: 64.sp,
                      color: PanAfricanColors.textSecondary,
                    ),
                    SizedBox(height: PanAfricanSpacing.lg),
                    Text(
                      'Not in a tribe yet',
                      style: PanAfricanTypography.titleSmall(context).copyWith(
                        color: PanAfricanColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: PanAfricanSpacing.sm),
                    Text(
                      'Join or create a tribe to compete together',
                      style: PanAfricanTypography.bodyMedium(context).copyWith(
                        color: PanAfricanColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: PanAfricanSpacing.xl),
                    FilledButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const TribeSelectionScreen(),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: PanAfricanColors.accent,
                        padding: EdgeInsets.symmetric(
                          horizontal: PanAfricanSpacing.xl,
                          vertical: PanAfricanSpacing.md,
                        ),
                      ),
                      child: const Text('Find a Tribe'),
                    ),
                  ],
                ),
              )
            : SingleChildScrollView(
                padding: EdgeInsets.all(PanAfricanSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PanAfricanCard(
                      padding: EdgeInsets.all(PanAfricanSpacing.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_storedNonEmpty(tribeData.value!['name']) != null)
                            Text(
                              _storedNonEmpty(tribeData.value!['name'])!,
                              style: PanAfricanTypography.titleMedium(context).copyWith(
                                color: PanAfricanColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          SizedBox(height: PanAfricanSpacing.md),
                          Row(
                            children: [
                              if (_storedNum(tribeData.value!['memberCount']) != null) ...[
                                Icon(Icons.people, size: 16.sp, color: PanAfricanColors.textSecondary),
                                SizedBox(width: PanAfricanSpacing.xs),
                                Text(
                                  '${_storedNum(tribeData.value!['memberCount'])} members',
                                  style: PanAfricanTypography.bodyMedium(context).copyWith(
                                    color: PanAfricanColors.textSecondary,
                                  ),
                                ),
                              ],
                              if (_storedNum(tribeData.value!['memberCount']) != null &&
                                  _storedNum(tribeData.value!['rank']) != null)
                                SizedBox(width: PanAfricanSpacing.lg),
                              if (_storedNum(tribeData.value!['rank']) != null) ...[
                                Icon(Icons.emoji_events, size: 16.sp, color: PanAfricanColors.accent),
                                SizedBox(width: PanAfricanSpacing.xs),
                                Text(
                                  'Rank #${_storedNum(tribeData.value!['rank'])}',
                                  style: PanAfricanTypography.bodyMedium(context).copyWith(
                                    color: PanAfricanColors.accent,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: PanAfricanSpacing.lg),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          final tribeId =
                              tribeData.value!['id']?.toString() ??
                              tribeData.value!['tribeId']?.toString() ??
                              '';
                          final tribeName =
                              _storedNonEmpty(tribeData.value!['name']) ?? '';
                          if (tribeId.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Tribe data is unavailable. Please refresh and try again.',
                                ),
                              ),
                            );
                            return;
                          }
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TribeChatScreen(
                                tribeId: tribeId,
                                tribeName: tribeName,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.chat),
                        label: const Text('Tribe Chat'),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.md),
                          side: const BorderSide(color: PanAfricanColors.accent),
                        ),
                      ),
                    ),
                    SizedBox(height: PanAfricanSpacing.lg),
                    Text(
                      'Tribe Leaderboard',
                      style: PanAfricanTypography.titleSmall(context).copyWith(
                        color: PanAfricanColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: PanAfricanSpacing.md),
                    PanAfricanCard(
                      padding: EdgeInsets.all(PanAfricanSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Top 3 Members',
                            style: PanAfricanTypography.bodyMedium(context).copyWith(
                              color: PanAfricanColors.textSecondary,
                            ),
                          ),
                          SizedBox(height: PanAfricanSpacing.md),
                          if ((tribeData.value!['leaderboardEntries'] as List?)?.isEmpty ?? true)
                            Text(
                              'No leaderboard entries yet',
                              style: PanAfricanTypography.bodySmall(context).copyWith(
                                color: PanAfricanColors.textSecondary,
                              ),
                            )
                          else
                            ...((tribeData.value!['leaderboardEntries'] as List)
                                .cast<Map<String, dynamic>>()
                                .map((entry) {
                                  final label = _storedPersonLabel(entry);
                                  if (label == null) {
                                    return const SizedBox.shrink();
                                  }
                                  final parts = <String>[];
                                  final rank = _storedNum(entry['rank']);
                                  if (rank != null) {
                                    parts.add('#$rank');
                                  }
                                  parts.add(label);
                                  final score = _storedNum(entry['score']);
                                  if (score != null) {
                                    parts.add('$score XP');
                                  }
                                  return Padding(
                                    padding: EdgeInsets.only(bottom: PanAfricanSpacing.xs),
                                    child: Text(
                                      parts.join('  •  '),
                                      style: PanAfricanTypography.bodySmall(context).copyWith(
                                        color: PanAfricanColors.textSecondary,
                                      ),
                                    ),
                                  );
                                })),
                        ],
                      ),
                    ),
                  ],
                ),
              );
  }
}
