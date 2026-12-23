import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/lingai_conversation_prefs.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_bubble.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_composer.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_conversation_settings.dart';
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
