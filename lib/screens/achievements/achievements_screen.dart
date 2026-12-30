import 'package:lingafriq/widgets/gamification/collectible_emblem.dart';
import 'dart:convert';

import 'package:flutter/material.dart' hide Badge;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/achievement_model.dart';
import '../../models/badge_model.dart';
import '../../models/user_gamification_model.dart';
import '../../providers/achievements_provider.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/gamification_state.dart';
import '../../utils/modern_griot_design_system.dart';
import '../../widgets/griot/griot_widgets.dart';
import 'package:lingafriq/design/tokens.g.dart';

const String _defaultLevelTitle = 'Stranger at the Village Gate';

class AchievementsScreen extends HookConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GamificationState gamificationState = ref.watch(gamificationProvider);
    ref.watch(achievementsProvider);
    final GamificationProvider gamificationNotifier =
        ref.read(gamificationProvider.notifier);
    final AchievementsProvider achievementsNotifier =
        ref.read(achievementsProvider.notifier);
    final UserGamificationModel gamification = gamificationNotifier.gamification;

    final ValueNotifier<bool?> fetching = useState<bool?>(null);
    final ValueNotifier<Map<String, dynamic>?> gamificationPayload =
        useState<Map<String, dynamic>?>(null);
    final ValueNotifier<int?> storedAchievementXp = useState<int?>(null);
    final ValueNotifier<List<Achievement>> storedUnlockedAchievements =
        useState<List<Achievement>>(const <Achievement>[]);

    Future<void> load() async {
      fetching.value = true;
      try {
        gamificationPayload.value = await _loadStoredGamificationPayload();
        storedAchievementXp.value = await _loadStoredAchievementXp();
        storedUnlockedAchievements.value =
            await _loadStoredUnlockedAchievements();
        await gamificationNotifier.refreshGamification();
        gamificationPayload.value = await _loadStoredGamificationPayload();
        storedAchievementXp.value = await _loadStoredAchievementXp();
        storedUnlockedAchievements.value =
            await _loadStoredUnlockedAchievements();
      } catch (_) {
        // Fall through to Retry when nothing stored is available.
      }
      if (context.mounted) fetching.value = false;
    }

    useEffect(() {
      Future.microtask(load);
      return null;
    }, const []);

    final int? storedXp = _honestXp(
      payload: gamificationPayload.value,
      modelXp: gamification.xp,
      modelTotalXp: gamification.totalXP,
      achievementXp: storedAchievementXp.value ??
          (achievementsNotifier.totalXP != 0
              ? achievementsNotifier.totalXP
              : null),
    );
    final int? storedLevel = _honestLevel(
      payload: gamificationPayload.value,
      modelLevel: gamification.level,
    );
    final String? storedRankTitle = _honestRankTitle(
      payload: gamificationPayload.value,
      modelTitle: gamification.levelTitle,
    );
    final List<String> storedUnlockedBadgeIds = _honestUnlockedBadgeIds(
      payload: gamificationPayload.value,
      modelIds: gamification.unlockedBadges,
    );
    final List<Badge> storedUnlockedBadges = BadgeDefinitions.getAllBadges()
        .where((Badge badge) => storedUnlockedBadgeIds.contains(badge.id))
        .toList();
    final List<Achievement> unlockedAchievements = _mergeUnlockedAchievements(
      storedUnlockedAchievements.value,
      achievementsNotifier.unlockedAchievements,
    );

    final bool hasStoredAwards = storedXp != null ||
        storedLevel != null ||
        storedRankTitle != null ||
        storedUnlockedBadges.isNotEmpty ||
        unlockedAchievements.isNotEmpty;
    final bool loadFailed = fetching.value == false &&
        _gamificationLoadFailed(gamificationState) &&
        !hasStoredAwards;

    return GriotScaffold(
      body: SafeArea(
        child: loadFailed
            ? _AchievementsRetry(onRetry: load)
            : ListView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                children: [
                  _buildHeader(context),
                  if (storedXp != null) ...[
                    SizedBox(height: 24.h),
                    _TotalHonorCard(xp: storedXp),
                  ],
                  if (storedLevel != null || storedRankTitle != null) ...[
                    SizedBox(height: 20.h),
                    _RankCard(
                      level: storedLevel,
                      title: storedRankTitle,
                      xp: storedXp,
                    ),
                  ],
                  if (storedUnlockedBadges.isNotEmpty ||
                      unlockedAchievements.isNotEmpty) ...[
                    SizedBox(height: 24.h),
                    _StoredAwardsSection(
                      badges: storedUnlockedBadges,
                      achievements: unlockedAchievements,
                    ),
                  ],
                  SizedBox(height: 32.h),
                ],
              ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => Navigator.maybePop(context),
          child: Container(
            width: 40.r,
            height: 40.r,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.arrow_back_rounded, size: 20.sp),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            'Achievements',
            style: ModernGriotTypography.headlineSmall(),
          ),
        ),
      ],
    );
  }
}

