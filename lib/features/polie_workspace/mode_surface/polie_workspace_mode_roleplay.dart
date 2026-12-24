import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_roleplay_parts.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
import 'package:lingafriq/widgets/lingai/tone_marked_text.dart';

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
      // Rich scenario card with warm character strip & mode chips
      Padding(
        padding: EdgeInsets.fromLTRB(layout.basePad, 12, layout.basePad, 6),
        child: Container(
          decoration: BoxDecoration(
            color: LingAiPalette.cardBg(a.context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: LingAiPalette.hairline(a.context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 12, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const LingAiMicroLabel('Scenario'),
                          const SizedBox(height: 2),
                          Text(
                            scene,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: LingAfriqFonts.display,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            sceneSubtitles[scene] ??
                                'Practise natural conversation in ${scene.toLowerCase()}.',
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 13,
                              color: LingAiPalette.secondaryInk(a.context),
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: LingAiPalette.tintWarm(a.context),
                        foregroundColor: cs.primary,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(color: LingAiPalette.warmBorder),
                        ),
                      ),
                      onPressed: () async {
                        final selected = await showLingAiRoleplayScenePicker(
                          a: a,
                          cs: cs,
                          scenes: scenes,
                          sceneSubtitles: sceneSubtitles,
                          scene: scene,
                        );
                        if (selected != null && selected.isNotEmpty) {
                          a.roleplayScene.value = selected;
                        }
                      },
                      icon: const Icon(Icons.swap_horiz_rounded, size: 16),
                      label: const Text(
                        'Scene',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: LingAiPalette.tintWarm(a.context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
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
                            style: TextStyle(
                              fontFamily: LingAfriqFonts.display,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                          Text(
                            '${character.role} · ${character.mood}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 12.5,
                              color: LingAiPalette.secondaryInk(a.context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final (value, label) in modes)
                          ChoiceChip(
                            label: Text(
                              label,
                              style: LingAfriqFonts.roleStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: activeDifficulty == value
                                    ? cs.onPrimary
                                    : cs.onSurface,
                              ),
                            ),
                            selected: activeDifficulty == value,
                            selectedColor: cs.primary,
                            backgroundColor: LingAiPalette.canvasBg(a.context),
                            side: BorderSide(
                              color: activeDifficulty == value
                                  ? cs.primary
                                  : LingAiPalette.hairline(a.context),
                            ),
                            showCheckmark: false,
                            onSelected: (_) => a.roleplayDifficulty.value = value,
                          ),
                      ],
                    ),
                    if (a.roleplayMessages.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const LingAiMicroLabel('Scene goals', icon: Icons.flag_outlined),
                          const Spacer(),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 32),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              foregroundColor: cs.primary,
                            ),
                            onPressed: () {
                              final checked =
                                  lingAiRoleplayCheckedGoals.value[scene] ??
                                      const <String>{};
                              showLingAiRoleplaySummarySheet(
                                a: a,
                                scene: scene,
                                character: character,
                                goals: goals,
                                checkedGoals: checked,
                              );
                            },
                            icon: const Icon(Icons.flag_rounded, size: 15),
                            label: const Text(
                              'Finish scene',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (goals.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        LingAiRoleplayGoalStrip(scene: scene, goals: goals),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      // Messages or ELSA/Speak numbered objectives empty state
      Expanded(
        child: a.roleplayMessages.isEmpty
            ? SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(layout.basePad, 10, layout.basePad, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: LingAiGreetingHeading(
                        language: a.translationTargetLang.value,
                        fallback: 'Say hello to ${character.name}',
                        pose: LingAiMascotPose.welcome,
                        mascotSize: 82,
                        compact: true,
                        subtitle:
                            'Open the conversation below or tap a goal as you complete it.',
                      ),
                    ),
                    if (goals.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ValueListenableBuilder<Map<String, Set<String>>>(
                        valueListenable: lingAiRoleplayCheckedGoals,
                        builder: (_, map, __) => LingAiRoleplayObjectiveCard(
                          goals: goals,
                          checkedGoals: map[scene] ?? const <String>{},
                          onToggle: (g) => toggleLingAiRoleplayGoal(scene, g),
                        ),
                      ),
                    ],
                  ],
                ),
              )
            : ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: layout.basePad, vertical: 8),
                itemCount: a.roleplayMessages.length,
                itemBuilder: (ctx, index) {
                  final item = a.roleplayMessages[index];
                  if (item.userText != null) {
                    return Align(
                      alignment: Alignment.centerRight,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: layout.screenWidth * 0.78),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            color: cs.primary,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              topRight: Radius.circular(18),
                              bottomLeft: Radius.circular(18),
                              bottomRight: Radius.circular(4),
                            ),
                          ),
                          child: Text(
                            item.userText!,
                            style: lingAiTargetStyle(
                              color: cs.onPrimary,
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                              height: 1.35,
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
                      constraints: BoxConstraints(maxWidth: layout.screenWidth * 0.88),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: LingAiPalette.cardBg(a.context),
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(18),
                            topRight: Radius.circular(18),
                            bottomRight: Radius.circular(18),
                            bottomLeft: Radius.circular(4),
                          ),
                          border: Border.all(color: LingAiPalette.hairline(a.context)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                LingAiCharacterPortrait(character: character, size: 28),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    character.name,
                                    style: LingAfriqFonts.roleStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: LingAiPalette.secondaryInk(a.context),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Listen',
                                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                                  padding: EdgeInsets.zero,
                                  onPressed: () => a.onSpeakText(
                                    ai.characterResponse.targetLang,
                                    languageName: a.translationTargetLang.value,
                                  ),
                                  icon: Icon(Icons.volume_up_outlined, size: 19, color: cs.primary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ToneMarkedText(
                              text: ai.characterResponse.targetLang,
                              style: lingAiTargetStyle(
                                color: cs.onSurface,
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                                height: 1.35,
                              ),
                            ),
                            if (showTranslation &&
                                ai.characterResponse.transliteration != '-' &&
                                ai.characterResponse.transliteration.trim().isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                ai.characterResponse.transliteration,
                                style: LingAfriqFonts.roleStyle(
                                  color: LingAiPalette.secondaryInk(a.context),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            if (showTranslation &&
                                ai.characterResponse.english != '-' &&
                                ai.characterResponse.english.trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                                decoration: BoxDecoration(
                                  color: LingAiPalette.canvasBg(a.context),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  ai.characterResponse.english,
                                  style: LingAfriqFonts.roleStyle(
                                    color: cs.onSurface,
                                    fontSize: 13.5,
                                  ),
                                ),
                              ),
                            ],
                            if (ai.coaching.feedback.trim().isNotEmpty &&
                                ai.coaching.feedback.trim() != '-') ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                                decoration: BoxDecoration(
                                  color: LingAiPalette.tintGold(a.context),
                                  borderRadius: BorderRadius.circular(12),
                                  border: const Border(
                                    left: BorderSide(color: LingAiPalette.orange, width: 3.5),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const LingAiMicroLabel("Director's note"),
                                    const SizedBox(height: 3),
                                    Text(
                                      ai.coaching.feedback,
                                      style: LingAfriqFonts.roleStyle(
                                        fontSize: 13,
                                        color: cs.onSurface,
                                        height: 1.38,
                                      ),
                                    ),
                                    if (showHints &&
                                        ai.coaching.betterPhrasing != null &&
                                        ai.coaching.betterPhrasing!.trim().isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        'Try: ${ai.coaching.betterPhrasing}',
                                        style: lingAiTargetStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w700,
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
      if (a.roleplayMessages.isNotEmpty &&
          a.roleplayMessages.last.ai?.coaching.betterPhrasing != null)
        LingAiSuggestedRepliesBar(
          replies: [a.roleplayMessages.last.ai!.coaching.betterPhrasing!],
          label: 'Try saying',
          enabled: !a.isBusy,
          onPick: (r) {
            a.roleplayInput.text = r;
            a.roleplayInput.selection = TextSelection.collapsed(offset: r.length);
          },
        ),
      buildLingAiRoleplayComposer(a: a, cs: cs, character: character),
    ],
  );
}
