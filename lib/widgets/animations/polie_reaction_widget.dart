import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lingafriq/widgets/lingai/lingai_character.dart';

/// Character reaction states for LingAI.
enum PolieReactionState {
  idle,
  happy,
  sad,
  excited,
  sleeping,
}

/// LingAI reaction overlay. Motion is handled by [LingAiCharacter].
class PolieReactionWidget extends StatelessWidget {
  final PolieReactionState state;
  final double size;
  final VoidCallback? onTap;

  const PolieReactionWidget({
    super.key,
    this.state = PolieReactionState.idle,
    this.size = 80,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (activity, expression) = switch (state) {
      PolieReactionState.idle => ('idle', 'neutral'),
      PolieReactionState.happy => ('idle', 'happy'),
      PolieReactionState.sad => ('encouraging', 'concerned'),
      PolieReactionState.excited => ('celebrating', 'happy'),
      PolieReactionState.sleeping => ('sleeping', 'neutral'),
    };
    final d = size.w;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: d,
        height: d,
        padding: EdgeInsets.all(d * 0.08),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFFBEAE7),
          border: Border.all(color: const Color(0xFFE8D5CF)),
        ),
        child: LingAiCharacter.forState(
          activity: activity,
          expression: expression,
        ),
      ),
    );
  }
}
