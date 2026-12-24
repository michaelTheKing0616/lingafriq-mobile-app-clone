
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/l10n/l10n_of.dart';
import 'package:lingafriq/design/tokens.g.dart';
import 'package:lingafriq/utils/pan_african_design_system.dart';
import 'package:lingafriq/widgets/pan_african_components.dart';
import 'package:lingafriq/utils/modern_griot_design_system.dart';
import 'package:lingafriq/services/content/curriculum_audio_service.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

import 'lq_kit.dart';

/// Header-band colours for the three result tiles. All carry white labels at
/// >= 4.5:1 (checked in lesson_complete_widget_test.dart).
const kLessonResultXp = LingAfriqTokens.hexFF8C5A00;
const kLessonResultAccuracy = ModernGriotColors.primary;
const kLessonResultTime = LingAfriqTokens.hexFFA3322B;

/// Cast who celebrate the learner (bundled stills shared with the tutorial).
const kLessonCompleteCast = [
  'assets/images/cast_still_Amara.png',
  'assets/images/cast_still_Kofi.png',
];

/// Lesson complete (lesson-flow pack: cheering characters over a ground line,
/// big headline, labelled stat tiles, actions pinned to a bottom bar).
///
/// One readable screen for everyone: entrance motion is a short stagger that
/// is skipped when the OS asks for reduced motion. Share is gated (not cut):
/// hidden for child / teen profiles, paused while offline.
class LessonCompleteWidget extends StatelessWidget {
  final int totalXP;
  final int comboBonus;
  final double accuracy;
  final int timeTaken;
  final int bestCombo;

  /// Questions answered in this lesson; 0 means a teach-only lesson, so the
  /// accuracy tile says "Not quizzed" instead of a misleading 0%.
  final int totalQuestions;

  /// False when the device has no connection: progress is already stored
  /// locally, so we say so and pause sharing.
  final bool online;

  /// Child / teen profiles never see outward sharing.
  final bool childMode;
  final VoidCallback onContinue;
  final VoidCallback? onShare;

  /// Words met in this lesson, previewed under the stat tiles.
  final List<String> practisedWords;

  /// Language for phrase audio in the "Phrases learned" row (optional).
  final String? language;

  /// Shown as a secondary "Practice again" button when set.
  final VoidCallback? onPracticeAgain;

  /// Short streak line, e.g. "Streak: 6 days", shown when the streak grew.
  final String? streakText;

  const LessonCompleteWidget({
    super.key,
    required this.totalXP,
    this.comboBonus = 0,
    required this.accuracy,
    required this.timeTaken,
    this.bestCombo = 0,
    this.totalQuestions = 1,
    this.online = true,
    this.childMode = false,
    required this.onContinue,
    this.onShare,
    this.practisedWords = const [],
    this.language,
    this.onPracticeAgain,
    this.streakText,
  });

  bool get _quizzed => totalQuestions > 0;

  String _time(AppLocalizations l) {
    final m = timeTaken ~/ 60, s = timeTaken % 60;
    return m > 0 ? l.lcTimeMinSec(m, s) : l.lcTimeSec(s);
  }

  String _message(AppLocalizations l) {
    if (!_quizzed) return l.lcMsgNoQuiz;
    if (accuracy >= 90) return l.lcMsgGreat;
    if (accuracy >= 75) return l.lcMsgGood;
    if (accuracy >= 55) return l.lcMsgSteady;
    return l.lcMsgReview;
  }

