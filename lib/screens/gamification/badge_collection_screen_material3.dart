import 'package:lingafriq/widgets/gamification/collectible_emblem.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:lingafriq/models/badge_model.dart';
import 'package:lingafriq/providers/gamification_provider.dart';
import 'package:lingafriq/providers/gamification_state.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/utils/performance_utils.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Beautiful Material 3 Badge Collection Screen
class BadgeCollectionScreenMaterial3 extends HookConsumerWidget {
  const BadgeCollectionScreenMaterial3({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = useState<String?>(null);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fetching = useState<bool?>(null);
    final gamificationPayload = useState<Map<String, dynamic>?>(null);

    // Watch gamification state for reactive updates when badges are unlocked
    final GamificationState gamificationState = ref.watch(gamificationProvider);
    final gamificationNotifier = ref.read(gamificationProvider.notifier);

    Future<void> load() async {
      fetching.value = true;
      try {
        gamificationPayload.value = await _loadStoredGamificationPayload();
        await gamificationNotifier.refreshGamification();
        gamificationPayload.value = await _loadStoredGamificationPayload();
      } catch (_) {
        // Fall through to Retry when nothing stored is available.
      }
      if (context.mounted) fetching.value = false;
    }

    useEffect(() {
      Future.microtask(load);
      return null;
    }, const []);

    final allBadgeMaps = useMemoized(
      () => BadgeDefinitions.getAllBadges().map((b) => b.toJson()).toList(),
    );
    final unlockedBadgeIds = _honestUnlockedBadgeIds(
      payload: gamificationPayload.value,
      modelIds: gamificationNotifier.gamification.unlockedBadges,
    ).toSet();
    final bool hasStoredUnlocks = unlockedBadgeIds.isNotEmpty;
    final bool loadFailed = fetching.value == false &&
        _gamificationLoadFailed(gamificationState) &&
        !hasStoredUnlocks &&
        gamificationPayload.value == null;

    final categories = ['All', 'Learning', 'Streak', 'Community', 'Achievement'];

    if (loadFailed) {
      return Scaffold(
        appBar: AppBar(
          title: Text(
            'Badge Collection',
            style: PanAfricanTypography.headlineMedium(context),
          ),
        ),
        body: Center(
          child: FilledButton(
            onPressed: load,
            child: const Text('Retry'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Badge Collection',
          style: PanAfricanTypography.headlineMedium(context),
        ),
        leading: Semantics(
          label: 'Back',
          button: true,
          child: IconButton(
            icon: const Icon(Icons.arrow_back, semanticLabel: 'Back'),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pop(context);
            },
          ),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: PanAfricanSpacing.md),
            padding: EdgeInsets.symmetric(
              horizontal: PanAfricanSpacing.sm,
              vertical: PanAfricanSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: context.panSecondary.withValues(alpha: 0.2),
              borderRadius: PanAfricanRadius.roundBR,
            ),
            child: Center(
              child: Text(
                '${unlockedBadgeIds.length}/${allBadgeMaps.length}',
                style: PanAfricanTypography.titleMedium(context, color: context.panSecondary),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Filters
          Container(
            padding: EdgeInsets.symmetric(vertical: PanAfricanSpacing.sm),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.md),
              child: Row(
                children: [
                  ...categories.map((category) {
                    final isSelected = selectedCategory.value == category ||
                        (category == 'All' && selectedCategory.value == null);
                    return Padding(
                      padding: EdgeInsets.only(right: PanAfricanSpacing.xs),
                      child: Semantics(
                        label: 'Filter by $category',
                        button: true,
                        child: FilterChip(
                          label: Text(
                            category,
                            style: PanAfricanTypography.labelMedium(context),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            HapticFeedback.lightImpact();
                            selectedCategory.value = selected && category != 'All' ? category : null;
                          },
                          selectedColor: ModernGriotColors.primaryContainer,
                          checkmarkColor: ModernGriotColors.primary,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // Badge Grid
          Expanded(
            child: allBadgeMaps.isEmpty
                ? Center(
                    child: Padding(
                      padding: EdgeInsets.all(PanAfricanSpacing.lg),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ExcludeSemantics(
                            child: Container(
                              width: 80.w,
                              height: 80.w,
                              decoration: BoxDecoration(
                                color: context.panSecondary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.workspace_premium_outlined,
                                size: 48.sp,
                                color: context.panSecondary,
                              ),
                            ),
                          ),
                          SizedBox(height: PanAfricanSpacing.md),
                          Text(
                            'No badges yet',
                            style: PanAfricanTypography.titleMedium(context),
                          ),
                          SizedBox(height: PanAfricanSpacing.xs),
                          Text(
                            'Complete lessons and challenges to earn badges!',
                            style: PanAfricanTypography.bodySmall(context),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : OptimizedListView.builder(
                    padding: EdgeInsets.all(PanAfricanSpacing.md),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: PanAfricanSpacing.md,
                      mainAxisSpacing: PanAfricanSpacing.md,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: allBadgeMaps.length,
                    itemBuilder: (context, index) {
                      final badge = allBadgeMaps[index];
                      final isUnlocked = unlockedBadgeIds.contains(badge['id']);

                      return _BadgeCard(
                        badge: badge,
                        isUnlocked: isUnlocked,
                        isDark: isDark,
                      )
                          .animate(delay: (index * 50).ms)
                          .fadeIn(duration: 300.ms)
                          .scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1));
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final Map<String, dynamic> badge;
  final bool isUnlocked;
  final bool isDark;

  const _BadgeCard({
    required this.badge,
    required this.isUnlocked,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final rarity = badge['rarity'] ?? 'common';
    final color = _getRarityColor(context, rarity);
    final colorScheme = Theme.of(context).colorScheme;

    final badgeName = badge['name'] ?? 'Badge';
    final statusLabel = isUnlocked ? 'unlocked' : 'locked';
    return Semantics(
      label: '$badgeName, $statusLabel',
      button: true,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.lightImpact();
          // Show badge details
        },
        child: Container(
        decoration: BoxDecoration(
          color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
          borderRadius: PanAfricanRadius.lgBR,
          border: Border.all(
            color: isUnlocked
                ? color
                : (isDark ? PanAfricanColors.borderDark : PanAfricanColors.borderLight),
            width: isUnlocked ? 2 : 1,
          ),
          boxShadow: isUnlocked ? PanAfricanShadows.md : PanAfricanShadows.sm,
        ),
        child: Stack(
          children: [
            // Glow effect for legendary badges (decorative)
            if (isUnlocked && rarity.toLowerCase() == 'legendary')
              Positioned.fill(
                child: ExcludeSemantics(
                  child: Container(
                  decoration: BoxDecoration(
                    borderRadius: PanAfricanRadius.lgBR,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        context.panSecondary.withValues(alpha: 0.15),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                ),
              ),
            Padding(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Badge icon
                  Container(
                    width: 64.w,
                    height: 64.w,
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? color.withValues(alpha: 0.15)
                          : (isDark
                              ? PanAfricanColors.surfaceContainerHighDark
                              : PanAfricanColors.surfaceContainerHighLight),
                      shape: BoxShape.circle,
                      boxShadow: isUnlocked ? PanAfricanShadows.glow(color) : null,
                    ),
                    child: Center(
                      child: ExcludeSemantics(
                        child: CollectibleBadgeIcon(
                          id: badge['id']?.toString() ?? '',
                          catalog: 'badge',
                          size: 56.w,
                          locked: !isUnlocked,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  // Badge name
                  Text(
                    badge['name'] ?? 'Badge',
                    style: PanAfricanTypography.titleSmall(
                      context,
                      color: isUnlocked ? null : PanAfricanColors.neutralMedium,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: PanAfricanSpacing.xs),
                  // Rarity chip
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: PanAfricanSpacing.xs,
                      vertical: PanAfricanSpacing.xxxs,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.2),
                      borderRadius: PanAfricanRadius.roundBR,
                    ),
                    child: Text(
                      rarity.toUpperCase(),
                      style: PanAfricanTypography.labelSmall(context, color: color),
                    ),
                  ),
                ],
              ),
            ),
            // Lock overlay
            if (!isUnlocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: (isDark ? Theme.of(context).colorScheme.scrim : colorScheme.surface).withValues(alpha: 0.6),
                    borderRadius: PanAfricanRadius.lgBR,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.lock_rounded,
                      color: PanAfricanColors.neutralMedium,
                      size: 28.sp,
                      semanticLabel: 'Locked',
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

  Color _getRarityColor(BuildContext context, String rarity) {
    switch (rarity.toLowerCase()) {
      case 'legendary':
        return context.panSecondary;
      case 'epic':
        return PanAfricanColors.ankaraPurple;
      case 'rare':
        return PanAfricanColors.kenteBlue;
      case 'uncommon':
        return ModernGriotColors.primary;
      default:
        return PanAfricanColors.neutralMedium;
    }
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

bool _payloadContainsAnyKey(Map<String, dynamic>? payload, List<String> keys) {
  if (payload == null) return false;
  for (final String key in keys) {
    if (payload.containsKey(key) && payload[key] != null) return true;
  }
  return false;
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

