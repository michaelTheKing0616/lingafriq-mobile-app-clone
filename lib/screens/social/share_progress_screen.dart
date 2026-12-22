import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/models/badge_model.dart';
import 'package:lingafriq/services/share_progress_gallery_save.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Captures the progress card as PNG bytes.
///
/// Throws [StateError] when the card is not laid out or PNG encoding fails.
Future<Uint8List> captureShareProgressPng(GlobalKey boundaryKey) async {
  final renderObject = boundaryKey.currentContext?.findRenderObject();
  if (renderObject is! RenderRepaintBoundary) {
    throw StateError('Progress card is not ready to capture.');
  }
  final image = await renderObject.toImage(pixelRatio: 3.0);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  if (byteData == null) {
    throw StateError('Could not encode the progress image.');
  }
  return byteData.buffer.asUint8List();
}

/// Stored values for one Share Progress card.
///
/// Missing fields stay null. Callers must not invent replacements.
class ShareProgressCardData {
  const ShareProgressCardData({
    required this.cardType,
    this.streakDays,
    this.lessons,
    this.xpEarned,
    this.wordsLearned,
    this.achievementName,
    this.achievementDetail,
  });

  final String cardType;
  final int? streakDays;
  final int? lessons;
  final int? xpEarned;
  final int? wordsLearned;
  final String? achievementName;
  final String? achievementDetail;

  /// Whether this card has enough stored data to render a shareable card.
  bool get hasStoredValues {
    switch (cardType) {
      case 'daily_streak':
        return streakDays != null && streakDays! > 0;
      case 'weekly_stats':
        return lessons != null || xpEarned != null || wordsLearned != null;
      case 'achievement':
        return achievementName != null && achievementName!.trim().isNotEmpty;
      default:
        return false;
    }
  }
}

/// Reads Share Progress values already stored on this phone.
///
/// Side effects: reads [SharedPreferences]. Does not call the network.
Future<ShareProgressCardData> loadShareProgressCardData(String cardType) async {
  final prefs = await SharedPreferences.getInstance();
  final gamification = _decodeJsonMap(prefs.getString('user_gamification'));

  switch (cardType) {
    case 'daily_streak':
      return ShareProgressCardData(
        cardType: cardType,
        streakDays: _storedPositiveInt(gamification, const [
          'dailyStreak',
          'daily_streak',
        ]),
      );
    case 'weekly_stats':
      final league = _decodeJsonMap(prefs.getString('league_state'));
      return ShareProgressCardData(
        cardType: cardType,
        lessons: _storedInt(gamification, const [
          'weeklyLessons',
          'lessonsThisWeek',
          'weekly_lessons',
        ]),
        xpEarned:
            _storedInt(league, const ['userWeeklyXP', 'weeklyXP', 'weekly_xp']) ??
            _storedInt(gamification, const [
              'weeklyXP',
              'weeklyXp',
              'xpThisWeek',
            ]),
        wordsLearned: _weeklyWordsFromHistory(
          prefs.getStringList('progress_history'),
        ),
      );
    case 'achievement':
      final unlocked = _latestStoredAchievement(prefs, gamification);
      return ShareProgressCardData(
        cardType: cardType,
        achievementName: unlocked?.name,
        achievementDetail: unlocked?.detail,
      );
    default:
      return ShareProgressCardData(cardType: cardType);
  }
}

class _StoredAchievement {
  const _StoredAchievement({required this.name, this.detail});

  final String name;
  final String? detail;
}

Map<String, dynamic>? _decodeJsonMap(String? raw) {
  if (raw == null || raw.trim().isEmpty) {
    return null;
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
  } catch (_) {
    return null;
  }
  return null;
}

int? _storedInt(Map<String, dynamic>? json, List<String> keys) {
  if (json == null) {
    return null;
  }
  for (final key in keys) {
    if (!json.containsKey(key) || json[key] == null) {
      continue;
    }
    final value = json[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    final parsed = int.tryParse(value.toString());
    if (parsed != null) {
      return parsed;
    }
  }
  return null;
}

int? _storedPositiveInt(Map<String, dynamic>? json, List<String> keys) {
  final value = _storedInt(json, keys);
  if (value == null || value <= 0) {
    return null;
  }
  return value;
}

String? _storedNonEmptyString(Object? value) {
  if (value == null) {
    return null;
  }
  final text = value.toString().trim();
  if (text.isEmpty) {
    return null;
  }
  return text;
}

String _formatStoredCount(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return value < 0 ? '-$buffer' : buffer.toString();
}

DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);

