import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_settings.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_layout.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_phrase_actions.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/tone_marked_text.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:share_plus/share_plus.dart';

Widget buildLingAiReplyBubble({
  required PolieModeSurfaceArgs a,
  required PolieModeSurfaceLayout layout,
  required ColorScheme cs,
  required ConversationPayload ai,
}) {
  String formatReplyForShare(ConversationPayload p) =>
      formatLingAiReplyForShare(p);
  final effectiveTranslations = ai.translations.isNotEmpty
                        ? ai.translations
                        : ((ai.englishTranslation ?? '').trim().isNotEmpty
                              ? [
                                  ConversationTranslation(
                                    lang: 'en',
                                    label: 'English',
                                    text: ai.englishTranslation!.trim(),
                                  ),
                                ]
                              : const <ConversationTranslation>[]);

  return LingAiPhraseScope(
    reply: ai,
    language: a.translationTargetLang.value,
    translations: effectiveTranslations,
    builder: (_, phrase) => LingAiTapToTranslate(
    alwaysShown: a.conversationIncludeEnglishTranslations.value,
    hasTranslations: effectiveTranslations.isNotEmpty,
    child: (bubbleContext, showTranslations) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2, right: 8),
                          child: LingAiGuideAvatar(size: 26),
                        ),
                        Flexible(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: layout.screenWidth * 0.78,
                            ),
                            child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                          decoration: BoxDecoration(
                            color: LingAiPalette.cardBg(bubbleContext),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              topRight: Radius.circular(18),
                              bottomRight: Radius.circular(18),
                              bottomLeft: Radius.circular(4),
                            ),
                            border: Border.all(
                              color: LingAiPalette.hairline(bubbleContext),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                children: [
                                  LingAiMicroLabel(
                                    'LingAI · ${a.translationTargetLang.value}',
                                    color: cs.primary,
                                  ),
                                  const Spacer(),
                                  if (!a.conversationIncludeEnglishTranslations.value &&
                                      effectiveTranslations.isNotEmpty)
                                    LingAiPillBadge(
                                      label: showTranslations
                                          ? 'Hide translation'
                                          : 'Tap to translate',
                                      backgroundColor: LingAiPalette.tintWarm(bubbleContext),
                                      foregroundColor: LingAiPalette.ink,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              // A hidden translation keeps its tap to reveal.
                              LingAiPhraseTapTarget(
                                phrase: showTranslations || effectiveTranslations.isEmpty
                                    ? phrase
                                    : null,
                                child: ToneMarkedText.hasAnyToneSignal(ai.messageTarget) &&
                                  !RegExp(r'[*_`#]').hasMatch(ai.messageTarget)
                                  ?
                                ToneMarkedText(
                                  text: ai.messageTarget,
                                  selectable: phrase == null,
                                  style: lingAiTargetStyle(
                                    color: cs.onSurface,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16.5,
                                    height: 1.38,
                                  ),
                                )
                              :
                                MarkdownBody(
                                  data: ai.messageTarget,
                                  styleSheet: MarkdownStyleSheet(
                                    p: lingAiTargetStyle(
                                      color: cs.onSurface,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 16,
                                      height: 1.38,
                                    ),
                                  ),
                                ),
                              ),
                              if (showTranslations &&
                                  effectiveTranslations.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                for (final t in effectiveTranslations) ...[
                                  Container(
                                    margin: const EdgeInsets.only(top: 4),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: LingAiPalette.canvasBg(bubbleContext),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: LingAiPalette.hairline(bubbleContext),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                t.label,
                                                style:
                                                    LingAfriqFonts.roleStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: cs.onSurfaceVariant,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                t.text,
                                                style:
                                                    LingAfriqFonts.roleStyle(
                                                  fontSize: 13.5,
                                                  color: cs.onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Listen (${t.label})',
                                          constraints: const BoxConstraints(
                                            minWidth: 32,
                                            minHeight: 32,
                                          ),
                                          padding: EdgeInsets.zero,
                                          onPressed: () => a.onSpeakText(
                                            t.text,
                                            languageName: t.label,
                                          ),
                                          icon: Icon(
                                            Icons.volume_up_outlined,
                                            size: 16,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                              if (ai.correction.hasCorrection &&
                                  (ai.correction.correction ?? '')
                                      .trim()
                                      .isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: LingAiPalette.tintGold(bubbleContext),
                                    borderRadius: BorderRadius.circular(10),
                                    border: const Border(
                                      left: BorderSide(color: LingAiPalette.orange, width: 3),
                                    ),
                                  ),
                                  child: Text(
                                    'LingAI suggests: ${ai.correction.correction}',
                                    style: lingAiTargetStyle(
                                      fontSize: 13.5,
                                      color: LingAiPalette.ink,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                              if (ai.newVocab.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                LingAiNewVocabSaver(
                                  language: a.translationTargetLang.value,
                                  words: [
                                    for (final v in ai.newVocab)
                                      (word: v.word, meaning: v.meaning),
                                  ],
                                ),
                              ],
                              if (phrase != null)
                                LingAiStudyPhraseButton(phrase: phrase),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  IconButton(
                                    tooltip: 'Listen',
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onPressed: () => a.onSpeakText(
                                      ai.messageTarget,
                                      languageName:
                                          a.translationTargetLang.value,
                                    ),
                                    icon: Icon(
                                      Icons.volume_up_outlined,
                                      size: 17,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  if (phrase != null)
                                    LingAiSavePhraseButton(phrase: phrase),
                                  IconButton(
                                    tooltip: 'Copy',
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onPressed: () async {
                                      await Clipboard.setData(
                                        ClipboardData(
                                          text: formatReplyForShare(ai),
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      Icons.copy_outlined,
                                      size: 16,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Share',
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onPressed: () =>
                                        Share.share(formatReplyForShare(ai)),
                                    icon: Icon(
                                      Icons.share_outlined,
                                      size: 16,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                            ),
                          ),
                        ),
                      ],
                    ),
  ),
  );
}
