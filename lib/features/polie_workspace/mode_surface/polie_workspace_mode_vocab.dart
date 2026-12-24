import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_ui_helpers.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/tone_marked_text.dart';

Widget buildPolieVocabModeSurface(PolieModeSurfaceArgs a) {
  final layout = a.layout();
  final cs = Theme.of(a.context).colorScheme;
  const categories = ['Greetings', 'Business', 'Culture', 'Food', 'Travel'];
  const difficulties = ['beginner', 'intermediate', 'advanced', 'mixed'];
  final card = a.vocabCard;
  final reduceMotion = MediaQuery.disableAnimationsOf(a.context);
  final seen = (10 - a.vocabDeckCount).clamp(0, 10);

  return SingleChildScrollView(
    key: a.key,
    padding: EdgeInsets.all(layout.basePad),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        layout.errorBanner(a.modeError),
        // Deck header (clean counts, ZERO debug text, single category row!)
        layout.card(
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.vocabSetName.value,
                            style: TextStyle(
                              fontFamily: LingAfriqFonts.display,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$seen/10 reviewed · ${a.vocabDeckCount} left in session',
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 12.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: difficulties.contains(a.vocabDifficultyTarget.value)
                            ? a.vocabDifficultyTarget.value
                            : 'mixed',
                        isDense: true,
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 13,
                          color: cs.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        items: [
                          for (final d in difficulties)
                            DropdownMenuItem(
                              value: d,
                              child: Text(d[0].toUpperCase() + d.substring(1)),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            a.vocabDifficultyTarget.value = v;
                            a.onLoadVocabCard();
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: seen / 10,
                    minHeight: 5,
                    backgroundColor: cs.surfaceContainerHigh,
                    valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final category in categories) ...[
                        ChoiceChip(
                          label: Text(
                            category,
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 12.5,
                              fontWeight: a.vocabSetName.value == category
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: a.vocabSetName.value == category
                                  ? cs.onPrimary
                                  : cs.onSurface,
                            ),
                          ),
                          selected: a.vocabSetName.value == category,
                          selectedColor: cs.primary,
                          backgroundColor: cs.surfaceContainerLowest,
                          side: BorderSide(
                            color: a.vocabSetName.value == category
                                ? cs.primary
                                : cs.outlineVariant,
                          ),
                          showCheckmark: false,
                          onSelected: (_) {
                            a.vocabSetName.value = category;
                            a.onLoadVocabCard();
                          },
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        // Word card (calm neutral surface, NO dark glow, NO sparkles!)
        if (card == null)
          layout.card(
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  LingAiGreetingHeading(
                    language: a.translationTargetLang.value,
                    fallback: 'Ready for a new word?',
                    pose: LingAiMascotPose.thumbsUp,
                    mascotSize: 108,
                    subtitle:
                        'Words you rate Good or Easy are added straight to your Living Dictionary.',
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: cs.primary,
                        foregroundColor: cs.onPrimary,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      onPressed: a.isBusy ? null : a.onLoadVocabCard,
                      icon: const Icon(Icons.style_outlined, size: 18),
                      label: Text(
                        a.isBusy ? 'Loading…' : 'Next Word',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else ...[
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              HapticFeedback.selectionClick();
              a.vocabReveal.value = !a.vocabReveal.value;
            },
            child: AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 13,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.78),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'AI draft · not yet reviewed',
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurfaceVariant.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      if (polieVocabCardMetaLine(partOfSpeech: card.partOfSpeech, difficulty: card.difficulty).isNotEmpty)
                        Text(
                          polieVocabCardMetaLine(partOfSpeech: card.partOfSpeech, difficulty: card.difficulty),
                          style: LingAfriqFonts.roleStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.45,
                            color: cs.onSurfaceVariant.withValues(alpha: 0.72),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  ToneMarkedText(
                    text: card.word,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: LingAfriqFonts.display,
                      fontSize: 34,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  if (card.pronunciation.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      card.pronunciation,
                      textAlign: TextAlign.center,
                      style: LingAfriqFonts.roleStyle(
                        fontSize: 15,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Center(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                      ),
                      onPressed: () => a.onSpeakText(
                        card.word,
                        languageName: a.translationTargetLang.value,
                      ),
                      icon: const Icon(Icons.volume_up_outlined, size: 18),
                      label: const Text('Listen'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!a.vocabReveal.value)
                    Text(
                      'Tap to reveal',
                      textAlign: TextAlign.center,
                      style: LingAfriqFonts.roleStyle(
                        fontSize: 13.5,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                  else ...[
                    Divider(color: cs.outlineVariant, height: 1),
                    const SizedBox(height: 16),
                    Text(
                      card.english,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: LingAfriqFonts.display,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: cs.primary,
                      ),
                    ),
                    if (card.example.target.trim().isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card.example.target,
                              style: LingAfriqFonts.roleStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: cs.onSurface,
                              ),
                            ),
                            if (card.example.english.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                card.example.english,
                                style: LingAfriqFonts.roleStyle(
                                  fontSize: 13.5,
                                  color: cs.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    if (card.memoryPeg.trim().isNotEmpty &&
                        card.memoryPeg.trim() != '-') ...[
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 16,
                            color: cs.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              card.memoryPeg,
                              style: LingAfriqFonts.roleStyle(
                                fontSize: 13,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if ((card.culturalNote ?? '').trim().isNotEmpty &&
                        card.culturalNote!.trim() != '-') ...[
                      const SizedBox(height: 8),
                      Text(
                        card.culturalNote!,
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Calm brand-aligned SRS buttons (NO stock neon red/orange/green/blue!)
          Row(
            children: [
              Expanded(
                child: polieSrsButton(
                  a.context,
                  'Again',
                  cs.surfaceContainerLowest,
                  a.isBusy ? null : () => a.onScoreSrs('again'),
                  intervalLabel: '1m',
                  foregroundColor: cs.error,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: polieSrsButton(
                  a.context,
                  'Hard',
                  cs.surfaceContainerHigh,
                  a.isBusy ? null : () => a.onScoreSrs('hard'),
                  intervalLabel: '10m',
                  foregroundColor: cs.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: polieSrsButton(
                  a.context,
                  'Good',
                  cs.primaryContainer,
                  a.isBusy ? null : () => a.onScoreSrs('good'),
                  intervalLabel: '1d',
                  foregroundColor: cs.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: polieSrsButton(
                  a.context,
                  'Easy',
                  cs.primary,
                  a.isBusy ? null : () => a.onScoreSrs('easy'),
                  intervalLabel: '4d',
                  foregroundColor: cs.onPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Rating a word Good or Easy adds it to your Living Dictionary.',
            textAlign: TextAlign.center,
            style: LingAfriqFonts.roleStyle(
              fontSize: 12.5,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ],
    ),
  );
}
