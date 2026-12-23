import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/lingai_conversation_prefs.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_models.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';

String formatLingAiReplyForShare(ConversationPayload ai) {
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

Future<void> showLingAiChatSettingsSheet(PolieModeSurfaceArgs a) async {
  final cs = Theme.of(a.context).colorScheme;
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
