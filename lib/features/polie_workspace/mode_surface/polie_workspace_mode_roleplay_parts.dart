import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/screens/ai_chat/roleplay_scenario_selection_screen.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';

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
    backgroundColor: LingAiPalette.cardBg(a.context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                fontWeight: FontWeight.w800,
                fontSize: 19,
                color: cs.onSurface,
              ),
            ),
          ),
          for (final s in scenes)
            ListTile(
              leading: LingAiCharacterPortrait(
                character: LingAiRoleplayCharacter.forSceneAndLanguage(
                  scene: s,
                  language: a.translationTargetLang.value,
                ),
                size: 38,
              ),
              title: Text(s, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(sceneSubtitles[s] ?? ''),
              trailing: s == scene
                  ? Icon(Icons.check_circle_rounded, color: cs.primary)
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
                  builder: (_) => RoleplayScenarioSelectionScreen(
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
        color: LingAiPalette.cardBg(a.context),
        border: Border(top: BorderSide(color: LingAiPalette.hairline(a.context))),
      ),
      child: Row(
        children: [
          IconButton.filled(
            tooltip: a.conversationVoiceListening
                ? 'Stop listening'
                : 'Voice input',
            constraints: const BoxConstraints(minWidth: 46, minHeight: 46),
            onPressed: a.isBusy ? null : a.onToggleConversationVoiceInput,
            style: IconButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
            ),
            icon: Icon(
              a.conversationVoiceListening
                  ? Icons.mic_rounded
                  : Icons.mic_none_rounded,
              size: 21,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LingAiComposerFieldBox(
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
                decoration: InputDecoration(
                  hintText: 'Respond to ${character.name}…',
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
            constraints: const BoxConstraints(minWidth: 46, minHeight: 46),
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

/// Tracks which scene goals the learner has checked off during the active session.
final ValueNotifier<Map<String, Set<String>>> lingAiRoleplayCheckedGoals =
    ValueNotifier<Map<String, Set<String>>>(const <String, Set<String>>{});

void toggleLingAiRoleplayGoal(String scene, String goal) {
  final next = <String, Set<String>>{
    for (final e in lingAiRoleplayCheckedGoals.value.entries)
      e.key: Set<String>.from(e.value),
  };
  final set = next.putIfAbsent(scene, () => <String>{});
  if (!set.remove(goal)) set.add(goal);
  lingAiRoleplayCheckedGoals.value = next;
}

/// Honest end-of-scene scorecard based strictly on real session data.
Future<void> showLingAiRoleplaySummarySheet({
  required PolieModeSurfaceArgs a,
  required String scene,
  required LingAiRoleplayCharacter character,
  required List<String> goals,
  required Set<String> checkedGoals,
}) {
  final cs = Theme.of(a.context).colorScheme;
  return showModalBottomSheet<void>(
    context: a.context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: LingAiPalette.cardBg(a.context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetCtx) => SafeArea(
      child: LingAiRoleplayScorecardBody(
        a: a,
        scene: scene,
        character: character,
        goals: goals,
        checkedGoals: checkedGoals,
        cs: cs,
        onDone: () => Navigator.of(sheetCtx).pop(),
      ),
    ),
  );
}

/// Reusable scorecard body so both the modal sheet and visual tests render
/// the exact same end-of-scene summary layout.
class LingAiRoleplayScorecardBody extends StatelessWidget {
  const LingAiRoleplayScorecardBody({
    super.key,
    required this.a,
    required this.scene,
    required this.character,
    required this.goals,
    required this.checkedGoals,
    required this.cs,
    required this.onDone,
  });

  final PolieModeSurfaceArgs a;
  final String scene;
  final LingAiRoleplayCharacter character;
  final List<String> goals;
  final Set<String> checkedGoals;
  final ColorScheme cs;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final userTurns = a.roleplayMessages
        .where((m) => (m.userText ?? '').trim().isNotEmpty)
        .length;
    final replyTurns = a.roleplayMessages.where((m) => m.ai != null).toList();
    final phrases = <String>[];
    for (final r in replyTurns) {
      final t = r.ai!.characterResponse.targetLang.trim();
      if (t.isNotEmpty && !phrases.contains(t) && phrases.length < 5) {
        phrases.add(t);
      }
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: LingAiPalette.tintGold(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: LingAiPalette.gold),
            ),
            child: Row(
              children: [
                const LingAiMascot(
                  pose: LingAiMascotPose.celebrate,
                  size: 62,
                  decorative: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const LingAiMicroLabel('Session complete'),
                      const SizedBox(height: 2),
                      const Text(
                        'Scene summary',
                        style: TextStyle(
                          fontFamily: LingAfriqFonts.display,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: LingAiPalette.ink,
                        ),
                      ),
                      Text(
                        '$scene · with ${character.name}',
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: LingAiPalette.ink.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: LingAiScorecardMetric(
                  label: 'Your turns',
                  value: '$userTurns',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LingAiScorecardMetric(
                  label: 'Replies',
                  value: '${replyTurns.length}',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LingAiScorecardMetric(
                  label: 'Goals',
                  value: '${checkedGoals.length}/${goals.length}',
                  highlight: true,
                ),
              ),
            ],
          ),
          if (phrases.isNotEmpty) ...[
            const SizedBox(height: 18),
            const LingAiMicroLabel('Phrases heard', icon: Icons.volume_up_outlined),
            const SizedBox(height: 8),
            for (final p in phrases)
              Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: LingAiPalette.tintWarm(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: LingAiPalette.warmBorder),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        p,
                        style: lingAiTargetStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Listen',
                      constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
                      padding: EdgeInsets.zero,
                      onPressed: () => a.onSpeakText(
                        p,
                        languageName: a.translationTargetLang.value,
                      ),
                      icon: Icon(Icons.volume_up_outlined, size: 20, color: cs.primary),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            onPressed: onDone,
            child: const Text(
              'Done',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class LingAiRoleplayGoalStrip extends StatelessWidget {
  const LingAiRoleplayGoalStrip({
    super.key,
    required this.scene,
    required this.goals,
  });

  final String scene;
  final List<String> goals;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ValueListenableBuilder<Map<String, Set<String>>>(
      valueListenable: lingAiRoleplayCheckedGoals,
      builder: (_, map, __) {
        final checked = map[scene] ?? const <String>{};
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final (i, g) in goals.indexed)
              Builder(builder: (_) {
                final done = checked.contains(g);
                return FilterChip(
                  selected: done,
                  showCheckmark: false,
                  avatar: Icon(
                    done ? Icons.check_circle_rounded : Icons.circle_outlined,
                    size: 15,
                    color: done ? cs.primary : LingAiPalette.secondaryInk(context),
                  ),
                  label: Text(
                    '${i + 1}. $g',
                    style: LingAfriqFonts.roleStyle(
                      fontSize: 12,
                      fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                      color: done ? cs.onSurface : LingAiPalette.secondaryInk(context),
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  selectedColor: LingAiPalette.tintGold(context),
                  backgroundColor: LingAiPalette.canvasBg(context),
                  side: BorderSide(
                    color: done
                        ? LingAiPalette.gold
                        : LingAiPalette.hairline(context),
                  ),
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => toggleLingAiRoleplayGoal(scene, g),
                );
              }),
          ],
        );
      },
    );
  }
}

class LingAiRoleplayGoalPill extends StatelessWidget {
  const LingAiRoleplayGoalPill({
    super.key,
    required this.scene,
    required this.goal,
    this.number,
  });

  final String scene;
  final String goal;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ValueListenableBuilder<Map<String, Set<String>>>(
      valueListenable: lingAiRoleplayCheckedGoals,
      builder: (_, map, __) {
        final done = (map[scene] ?? const <String>{}).contains(goal);
        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => toggleLingAiRoleplayGoal(scene, goal),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: done
                  ? LingAiPalette.tintRed(context)
                  : LingAiPalette.cardBg(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: done ? cs.primary : LingAiPalette.hairline(context),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  done
                      ? Icons.check_circle_rounded
                      : Icons.check_circle_outline_rounded,
                  size: 16,
                  color: done ? cs.primary : LingAiPalette.secondaryInk(context),
                ),
                const SizedBox(width: 6),
                Text(
                  number == null ? goal : '$number. $goal',
                  style: LingAfriqFonts.roleStyle(
                    fontSize: 12.5,
                    fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
