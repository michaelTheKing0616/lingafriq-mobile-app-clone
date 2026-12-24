import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/lingai_conversation_history.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';
import 'package:lingafriq/widgets/lingai/tone_marked_text.dart';

Future<void> showLingAiConversationSummarySheet(PolieModeSurfaceArgs a) async {
  final session = LingAiConversationSession.fromTurns(
    id: 'conv_${a.translationTargetLang.value.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch}',
    language: a.translationTargetLang.value,
    messages: a.conversationMessages,
  );
  await LingAiConversationHistoryStore.saveSession(session);
  if (!a.context.mounted) return;
  final cs = Theme.of(a.context).colorScheme;

  await showModalBottomSheet<void>(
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
                  pose: LingAiMascotPose.thumbsUp,
                  size: 46,
                  decorative: true,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chat summary',
                        style: TextStyle(
                          fontFamily: LingAfriqFonts.display,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      Text(
                        '${session.language} · saved to History',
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
                Expanded(child: _ChatStatTile(label: 'Your turns', value: '${session.userTurns}')),
                const SizedBox(width: 8),
                Expanded(child: _ChatStatTile(label: 'LingAI replies', value: '${session.aiTurns}')),
                const SizedBox(width: 8),
                Expanded(child: _ChatStatTile(label: 'Suggestions', value: '${session.correctionsCount}')),
              ],
            ),
            if (session.samplePhrases.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Phrases practised',
                style: LingAfriqFonts.roleStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              for (final p in session.samplePhrases)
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
                        child: ToneMarkedText(
                          text: p,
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
                          languageName: session.language,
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

Future<void> showLingAiConversationHistorySheet(PolieModeSurfaceArgs a) async {
  final saved = await LingAiConversationHistoryStore.load();
  if (!a.context.mounted) return;
  final cs = Theme.of(a.context).colorScheme;
  final current = a.conversationMessages.isNotEmpty
      ? LingAiConversationSession.fromTurns(
          id: 'current',
          language: a.translationTargetLang.value,
          messages: a.conversationMessages,
        )
      : null;

  await showModalBottomSheet<void>(
    context: a.context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: cs.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetCtx).height * 0.72,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Chat history',
                style: TextStyle(
                  fontFamily: LingAfriqFonts.display,
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              if (current == null && saved.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      const LingAiMascot(
                        pose: LingAiMascotPose.idle,
                        size: 56,
                        decorative: true,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No saved chats yet. Tap Summary after a chat to save it here.',
                        textAlign: TextAlign.center,
                        style: LingAfriqFonts.roleStyle(
                          fontSize: 13.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      if (current != null)
                        _HistoryRow(session: current, isCurrent: true),
                      for (final s in saved) _HistoryRow(session: s, isCurrent: false),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.session, required this.isCurrent});
  final LingAiConversationSession session;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dateLabel = isCurrent
        ? 'Active chat'
        : session.startedAtIso.split('T').first;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrent ? cs.primaryContainer.withValues(alpha: 0.45) : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                session.language,
                style: LingAfriqFonts.roleStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '· $dateLabel',
                style: LingAfriqFonts.roleStyle(
                  fontSize: 12,
                  color: cs.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                '${session.userTurns + session.aiTurns} turns',
                style: LingAfriqFonts.roleStyle(
                  fontSize: 11.5,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (session.preview.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              session.preview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: LingAfriqFonts.roleStyle(
                fontSize: 13,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChatStatTile extends StatelessWidget {
  const _ChatStatTile({required this.label, required this.value});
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
              fontSize: 11,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