/// Words learned this week from stored cumulative progress history.
///
/// Returns null when history cannot support a weekly delta.
int? _weeklyWordsFromHistory(List<String>? historyJson) {
  if (historyJson == null || historyJson.isEmpty) {
    return null;
  }
  final rows = <({DateTime day, int words})>[];
  for (final raw in historyJson) {
    final map = _decodeJsonMap(raw);
    if (map == null) {
      continue;
    }
    final words = _storedInt(map, const ['wordsLearned', 'words_learned']);
    final updated = DateTime.tryParse(map['lastUpdated']?.toString() ?? '');
    if (words == null || updated == null) {
      continue;
    }
    rows.add((day: _day(updated), words: words));
  }
  if (rows.isEmpty) {
    return null;
  }
  rows.sort((a, b) => a.day.compareTo(b.day));
  final today = _day(DateTime.now());
  final weekStart = today.subtract(Duration(days: today.weekday - 1));
  int? baseline;
  int? latestThisWeek;
  for (final row in rows) {
    if (row.day.isBefore(weekStart)) {
      baseline = row.words;
    } else if (!row.day.isAfter(today)) {
      latestThisWeek = row.words;
    }
  }
  if (baseline == null || latestThisWeek == null) {
    return null;
  }
  final delta = latestThisWeek - baseline;
  if (delta < 0) {
    return null;
  }
  return delta;
}

_StoredAchievement? _latestStoredAchievement(
  SharedPreferences prefs,
  Map<String, dynamic>? gamification,
) {
  final unlocked = <({DateTime? unlockedAt, _StoredAchievement achievement})>[];

  for (final raw in prefs.getStringList('achievements') ?? const <String>[]) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        continue;
      }
      final map = Map<String, dynamic>.from(decoded);
      if (map['isUnlocked'] != true) {
        continue;
      }
      final name = _storedNonEmptyString(map['name']);
      if (name == null) {
        continue;
      }
      unlocked.add((
        unlockedAt: DateTime.tryParse(map['unlockedAt']?.toString() ?? ''),
        achievement: _StoredAchievement(
          name: name,
          detail: _storedNonEmptyString(map['description']),
        ),
      ));
    } catch (_) {
      continue;
    }
  }

  final unlockedBadgeIds = gamification?['unlockedBadges'];
  if (unlockedBadgeIds is List) {
    final catalog = {
      for (final badge in BadgeDefinitions.getAllBadges()) badge.id: badge,
    };
    for (final rawId in unlockedBadgeIds) {
      final id = _storedNonEmptyString(rawId);
      if (id == null) {
        continue;
      }
      final badge = catalog[id];
      if (badge == null) {
        continue;
      }
      unlocked.add((
        unlockedAt: null,
        achievement: _StoredAchievement(
          name: badge.name,
          detail: _storedNonEmptyString(badge.description),
        ),
      ));
    }
  }

  if (unlocked.isEmpty) {
    return null;
  }
  unlocked.sort((a, b) {
    final aTime = a.unlockedAt;
    final bTime = b.unlockedAt;
    if (aTime == null && bTime == null) {
      return 0;
    }
    if (aTime == null) {
      return 1;
    }
    if (bTime == null) {
      return -1;
    }
    return bTime.compareTo(aTime);
  });
  return unlocked.first.achievement;
}

class ShareProgressScreen extends HookConsumerWidget {
  final String cardType; // 'daily_streak', 'weekly_stats', 'achievement'
  final ShareProgressGallerySave gallerySave;
  final bool? gallerySaveSupported;

