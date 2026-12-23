import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_ui_helpers.dart';
import 'package:lingafriq/screens/ai_chat/roleplay_scenario_selection_screen.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

Future<String?> showLingAiRoleplayScenePicker({
  required PolieModeSurfaceArgs a,
  required ColorScheme cs,
  required List<String> scenes,
  required Map<String, String> sceneSubtitles,
  required String scene,
}) {
  return showModalBottomSheet<String>(
                          context: a.context,
                          showDragHandle: true,
                          backgroundColor: cs.surfaceContainerLowest,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder: (sheetCtx) => SafeArea(
                            child: ListView(
                              shrinkWrap: true,
                              padding: const EdgeInsets.only(bottom: 12),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                                  child: Text(
                                    'Choose a scene',
                                    style: TextStyle(
                                      fontFamily: LingAfriqFonts.display,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 18,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ),
                                for (final s in scenes)
                                  ListTile(
                                    leading: LingAiCharacterPortrait(
                                      character: LingAiRoleplayCharacter
                                          .forSceneAndLanguage(
                                        scene: s,
                                        language: a.translationTargetLang.value,
                                      ),
                                      size: 36,
                                    ),
                                    title: Text(s),
                                    subtitle: Text(sceneSubtitles[s] ?? ''),
                                    trailing: s == scene
                                        ? Icon(Icons.check_rounded, color: cs.primary)
                                        : null,
                                    onTap: () => Navigator.of(sheetCtx).pop(s),
                                  ),
                                const Divider(height: 16),
                                ListTile(
                                  leading: Icon(Icons.explore_outlined, color: cs.primary),
                                  title: const Text('Browse all scenarios'),
                                  onTap: () {
                                    Navigator.of(sheetCtx).pop();
                                    Navigator.of(a.context).push(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            RoleplayScenarioSelectionScreen(
                                              language: a.translationTargetLang.value.toLowerCase(),
                                              languageName: a.translationTargetLang.value,
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
}

Widget buildLingAiRoleplayComposer({
  required PolieModeSurfaceArgs a,
  required ColorScheme cs,
  required LingAiRoleplayCharacter character,
}) {
  return SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLowest,
            border: Border(top: BorderSide(color: cs.outlineVariant)),
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: a.conversationVoiceListening
                    ? 'Stop listening'
                    : 'Voice input',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onPressed: a.isBusy ? null : a.onToggleConversationVoiceInput,
                icon: Icon(
                  a.conversationVoiceListening
                      ? Icons.mic_rounded
                      : Icons.mic_none_rounded,
                  color: a.conversationVoiceListening
                      ? cs.primary
                      : cs.onSurfaceVariant,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: a.roleplayInput,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) {
                    if (!a.isBusy) a.onSendRoleplay();
                  },
                  style: LingAfriqFonts.roleStyle(
                    color: cs.onSurface,
                    fontSize: 15,
                  ),
                  decoration: polieInputDecoration(
                    a.theme,
                    'Respond to ${character.name}...',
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
                onPressed: a.isBusy ? null : a.onSendRoleplay,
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
    ),
  );
}
