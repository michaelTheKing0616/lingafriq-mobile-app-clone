import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:lingafriq/features/polie_workspace/lingai_conversation_prefs.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_composer.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:lingafriq/services/learning/living_dictionary_service.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:share_plus/share_plus.dart';

Widget buildPolieConversationModeSurface(PolieModeSurfaceArgs a) {
  final layout = a.layout();
  final cs = Theme.of(a.context).colorScheme;
  const starterPrompts = <String>[
    'Tell me about your day',
    'Teach me a proverb',
    "Let's talk about food",
  ];

  String formatReplyForShare(ConversationPayload ai) {
    final buf = StringBuffer(ai.messageTarget.trim());
    if (ai.translations.isNotEmpty) {
      for (final t in ai.translations) {
        buf.write('\n[${t.label}] ${t.text}');
      }
    } else if ((ai.englishTranslation ?? '').trim().isNotEmpty) {
      buf.write('\n[English] ${ai.englishTranslation!.trim()}');
    }
    return buf.toString();
  }

  Future<void> openChatSettings() async {
    const styles = <String>['formal', 'humorous', 'witty', 'terse', 'lengthy'];
    await showModalBottomSheet<void>(
      context: a.context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: cs.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final replyLang = LingAiConversationPrefs.replyLanguage.value;
          final transLangs =
              LingAiConversationPrefs.translationLanguages.value;
          final level = LingAiConversationPrefs.learnerLevel.value;
          final style = a.conversationResponseStyle.value;
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Chat settings',
                    style: TextStyle(
                      fontFamily: LingAfriqFonts.display,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'LingAI replies in',
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final (code, label)
                          in LingAiConversationPrefs.replyLanguageOptions)
                        ChoiceChip(
                          label: Text(label),
                          selected: replyLang == code,
                          showCheckmark: false,
                          selectedColor: cs.primaryContainer,
                          side: BorderSide(
                            color: replyLang == code
                                ? cs.primary
                                : cs.outlineVariant,
                          ),
                          onSelected: (_) {
                            LingAiConversationPrefs.replyLanguage.value = code;
                            setSheetState(() {});
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Show translations'),
                    value: a.conversationIncludeEnglishTranslations.value,
                    onChanged: (v) {
                      a.conversationIncludeEnglishTranslations.value = v;
                      setSheetState(() {});
                    },
                  ),
                  if (a.conversationIncludeEnglishTranslations.value) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Translation languages',
                      style: LingAfriqFonts.roleStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final (code, label) in LingAiConversationPrefs
                            .translationLanguageOptions)
                          FilterChip(
                            label: Text(label),
                            selected: transLangs.contains(code),
                            selectedColor: cs.primaryContainer,
                            side: BorderSide(
                              color: transLangs.contains(code)
                                  ? cs.primary
                                  : cs.outlineVariant,
                            ),
                            onSelected: (sel) {
                              final next = [...transLangs];
                              if (sel && !next.contains(code)) {
                                next.add(code);
                              } else if (!sel) {
                                next.remove(code);
                              }
                              LingAiConversationPrefs
                                  .translationLanguages.value = next;
                              setSheetState(() {});
                            },
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Level',
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final (code, label)
                          in LingAiConversationPrefs.levelOptions)
                        ChoiceChip(
                          label: Text(label),
                          selected: level == code,
                          showCheckmark: false,
                          selectedColor: cs.primaryContainer,
                          side: BorderSide(
                            color: level == code
                                ? cs.primary
                                : cs.outlineVariant,
                          ),
                          onSelected: (_) {
                            LingAiConversationPrefs.learnerLevel.value = code;
                            setSheetState(() {});
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Style',
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final s in styles)
                        ChoiceChip(
                          label: Text(s[0].toUpperCase() + s.substring(1)),
                          selected: style == s,
                          showCheckmark: false,
                          selectedColor: cs.primaryContainer,
                          side: BorderSide(
                            color:
                                style == s ? cs.primary : cs.outlineVariant,
                          ),
                          onSelected: (_) {
                            a.conversationResponseStyle.value = s;
                            setSheetState(() {});
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  return Container(
    key: a.key,
    color: cs.surface,
    child: Column(
      children: [
        layout.errorBanner(a.modeError),
        // Compact chat sub-header: Rive guide avatar + honest label + Reply Language pill + Chat Settings
        Container(
          padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            border: Border(bottom: BorderSide(color: cs.outlineVariant)),
          ),
          child: Row(
            children: [
              const LingAiGuideAvatar(size: 32),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'LingAI',
                      maxLines: 1,
                      style: LingAfriqFonts.roleStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: cs.onSurface,
                      ),
                    ),
                    ValueListenableBuilder<String>(
                      valueListenable: LingAiConversationPrefs.replyLanguage,
                      builder: (_, code, __) => Text(
                        'Replies in: ${LingAiConversationPrefs.labelForReplyLanguage(code)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LingAfriqFonts.roleStyle(
                          color: cs.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                onPressed: openChatSettings,
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('Settings'),
              ),
            ],
          ),
        ),
        // Message stream or welcoming empty state with greeting + starter chips
        Expanded(
          child: a.conversationMessages.isEmpty &&
                  !a.conversationStreamingActive
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      const LingAiMascot(
                        pose: LingAiMascotPose.wave,
                        size: 88,
                        decorative: true,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Hello! Ready to practise ${a.translationTargetLang.value}?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: LingAfriqFonts.display,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Write or hold the mic to start talking. Open Settings to pick reply and translation languages.',
                        textAlign: TextAlign.center,
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 14,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final starter in starterPrompts)
                            ActionChip(
                              label: Text(starter),
                              backgroundColor: cs.surfaceContainerLowest,
                              side: BorderSide(color: cs.outlineVariant),
                              onPressed: a.isBusy
                                  ? null
                                  : () => a.onSendConversation(starter),
                            ),
                        ],
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  itemCount: a.conversationMessages.length +
                      (a.conversationStreamingActive ? 1 : 0),
                  itemBuilder: (ctx, index) {
                    if (a.conversationStreamingActive &&
                        index == a.conversationMessages.length) {
                      final streamingText =
                          a.conversationStreamingTarget.trim();
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: layout.screenWidth * 0.80,
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: cs.outlineVariant),
                            ),
                            child: Text(
                              streamingText.isEmpty
                                  ? 'LingAI is thinking...'
                                  : streamingText,
                              style: LingAfriqFonts.roleStyle(
                                color: streamingText.isEmpty
                                    ? cs.onSurfaceVariant
                                    : cs.onSurface,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    final turn = a.conversationMessages[index];
                    if (turn.userText != null) {
                      return Align(
                        alignment: Alignment.centerRight,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: layout.screenWidth * 0.78,
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: cs.primary,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              turn.userText!,
                              style: LingAfriqFonts.roleStyle(
                                color: cs.onPrimary,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    final ai = turn.ai!;
                    if (ai.isError) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: layout.screenWidth * 0.82,
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cs.errorContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ai.errorMessage ??
                                      'LingAI could not reply right now.',
                                  style: LingAfriqFonts.roleStyle(
                                    color: cs.onErrorContainer,
                                    fontSize: 14,
                                  ),
                                ),
                                if ((turn.userMessageForRetry ?? '')
                                    .isNotEmpty) ...[
                                  const SizedBox(height: 6),
                                  TextButton(
                                    onPressed: a.isBusy
                                        ? null
                                        : () => a.onSendConversation(
                                            turn.userMessageForRetry),
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }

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

                    return Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: layout.screenWidth * 0.82,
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
                              if (a.conversationIncludeEnglishTranslations
                                      .value &&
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
                    );
                  },
                ),
        ),
        buildPolieConversationComposer(a, layout),
      ],
    ),
  );
}
