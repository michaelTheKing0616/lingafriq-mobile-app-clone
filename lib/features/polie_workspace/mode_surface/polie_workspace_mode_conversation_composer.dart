import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_layout.dart';
import 'package:lingafriq/l10n/generated/app_localizations.dart';
import 'package:lingafriq/screens/ai_chat/polie_workspace_shared.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

Widget buildPolieConversationComposer(
  PolieModeSurfaceArgs a,
  PolieModeSurfaceLayout layout,
) {
  final cs = Theme.of(a.context).colorScheme;
  final l10n = AppLocalizations.of(a.context);
  final harvest = PolieHarvestScope.maybeOf(a.context);

  return SafeArea(
    top: false,
    child: Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: LingAiPalette.cardBg(a.context),
        border: Border(top: BorderSide(color: LingAiPalette.hairline(a.context))),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (harvest != null)
            PolieEnhancedConversationBar(
              controller: harvest,
              input: a.conversationInput,
              enabled: !a.isBusy,
              topicPrompt: (topic) => l10n?.polieLetsTalkAbout(topic) ?? 'Let us talk about $topic',
              correctionOnLabel: 'Corrections on',
              correctionOffLabel: 'Corrections off',
            ),
          Row(
            children: [
              Semantics(
                button: true,
                label: a.conversationVoiceListening
                    ? 'Stop listening'
                    : 'Hold to talk in ${a.translationTargetLang.value}',
                child: GestureDetector(
                  onLongPressStart: a.isBusy
                      ? null
                      : (_) => unawaited(a.onStartConversationVoiceInput()),
                  onLongPressEnd: a.isBusy
                      ? null
                      : (_) => unawaited(a.onStopConversationVoiceInput()),
                  onLongPressCancel: a.isBusy
                      ? null
                      : () => unawaited(a.onStopConversationVoiceInput()),
                  child: IconButton(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    onPressed: a.isBusy
                        ? null
                        : () => unawaited(a.onToggleConversationVoiceInput()),
                    style: IconButton.styleFrom(
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                    ),
                    tooltip: a.conversationVoiceListening
                        ? 'Stop listening'
                        : 'Hold to talk',
                    icon: Icon(
                      a.conversationVoiceListening
                          ? Icons.mic_rounded
                          : Icons.mic_none_rounded,
                      size: 20,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LingAiComposerFieldBox(
                  child: TextField(
                    controller: a.conversationInput,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) {
                      if (!a.isBusy) a.onSendConversation();
                    },
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 15,
                      color: cs.onSurface,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Message LingAI…',
                      hintStyle: LingAfriqFonts.roleStyle(
                        color: LingAiPalette.secondaryInk(a.context),
                        fontSize: 14.5,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(vertical: 11),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: 'Send',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                style: IconButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                ),
                onPressed: a.isBusy ? null : () => a.onSendConversation(),
                icon: a.isBusy
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: cs.onPrimary,
                        ),
                      )
                    : const Icon(Icons.send_rounded, size: 20),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
