import 'package:lingafriq/widgets/lingai/lingai_upgrade_widgets.dart';
import 'package:flutter/material.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_args.dart';
import 'package:lingafriq/features/polie_workspace/mode_surface/polie_workspace_mode_surface_layout.dart';
import 'package:lingafriq/features/polie_workspace/polie_workspace_ui_helpers.dart';
import 'package:lingafriq/theme/lingafriq_fonts.dart';
import 'package:lingafriq/widgets/lingai/lingai_characters.dart';

Widget buildPolieTutorPracticePanel(
  PolieModeSurfaceArgs a,
  PolieModeSurfaceLayout layout,
) {
  final cs = Theme.of(a.context).colorScheme;
  final fb = a.tutorFeedback;
  final verdictLower = (fb?.verdict ?? '').toLowerCase();
  final verdictLabel = switch (verdictLower) {
    'correct' => 'Correct',
    'close' => 'Close',
    'incorrect' => 'Try again',
    _ => fb?.verdict ?? '',
  };
  final mascotPose = verdictLower == 'correct'
      ? LingAiMascotPose.thumbsUp
      : (verdictLower == 'close'
            ? LingAiMascotPose.idle
            : LingAiMascotPose.sad);

  return layout.card(
    Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Practice',
            style: TextStyle(
              fontFamily: LingAfriqFonts.display,
              color: cs.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            a.tutorLesson?.practiceQuestion ??
                'How would you apply this concept?',
            style: LingAfriqFonts.roleStyle(
              color: cs.onSurface,
              fontWeight: FontWeight.w600,
              fontSize: 17,
            ),
          ),
          if ((a.tutorLesson?.practiceHint ?? '').trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Hint: ${a.tutorLesson!.practiceHint}',
              style: LingAfriqFonts.roleStyle(
                color: cs.onSurfaceVariant,
                fontSize: 14,
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: a.tutorInput,
            minLines: 2,
            maxLines: 4,
            style: LingAfriqFonts.roleStyle(color: cs.onSurface, fontSize: 15),
            decoration: polieInputDecoration(
              a.theme,
              'Type your answer here...',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (a.onToggleTutorVoiceInput != null) ...[
                Semantics(
                  button: true,
                  label: a.tutorVoiceListening
                      ? 'Stop voice input'
                      : 'Speak your answer',
                  child: IconButton.filled(
                    style: IconButton.styleFrom(
                      minimumSize: const Size(46, 46),
                      backgroundColor: cs.primary,
                      foregroundColor: cs.onPrimary,
                    ),
                    tooltip: a.tutorVoiceListening
                        ? 'Tap to stop recording'
                        : 'Speak answer',
                    onPressed: a.isBusy ? null : a.onToggleTutorVoiceInput,
                    icon: Icon(
                      a.tutorVoiceListening
                          ? Icons.mic_rounded
                          : Icons.mic_none_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: cs.primary,
                    foregroundColor: cs.onPrimary,
                    minimumSize: const Size.fromHeight(46),
                  ),
                  onPressed: a.isBusy || a.tutorLesson == null
                      ? null
                      : a.onCheckTutorAnswer,
                  child: Text(a.isBusy ? 'Checking...' : 'Check answer'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 46),
                ),
                onPressed: () => a.tutorFlipped.value = false,
                child: const Text('Back'),
              ),
            ],
          ),
          if (fb != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      LingAiMascot(pose: mascotPose, size: 40, decorative: true),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          verdictLabel,
                          style: TextStyle(
                            fontFamily: LingAfriqFonts.display,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (fb.encouragement.trim().isNotEmpty &&
                      fb.encouragement != '-') ...[
                    const SizedBox(height: 8),
                    Text(
                      fb.encouragement,
                      style: LingAfriqFonts.roleStyle(
                        color: cs.onSurface,
                        fontSize: 14,
                      ),
                    ),
                  ],
                  if (fb.correction.trim().isNotEmpty &&
                      fb.correction != '-') ...[
                    const SizedBox(height: 8),
                    Text(
                      'Suggested: ${fb.correction}',
                      style: LingAfriqFonts.roleStyle(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                  if (fb.why.trim().isNotEmpty && fb.why != '-') ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(12),
                        border: const Border(
                          left: BorderSide(color: LingAiPalette.orange, width: 3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Why',
                            style: LingAfriqFonts.roleStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: cs.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                      fb.why,
                      style: LingAfriqFonts.roleStyle(
                        color: cs.onSurface,
                        fontSize: 13.5,
                      ),
                    ),
                        ],
                      ),
                    ),
                  ],
                  if (fb.nextStep.trim().isNotEmpty && fb.nextStep != '-') ...[
                    const SizedBox(height: 8),
                    Text(
                      'Next step: ${fb.nextStep}',
                      style: LingAfriqFonts.roleStyle(
                        color: cs.onSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 13.5,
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
  );
}
