import 'package:lingafriq/widgets/gamification/collectible_emblem.dart';
import 'dart:convert';

import 'package:flutter/material.dart' hide Badge;
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../utils/performance_utils.dart';
import '../../providers/gamification_provider.dart';
import '../../providers/gamification_state.dart';
import '../../models/badge_model.dart';
import '../../widgets/empty_state_widget.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';

/// Screen displaying all badges with unlock status
class BadgeCollectionScreen extends ConsumerStatefulWidget {
  const BadgeCollectionScreen({super.key});

  @override
  ConsumerState<BadgeCollectionScreen> createState() => _BadgeCollectionScreenState();
}

class _BadgeCollectionScreenState extends ConsumerState<BadgeCollectionScreen> {
  BadgeCategory? _selectedCategory;
  BadgeRarity? _selectedRarity;
  bool? _fetching;
  Map<String, dynamic>? _gamificationPayload;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() => _fetching = true);
    try {
      _gamificationPayload = await _loadStoredGamificationPayload();
      await ref.read(gamificationProvider.notifier).refreshGamification();
      _gamificationPayload = await _loadStoredGamificationPayload();
    } catch (_) {
      // Fall through to Retry when nothing stored is available.
    }
    if (mounted) setState(() => _fetching = false);
  }

  @override
  Widget build(BuildContext context) {
    final GamificationState gamificationState = ref.watch(gamificationProvider);
    final gamification = ref.read(gamificationProvider.notifier);
    final allBadges = gamification.allBadges;
    final unlockedIds = _honestUnlockedBadgeIds(
      payload: _gamificationPayload,
      modelIds: gamification.gamification.unlockedBadges,
    ).toSet();
    final unlockedBadges =
        allBadges.where((Badge badge) => unlockedIds.contains(badge.id)).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool loadFailed = _fetching == false &&
        _gamificationLoadFailed(gamificationState) &&
        unlockedBadges.isEmpty &&
        _gamificationPayload == null;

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
            onPressed: _load,
            child: const Text('Retry'),
          ),
        ),
      );
    }

    // Filter badges
    var filteredBadges = allBadges;
    if (_selectedCategory != null) {
      filteredBadges = filteredBadges.where((b) => b.category == _selectedCategory).toList();
    }
    if (_selectedRarity != null) {
      filteredBadges = filteredBadges.where((b) => b.rarity == _selectedRarity).toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Badge Collection',
          style: PanAfricanTypography.headlineMedium(context),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
          },
        ),
        actions: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: PanAfricanSpacing.sm,
              vertical: PanAfricanSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: context.panSecondary.withValues(alpha: 0.2),
              borderRadius: PanAfricanRadius.roundBR,
            ),
            child: Text(
              '${unlockedBadges.length}/${allBadges.length}',
              style: PanAfricanTypography.titleMedium(context, color: context.panSecondary),
            ),
          ),
          SizedBox(width: PanAfricanSpacing.md),
        ],
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.all(PanAfricanSpacing.md),
            child: Row(
              children: [
                _buildFilterChip(
                  context,
                  label: 'All',
                  selected: _selectedCategory == null && _selectedRarity == null,
                  onSelected: () {
                    HapticFeedback.lightImpact();
                    setState(() {
                      _selectedCategory = null;
                      _selectedRarity = null;
                    });
                  },
                ),
                SizedBox(width: PanAfricanSpacing.xs),
                ...BadgeCategory.values.map((category) => Padding(
                      padding: EdgeInsets.only(right: PanAfricanSpacing.xs),
                      child: _buildFilterChip(
                        context,
                        label: category.name.toUpperCase(),
                        selected: _selectedCategory == category,
                        onSelected: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _selectedCategory = category;
                            _selectedRarity = null;
                          });
                        },
                      ),
                    )),
                SizedBox(width: PanAfricanSpacing.xs),
                ...BadgeRarity.values.map((rarity) => Padding(
                      padding: EdgeInsets.only(right: PanAfricanSpacing.xs),
                      child: _buildFilterChip(
                        context,
                        label: rarity.name.toUpperCase(),
                        selected: _selectedRarity == rarity,
                        onSelected: () {
                          HapticFeedback.lightImpact();
                          setState(() {
                            _selectedRarity = rarity;
                            _selectedCategory = null;
                          });
                        },
                      ),
                    )),
              ],
            ),
          ),
          // Badge grid
          Expanded(
            child: filteredBadges.isEmpty
                ? const AppEmptyState(
                    icon: Icons.emoji_events_rounded,
                    title: 'No badges yet',
                    subtitle: 'Complete lessons and challenges to earn badges',
                  )
                : OptimizedListView.builder(
              padding: EdgeInsets.all(PanAfricanSpacing.md),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: PanAfricanSpacing.md,
                mainAxisSpacing: PanAfricanSpacing.md,
                childAspectRatio: 0.85,
              ),
              itemCount: filteredBadges.length,
              itemBuilder: (context, index) {
                final badge = filteredBadges[index];
                final isUnlocked = unlockedIds.contains(badge.id);
                return _BadgeCard(
                  badge: badge,
                  isUnlocked: isUnlocked,
                  isDark: isDark,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return FilterChip(
      label: Text(
        label,
        style: PanAfricanTypography.labelMedium(context),
      ),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: ModernGriotColors.primaryContainer,
      checkmarkColor: ModernGriotColors.primary,
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final Badge badge;
  final bool isUnlocked;
  final bool isDark;

  const _BadgeCard({
    required this.badge,
    required this.isUnlocked,
    required this.isDark,
  });

  Color _getRarityColor(BuildContext context, BadgeRarity rarity) {
    switch (rarity) {
      case BadgeRarity.common:
        return PanAfricanColors.neutralMedium;
      case BadgeRarity.uncommon:
        return ModernGriotColors.primary;
      case BadgeRarity.rare:
        return PanAfricanColors.kenteBlue;
      case BadgeRarity.epic:
        return PanAfricanColors.ankaraPurple;
      case BadgeRarity.legendary:
        return context.panSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final rarityColor = _getRarityColor(context, badge.rarity);
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        // Show badge details
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? PanAfricanColors.cardDark : PanAfricanColors.cardLight,
          borderRadius: PanAfricanRadius.lgBR,
          border: Border.all(
            color: isUnlocked ? rarityColor : (isDark ? PanAfricanColors.borderDark : PanAfricanColors.borderLight),
            width: isUnlocked ? 2 : 1,
          ),
          boxShadow: isUnlocked ? PanAfricanShadows.md : PanAfricanShadows.sm,
        ),
        child: Stack(
          children: [
            if (isUnlocked && badge.rarity == BadgeRarity.legendary)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: PanAfricanRadius.lgBR,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        context.panSecondary.withValues(alpha: 0.1),
                        Colors.transparent,
                      ],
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
                          ? rarityColor.withValues(alpha: 0.15)
                          : (isDark ? PanAfricanColors.surfaceContainerHighDark : PanAfricanColors.surfaceContainerHighLight),
                      shape: BoxShape.circle,
                      boxShadow: isUnlocked ? PanAfricanShadows.glow(rarityColor) : null,
                    ),
                    child: Center(
                      child: CollectibleBadgeIcon(
                        id: badge.id,
                        catalog: 'badge',
                        size: 56.w,
                        locked: !isUnlocked,
                      ),
                    ),
                  ),
                  SizedBox(height: PanAfricanSpacing.sm),
                  // Badge name
                  Text(
                    badge.name,
                    style: PanAfricanTypography.titleSmall(
                      context,
                      color: isUnlocked ? null : PanAfricanColors.neutralMedium,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: PanAfricanSpacing.xs),
                  // Rarity indicator
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: PanAfricanSpacing.xs,
                      vertical: PanAfricanSpacing.xxxs,
                    ),
                    decoration: BoxDecoration(
                      color: rarityColor.withValues(alpha: 0.2),
                      borderRadius: PanAfricanRadius.roundBR,
                    ),
                    child: Text(
                      badge.rarity.name.toUpperCase(),
                      style: PanAfricanTypography.labelSmall(context, color: rarityColor),
                    ),
                  ),
                ],
              ),
            ),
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
                    ),
                  ),
                ),
              ),
          ],
        ),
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

