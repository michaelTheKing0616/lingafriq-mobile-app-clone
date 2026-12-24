import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_language_sheet.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_parsing.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_shared.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_translation_widgets.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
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
  const tones = ['formal', 'casual', 'poetic', 'literal'];
  const quickStarters = [
    'Good morning, how are you?',
    'How much is this?',
    'Thank you very much',
  ];

  Future<void> pickLang(String caption, String value, ValueChanged<String> onSelected) async {
    final picked = await showModalBottomSheet<String>(
      context: a.context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: LingAiPalette.cardBg(a.context),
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
  }

  Widget sourcePanel() {
    final len = a.translationInput.text.length;
    return Container(
      decoration: BoxDecoration(
        color: LingAiPalette.cardBg(a.context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LingAiPalette.hairline(a.context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 14, 0),
            child: Row(
              children: [
                LingAiMicroLabel(a.translationSourceLang.value),
                const Spacer(),
                if (len > 0)
                  Text(
                    '$len',
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: LingAiPalette.secondaryInk(a.context),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
            child: TextField(
              controller: a.translationInput,
              minLines: layout.isPhone ? 4 : 6,
              maxLines: 8,
              style: LingAfriqFonts.roleStyle(
                fontSize: 19,
                fontWeight: FontWeight.w500,
                color: cs.onSurface,
                height: 1.38,
              ),
              decoration: InputDecoration(
                hintText: 'Enter text to translate…',
                hintStyle: LingAfriqFonts.roleStyle(
                  color: LingAiPalette.secondaryInk(a.context).withValues(alpha: 0.7),
                  fontSize: 19,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: LingAiPalette.hairline(a.context)),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 10, 8),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Paste',
                  constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
                  onPressed: () async {
                    final data = await Clipboard.getData('text/plain');
                    final txt = data?.text?.trim() ?? '';
                    if (txt.isNotEmpty) {
                      a.translationInput.text = txt;
                      a.translationInput.selection =
                          TextSelection.collapsed(offset: txt.length);
                    }
                  },
                  icon: Icon(
                    Icons.content_paste_rounded,
                    size: 20,
                    color: LingAiPalette.secondaryInk(a.context),
                  ),
                ),
                IconButton(
                  tooltip: 'Speak',
                  constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
                  onPressed: a.isBusy ? null : a.onToggleConversationVoiceInput,
                  style: a.conversationVoiceListening
                      ? IconButton.styleFrom(
                          backgroundColor: cs.primary,
                          foregroundColor: cs.onPrimary,
                        )
                      : null,
                  icon: Icon(
                    a.conversationVoiceListening
                        ? Icons.mic_rounded
                        : Icons.mic_none_rounded,
                    size: 20,
                    color: a.conversationVoiceListening
                        ? cs.onPrimary
                        : LingAiPalette.secondaryInk(a.context),
                  ),
                ),
                if (a.translationInput.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear',
                    constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
                    onPressed: () => a.translationInput.clear(),
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: LingAiPalette.secondaryInk(a.context),
                    ),
                  ),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    minimumSize: const Size(112, 42),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(21),
                    ),
                  ),
                  onPressed: a.isBusy
                      ? null
                      : () => a.onRunTranslation(a.translationInput.text),
                  icon: Icon(
                    a.isBusy ? Icons.hourglass_top_rounded : Icons.arrow_forward_rounded,
                    size: 17,
                  ),
                  label: Text(
                    a.isBusy ? 'Working…' : 'Translate',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget targetPanel() {
    final toneLabel = a.translationTone.value;
    final capTone = toneLabel.isEmpty
        ? ''
        : toneLabel[0].toUpperCase() + toneLabel.substring(1);
    return Container(
      decoration: BoxDecoration(
        color: LingAiPalette.tintRed(a.context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: LingAiPalette.borderRed(a.context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 14, 0),
            child: Row(
              children: [
                LingAiMicroLabel(a.translationTargetLang.value, color: cs.primary),
                const Spacer(),
                if (capTone.isNotEmpty)
                  LingAiPillBadge(
                    label: capTone,
                    backgroundColor: LingAiPalette.cardBg(a.context),
                    foregroundColor: cs.onSurface,
                    borderColor: LingAiPalette.borderRed(a.context),
                  ),
              ],
            ),
          ),
          if (!hasOutput)
            LingAiTranslationEmptyTarget(
              targetLanguage: a.translationTargetLang.value,
              starters: quickStarters,
              enabled: !a.isBusy,
              onPickStarter: (starter) {
                a.translationInput.text = starter;
                a.onRunTranslation(starter);
              },
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ToneMarkedText(
                    text: primaryOut,
                    selectable: true,
                    style: lingAiTargetStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                      height: 1.3,
                    ),
                  ),
                  if ((a.translationOutput?.culturalNote ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: BoxDecoration(
                        color: LingAiPalette.cardBg(a.context),
                        borderRadius: BorderRadius.circular(12),
                        border: const Border(
                          left: BorderSide(color: LingAiPalette.orange, width: 3.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const LingAiMicroLabel('Cultural note'),
                          const SizedBox(height: 3),
                          Text(
                            a.translationOutput!.culturalNote,
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 13,
                              color: cs.onSurface,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Divider(height: 1, thickness: 1, color: LingAiPalette.borderRed(a.context)),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 10, 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Listen',
                    constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
                    onPressed: () => a.onSpeakText(
                      primaryOut,
                      languageName: a.translationTargetLang.value,
                    ),
                    icon: Icon(Icons.volume_up_outlined, size: 20, color: cs.primary),
                  ),
                  IconButton(
                    tooltip: 'Copy',
                    constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: primaryOut));
                      if (a.context.mounted) {
                        ScaffoldMessenger.of(a.context).showSnackBar(
                          const SnackBar(content: Text('Translation copied')),
                        );
                      }
                    },
                    icon: Icon(Icons.copy_outlined, size: 20, color: cs.onSurface),
                  ),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: LingAiPalette.cardBg(a.context),
                      foregroundColor: cs.primary,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: BorderSide(color: LingAiPalette.borderRed(a.context)),
                      ),
                    ),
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
                          const SnackBar(content: Text('Saved to Living Dictionary')),
                        );
                      } catch (_) {
                        messenger.showSnackBar(
                          const SnackBar(content: Text('Could not save right now')),
                        );
                      }
                    },
                    icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                    label: const Text('Save phrase', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  return SingleChildScrollView(
    key: a.key,
    padding: EdgeInsets.fromLTRB(layout.basePad, 12, layout.basePad, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        layout.errorBanner(a.modeError),
        LingAiTranslationLangBar(
          fromLabel: l10n?.polieTranslationSourceLabel ?? 'From',
          fromValue: a.translationSourceLang.value,
          toLabel: l10n?.polieTranslationTargetLabel ?? 'To',
          toValue: a.translationTargetLang.value,
          onPickFrom: () => pickLang(
            l10n?.polieTranslationSourceLabel ?? 'From',
            a.translationSourceLang.value,
            (v) => a.translationSourceLang.value = v,
          ),
          onPickTo: () => pickLang(
            l10n?.polieTranslationTargetLabel ?? 'To',
            a.translationTargetLang.value,
            (v) => a.translationTargetLang.value = v,
          ),
          onSwap: () async {
            final prev = a.translationSourceLang.value;
            a.translationSourceLang.value = a.translationTargetLang.value;
            a.translationTargetLang.value = prev;
            await a.onTranslationLanguagesChanged();
          },
        ),
        const SizedBox(height: 10),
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
                            fontWeight: FontWeight.w700,
                            color: a.translationTone.value == tone ? cs.onPrimary : cs.onSurface,
                          ),
                        ),
                        selected: a.translationTone.value == tone,
                        selectedColor: cs.primary,
                        backgroundColor: LingAiPalette.cardBg(a.context),
                        side: BorderSide(
                          color: a.translationTone.value == tone
                              ? cs.primary
                              : LingAiPalette.hairline(a.context),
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
            const SizedBox(width: 6),
            Container(
              decoration: BoxDecoration(
                color: LingAiPalette.cardBg(a.context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: LingAiPalette.hairline(a.context)),
              ),
              child: IconButton(
                tooltip: 'History',
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                onPressed: a.onOpenTranslationHistory,
                icon: Icon(Icons.history_rounded, size: 20, color: LingAiPalette.secondaryInk(a.context)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (layout.isPhone) ...[
          sourcePanel(),
          const LingAiDirectionConnector(),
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
          const LingAiMicroLabel('Alternatives'),
          const SizedBox(height: 8),
          Material(
            color: LingAiPalette.cardBg(a.context),
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: LingAiPalette.hairline(a.context)),
            ),
            child: Column(
              children: [
                for (final (i, alt) in effectiveAlternatives.take(5).indexed) ...[
                  if (i > 0) Divider(height: 1, color: LingAiPalette.hairline(a.context)),
                  ListTile(
                    dense: true,
                    title: Text(alt.text, style: lingAiTargetStyle(fontSize: 15, color: cs.onSurface)),
                    subtitle: alt.note.trim().isNotEmpty
                        ? Text(alt.note, style: LingAfriqFonts.roleStyle(fontSize: 12, color: LingAiPalette.secondaryInk(a.context)))
                        : null,
                    trailing: Icon(Icons.north_west_rounded, size: 16, color: cs.primary),
                    onTap: a.isBusy
                        ? null
                        : () {
                            a.translationInput.text = alt.text;
                            a.onRunTranslation(alt.text);
                          },
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
