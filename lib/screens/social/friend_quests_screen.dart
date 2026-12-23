import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:share_plus/share_plus.dart';
import '../../l10n/l10n_of.dart';
import '../../providers/dio_provider.dart';
import '../../utils/pan_african_design_system.dart';
import '../../config/api_contract.dart';
import '../../services/deep_link_service.dart';
import 'create_friend_quest_screen.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

class FriendQuestsScreen extends HookConsumerWidget {
  const FriendQuestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dio = ref.read(client);
    final quests = useState<List<Map<String, dynamic>>>([]);
    final isLoading = useState<bool>(true);
    final loadFailed = useState<bool>(false);
    final selectedTab = useState<int>(0); // 0: active, 1: completed

    Future<void> loadQuests() async {
      isLoading.value = true;
      loadFailed.value = false;
      try {
        final response = await dio.get(
          ApiContract.url(ApiContract.social.friendQuests),
          queryParameters: {
            'status': selectedTab.value == 0 ? 'active' : 'completed',
            'page': 1,
            'limit': 50,
          },
        );

        final parsed = _parseStoredQuestList(response.statusCode, response.data);
        if (parsed == null) {
          quests.value = [];
          loadFailed.value = true;
        } else {
          quests.value = parsed;
          loadFailed.value = false;
        }
      } catch (_) {
        quests.value = [];
        loadFailed.value = true;
      } finally {
        isLoading.value = false;
      }
    }

    useEffect(() {
      loadQuests();
      return null;
    }, []);

