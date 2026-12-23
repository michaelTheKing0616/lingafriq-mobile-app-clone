import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_ui_helpers.dart';
import 'package:lingafriq/screens/ai_chat/roleplay_scenario_selection_screen.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

Widget buildPolieRoleplayModeSurface(PolieModeSurfaceArgs a) {
  final layout = a.layout();
  final cs = Theme.of(a.context).colorScheme;
  const scenes = [
    'Market',
    'Restaurant',
    'Meeting Elder',
    'Job Interview',
    'Family Dinner',
  ];
  const sceneSubtitles = <String, String>{
    'Market': 'Greet the seller, ask prices, and practise polite bargaining.',
    'Restaurant': 'Ask about dishes, order food, and request the bill.',
    'Meeting Elder': 'Use respectful greetings and polite expressions.',
    'Job Interview': 'Introduce yourself clearly and answer common questions.',
    'Family Dinner': 'Join warm table conversation and compliment the meal.',
  };
  const sceneGoals = <String, List<String>>{
    'Market': ['Greet the vendor', 'Ask the price', 'Thank them politely'],
    'Restaurant': ['Ask for a recommendation', 'Place your order', 'Ask for the bill'],
    'Meeting Elder': ['Offer a respectful greeting', 'Introduce yourself', 'Thank them for their time'],
    'Job Interview': ['Introduce your background', 'Share one strength', 'Ask a closing question'],
    'Family Dinner': ['Greet everyone', 'Compliment the meal', 'Share about your day'],
  };
  const modes = <(String, String)>[
    ('bilingual', 'Bilingual'),
    ('hints', 'Hints'),
    ('immersion', 'Immersion'),
  ];

  final scene = a.roleplayScene.value;
  final character = LingAiRoleplayCharacter.forSceneAndLanguage(
    scene: scene,
    language: a.translationTargetLang.value,
  );
  final activeDifficulty = a.roleplayDifficulty.value.toLowerCase().trim();
  final showTranslation = activeDifficulty != 'immersion';
  final showHints = activeDifficulty == 'hints';
  final goals = sceneGoals[scene] ?? const <String>[];

  return Column(
    key: a.key,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      layout.errorBanner(a.modeError),
      // Scene & character header card (fixed layout: portrait + name on row, chips on separate row)
      Padding(
        padding: EdgeInsets.fromLTRB(layout.basePad, layout.basePad, layout.basePad, 8),
        child: layout.card(
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            scene,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: LingAfriqFonts.display,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            sceneSubtitles[scene] ??
                                'Practise natural conversation in ${scene.toLowerCase()}.',
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 13,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      onPressed: () async {
                        final selected = await showModalBottomSheet<String>(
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
                        if (selected != null && selected.isNotEmpty) {
                          a.roleplayScene.value = selected;
                        }
                      },
                      icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                      label: const Text('Scene'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Character row — ALWAYS full width for name/role/mood (never squished next to chips!)
                Row(
                  children: [
                    LingAiCharacterPortrait(character: character, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            character.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          Text(
                            '${character.role} · ${character.mood}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 12.5,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Working Bilingual / Hints / Immersion chips on their OWN row
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    for (final (value, label) in modes)
                      ChoiceChip(
                        label: Text(
                          label,
                          style: LingAfriqFonts.roleStyle(
                            fontSize: 12.5,
                            fontWeight: activeDifficulty == value
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: activeDifficulty == value
                                ? cs.onPrimaryContainer
                                : cs.onSurface,
                          ),
                        ),
                        selected: activeDifficulty == value,
                        selectedColor: cs.primaryContainer,
                        backgroundColor: cs.surfaceContainerLowest,
                        side: BorderSide(
                          color: activeDifficulty == value
                              ? cs.primary
                              : cs.outlineVariant,
                        ),
                        showCheckmark: false,
                        onSelected: (_) {
                          a.roleplayDifficulty.value = value;
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      // Messages or welcoming empty state
      Expanded(
        child: a.roleplayMessages.isEmpty
            ? SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: layout.basePad,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    const LingAiMascot(
                      pose: LingAiMascotPose.welcome,
                      size: 84,
                      decorative: true,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Say hello to ${character.name}',
                      style: TextStyle(
                        fontFamily: LingAfriqFonts.display,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Start with a greeting or pick a goal below.',
                      textAlign: TextAlign.center,
                      style: LingAfriqFonts.roleStyle(
                        fontSize: 13.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    if (goals.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final g in goals)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: cs.surfaceContainerLowest,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: cs.outlineVariant),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 16,
                                    color: cs.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    g,
                                    style: LingAfriqFonts.roleStyle(
                                      fontSize: 12.5,
                                      color: cs.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.symmetric(
                  horizontal: layout.basePad,
                  vertical: 8,
                ),
                itemCount: a.roleplayMessages.length,
                itemBuilder: (ctx, index) {
                  final item = a.roleplayMessages[index];
                  if (item.userText != null) {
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
                            item.userText!,
                            style: LingAfriqFonts.roleStyle(
                              color: cs.onPrimary,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  final ai = item.ai!;
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: layout.screenWidth * 0.86,
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cs.outlineVariant),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                LingAiCharacterPortrait(
                                  character: character,
                                  size: 28,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    character.name,
                                    style: LingAfriqFonts.roleStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Listen',
                                  constraints: const BoxConstraints(
                                    minWidth: 36,
                                    minHeight: 36,
                                  ),
                                  padding: EdgeInsets.zero,
                                  onPressed: () => a.onSpeakText(
                                    ai.characterResponse.targetLang,
                                    languageName: a.translationTargetLang.value,
                                  ),
                                  icon: Icon(
                                    Icons.volume_up_outlined,
                                    size: 18,
                                    color: cs.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ai.characterResponse.targetLang,
                              style: LingAfriqFonts.roleStyle(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w600,
                                fontSize: 15.5,
                              ),
                            ),
                            if (showTranslation &&
                                ai.characterResponse.transliteration != '-' &&
                                ai.characterResponse.transliteration
                                    .trim()
                                    .isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                ai.characterResponse.transliteration,
                                style: LingAfriqFonts.roleStyle(
                                  color: cs.onSurfaceVariant,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            if (showTranslation &&
                                ai.characterResponse.english != '-' &&
                                ai.characterResponse.english
                                    .trim()
                                    .isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                ai.characterResponse.english,
                                style: LingAfriqFonts.roleStyle(
                                  color: cs.onSurfaceVariant,
                                  fontSize: 13.5,
                                ),
                              ),
                            ],
                            if (ai.coaching.feedback.trim().isNotEmpty &&
                                ai.coaching.feedback.trim() != '-') ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Director's note",
                                      style: LingAfriqFonts.roleStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      ai.coaching.feedback,
                                      style: LingAfriqFonts.roleStyle(
                                        fontSize: 12.5,
                                        color: cs.onSurface,
                                      ),
                                    ),
                                    if (showHints &&
                                        ai.coaching.betterPhrasing != null &&
                                        ai.coaching.betterPhrasing!
                                            .trim()
                                            .isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Try: ${ai.coaching.betterPhrasing}',
                                        style: LingAfriqFonts.roleStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: cs.primary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
      // Composer (real voice toggle + line send icon — no fake mic, no globe emoji!)
      SafeArea(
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
      ),
    ],
  );
}
