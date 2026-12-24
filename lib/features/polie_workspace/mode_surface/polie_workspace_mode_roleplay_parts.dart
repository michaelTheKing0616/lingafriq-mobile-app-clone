import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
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
                style: IconButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                ),
                icon: Icon(
                  a.conversationVoiceListening
                      ? Icons.mic_rounded
                      : Icons.mic_none_rounded,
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

/// Shows an honest end-of-scene summary based strictly on real session data.
Future<void> showLingAiRoleplaySummarySheet({
  required PolieModeSurfaceArgs a,
  required String scene,
  required LingAiRoleplayCharacter character,
  required List<String> goals,
  required Set<String> checkedGoals,
}) {
  final cs = Theme.of(a.context).colorScheme;
  final userTurns = a.roleplayMessages.where((m) => (m.userText ?? '').trim().isNotEmpty).length;
  final replyTurns = a.roleplayMessages.where((m) => m.ai != null).toList();
  final phrases = <String>[];
  for (final r in replyTurns) {
    final t = r.ai!.characterResponse.targetLang.trim();
    if (t.isNotEmpty && !phrases.contains(t) && phrases.length < 5) {
      phrases.add(t);
    }
  }

  return showModalBottomSheet<void>(
    context: a.context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: cs.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const LingAiMascot(
                  pose: LingAiMascotPose.celebrate,
                  size: 48,
                  decorative: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scene summary',
                        style: TextStyle(
                          fontFamily: LingAfriqFonts.display,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        '$scene · with ${character.name}',
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 13,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _SummaryMetric(
                    label: 'Your turns',
                    value: '$userTurns',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Replies',
                    value: '${replyTurns.length}',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Goals',
                    value: '${checkedGoals.length}/${goals.length}',
                  ),
                ),
              ],
            ),
            if (phrases.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Phrases heard',
                style: LingAfriqFonts.roleStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              for (final p in phrases)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: cs.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          p,
                          style: LingAfriqFonts.roleStyle(
                            fontSize: 13.5,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Listen',
                        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                        padding: EdgeInsets.zero,
                        onPressed: () => a.onSpeakText(
                          p,
                          languageName: a.translationTargetLang.value,
                        ),
                        icon: Icon(Icons.volume_up_outlined, size: 18, color: cs.primary),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: cs.primary,
                foregroundColor: cs.onPrimary,
                minimumSize: const Size.fromHeight(46),
              ),
              onPressed: () => Navigator.of(sheetCtx).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: LingAiPalette.gold.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: LingAiPalette.gold),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontFamily: LingAfriqFonts.display,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: LingAiPalette.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: LingAfriqFonts.roleStyle(
              fontSize: 11.5,
              color: cs.onSurfaceVariant,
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
              FilterChip(
                selected: checked.contains(g),
                label: Text(
                  '$i. $g',
                  style: LingAfriqFonts.roleStyle(
                    fontSize: 11.5,
                    color: checked.contains(g)
                        ? cs.onPrimaryContainer
                        : cs.onSurfaceVariant,
                  ),
                ),
                selectedColor: cs.primaryContainer,
                backgroundColor: cs.surfaceContainerLow,
                side: BorderSide(color: cs.outlineVariant),
                visualDensity: VisualDensity.compact,
                onSelected: (_) => toggleLingAiRoleplayGoal(scene, g),
              ),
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
              color: done ? cs.primaryContainer : cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: done ? cs.primary : cs.outlineVariant,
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
                  color: done ? cs.primary : cs.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Text(
                  number == null ? goal : '$number. $goal',
                  style: LingAfriqFonts.roleStyle(
                    fontSize: 12.5,
                    color: done ? cs.onPrimaryContainer : cs.onSurface,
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
