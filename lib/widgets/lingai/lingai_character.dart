import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

/// The single swap point for in-app characters.
/// Replace the rendering here when a new character is ready.
class LingAiCharacter extends StatelessWidget {
  const LingAiCharacter({
    super.key,
    this.pose = LingAiMascotPose.idle,
    this.width,
    this.height,
    this.semanticLabel,
    this.decorative = false,
    this.alignment = Alignment.center,
    this.filterQuality = FilterQuality.medium,
    this.errorBuilder,
  })  : activity = '',
        expression = '',
        reducedMotion = false,
        speechLevel = 0,
        gestureSerial = 0;

  LingAiCharacter.forState({
    super.key,
    required this.activity,
    required this.expression,
    this.width,
    this.height,
    this.semanticLabel,
    this.decorative = false,
    this.alignment = Alignment.center,
    this.reducedMotion = false,
    this.speechLevel = 0,
    this.gestureSerial = 0,
  })  : pose = poseFor(activity: activity, expression: expression),
        filterQuality = FilterQuality.medium,
        errorBuilder = null;

  final LingAiMascotPose pose;
  final double? width;
  final double? height;
  final String? semanticLabel;
  final bool decorative;
  final Alignment alignment;
  final FilterQuality filterQuality;
  final ImageErrorWidgetBuilder? errorBuilder;

  /// Live state retained here for the future Rive Character Designer asset.
  final String activity;
  final String expression;
  final bool reducedMotion;
  final double speechLevel;
  final int gestureSerial;

  static LingAiMascotPose poseFor({
    String activity = 'idle',
    String expression = 'neutral',
  }) {
    switch (activity) {
      case 'celebrating':
      case 'cheer':
        return LingAiMascotPose.celebrate;
      case 'waving':
      case 'greeting':
        return LingAiMascotPose.wave;
      case 'encouraging':
        return LingAiMascotPose.thumbsUp;
      case 'hinting':
        return expression == 'concerned' || expression == 'sad'
            ? LingAiMascotPose.sad
            : LingAiMascotPose.pointRight;
      case 'pointUp':
        return LingAiMascotPose.pointRight;
      case 'sleeping':
        return LingAiMascotPose.idle;
    }
    switch (expression) {
      case 'concerned':
      case 'sad':
        return LingAiMascotPose.sad;
      case 'proud':
        return LingAiMascotPose.thumbsUp;
      case 'happy':
      case 'playful':
      case 'encouraging':
        return LingAiMascotPose.welcome;
    }
    switch (activity) {
      case 'speaking':
        return LingAiMascotPose.welcome;
      case 'thinking':
      case 'listening':
        return LingAiMascotPose.idle;
    }
    if (expression == 'focused') return LingAiMascotPose.determined;
    if (expression == 'surprised') return LingAiMascotPose.welcome;
    return LingAiMascotPose.idle;
  }

  /// Compatibility identifiers used by lesson presenters and image precaching.
  static const tutorialSpeakers = <String>[
    'assets/images/mascots/mascot_wave.png',
    'assets/images/mascots/mascot_welcome.png',
    'assets/images/mascots/mascot_thumbs_up.png',
    'assets/images/mascots/mascot_idle.png',
  ];
  static const lessonCompleteCast = <String>[
    'assets/images/mascots/mascot_celebrate.png',
  ];

  static LingAiMascotPose poseForTutorialSpeaker(String? speaker) {
    return LingAiMascotPose.values.firstWhere(
      (p) => p.assetPath == speaker,
      orElse: () => LingAiMascotPose.welcome,
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      pose.assetPath,
      width: width,
      height: height,
      fit: BoxFit.contain,
      alignment: alignment,
      gaplessPlayback: true,
      filterQuality: filterQuality,
      excludeFromSemantics: decorative,
      semanticLabel: decorative ? null : (semanticLabel ?? pose.defaultLabel),
      errorBuilder: errorBuilder ??
          (_, __, ___) => SizedBox(
                width: width,
                height: height,
                child: LayoutBuilder(
                  builder: (context, c) {
                    final size = width ??
                        height ??
                        (c.biggest.isFinite
                            ? c.biggest.shortestSide
                            : 72.0);
                    return Icon(
                      Icons.sentiment_satisfied_rounded,
                      size: size * 0.55,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    );
                  },
                ),
              ),
    );
    final sized = width == null && height == null
        ? SizedBox.expand(child: image)
        : image;
    final rendered = _LingAiMotion(character: this, child: sized);
    return decorative ? ExcludeSemantics(child: rendered) : rendered;
  }
}

/// Finite, grounded gestures that always settle. Motion stops when the OS or
/// the character session requests reduced motion.
class _LingAiMotion extends StatefulWidget {
  const _LingAiMotion({required this.character, required this.child});

  final LingAiCharacter character;
  final Widget child;

  @override
  State<_LingAiMotion> createState() => _LingAiMotionState();
}

class _LingAiMotionState extends State<_LingAiMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
    value: 1,
  );

  bool get _still =>
      widget.character.reducedMotion ||
      (MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  void _rest() {
    _controller.stop();
    _controller.value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still) _rest();
  }

  @override
  void didUpdateWidget(_LingAiMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    final a = oldWidget.character;
    final b = widget.character;
    if (_still) {
      _rest();
      return;
    }
    if (a.pose != b.pose ||
        a.activity != b.activity ||
        a.expression != b.expression ||
        a.gestureSerial != b.gestureSerial) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final c = widget.character;
        final t = _controller.value;
        final wave = math.sin(math.pi * t);
        final e = t >= 1 ? 0.0 : wave * wave;
        var dx = 0.0;
        var dy = 0.0;
        var angle = 0.0;
        var scale = 1.0;

        if (!_still) {
          switch (c.activity) {
            case 'thinking':
              angle = -0.022 - 0.012 * e;
              dx = -0.008 * e;
            case 'listening':
              angle = 0.022 + 0.008 * e;
            case 'speaking':
              dy = -0.018 * math.sin(math.pi * 3 * t).abs() * e;
              final speech = c.speechLevel.isFinite
                  ? c.speechLevel.clamp(0.0, 1.0)
                  : 0.0;
              dy -= 0.012 * speech;
              angle = 0.012 * speech;
            case 'sleeping':
              angle = -0.015;
              scale = 0.98;
            case 'encouraging':
              dy = 0.012 * e;
              angle = -0.018 * e;
            default:
              switch (c.pose) {
                case LingAiMascotPose.celebrate:
                  dy = -0.05 * e;
                  scale = 1 - 0.015 * e;
                case LingAiMascotPose.wave:
                  angle = 0.045 * math.sin(2 * math.pi * t) * math.max(e, 0);
                case LingAiMascotPose.thumbsUp:
                  dy = -0.022 * e;
                  angle = 0.012 * e;
                case LingAiMascotPose.welcome:
                  dy = -0.016 * e;
                  angle = -0.016 * e;
                case LingAiMascotPose.pointLeft:
                  dx = -0.022 * e;
                  angle = -0.018 * e;
                case LingAiMascotPose.pointRight:
                  dx = 0.022 * e;
                  angle = 0.018 * e;
                case LingAiMascotPose.sad:
                  dy = 0.012 * e;
                case LingAiMascotPose.determined:
                  angle = -0.012 * e;
                case LingAiMascotPose.idle:
                  dy = -0.01 * e;
              }
          }
        }

        return FractionalTranslation(
          translation: Offset(dx, dy),
          child: Transform.rotate(
            angle: angle,
            alignment: Alignment.bottomCenter,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.bottomCenter,
              child: child,
            ),
          ),
        );
      },
    );
  }
}
