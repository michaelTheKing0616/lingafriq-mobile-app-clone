import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/widgets/learning_path/path_tokens.dart';
import 'dart:math' as math;

/// LingAI moods on the learning path.
enum PoliePathMood { idle, cheer, pointUp, sleepy }

String poliePathMoodWireName(PoliePathMood mood) {
  switch (mood) {
    case PoliePathMood.idle:
      return 'idle';
    case PoliePathMood.cheer:
      return 'cheer';
    case PoliePathMood.pointUp:
      return 'pointUp';
    case PoliePathMood.sleepy:
      return 'sleepy';
  }
}

const String kPoliePathRivAsset = 'assets/rive/path/polie_path.riv';

/// LingAI on the lesson path, rendered by the shared character widget.
class PoliePathMascot extends StatefulWidget {
  const PoliePathMascot({
    super.key,
    this.mood = PoliePathMood.idle,
    this.reducedMotion = false,
    this.bundleLicensed = true,
    this.rivAssetPresent = false,
    this.polieLabel = 'Polie, your learning guide',
    this.onTap,
    this.compact = false,
  });

  final PoliePathMood mood;
  final bool reducedMotion;
  final bool bundleLicensed;
  /// Set true when [kPoliePathRivAsset] is in the asset bundle (F-007 copy).
  final bool rivAssetPresent;
  final String polieLabel;
  final VoidCallback? onTap;

  /// Beside-node size for Candy Crush-style "avatar marks where you are".
  final bool compact;

  @override
  State<PoliePathMascot> createState() => _PoliePathMascotState();
}

class _PoliePathMascotState extends State<PoliePathMascot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob;
  @override
  void initState() {
    super.initState();
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (!widget.reducedMotion) {
      _bob.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(PoliePathMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reducedMotion != widget.reducedMotion) {
      if (widget.reducedMotion) {
        _bob.stop();
        _bob.value = 0;
      } else {
        _bob.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.compact ? 56.w : 120.w;
    final h = widget.compact ? 68.h : 140.h;

    // The parent Semantics supplies the accessible label.
    final Widget child = ExcludeSemantics(
      child: PoliePathStillFrame(
        mood: widget.mood,
        label: widget.polieLabel,
        animate: !widget.reducedMotion,
        bob: _bob,
        compact: widget.compact,
      ),
    );

    return Semantics(
      button: widget.onTap != null,
      label: widget.polieLabel,
      child: GestureDetector(
        onTap: () {
          widget.onTap?.call();
        },
        behavior: HitTestBehavior.opaque,
        child: SizedBox(width: w, height: h, child: child),
      ),
    );
  }
}

/// Static or lightly moving LingAI frame (still under reduced motion).
class PoliePathStillFrame extends StatelessWidget {
  const PoliePathStillFrame({
    super.key,
    required this.mood,
    required this.label,
    this.animate = false,
    this.bob,
    this.hintRiveReady = false,
    this.compact = false,
  });

  final PoliePathMood mood;
  final String label;
  final bool animate;
  final Animation<double>? bob;
  final bool hintRiveReady;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget body = FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LingAiCharacter(
          pose: switch (mood) {
            PoliePathMood.cheer => LingAiMascotPose.celebrate,
            PoliePathMood.pointUp => LingAiMascotPose.wave,
            PoliePathMood.idle || PoliePathMood.sleepy => LingAiMascotPose.idle,
          },
          width: 72.w,
          height: 72.h,
          decorative: true,
        ),
          if (!compact) ...[
            SizedBox(height: 6.h),
            SizedBox(
              width: 108.w,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            Text(
              poliePathMoodWireName(mood),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
            ),
          ],
        ],
      ),
    );

    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (animate && bob != null && !still) {
      body = AnimatedBuilder(
        animation: bob!,
        builder: (context, child) {
          // Zero at the initial frame; eases in and out of each gentle breath.
          final t = bob!.value;
          final eased = (1 - math.cos(t * math.pi)) / 2;
          final amplitude = mood == PoliePathMood.sleepy ? 1.5 : 3.0;
          return Transform.translate(
            offset: Offset(0, -eased * amplitude),
            child: child,
          );
        },
        child: body,
      );
    }

    return Semantics(
      label: '$label. ${poliePathMoodWireName(mood)}.',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: compact
              ? Colors.transparent
              : cs.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(compact ? 16.r : 24.r),
          border: compact
              ? null
              : Border.all(
                  color: hintRiveReady
                      ? PathBrandColors.gold.withValues(alpha: 0.55)
                      : cs.outlineVariant.withValues(alpha: 0.4),
                ),
        ),
        child: body,
      ),
    );
  }
}
