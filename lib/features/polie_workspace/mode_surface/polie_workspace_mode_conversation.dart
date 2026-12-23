import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/lingai_conversation_prefs.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_bubble.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_composer.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_settings.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_sheets.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

Widget buildPolieConversationModeSurface(PolieModeSurfaceArgs a) {
  final layout = a.layout();
  final cs = Theme.of(a.context).colorScheme;
  const starterPrompts = <String>[
    'Tell me about your day',
    'Teach me a proverb',
    "Let's talk about food",
  ];

  Future<void> openChatSettings() => showLingAiChatSettingsSheet(a);
  return Container(
    key: a.key,
    color: cs.surface,
    child: Column(
      children: [
        layout.errorBanner(a.modeError),
        // Compact chat sub-header: guide avatar + directly reachable Reply & Translation language controls
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            border: Border(bottom: BorderSide(color: cs.outlineVariant)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const LingAiGuideAvatar(size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'LingAI',
                      maxLines: 1,
                      style: LingAfriqFonts.roleStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: cs.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Chat history',
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    padding: EdgeInsets.zero,
                    onPressed: () => showLingAiConversationHistorySheet(a),
                    icon: Icon(Icons.history_rounded, size: 19, color: cs.onSurfaceVariant),
                  ),
                  if (a.conversationMessages.isNotEmpty)
                    IconButton(
                      tooltip: 'Chat summary',
                      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                      padding: EdgeInsets.zero,
                      onPressed: () => showLingAiConversationSummarySheet(a),
                      icon: Icon(Icons.summarize_outlined, size: 19, color: cs.primary),
                    ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    onPressed: openChatSettings,
                    icon: const Icon(Icons.tune_rounded, size: 17),
                    label: const Text('Settings'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ValueListenableBuilder<String>(
                      valueListenable: LingAiConversationPrefs.replyLanguage,
                      builder: (_, code, __) => PopupMenuButton<String>(
                        tooltip: 'Choose reply language',
                        initialValue: code,
                        onSelected: (next) {
                          LingAiConversationPrefs.replyLanguage.value = next;
                        },
                        itemBuilder: (_) => [
                          for (final (k, label)
                              in LingAiConversationPrefs.replyLanguageOptions)
                            PopupMenuItem<String>(value: k, child: Text(label)),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: cs.primary.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.record_voice_over_outlined,
                                size: 14,
                                color: cs.onPrimaryContainer,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Reply: ${LingAiConversationPrefs.labelForReplyLanguage(code)}',
                                style: LingAfriqFonts.roleStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 2),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 15,
                                color: cs.onPrimaryContainer,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ValueListenableBuilder<bool>(
                      valueListenable: a.conversationIncludeEnglishTranslations,
                      builder: (_, enabled, __) =>
                          ValueListenableBuilder<List<String>>(
                        valueListenable:
                            LingAiConversationPrefs.translationLanguages,
                        builder: (_, langs, __) => InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: openChatSettings,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: enabled && langs.isNotEmpty
                                  ? cs.tertiaryContainer
                                  : cs.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: enabled && langs.isNotEmpty
                                    ? cs.onTertiaryContainer
                                        .withValues(alpha: 0.16)
                                    : cs.outlineVariant,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.translate_rounded,
                                  size: 14,
                                  color: enabled && langs.isNotEmpty
                                      ? cs.onTertiaryContainer
                                      : cs.onSurfaceVariant,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'Translate: ${LingAiConversationPrefs.formatTranslationLanguages(langs, enabled)}',
                                  style: LingAfriqFonts.roleStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: enabled && langs.isNotEmpty
                                        ? cs.onTertiaryContainer
                                        : cs.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 15,
                                  color: enabled && langs.isNotEmpty
                                      ? cs.onTertiaryContainer
                                      : cs.onSurfaceVariant,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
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

                    return buildLingAiReplyBubble(
                      a: a,
                      layout: layout,
                      cs: cs,
                      ai: ai,
                    );
                  },
                ),
        ),
        buildPolieConversationComposer(a, layout),
      ],
    ),
  );
}