class _AchievementsRetry extends StatelessWidget {
  const _AchievementsRetry({required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Achievements',
              style: ModernGriotTypography.headlineSmall(),
            ),
            SizedBox(height: 16.h),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalHonorCard extends StatelessWidget {
  const _TotalHonorCard({required this.xp});

  final int xp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        gradient: ModernGriotGradients.signatureGradient,
        borderRadius: ModernGriotRadius.borderXl,
        boxShadow: ModernGriotShadows.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Honor',
            style: ModernGriotTypography.labelLarge(
              color: ModernGriotColors.onPrimary.withAlpha(180),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '$xp XP',
            style: ModernGriotTypography.displaySmall(
              color: ModernGriotColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RankCard extends StatelessWidget {
  const _RankCard({
    required this.level,
    required this.title,
    required this.xp,
  });

  final int? level;
  final String? title;
  final int? xp;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final double? progress = _rankProgress(xp: xp, level: level);
    return GriotCard(
      child: Row(
        children: [
          Container(
            width: 56.r,
            height: 56.r,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [LingAfriqTokens.hexFFFCD116, LingAfriqTokens.hexFFFF9800],
              ),
              borderRadius: ModernGriotRadius.borderLg,
            ),
            child: Icon(
              Icons.shield_rounded,
              size: 28.sp,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (title != null)
                      Flexible(
                        child: Text(
                          title!,
                          style: ModernGriotTypography.titleLarge(),
                        ),
                      ),
                    if (title != null && level != null) SizedBox(width: 8.w),
                    if (level != null)
                      GriotBadgePill(
                        label: 'Rank $level',
                        color: cs.secondaryContainer,
                        textColor: cs.onSecondaryContainer,
                      ),
                  ],
                ),
                if (progress != null) ...[
                  SizedBox(height: 8.h),
                  GriotProgressBar(
                    value: progress,
                    height: 8,
                    showGlowTip: true,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoredAwardsSection extends StatelessWidget {
  const _StoredAwardsSection({
    required this.badges,
    required this.achievements,
  });

  final List<Badge> badges;
  final List<Achievement> achievements;

  @override
  Widget build(BuildContext context) {
    final List<_AwardCellData> awards = <_AwardCellData>[
      ...badges.map(
        (Badge badge) =>
            _AwardCellData(label: badge.name, iconText: badge.icon, id: badge.id, catalog: 'badge'),
      ),
      ...achievements.map(
        (Achievement achievement) => _AwardCellData(
          label: achievement.name,
          iconText: achievement.icon,
          id: achievement.id,
          catalog: 'achievement',
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Achievements', style: ModernGriotTypography.titleLarge()),
        SizedBox(height: 12.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
          ),
          itemCount: awards.length,
          itemBuilder: (BuildContext context, int index) {
            return _AwardCell(award: awards[index]);
          },
        ),
      ],
    );
  }
}

class _AwardCellData {
  const _AwardCellData({
    required this.label,
    required this.iconText,
    this.id = '',
    this.catalog,
  });

  final String label;
  final String iconText;
  final String id;
  final String? catalog;
}

class _AwardCell extends StatelessWidget {
  const _AwardCell({required this.award});

  final _AwardCellData award;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: ModernGriotRadius.borderXl,
        boxShadow: ModernGriotShadows.sm,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CollectibleBadgeIcon(id: award.id, catalog: award.catalog, size: 44),
          SizedBox(height: 4.h),
          Text(
            award.label,
            style: TextStyle(
              fontSize: 9.sp,
              fontWeight: FontWeight.w600,
              color: cs.onSurface,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

bool _gamificationLoadFailed(GamificationState state) {
  return state.hasError ||
      (state.serverBalanceError != null &&
          state.serverBalanceError!.trim().isNotEmpty);
}

Map<String, dynamic>? _decodeStoredJsonMap(String? raw) {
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

Future<Map<String, dynamic>?> _loadStoredGamificationPayload() async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return _decodeStoredJsonMap(prefs.getString('user_gamification'));
  } catch (_) {
    return null;
  }
}

Future<int?> _loadStoredAchievementXp() async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('total_xp')) return null;
    return prefs.getInt('total_xp');
  } catch (_) {
    return null;
  }
}

Future<List<Achievement>> _loadStoredUnlockedAchievements() async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String> raw = prefs.getStringList('achievements') ?? <String>[];
    return raw
        .map((String json) {
          try {
            return Achievement.fromJson(json);
          } catch (_) {
            return null;
          }
        })
        .whereType<Achievement>()
        .where((Achievement achievement) => achievement.isUnlocked)
        .toList();
  } catch (_) {
    return const <Achievement>[];
  }
}

bool _payloadContainsAnyKey(Map<String, dynamic>? payload, List<String> keys) {
  if (payload == null) return false;
  for (final String key in keys) {
    if (payload.containsKey(key) && payload[key] != null) return true;
  }
  return false;
}

int? _storedIntFromPayload(Map<String, dynamic>? payload, List<String> keys) {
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

int? _honestXp({
  required Map<String, dynamic>? payload,
  required int modelXp,
  required int modelTotalXp,
  required int? achievementXp,
}) {
  if (payload != null) {
    return _storedIntFromPayload(
      payload,
      const <String>['xp', 'totalXP', 'total_xp'],
    );
  }
  if (achievementXp != null) return achievementXp;
  if (modelXp != 0) return modelXp;
  if (modelTotalXp != 0) return modelTotalXp;
  return null;
}

int? _honestLevel({
  required Map<String, dynamic>? payload,
  required int modelLevel,
}) {
  if (payload != null) {
    return _storedIntFromPayload(payload, const <String>['level']);
  }
  if (modelLevel != 1) return modelLevel;
  return null;
}

String? _honestRankTitle({
  required Map<String, dynamic>? payload,
  required String modelTitle,
}) {
  if (payload != null && payload.containsKey('levelTitle')) {
    final String title = payload['levelTitle']?.toString().trim() ?? '';
    if (title.isEmpty) return null;
    return title;
  }
  final String trimmed = modelTitle.trim();
  if (trimmed.isEmpty || trimmed == _defaultLevelTitle) return null;
  return trimmed;
}

List<String> _honestUnlockedBadgeIds({
  required Map<String, dynamic>? payload,
  required List<String> modelIds,
}) {
  if (payload != null &&
      _payloadContainsAnyKey(
        payload,
        const <String>['unlockedBadges', 'unlocked_badges'],
      )) {
    final dynamic raw =
        payload['unlockedBadges'] ?? payload['unlocked_badges'] ?? <dynamic>[];
    if (raw is List) {
      return raw
          .map((dynamic id) => id?.toString() ?? '')
          .where((String id) => id.isNotEmpty)
          .toList();
    }
  }
  return modelIds.where((String id) => id.trim().isNotEmpty).toList();
}

List<Achievement> _mergeUnlockedAchievements(
  List<Achievement> stored,
  List<Achievement> live,
) {
  final Map<String, Achievement> byId = <String, Achievement>{};
  for (final Achievement achievement in stored) {
    if (achievement.isUnlocked) byId[achievement.id] = achievement;
  }
  for (final Achievement achievement in live) {
    if (achievement.isUnlocked) byId[achievement.id] = achievement;
  }
  return byId.values.toList();
}

double? _rankProgress({required int? xp, required int? level}) {
  if (xp == null || level == null || level < 1) return null;
  final int currentFloor = LevelTitles.getXPForLevel(level);
  final int nextFloor = LevelTitles.getXPForLevel(level + 1);
  final int span = nextFloor - currentFloor;
  if (span <= 0) return null;
  final double raw = (xp - currentFloor) / span;
  if (raw.isNaN) return null;
  return raw.clamp(0.0, 1.0);
}
