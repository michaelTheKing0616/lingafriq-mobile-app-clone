import 'package:flutter/material.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

/// Unified DeepL-style language pair bar with circular swap button.
class LingAiTranslationLangBar extends StatelessWidget {
  const LingAiTranslationLangBar({
    super.key,
    required this.fromLabel,
    required this.fromValue,
    required this.toLabel,
    required this.toValue,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onSwap,
  });

  final String fromLabel;
  final String fromValue;
  final String toLabel;
  final String toValue;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: LingAiPalette.cardBg(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LingAiPalette.hairline(context)),
      ),
      child: Row(
        children: [
          _LangSlot(caption: fromLabel, value: fromValue, onTap: onPickFrom),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: LingAiPalette.tintWarm(context),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              tooltip: 'Swap languages',
              padding: EdgeInsets.zero,
              onPressed: onSwap,
              icon: Icon(Icons.swap_horiz_rounded, size: 20, color: cs.primary),
            ),
          ),
          _LangSlot(
            caption: toLabel,
            value: toValue,
            onTap: onPickTo,
            alignEnd: true,
          ),
        ],
      ),
    );
  }
}

class _LangSlot extends StatelessWidget {
  const _LangSlot({
    required this.caption,
    required this.value,
    required this.onTap,
    this.alignEnd = false,
  });

  final String caption;
  final String value;
  final VoidCallback onTap;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Column(
            crossAxisAlignment:
                alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                caption.toUpperCase(),
                maxLines: 1,
                style: LingAfriqFonts.roleStyle(
                  fontSize: 10,
                  color: LingAiPalette.secondaryInk(context),
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: LingAfriqFonts.display,
                        fontSize: 15.5,
                        color: cs.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: LingAiPalette.secondaryInk(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Gold direction connector pill between stacked source and target cards.
class LingAiDirectionConnector extends StatelessWidget {
  const LingAiDirectionConnector({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            color: LingAiPalette.gold,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.arrow_downward_rounded,
            size: 16,
            color: LingAiPalette.ink,
          ),
        ),
      ),
    );
  }
}

/// Empty target panel state with expressive mascot and quick starter phrases.
class LingAiTranslationEmptyTarget extends StatelessWidget {
  const LingAiTranslationEmptyTarget({
    super.key,
    required this.targetLanguage,
    required this.starters,
    required this.enabled,
    required this.onPickStarter,
  });

  final String targetLanguage;
  final List<String> starters;
  final bool enabled;
  final ValueChanged<String> onPickStarter;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const LingAiMascot(
                pose: LingAiMascotPose.pointRight,
                size: 62,
                decorative: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ready to translate',
                      style: TextStyle(
                        fontFamily: LingAfriqFonts.display,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Your $targetLanguage translation with tone marks will appear here.',
                      style: LingAfriqFonts.roleStyle(
                        fontSize: 13,
                        color: LingAiPalette.secondaryInk(context),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const LingAiMicroLabel('Try a phrase'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final starter in starters)
                Material(
                  color: LingAiPalette.cardBg(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: LingAiPalette.borderRed(context)),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: enabled ? () => onPickStarter(starter) : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      child: Text(
                        starter,
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
