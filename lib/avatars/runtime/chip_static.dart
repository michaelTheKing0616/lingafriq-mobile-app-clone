import 'package:lingafriq/widgets/lingai/lingai_character.dart';
import 'package:flutter/material.dart';

import '../customisation/palette.dart';

/// Long lists use raster chips instead of live Rive artboards (EP-§4.5-06).
abstract final class ChipStaticPolicy {
  static const int longListItemThreshold = 8;

  static bool useStaticForList(int itemCount) =>
      itemCount >= longListItemThreshold;
}

/// Static chip face for list rows: brand skin tone + expression silhouette.
class StaticAvatarChip extends StatelessWidget {
  const StaticAvatarChip({
    super.key,
    required this.preset,
    required this.size,
    this.expression = 'neutral',
    this.skinToneId = 1,
  }) : assert(size == 32 || size == 48 || size == 64);

  final String preset;
  final String expression;
  final double size;
  final int skinToneId;

  @override
  Widget build(BuildContext context) {
    final safeId = skinToneId.clamp(1, AvatarSkinTone.catalog.length);
    final tone = AvatarSkinTone.byId(safeId);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: '$preset, $expression',
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.color,
            shape: BoxShape.circle,
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.6),
              width: 1,
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(size * 0.12),
            child: LingAiCharacter.forState(
              activity: 'idle',
              expression: expression,
              decorative: true,
            ),
          ),
        ),
      ),
    );
  }

}

/// Picks [staticChip] in long lists; otherwise builds [liveChip].
class ListAvatarChip extends StatelessWidget {
  const ListAvatarChip({
    super.key,
    required this.listItemCount,
    required this.staticChip,
    required this.liveChip,
  });

  final int listItemCount;
  final Widget staticChip;
  final Widget liveChip;

  @override
  Widget build(BuildContext context) {
    if (ChipStaticPolicy.useStaticForList(listItemCount)) {
      return staticChip;
    }
    return liveChip;
  }
}
