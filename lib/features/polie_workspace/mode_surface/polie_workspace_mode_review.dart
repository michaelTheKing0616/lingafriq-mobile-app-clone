import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_ui_helpers.dart';
import 'package:lingafriq/screens/vocabulary/living_dictionary_screen.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

Widget buildPolieReviewModeSurface(PolieModeSurfaceArgs a) {
  return _LingAiReviewSurface(args: a);
}

class _LingAiReviewSurface extends StatefulWidget {
  const _LingAiReviewSurface({required this.args});
  final PolieModeSurfaceArgs args;

  @override
  State<_LingAiReviewSurface> createState() => _LingAiReviewSurfaceState();
}

class _LingAiReviewSurfaceState extends State<_LingAiReviewSurface> {
  int _tab = 0; // 0 = Review session, 1 = Insights

  @override
  Widget build(BuildContext context) {
    final a = widget.args;
    final layout = a.layout();
    final cs = Theme.of(context).colorScheme;
    final payload = a.reviewPayload;
    final hasData = payload != null &&
        (payload.wordsSeen > 0 || payload.lessonsDone > 0 || payload.accuracy > 0);
    final periods = const [('week', 'Week'), ('month', 'Month'), ('all', 'All time')];

    return Column(
      key: a.key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(layout.basePad, 12, layout.basePad, 8),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment<int>(value: 0, label: Text('Review')),
                    ButtonSegment<int>(value: 1, label: Text('Insights')),
                  ],
                  selected: <int>{_tab},
                  onSelectionChanged: (sel) {
                    setState(() => _tab = sel.first);
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Refresh',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onPressed: a.isBusy ? null : a.onLoadReview,
                icon: Icon(Icons.refresh_rounded, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              layout.basePad,
              8,
              layout.basePad,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                layout.errorBanner(a.modeError),
                if (_tab == 0) ...[
                  layout.card(
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const LingAiMascot(
                            pose: LingAiMascotPose.idle,
                            size: 80,
                            decorative: true,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            hasData
                                ? 'Ready to practise?'
                                : 'Start building your review deck',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: LingAfriqFonts.display,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            hasData
                                ? 'Review words you learned in Vocabulary and phrases saved to your Living Dictionary.'
                                : 'Save phrases from Translation, Tutor, or Conversation, or rate Vocabulary words Good or Easy.',
                            textAlign: TextAlign.center,
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 14,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: cs.primary,
                              foregroundColor: cs.onPrimary,
                              minimumSize: const Size.fromHeight(46),
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const LivingDictionaryScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.menu_book_outlined, size: 18),
                            label: const Text('Open Living Dictionary'),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(44),
                              side: BorderSide(color: cs.outline),
                              foregroundColor: cs.primary,
                            ),
                            onPressed: a.isBusy ? null : a.onLoadReview,
                            icon: const Icon(Icons.replay_rounded, size: 18),
                            label: Text(
                              a.isBusy ? 'Refreshing...' : 'Refresh summary',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  // Insights tab (separate from active Review!)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (value, label) in periods)
                        poliePeriodChip(
                          context: context,
                          label: label,
                          selected: a.reviewPeriod.value == value,
                          onTap: () {
                            a.reviewPeriod.value = value;
                            a.onLoadReview();
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (!hasData)
                    layout.card(
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            const LingAiMascot(
                              pose: LingAiMascotPose.wave,
                              size: 80,
                              decorative: true,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Not enough data yet',
                              style: TextStyle(
                                fontFamily: LingAfriqFonts.display,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: cs.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Complete a Tutor lesson or review a few Vocabulary cards to see honest progress stats here.',
                              textAlign: TextAlign.center,
                              style: LingAfriqFonts.roleStyle(
                                fontSize: 13.5,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    GridView.count(
                      crossAxisCount: layout.isPhone ? 2 : 4,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: layout.isPhone ? 1.55 : 1.7,
                      children: [
                        polieStatCard(
                          context,
                          'Words seen',
                          '${payload.wordsSeen}',
                          cs.primary,
                        ),
                        polieStatCard(
                          context,
                          'Accuracy',
                          payload.accuracy > 0
                              ? '${payload.accuracy.toStringAsFixed(0)}%'
                              : 'Not yet',
                          cs.primary,
                        ),
                        polieStatCard(
                          context,
                          'Streak',
                          '${payload.streak}d',
                          cs.primary,
                        ),
                        polieStatCard(
                          context,
                          'Tutor sessions',
                          '${payload.lessonsDone}',
                          cs.primary,
                        ),
                      ],
                    ),
                    if (payload.skillBars.values.any((v) => v > 0)) ...[
                      const SizedBox(height: 14),
                      layout.card(
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Skills breakdown',
                                style: TextStyle(
                                  fontFamily: LingAfriqFonts.display,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 10),
                              for (final e in payload.skillBars.entries
                                  .where((e) => e.value > 0)) ...[
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 100,
                                      child: Text(
                                        e.key,
                                        style: LingAfriqFonts.roleStyle(
                                          fontSize: 13,
                                          color: cs.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: e.value.clamp(0.0, 1.0),
                                          minHeight: 7,
                                          backgroundColor:
                                              cs.surfaceContainerHigh,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                            cs.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (payload.coachingParagraph.trim().isNotEmpty &&
                        payload.coachingParagraph.trim() != '-') ...[
                      const SizedBox(height: 14),
                      layout.card(
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Summary',
                                style: TextStyle(
                                  fontFamily: LingAfriqFonts.display,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: cs.onSurface,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                payload.coachingParagraph,
                                style: LingAfriqFonts.roleStyle(
                                  fontSize: 14,
                                  color: cs.onSurface,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (payload.nextSteps.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Next steps',
                        style: TextStyle(
                          fontFamily: LingAfriqFonts.display,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final step in payload.nextSteps) ...[
                        Material(
                          color: cs.surfaceContainerLowest,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: cs.outlineVariant),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const LivingDictionaryScreen(),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          step.title,
                                          style: LingAfriqFonts.roleStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: cs.onSurface,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          step.why,
                                          style: LingAfriqFonts.roleStyle(
                                            fontSize: 13,
                                            color: cs.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    color: cs.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