    return Scaffold(
      backgroundColor: isDark ? PanAfricanColors.backgroundDark : PanAfricanColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Friend Quests'),
        backgroundColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
        foregroundColor: isDark ? PanAfricanColors.textPrimaryDark : PanAfricanColors.textPrimary,
        elevation: 0,
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, semanticLabel: 'Back'),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
      body: Column(
        children: [
          _buildTabBar(context, selectedTab, loadQuests),
          Expanded(
            child: isLoading.value
                ? const Center(child: CircularProgressIndicator(color: ModernGriotColors.primary))
                : loadFailed.value
                    ? _buildLoadError(context, loadQuests)
                    : quests.value.isEmpty
                        ? _buildEmptyState(context, isDark)
                        : RefreshIndicator(
                            onRefresh: loadQuests,
                            color: ModernGriotColors.primary,
                            child: ListView.builder(
                              padding: EdgeInsets.all(PanAfricanSpacing.md),
                              itemCount: quests.value.length,
                              itemBuilder: (context, index) {
                                return _buildQuestCard(
                                  context,
                                  quests.value[index],
                                  isDark,
                                  ref,
                                  loadQuests,
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: Semantics(
        label: 'Create Quest',
        button: true,
        child: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CreateFriendQuestScreen(),
              ),
            ).then((_) => loadQuests());
          },
          backgroundColor: ModernGriotColors.primary,
          icon: const Icon(Icons.add, semanticLabel: 'Add'),
          label: const Text('Create Quest'),
        ),
      ),
    );
  }

  Widget _buildLoadError(BuildContext context, VoidCallback onRetry) {
    final l10n = l10nOf(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(PanAfricanSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48.sp,
              color: context.panError,
            ),
            SizedBox(height: PanAfricanSpacing.md),
            Text(
              l10n.errorOccurred,
              textAlign: TextAlign.center,
              style: PanAfricanTypography.bodyLarge(context).copyWith(
                color: PanAfricanColors.textSecondary,
              ),
            ),
            SizedBox(height: PanAfricanSpacing.lg),
            OutlinedButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                onRetry();
              },
              child: Text(l10n.tryAgain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabBar(BuildContext context, ValueNotifier<int> selectedTab, VoidCallback onTabChange) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
        boxShadow: PanAfricanShadows.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTab(
              context,
              'Active',
              0,
              selectedTab.value == 0,
              () {
                selectedTab.value = 0;
                onTabChange();
              },
            ),
          ),
          Expanded(
            child: _buildTab(
              context,
              'Completed',
              1,
              selectedTab.value == 1,
              () {
                selectedTab.value = 1;
                onTabChange();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(
    BuildContext context,
    String label,
    int index,
    bool isSelected,
    VoidCallback onTap,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: label,
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        child: Container(
        padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.md),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? ModernGriotColors.primary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: PanAfricanTypography.titleMedium(context).copyWith(
            color: isSelected
                ? ModernGriotColors.primary
                : (isDark ? PanAfricanColors.textSecondaryDark : PanAfricanColors.textSecondary),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Icon(
              Icons.emoji_events_outlined,
              size: 80.sp,
              color: PanAfricanColors.textSecondary,
            ),
          ),
          SizedBox(height: PanAfricanSpacing.md),
          Text(
            'No quests yet',
            style: PanAfricanTypography.titleLarge(context).copyWith(
              color: PanAfricanColors.textSecondary,
            ),
          ),
          SizedBox(height: PanAfricanSpacing.sm),
          Text(
            'Create a quest with friends to start learning together!',
            textAlign: TextAlign.center,
            style: PanAfricanTypography.bodyMedium(context).copyWith(
              color: PanAfricanColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestCard(
    BuildContext context,
    Map<String, dynamic> quest,
    bool isDark,
    WidgetRef ref,
    VoidCallback onRefresh,
  ) {
    final questType = quest['questType'] as String? ?? '';
    final target = _storedNum(quest['target']);
    final totalProgress = _storedNum(quest['totalProgress']);
    final userProgress = _asStringKeyedMap(quest['userProgress']);
    final userCurrent = userProgress == null ? null : _storedNum(userProgress['current']);
    final status = _storedText(quest['status']);
    final expiresAt = _storedDateTime(quest['expiresAt']);
    final participants = _namedParticipants(quest['participants']);
    final rewardXP = _storedNum(quest['rewardXP']);

    final hasProgressPair = target != null && totalProgress != null;
    final progressPercent = hasProgressPair && target > 0
        ? (totalProgress / target).clamp(0.0, 1.0)
        : 0.0;
    final isCompleted = status == 'completed';
    final timeRemaining = expiresAt != null
        ? expiresAt.difference(DateTime.now())
        : const Duration(days: 0);

    final questTitle = _getQuestTypeLabel(questType);
    final progressLabel = hasProgressPair
        ? '${totalProgress.toInt()} of ${target.toInt()}'
        : null;
    final participantsLabel = participants.isEmpty
        ? 'No participants'
        : '${participants.length} participant${participants.length == 1 ? '' : 's'}';
    final cardLabel = progressLabel == null
        ? '$questTitle. $participantsLabel.${isCompleted ? ' Completed.' : ''}'
        : '$questTitle. Progress: $progressLabel. $participantsLabel.${isCompleted ? ' Completed.' : ''}';

    return Semantics(
      label: cardLabel,
      child: Container(
      margin: EdgeInsets.only(bottom: PanAfricanSpacing.md),
      decoration: BoxDecoration(
        color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
        borderRadius: PanAfricanRadius.lgBR,
        boxShadow: PanAfricanShadows.sm,
        border: isCompleted
            ? Border.all(color: context.panSuccess, width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(PanAfricanSpacing.sm),
                      decoration: BoxDecoration(
                        color: ModernGriotColors.primary.withValues(alpha: 0.1),
                        borderRadius: PanAfricanRadius.mdBR,
                      ),
                      child: Icon(
                        _getQuestTypeIcon(questType),
                        color: ModernGriotColors.primary,
                        size: 24.sp,
                        semanticLabel: questTitle,
                      ),
                    ),
                    SizedBox(width: PanAfricanSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getQuestTypeLabel(questType),
                            style: PanAfricanTypography.titleMedium(context).copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (target != null)
                            Text(
                              'Target: $target',
                              style: PanAfricanTypography.bodySmall(context).copyWith(
                                color: PanAfricanColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (isCompleted)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: PanAfricanSpacing.sm,
                          vertical: PanAfricanSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: context.panSuccess,
                          borderRadius: PanAfricanRadius.roundBR,
                        ),
                        child: Text(
                          'Completed',
                          style: PanAfricanTypography.labelSmall(context).copyWith(
                            color: Theme.of(context).colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    Semantics(
                      label: 'Share quest',
                      button: true,
                      child: IconButton(
                        icon: const Icon(Icons.share, semanticLabel: 'Share'),
                        onPressed: () {
                          final questId = quest['id'] as String? ?? '';
                          final link = DeepLinkService.questLink(questId);
                          Share.share('Join my friend quest on LingAfriq! $link');
                        },
                      ),
                    ),
                  ],
                ),
                if (hasProgressPair) ...[
                  SizedBox(height: PanAfricanSpacing.md),
                  Semantics(
                    label: 'Progress: $progressLabel',
                    value: '${(progressPercent * 100).round()}%',
                    child: LinearProgressIndicator(
                      value: progressPercent,
                      backgroundColor: isDark ? PanAfricanColors.surfaceContainerDark : PanAfricanColors.surfaceContainerLight,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        isCompleted ? context.panSuccess : ModernGriotColors.primary,
                      ),
                      minHeight: 8.h,
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${totalProgress.toInt()} / ${target.toInt()}',
                        style: PanAfricanTypography.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (!isCompleted && expiresAt != null)
                        Text(
                          _formatTimeRemaining(timeRemaining),
                          style: PanAfricanTypography.bodySmall(context).copyWith(
                            color: PanAfricanColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ] else if (!isCompleted && expiresAt != null) ...[
                  SizedBox(height: PanAfricanSpacing.sm),
                  Text(
                    _formatTimeRemaining(timeRemaining),
                    style: PanAfricanTypography.bodySmall(context).copyWith(
                      color: PanAfricanColors.textSecondary,
                    ),
                  ),
                ],
                SizedBox(height: PanAfricanSpacing.md),
                Row(
                  children: [
                    Text(
                      'Participants: ',
                      style: PanAfricanTypography.bodySmall(context).copyWith(
                        color: PanAfricanColors.textSecondary,
                      ),
                    ),
                    ...participants.take(3).map((p) {
                      final display = p.display;
                      return Padding(
                        padding: EdgeInsets.only(right: PanAfricanSpacing.xs),
                        child: CircleAvatar(
                          radius: 12.w,
                          backgroundColor: ModernGriotColors.primary,
                          child: Text(
                            display[0].toUpperCase(),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    }),
                    if (participants.length > 3)
                      Text(
                        ' +${participants.length - 3}',
                        style: PanAfricanTypography.bodySmall(context).copyWith(
                          color: PanAfricanColors.textSecondary,
                        ),
                      ),
                  ],
                ),
                if (userCurrent != null && target != null) ...[
                  SizedBox(height: PanAfricanSpacing.sm),
                  Text(
                    'Your progress: $userCurrent / $target',
                    style: PanAfricanTypography.bodySmall(context).copyWith(
                      color: ModernGriotColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
                if (isCompleted && rewardXP != null) ...[
                  SizedBox(height: PanAfricanSpacing.sm),
                  Container(
                    padding: EdgeInsets.all(PanAfricanSpacing.sm),
                    decoration: BoxDecoration(
                      color: context.panSuccess.withValues(alpha: 0.1),
                      borderRadius: PanAfricanRadius.mdBR,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.stars, color: context.panSuccess, size: 20.sp),
                        SizedBox(width: PanAfricanSpacing.sm),
                        Text(
                          'Reward: +$rewardXP XP',
                          style: PanAfricanTypography.bodyMedium(context).copyWith(
                            color: context.panSuccess,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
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

  IconData _getQuestTypeIcon(String questType) {
    switch (questType) {
      case 'complete_lessons':
        return Icons.school;
      case 'earn_xp':
        return Icons.stars;
      case 'practice_days':
        return Icons.calendar_today;
      case 'vocabulary_review':
        return Icons.book;
      default:
        return Icons.emoji_events;
    }
  }

  String _getQuestTypeLabel(String questType) {
    switch (questType) {
      case 'complete_lessons':
        return 'Complete Lessons Together';
      case 'earn_xp':
        return 'Earn XP Together';
      case 'practice_days':
        return 'Practice Daily Together';
      case 'vocabulary_review':
        return 'Review Vocabulary Together';
      default:
        return 'Friend Quest';
    }
  }

  String _formatTimeRemaining(Duration duration) {
    if (duration.isNegative) return 'Expired';
    if (duration.inDays > 0) return '${duration.inDays}d remaining';
    if (duration.inHours > 0) return '${duration.inHours}h remaining';
    return '${duration.inMinutes}m remaining';
  }
}

class _NamedParticipant {
  const _NamedParticipant({required this.display});

  final String display;
}

String? _storedText(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  if (text.isEmpty) return null;
  return text;
}

num? _storedNum(dynamic value) {
  if (value is num) return value;
  if (value is String) return num.tryParse(value.trim());
  return null;
}

DateTime? _storedDateTime(dynamic value) {
  final text = _storedText(value);
  if (text == null) return null;
  return DateTime.tryParse(text);
}

Map<String, dynamic>? _asStringKeyedMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((key, val) => MapEntry(key.toString(), val));
  }
  return null;
}

String? _storedPersonDisplay(Map<dynamic, dynamic> person) {
  final name = _storedText(person['name']);
  if (name != null) return name;

  final first = _storedText(person['first_name'] ?? person['firstName']);
  final last = _storedText(person['last_name'] ?? person['lastName']);
  if (first != null || last != null) {
    return <String>[
      if (first != null) first,
      if (last != null) last,
    ].join(' ');
  }

  final username = _storedText(person['username']);
  if (username != null) return username;
  return _storedText(person['id'] ?? person['_id']);
}

List<_NamedParticipant> _namedParticipants(dynamic raw) {
  if (raw is! List) return const <_NamedParticipant>[];
  final out = <_NamedParticipant>[];
  for (final item in raw) {
    final person = _asStringKeyedMap(item);
    if (person == null) continue;
    final display = _storedPersonDisplay(person);
    if (display == null) continue;
    out.add(_NamedParticipant(display: display));
  }
  return out;
}

/// Returns stored quests, an empty list for a stored empty payload, or null
/// when the response is unsuccessful, non-2xx, or malformed.
List<Map<String, dynamic>>? _parseStoredQuestList(int? statusCode, dynamic data) {
  if (statusCode != 200) return null;
  final payload = _asStringKeyedMap(data);
  if (payload == null) return null;
  if (payload['success'] != true) return null;
  final rawQuests = payload['quests'];
  if (rawQuests is! List) return null;

  final quests = <Map<String, dynamic>>[];
  for (final item in rawQuests) {
    final quest = _asStringKeyedMap(item);
    if (quest != null) quests.add(quest);
  }
  return quests;
}