  @override
  Widget build(BuildContext context) {
    final l = l10nOf(context);
    final scheme = Theme.of(context).colorScheme;
    final motion = !MediaQuery.disableAnimationsOf(context);
    final gap = PanAfricanSpacing.md;
    final accuracyText = _quizzed
        ? l.lcPercent(accuracy.round())
        : l.lcNoQuizValue;
    final showShare = onShare != null && !childMode;

    Widget enter(Widget w, int i) => motion
        ? w
              .animate(delay: (120 * i).ms)
              .fadeIn(duration: 280.ms)
              .slideY(begin: 0.12, end: 0, curve: Curves.easeOutCubic)
        : w;

    // Large text: tiles become full-width rows so labels never break
    // mid-word; normal text keeps the pack's three side-by-side tiles.
    final bigText = MediaQuery.textScalerOf(context).scale(10) > 13;
    // Stats without data are hidden instead of showing "+0", "Not quizzed"
    // or "0s" (lesson engagement plan, item 8).
    final stats = [
      if (totalXP > 0)
        (0, l.lcStatXp, '+$totalXP', Icons.bolt_rounded, kLessonResultXp),
      if (_quizzed)
        (
          1,
          l.lcStatAccuracy,
          accuracyText,
          Icons.track_changes_rounded,
          kLessonResultAccuracy,
        ),
      if (timeTaken >= 5)
        (2, l.lcStatTime, _time(l), Icons.timer_rounded, kLessonResultTime),
    ];
    Widget tile(int i) => enter(
      _ResultTile(
        key: Key('lc-tile-${stats[i].$1}'),
        label: stats[i].$2,
        value: stats[i].$3,
        icon: stats[i].$4,
        color: stats[i].$5,
        row: bigText,
      ),
      i + 2,
    );
    final tiles = stats.isEmpty
        ? const SizedBox.shrink()
        : Semantics(
      container: true,
      label: l.lcSummaryA11y(totalXP, accuracyText, _time(l)),
      child: ExcludeSemantics(
        child: bigText
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < stats.length; i++) ...[
                    if (i > 0) SizedBox(height: PanAfricanSpacing.xs),
                    tile(i),
                  ],
                ],
              )
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < stats.length; i++) ...[
                      if (i > 0) SizedBox(width: PanAfricanSpacing.xs),
                      Expanded(child: tile(i)),
                    ],
                  ],
                ),
              ),
      ),
    );

    final chips = [
      if (bestCombo > 1)
        _Chip(
          icon: Icons.local_fire_department_rounded,
          text: l.lcBestRun(bestCombo),
        ),
      if (comboBonus > 0)
        _Chip(
          icon: Icons.lightbulb_outline_rounded,
          text: l.lcComboBonus(comboBonus),
        ),
    ];

    // Tablets: a wider centred column, bigger hero and full-width footer.
    final wide = MediaQuery.sizeOf(context).width >= 600;
    final maxW = wide ? 640.0 : 520.0;
    final body = LayoutBuilder(
      builder: (context, box) {
        final heroH = (box.maxHeight * 0.30).clamp(96.0, wide ? 380.0 : 260.0);
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: gap, vertical: gap),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight - gap * 2),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxW),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    enter(_Hero(height: heroH, label: l.lcHeroA11y), 0),
                    SizedBox(height: gap),
                    enter(
                      Text(
                        l.lessonComplete,
                        key: const Key('lc-title'),
                        textAlign: TextAlign.center,
                        style: PanAfricanTypography.headlineSmall(context)
                            .copyWith(
                              fontWeight: FontWeight.w800,
                              color: LqColors.ink,
                            ),
                      ),
                      1,
                    ),
                    SizedBox(height: PanAfricanSpacing.xs),
                    Text(
                      _message(l),
                      textAlign: TextAlign.center,
                      style: PanAfricanTypography.bodyMedium(
                        context,
                      ).copyWith(color: scheme.onSurfaceVariant),
                    ),
                    if (stats.isNotEmpty) SizedBox(height: PanAfricanSpacing.lg),
                    tiles,
                    if (practisedWords.isNotEmpty) ...[
                      SizedBox(height: PanAfricanSpacing.lg),
                      enter(_WordsPreview(words: practisedWords, language: language), 5),
                    ],
                    if (streakText != null && streakText!.trim().isNotEmpty) ...[
                      SizedBox(height: gap),
                      Center(
                        child: _Chip(
                          icon: Icons.local_fire_department_rounded,
                          text: streakText!,
                        ),
                      ),
                    ],
                    if (chips.isNotEmpty) ...[
                      SizedBox(height: gap),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: PanAfricanSpacing.xs,
                        runSpacing: PanAfricanSpacing.xs,
                        children: chips,
                      ),
                    ],
                    if (!online) ...[
                      SizedBox(height: gap),
                      _OfflineNote(text: l.lcOffline),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    final compactShare = bigText || MediaQuery.sizeOf(context).width < 360;
    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(gap, PanAfricanSpacing.sm, gap, gap),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: Row(
              children: [
                if (showShare) ...[
                  _ShareButton(
                    compact: compactShare,
                    label: l.lcShare,
                    a11y: l.lcShareA11y,
                    onPressed: online ? onShare : null,
                  ),
                  SizedBox(width: PanAfricanSpacing.sm),
                ],
                if (onPracticeAgain != null) ...[
                  Expanded(
                    child: LqButton(
                      key: const Key('lc-practice-again'),
                      onPressed: onPracticeAgain,
                      label: 'Practice again',
                      outlined: true,
                    ),
                  ),
                  SizedBox(width: PanAfricanSpacing.sm),
                ],
                Expanded(
                  flex: 2,
                  child: Semantics(
                    label: l.lcContinueA11y,
                    button: true,
                    excludeSemantics: true,
                    child: PanAfricanButton(
                      key: const Key('lc-continue'),
                      onPressed: onContinue,
                      label: l.lcContinue,
                      // Material arrows auto-mirror in RTL.
                      icon: Icons.arrow_forward_rounded,
                      iconScalesWithText: true,
                      backgroundColor: ModernGriotColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return SafeArea(
      child: Column(
        children: [
          Expanded(child: body),
          bar,
        ],
      ),
    );
  }
}

/// Two cast members cheering on a sunburst in the brand's kente colours, with
/// a ground line (layout borrowed from the pack, art and colours our own).
/// LingAI mascot celebrating on a flat gold-tinted disc.
class _Hero extends StatelessWidget {
  const _Hero({required this.height, required this.label});
  final double height;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: label,
      child: SizedBox(
        key: const Key('lc-hero'),
        height: height,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: SunburstPainter()),
            ),
            LingAiMascot(
              key: const Key('lc-cast-0'),
              pose: LingAiMascotPose.celebrate,
              size: height * 0.92,
              decorative: true,
            ),
          ],
        ),
      ),
    );
  }
}