  const ShareProgressScreen({
    super.key,
    this.cardType = 'daily_streak',
    this.gallerySave = const ShareProgressGallerySave(),
    this.gallerySaveSupported,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final globalKey = useMemoized(() => GlobalKey());
    final isBusy = useState(false);
    final reloadTick = useState(0);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canSaveToGallery =
        gallerySaveSupported ?? shareProgressGallerySaveSupported();
    final cardFuture = useMemoized(
      () => loadShareProgressCardData(cardType),
      [cardType, reloadTick.value],
    );
    final cardSnapshot = useFuture(cardFuture);
    final cardData = cardSnapshot.data;
    final hasShareableCard =
        cardSnapshot.connectionState == ConnectionState.done &&
        cardData != null &&
        cardData.hasStoredValues;

    void showMessage(String message) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> shareCard() async {
      if (isBusy.value || !hasShareableCard) return;
      isBusy.value = true;
      try {
        final pngBytes = await captureShareProgressPng(globalKey);
        final tempDir = await getTemporaryDirectory();
        final file = File(
          '${tempDir.path}/share_progress_${DateTime.now().millisecondsSinceEpoch}.png',
        );
        await file.writeAsBytes(pngBytes);

        await Share.shareXFiles([
          XFile(file.path),
        ], text: 'Check out my progress on LingAfriq!');
      } catch (_) {
        showMessage('Could not share this progress card.');
      } finally {
        if (context.mounted) {
          isBusy.value = false;
        }
      }
    }

    Future<void> saveToGallery() async {
      if (isBusy.value || !hasShareableCard) return;
      isBusy.value = true;
      try {
        final pngBytes = await captureShareProgressPng(globalKey);
        final outcome = await gallerySave.savePngBytes(
          pngBytes,
          name: 'share_progress_${DateTime.now().millisecondsSinceEpoch}',
        );
        showMessage(shareProgressSaveMessage(outcome));
      } catch (_) {
        showMessage(shareProgressSaveMessage(ShareProgressSaveOutcome.failed));
      } finally {
        if (context.mounted) {
          isBusy.value = false;
        }
      }
    }

    return Scaffold(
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
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: Center(
                  child: _buildBody(
                    context: context,
                    isDark: isDark,
                    snapshot: cardSnapshot,
                    cardData: cardData,
                    globalKey: globalKey,
                    onRetry: () => reloadTick.value++,
                  ),
                ),
              ),
              if (hasShareableCard)
                Padding(
                  padding: EdgeInsets.all(PolieSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!canSaveToGallery)
                        Padding(
                          padding: EdgeInsets.only(bottom: PolieSpacing.sm),
                          child: Text(
                            shareProgressSaveUnsupportedMessage,
                            textAlign: TextAlign.center,
                            style: PolieTypography.body(context).copyWith(
                              color: PolieColors.textPrimary,
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          if (canSaveToGallery) ...[
                            Expanded(
                              child: Semantics(
                                label: 'Save progress image to photos',
                                button: true,
                                child: OutlinedButton.icon(
                                  onPressed: isBusy.value ? null : saveToGallery,
                                  icon: isBusy.value
                                      ? SizedBox(
                                          width: 18.w,
                                          height: 18.w,
                                          child:
                                              const CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: PolieColors.textPrimary,
                                              ),
                                        )
                                      : const Icon(
                                          Icons.download_rounded,
                                          semanticLabel: 'Save',
                                        ),
                                  label: Text(isBusy.value ? 'Saving' : 'Save'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: PolieColors.textPrimary,
                                    side: const BorderSide(
                                      color: PolieColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: PolieSpacing.md),
                          ],
                          Expanded(
                            child: Semantics(
                              label: 'Share progress on social media',
                              button: true,
                              child: PoliePrimaryButton(
                                label: 'Share',
                                icon: Icons.share_rounded,
                                loading: isBusy.value,
                                enabled: !isBusy.value,
                                onPressed: shareCard,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(PolieSpacing.lg),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: PolieColors.textPrimary),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pop();
            },
          ),
          Expanded(
            child: Text(
              'Share Progress',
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

  Widget _buildBody({
    required BuildContext context,
    required bool isDark,
    required AsyncSnapshot<ShareProgressCardData> snapshot,
    required ShareProgressCardData? cardData,
    required GlobalKey globalKey,
    required VoidCallback onRetry,
  }) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const CircularProgressIndicator(color: PolieColors.textPrimary);
    }
    if (snapshot.hasError || cardData == null || !cardData.hasStoredValues) {
      return _buildUnavailable(context, onRetry);
    }
    return RepaintBoundary(
      key: globalKey,
      child: _buildProgressCard(context, cardData, isDark),
    );
  }

  Widget _buildUnavailable(BuildContext context, VoidCallback onRetry) {
    return Padding(
      padding: EdgeInsets.all(PolieSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'This progress card is unavailable.',
            textAlign: TextAlign.center,
            style: PolieTypography.body(context).copyWith(
              color: PolieColors.textPrimary,
              fontSize: 18.sp,
            ),
          ),
          SizedBox(height: PolieSpacing.lg),
          OutlinedButton(
            onPressed: onRetry,
            style: OutlinedButton.styleFrom(
              foregroundColor: PolieColors.textPrimary,
              side: const BorderSide(color: PolieColors.textPrimary),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    ShareProgressCardData data,
    bool isDark,
  ) {
    switch (data.cardType) {
      case 'daily_streak':
        return _buildStreakCard(context, isDark, data.streakDays!);
      case 'weekly_stats':
        return _buildWeeklyStatsCard(context, isDark, data);
      case 'achievement':
        return _buildAchievementCard(context, isDark, data);
      default:
        return _buildUnavailable(context, () {});
    }
  }

  Widget _buildStreakCard(BuildContext context, bool isDark, int streakDays) {
    return Container(
      width: 400.w,
      height: 600.h,
      padding: EdgeInsets.all(PolieSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PolieColors.primary, PolieColors.royalAmethyst],
        ),
        borderRadius: BorderRadius.circular(PolieRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 120.sp,
            color: PolieColors.goldEmber,
          ),
          SizedBox(height: PolieSpacing.xl),
          Text(
            '🔥 $streakDays Day Streak! 🔥',
            style: PolieTypography.h1(context).copyWith(
              color: Theme.of(context).colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 32.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: PolieSpacing.lg),
          Text(
            'I\'ve been learning every day!',
            style: PolieTypography.body(context).copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onPrimary.withValues(alpha: 0.9),
              fontSize: 18.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: PolieSpacing.xl),
          Container(
            padding: EdgeInsets.all(PolieSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(PolieRadius.md),
            ),
            child: Text(
              'LingAfriq',
              style: PolieTypography.body(
                context,
              ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyStatsCard(
    BuildContext context,
    bool isDark,
    ShareProgressCardData data,
  ) {
    return Container(
      width: 400.w,
      height: 600.h,
      padding: EdgeInsets.all(PolieSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PolieColors.electricTeal, PolieColors.royalAmethyst],
        ),
        borderRadius: BorderRadius.circular(PolieRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'This Week',
            style: PolieTypography.h2(
              context,
            ).copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: PolieSpacing.xl),
          if (data.lessons != null) ...[
            _buildStatRow(
              context,
              'Lessons',
              _formatStoredCount(data.lessons!),
              Icons.school_rounded,
            ),
            SizedBox(height: PolieSpacing.md),
          ],
          if (data.xpEarned != null) ...[
            _buildStatRow(
              context,
              'XP Earned',
              _formatStoredCount(data.xpEarned!),
              Icons.star_rounded,
            ),
            SizedBox(height: PolieSpacing.md),
          ],
          if (data.wordsLearned != null) ...[
            _buildStatRow(
              context,
              'Words Learned',
              _formatStoredCount(data.wordsLearned!),
              Icons.book_rounded,
            ),
            SizedBox(height: PolieSpacing.md),
          ],
          SizedBox(height: PolieSpacing.xl),
          Container(
            padding: EdgeInsets.all(PolieSpacing.md),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.onPrimary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(PolieRadius.md),
            ),
            child: Text(
              'LingAfriq',
              style: PolieTypography.body(context).copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.onPrimary, size: 32),
        SizedBox(width: PolieSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: PolieTypography.body(context).copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onPrimary.withValues(alpha: 0.8),
              ),
            ),
            Text(
              value,
              style: PolieTypography.h2(context).copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAchievementCard(
    BuildContext context,
    bool isDark,
    ShareProgressCardData data,
  ) {
    return Container(
      width: 400.w,
      height: 600.h,
      padding: EdgeInsets.all(PolieSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PolieColors.goldEmber, PolieColors.error],
        ),
        borderRadius: BorderRadius.circular(PolieRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.workspace_premium_rounded,
            size: 120.sp,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
          SizedBox(height: PolieSpacing.xl),
          Text(
            'Achievement Unlocked!',
            style: PolieTypography.h1(context).copyWith(
              color: Theme.of(context).colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 28.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: PolieSpacing.lg),
          Text(
            data.achievementName!,
            style: PolieTypography.h2(context).copyWith(
              color: Theme.of(context).colorScheme.onPrimary,
              fontSize: 24.sp,
            ),
            textAlign: TextAlign.center,
          ),
          if (data.achievementDetail != null) ...[
            SizedBox(height: PolieSpacing.lg),
            Text(
              data.achievementDetail!,
              style: PolieTypography.body(context).copyWith(
                color: Theme.of(
                  context,
                ).colorScheme.onPrimary.withValues(alpha: 0.9),
                fontSize: 18.sp,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          SizedBox(height: PolieSpacing.xl),
          Container(
            padding: EdgeInsets.all(PolieSpacing.md),
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.onPrimary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(PolieRadius.md),
            ),
            child: Text(
              'LingAfriq',
              style: PolieTypography.body(context).copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
