import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_language_sheet.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_parsing.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_shared.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/tone_marked_text.dart';

Widget buildPolieTranslationModeSurface(PolieModeSurfaceArgs a) {
  final layout = a.layout();
  final cs = Theme.of(a.context).colorScheme;
  final l10n = AppLocalizations.of(a.context);
  final primaryOut = a.translationOutput?.primary ?? '';
  final hasOutput = primaryOut.trim().isNotEmpty;
  final alternatives = a.translationOutput?.alternatives ?? const <AltItem>[];
  final effectiveAlternatives = !hasOutput
      ? const <AltItem>[]
      : (alternatives.isNotEmpty
            ? alternatives
            : buildFallbackAlternatives(primaryOut, a.translationTone.value));
  final tones = const ['formal', 'casual', 'poetic', 'literal'];

  Widget languagePickerButton({
    required String caption,
    required String value,
    required ValueChanged<String> onSelected,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final picked = await showModalBottomSheet<String>(
            context: a.context,
            isScrollControlled: true,
            showDragHandle: true,
            backgroundColor: cs.surfaceContainerLowest,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (sheetCtx) => PolieLanguageSearchSheet(
              title: caption,
              selectedDisplayName: value,
              onSelected: (opt) => Navigator.of(sheetCtx).pop(opt.displayName),
            ),
          );
          if (picked != null && picked.isNotEmpty) {
            onSelected(picked);
            await a.onTranslationLanguagesChanged();
          }
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      caption,
                      maxLines: 1,
                      style: LingAfriqFonts.roleStyle(
                        fontSize: 11,
                        color: cs.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LingAfriqFonts.roleStyle(
                        fontSize: 14,
                        color: cs.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: cs.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget sourcePanel() => layout.card(
    Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: a.translationInput,
            minLines: layout.isPhone ? 3 : 5,
            maxLines: 6,
            style: LingAfriqFonts.roleStyle(
              fontSize: 17,
              color: cs.onSurface,
            ),
            decoration: InputDecoration(
              hintText: 'Enter text to translate',
              hintStyle: LingAfriqFonts.roleStyle(
                color: cs.onSurfaceVariant,
                fontSize: 16,
              ),
              border: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              IconButton(
                tooltip: 'Paste',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onPressed: () async {
                  final data = await Clipboard.getData('text/plain');
                  final txt = data?.text?.trim() ?? '';
                  if (txt.isNotEmpty) {
                    a.translationInput.text = txt;
                    a.translationInput.selection = TextSelection.collapsed(
                      offset: txt.length,
                    );
                  }
                },
                icon: Icon(
                  Icons.content_paste_rounded,
                  size: 20,
                  color: cs.onSurfaceVariant,
                ),
              ),
              IconButton(
                tooltip: 'Speak',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onPressed: a.isBusy ? null : a.onToggleConversationVoiceInput,
                icon: Icon(
                  a.conversationVoiceListening
                      ? Icons.mic_rounded
                      : Icons.mic_none_rounded,
                  size: 20,
                  color: a.conversationVoiceListening
                      ? cs.primary
                      : cs.onSurfaceVariant,
                ),
              ),
              if (a.translationInput.text.isNotEmpty)
                IconButton(
                  tooltip: 'Clear',
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  onPressed: () => a.translationInput.clear(),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  minimumSize: const Size(96, 40),
                ),
                onPressed: a.isBusy
                    ? null
                    : () => a.onRunTranslation(a.translationInput.text),
                child: Text(a.isBusy ? 'Working...' : 'Translate'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget targetPanel() => layout.card(
    // Target panel on a light brand-red tint (DeepL/Translate stacked panels).
    color: cs.primaryContainer.withValues(alpha: 0.45),
    Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!hasOutput)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  const LingAiMascot(
                    pose: LingAiMascotPose.pointRight,
                    size: 52,
                    decorative: true,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Your translation will appear here.',
                      style: LingAfriqFonts.roleStyle(
                        fontSize: 14.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            ToneMarkedText(
              text: primaryOut,
              selectable: true,
              style: LingAfriqFonts.roleStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
            if ((a.translationOutput?.culturalNote ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  a.translationOutput!.culturalNote,
                  style: LingAfriqFonts.roleStyle(
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  tooltip: 'Listen',
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  onPressed: () => a.onSpeakText(
                    primaryOut,
                    languageName: a.translationTargetLang.value,
                  ),
                  icon: Icon(
                    Icons.volume_up_outlined,
                    size: 20,
                    color: cs.onSurface,
                  ),
                ),
                IconButton(
                  tooltip: 'Copy',
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: primaryOut));
                    if (a.context.mounted) {
                      ScaffoldMessenger.of(a.context).showSnackBar(
                        const SnackBar(content: Text('Translation copied')),
                      );
                    }
                  },
                  icon: Icon(
                    Icons.copy_outlined,
                    size: 20,
                    color: cs.onSurface,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(a.context);
                    try {
                      await LivingDictionaryService().addEntry(
                        language: a.translationTargetLang.value,
                        lemma: primaryOut.trim(),
                        translation: a.translationInput.text.trim(),
                        context: a.translationOutput?.culturalNote.trim(),
                        entrySource: 'translation',
                        reviewStatus: 'unreviewed',
                      );
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Saved to Living Dictionary'),
                        ),
                      );
                    } catch (_) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Could not save right now'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: const Text('Save phrase'),
                ),
              ],
            ),
          ],
        ],
      ),
    ),
  );

  return SingleChildScrollView(
    key: a.key,
    padding: EdgeInsets.all(layout.basePad),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        layout.errorBanner(a.modeError),
        // Language pair bar with swap button
        Row(
          children: [
            languagePickerButton(
              caption: l10n?.polieTranslationSourceLabel ?? 'From',
              value: a.translationSourceLang.value,
              onSelected: (v) => a.translationSourceLang.value = v,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: IconButton(
                tooltip: 'Swap languages',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onPressed: () async {
                  final prev = a.translationSourceLang.value;
                  a.translationSourceLang.value = a.translationTargetLang.value;
                  a.translationTargetLang.value = prev;
                  await a.onTranslationLanguagesChanged();
                },
                icon: Icon(Icons.swap_horiz_rounded, color: cs.onSurface),
              ),
            ),
            languagePickerButton(
              caption: l10n?.polieTranslationTargetLabel ?? 'To',
              value: a.translationTargetLang.value,
              onSelected: (v) => a.translationTargetLang.value = v,
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Single tidy controls row: scrollable register chips + single History button
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final tone in tones) ...[
                      ChoiceChip(
                        label: Text(
                          tone[0].toUpperCase() + tone.substring(1),
                          style: LingAfriqFonts.roleStyle(
                            fontSize: 12.5,
                            fontWeight: a.translationTone.value == tone
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: a.translationTone.value == tone
                                ? cs.onPrimaryContainer
                                : cs.onSurface,
                          ),
                        ),
                        selected: a.translationTone.value == tone,
                        selectedColor: cs.primaryContainer,
                        backgroundColor: cs.surfaceContainerLowest,
                        side: BorderSide(
                          color: a.translationTone.value == tone
                              ? cs.primary
                              : cs.outlineVariant,
                        ),
                        showCheckmark: false,
                        onSelected: (_) => a.translationTone.value = tone,
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: 'History',
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              onPressed: a.onOpenTranslationHistory,
              icon: Icon(Icons.history_rounded, color: cs.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (layout.isPhone) ...[
          sourcePanel(),
          const SizedBox(height: 12),
          targetPanel(),
        ] else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: sourcePanel()),
              const SizedBox(width: 12),
              Expanded(child: targetPanel()),
            ],
          ),
        if (effectiveAlternatives.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            'Alternatives',
            style: TextStyle(
              fontFamily: LingAfriqFonts.display,
              fontWeight: FontWeight.w700,
              fontSize: 15,
              color: cs.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final alt in effectiveAlternatives.take(6))
                ActionChip(
                  label: Text(
                    alt.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: a.isBusy
                      ? null
                      : () {
                          a.translationInput.text = alt.text;
                          a.onRunTranslation(alt.text);
                        },
                ),
            ],
          ),
        ],
      ],
    ),
  );
}
