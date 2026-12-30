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
  });

  LingAiCharacter.forState({
    super.key,
    required String activity,
    required String expression,
    this.width,
    this.height,
    this.semanticLabel,
    this.decorative = false,
    this.alignment = Alignment.center,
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
      case 'hinting':
      case 'pointUp':
        return LingAiMascotPose.determined;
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
      case 'focused':
        return LingAiMascotPose.determined;
    }
    if (activity == 'encouraging') return LingAiMascotPose.thumbsUp;
    if (activity == 'thinking' || activity == 'listening') {
      return LingAiMascotPose.determined;
    }
    if (activity == 'speaking') return LingAiMascotPose.welcome;
    return LingAiMascotPose.idle;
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
    return decorative ? ExcludeSemantics(child: sized) : sized;
  }
}
