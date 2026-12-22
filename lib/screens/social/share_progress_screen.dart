import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:lingafriq/services/share_progress_gallery_save.dart';
import 'package:lingafriq/utils/polie_design_tokens.dart';
import 'package:lingafriq/widgets/polie/polie_components.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final canSaveToGallery =
        gallerySaveSupported ?? shareProgressGallerySaveSupported();

    void showMessage(String message) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }

    Future<void> shareCard() async {
      if (isBusy.value) return;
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
      if (isBusy.value) return;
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
                  child: RepaintBoundary(
                    key: globalKey,
                    child: _buildProgressCard(context, cardType, isDark),
                  ),
                ),
              ),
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
                                        child: const CircularProgressIndicator(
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

  Widget _buildProgressCard(BuildContext context, String type, bool isDark) {
    switch (type) {
      case 'daily_streak':
        return _buildStreakCard(context, isDark);
      case 'weekly_stats':
        return _buildWeeklyStatsCard(context, isDark);
      case 'achievement':
        return _buildAchievementCard(context, isDark);
      default:
        return _buildStreakCard(context, isDark);
    }
  }

  Widget _buildStreakCard(BuildContext context, bool isDark) {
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
            '🔥 30 Day Streak! 🔥',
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

  Widget _buildWeeklyStatsCard(BuildContext context, bool isDark) {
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
          _buildStatRow(context, 'Lessons', '15', Icons.school_rounded),
          SizedBox(height: PolieSpacing.md),
          _buildStatRow(context, 'XP Earned', '2,450', Icons.star_rounded),
          SizedBox(height: PolieSpacing.md),
          _buildStatRow(context, 'Words Learned', '120', Icons.book_rounded),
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

  Widget _buildAchievementCard(BuildContext context, bool isDark) {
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
            'Polyglot Master',
            style: PolieTypography.h2(context).copyWith(
              color: Theme.of(context).colorScheme.onPrimary,
              fontSize: 24.sp,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: PolieSpacing.lg),
          Text(
            'Learned 5 languages!',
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