class SunburstPainter extends CustomPainter {
  const SunburstPainter();

  static const rays = [
    LingAfriqTokens.hexFFF2B705,
    ModernGriotColors.primary,
    LingAfriqTokens.hexFFC0392B,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.55);
    final r = size.height * 0.62;
    // Flat gold-tinted disc (replaces the radial sunburst rays).
    canvas.drawCircle(c, r, Paint()..color = LqColors.goldTint);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = LqColors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height - 4),
        width: size.height * 1.3,
        height: 10,
      ),
      Paint()..color = LingAfriqTokens.hex22000000,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Pack-style result tile: coloured header band with a caps label, white
/// body with icon + value.
class _ResultTile extends StatelessWidget {
  const _ResultTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.row = false,
  });
  final String label, value;
  final IconData icon;
  final Color color;

  /// Full-width row form (used at large text scales).
  final bool row;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    // Home v3 KPI tile: white card, thin border, coloured chip with dark ink
    // (gold XP, red accuracy, warm time).
    final chip = color == kLessonResultXp
        ? LqColors.gold
        : color == kLessonResultTime
        ? LqColors.warmTint
        : LqColors.accentTint;
    final valueInk = color == kLessonResultAccuracy
        ? LqColors.accent
        : LqColors.ink;
    final valuePill = Container(
      padding: EdgeInsets.symmetric(
        horizontal: PanAfricanSpacing.xs,
        vertical: PanAfricanSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: chip,
        borderRadius: BorderRadius.circular(999),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: valueInk, size: 18.sp),
            SizedBox(width: PanAfricanSpacing.xxs),
            Text(
              value,
              style: PanAfricanTypography.titleMedium(
                context,
              ).copyWith(color: valueInk, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
    final labelText = Text(
      label.toUpperCase(),
      textAlign: TextAlign.center,
      style: PanAfricanTypography.labelSmall(context).copyWith(
        color: LqColors.muted,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: LqColors.canvas,
        borderRadius: radius,
        border: Border.all(color: LqColors.border, width: 1.5),
      ),
      child: Padding(
        padding: EdgeInsets.all(PanAfricanSpacing.sm),
        child: row
            ? Row(
                children: [
                  Expanded(child: labelText),
                  valuePill,
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  labelText,
                  SizedBox(height: PanAfricanSpacing.xs),
                  valuePill,
                ],
              ),
      ),
    );
  }
}
class _ShareButton extends StatelessWidget {
  const _ShareButton({
    required this.compact,
    required this.label,
    required this.a11y,
    required this.onPressed,
  });
  final bool compact;
  final String label, a11y;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = OutlinedButton.styleFrom(
      minimumSize: Size(AdaptiveLayout.minTouchTarget, 48.h),
      padding: EdgeInsets.symmetric(horizontal: PanAfricanSpacing.sm),
      foregroundColor: ModernGriotColors.primary,
      side: BorderSide(color: scheme.outline),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    );
    final button = compact
        ? OutlinedButton(
            key: const Key('lc-share'),
            onPressed: onPressed,
            style: style,
            child: Icon(Icons.ios_share_rounded, size: 22.sp),
          )
        : OutlinedButton.icon(
            key: const Key('lc-share'),
            onPressed: onPressed,
            icon: Icon(Icons.ios_share_rounded, size: 20.sp),
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: PanAfricanTypography.labelLarge(
                  context,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            style: style,
          );
    final child = Semantics(
      label: a11y,
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      child: Tooltip(message: label, excludeFromSemantics: true, child: button),
    );
    return compact ? child : Expanded(child: child);
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: PanAfricanColors.onTertiaryContainer.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: PanAfricanSpacing.sm,
          vertical: PanAfricanSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18.sp,
              color: PanAfricanColors.onTertiaryContainer,
            ),
            SizedBox(width: PanAfricanSpacing.xxs),
            Flexible(
              child: Text(
                text,
                style: PanAfricanTypography.labelLarge(context).copyWith(
                  color: PanAfricanColors.onTertiaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineNote extends StatelessWidget {
  const _OfflineNote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PanAfricanCard(
      key: const Key('lc-offline'),
      padding: EdgeInsets.all(PanAfricanSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cloud_off_rounded, color: scheme.onSurfaceVariant),
          SizedBox(width: PanAfricanSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: PanAfricanTypography.bodySmall(
                context,
              ).copyWith(color: scheme.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact "Words you practiced" preview under the result tiles.
class _WordsPreview extends StatelessWidget {
  const _WordsPreview({required this.words, this.language});
  final List<String> words;
  final String? language;

  @override
  Widget build(BuildContext context) {
    final shown = <String>[];
    for (final w in words) {
      final t = w.trim();
      if (t.isNotEmpty && !shown.contains(t)) shown.add(t);
    }
    if (shown.isEmpty) return const SizedBox.shrink();
    return Container(
      key: const Key('lc-words-preview'),
      padding: EdgeInsets.all(PanAfricanSpacing.md),
      decoration: BoxDecoration(
        color: LqColors.canvas,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: LqColors.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Phrases learned',
            style: PanAfricanTypography.labelLarge(
              context,
            ).copyWith(color: LqColors.ink, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: PanAfricanSpacing.xs),
          Wrap(
            spacing: PanAfricanSpacing.xs,
            runSpacing: PanAfricanSpacing.xs,
            children: [
              for (final w in shown.take(8))
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: PanAfricanSpacing.sm,
                    vertical: PanAfricanSpacing.xxs,
                  ),
                  decoration: BoxDecoration(
                    color: LqColors.surface,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: LqColors.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (language != null) ...[
                        _PhraseAudio(language: language!, text: w),
                        SizedBox(width: PanAfricanSpacing.xxs),
                      ],
                      Text(
                    w,
                    style: PanAfricanTypography.bodyMedium(
                      context,
                    ).copyWith(color: LqColors.ink),
                  ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhraseAudio extends ConsumerWidget {
  const _PhraseAudio({required this.language, required this.text});
  final String language;
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: 'Listen to $text',
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () async {
          try {
            await ref.read(curriculumAudioServiceProvider).speakPhrase(
              language: language,
              text: text,
              slow: false,
            );
          } catch (_) {}
        },
        child: const Icon(
          Icons.volume_up_rounded,
          size: 18,
          color: LqColors.accent,
        ),
      ),
    );
  }
}
