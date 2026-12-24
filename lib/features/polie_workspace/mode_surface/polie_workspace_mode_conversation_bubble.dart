import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_settings.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_layout.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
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

  return LingAiTapToTranslate(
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
                            color: cs.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (ToneMarkedText.hasAnyToneSignal(ai.messageTarget) &&
                                  !RegExp(r'[*_`#]').hasMatch(ai.messageTarget))
                                ToneMarkedText(
                                  text: ai.messageTarget,
                                  selectable: true,
                                  style: LingAfriqFonts.roleStyle(
                                    color: cs.onSurface,
                                    fontSize: 15,
                                    height: 1.4,
                                  ),
                                )
                              else
                                MarkdownBody(
                                  data: ai.messageTarget,
                                  styleSheet: MarkdownStyleSheet(
                                    p: LingAfriqFonts.roleStyle(
                                      color: cs.onSurface,
                                      fontSize: 15,
                                      height: 1.4,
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
                                      color: cs.surfaceContainerLow,
                                      borderRadius: BorderRadius.circular(10),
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
                                    color: cs.primaryContainer
                                        .withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    'LingAI suggests: ${ai.correction.correction}',
                                    style: LingAfriqFonts.roleStyle(
                                      fontSize: 12.5,
                                      color: cs.onPrimaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                              if (ai.suggestedReplies.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: [
                                    for (final r in ai.suggestedReplies.take(3))
                                      ActionChip(
                                        visualDensity: VisualDensity.compact,
                                        label: Text(
                                          r,
                                          style: LingAfriqFonts.roleStyle(
                                            fontSize: 12,
                                          ),
                                        ),
                                        onPressed: a.isBusy
                                            ? null
                                            : () => a.onSendConversation(r),
                                      ),
                                  ],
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
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: 'Listen',
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 34,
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
                                  IconButton(
                                    tooltip: 'Save to Living Dictionary',
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 34,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onPressed: () async {
                                      final messenger =
                                          ScaffoldMessenger.of(a.context);
                                      try {
                                        await LivingDictionaryService()
                                            .addEntry(
                                          language:
                                              a.translationTargetLang.value,
                                          lemma: ai.messageTarget.trim(),
                                          translation: effectiveTranslations
                                                  .isNotEmpty
                                              ? effectiveTranslations.first.text
                                              : null,
                                          entrySource: 'conversation',
                                          reviewStatus: 'unreviewed',
                                        );
                                        messenger.showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              'Saved to Living Dictionary',
                                            ),
                                          ),
                                        );
                                      } catch (_) {}
                                    },
                                    icon: Icon(
                                      Icons.bookmark_add_outlined,
                                      size: 17,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Copy',
                                    constraints: const BoxConstraints(
                                      minWidth: 34,
                                      minHeight: 34,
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
                                      minWidth: 34,
                                      minHeight: 34,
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
  );
}
